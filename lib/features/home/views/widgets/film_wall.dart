import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../../core/motion.dart';
import '../../data/home_models.dart';

/// Where the wall is in picking a film.
enum FilmWallMode { free, rolling, suspense, picked }

/// Thousands of tiny covers in wavy rows, like a crocodile's skin. An eye of
/// magnified covers follows the pointer. Holding, moving and letting go picks
/// the film under the finger; [FilmWallState.roll] throws the eye like a ball
/// that bounces off the edges until it stops on one. The films repeat to fill
/// the wall, so a short list still looks full.
class FilmWall extends StatefulWidget {
  const FilmWall({
    super.key,
    required this.films,
    required this.onModeChanged,
    required this.onPicked,
  });

  final List<Film> films;
  final ValueChanged<FilmWallMode> onModeChanged;

  /// The film it stopped at, after the suspense.
  final ValueChanged<Film> onPicked;

  @override
  State<FilmWall> createState() => FilmWallState();
}

class FilmWallState extends State<FilmWall>
    with SingleTickerProviderStateMixin {
  // A prime, so that repeated films do not line up in columns.
  static const _slots = 397;
  static const _atlasCols = 20;
  static const _shader = 'shaders/film_wall.frag';

  final _random = math.Random();
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  final _covers = <String, ui.Image>{};
  final _streams = <ImageStream, ImageStreamListener>{};
  List<Film> _wall = const [];
  ui.FragmentShader? _program;
  ui.Image? _atlas;
  ui.Image? _small;
  bool _dirty = true;
  double _built = -1;

  FilmWallMode _mode = FilmWallMode.free;
  Size _size = Size.zero;
  Offset? _pointer;
  Offset _lens = Offset.zero;
  Offset _velocity = Offset.zero;
  double _now = 0;
  Duration _last = Duration.zero;
  double _landedAt = 0;
  double _lastRipple = 0;
  double _scale = 1;
  double _zoom = _openZoom;
  bool _held = false;
  Film? _winner;
  String? _previous;
  final _ripples = <({Offset at, double born, double strength})>[];

  static const _openZoom = 5.5;
  // While picking, the eye barely magnifies, so no cover can be made out.
  static const _secretZoom = 2.0;

  @override
  void initState() {
    super.initState();
    _lay();
    _loadShader();
    _ticker.start();
  }

  @override
  void didUpdateWidget(FilmWall oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = {for (final film in widget.films) film.imdbId};
    final before = {for (final film in oldWidget.films) film.imdbId};
    if (ids.length != before.length || !ids.containsAll(before)) {
      _lay();
      reset();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    for (final entry in _streams.entries) {
      entry.key.removeListener(entry.value);
    }
    for (final image in _covers.values) {
      image.dispose();
    }
    _atlas?.dispose();
    _small?.dispose();
    _program?.dispose();
    super.dispose();
  }

  Future<void> _loadShader() async {
    final program = await ui.FragmentProgram.fromAsset(_shader);
    if (mounted) _program = program.fragmentShader();
  }

  /// Which film sits in which place, and asks for the covers not yet here.
  void _lay() {
    _wall = ([...widget.films]..shuffle(_random)).take(_slots).toList();
    _dirty = true;
    for (final film in _wall) {
      final url = film.posterUrl;
      if (url == null || url.isEmpty || _covers.containsKey(film.imdbId)) {
        continue;
      }
      final stream = CachedNetworkImageProvider(_sized(url))
          .resolve(ImageConfiguration.empty);
      final listener = ImageStreamListener((info, _) {
        _covers[film.imdbId]?.dispose();
        _covers[film.imdbId] = info.image.clone();
        info.dispose();
        _dirty = true;
      }, onError: (_, __) {});
      _streams[stream] = listener;
      stream.addListener(listener);
    }
  }

  /// The image server's small size, where it offers one.
  String _sized(String url) =>
      url.contains('._V1_') ? '${url.split('._V1_').first}._V1_SX100.jpg' : url;

  ui.Image _compose(double w, double h) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rows = (_slots / _atlasCols).ceil();
    for (var i = 0; i < _slots; i++) {
      final film = _wall[i % _wall.length];
      final slot =
          Rect.fromLTWH((i % _atlasCols) * w, (i ~/ _atlasCols) * h, w, h);
      final cover = _covers[film.imdbId];
      if (cover == null) {
        // Until the cover arrives, or if it has none.
        final hue = (film.imdbId.hashCode % 360).toDouble();
        canvas.drawRect(slot,
            Paint()..color = HSLColor.fromAHSL(1, hue, .25, .42).toColor());
      } else {
        paintImage(
            canvas: canvas,
            rect: slot,
            image: cover,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium);
      }
    }
    final picture = recorder.endRecording();
    final image =
        picture.toImageSync((_atlasCols * w).toInt(), (rows * h).toInt());
    picture.dispose();
    return image;
  }

  Size get _tile {
    final w = (_size.width / 125).clamp(7.5, 13.0);
    return Size(w, w * 1.75);
  }

  double get _radius => (_size.shortestSide * .27).clamp(100.0, 260.0) * _scale;

  bool get _still => calmMotion(const Duration(seconds: 1)) == Duration.zero;

  void _set(FilmWallMode mode) {
    _mode = mode;
    widget.onModeChanged(mode);
  }

  /// Throws the eye to the left, at a random angle and strength.
  void roll() {
    if (_wall.isEmpty || _size.isEmpty) return;
    _held = false;
    if (_still) {
      // No travel for those who asked for less motion: it is simply there.
      _lens = Offset(_random.nextDouble() * _size.width,
          _random.nextDouble() * _size.height);
      _land(_lens);
      return;
    }
    final angle = math.pi + (_random.nextDouble() - .5) * 1.6;
    _velocity = Offset.fromDirection(
        angle, _size.longestSide * (1.5 + _random.nextDouble() * .9));
    _set(FilmWallMode.rolling);
  }

  /// Back to exploring.
  void reset() {
    _held = false;
    if (_mode == FilmWallMode.free) return;
    _set(FilmWallMode.free);
  }

  void _tick(Duration elapsed) {
    final dt = math.min((elapsed - _last).inMicroseconds / 1e6, 1 / 30);
    _last = elapsed;
    _now = elapsed.inMicroseconds / 1e6;
    if (_size.isEmpty || _wall.isEmpty) return;
    // Covers arrive one by one; take them in now and then.
    if (_dirty && (_built < 0 || _now - _built > .4)) {
      _dirty = false;
      _built = _now;
      _atlas?.dispose();
      _small?.dispose();
      _atlas = _compose(100, 150);
      _small = _compose(12, 18);
    }

    final secret = _mode != FilmWallMode.free;
    var scale = 1.0;
    if (_mode == FilmWallMode.suspense) {
      // A heartbeat before the reveal.
      scale =
          .92 + .16 * math.pow(math.sin((_now - _landedAt) * math.pi * 2.6), 8);
    }
    _scale += (scale - _scale) * math.min(1, dt * 10);
    _zoom += ((secret ? _secretZoom : _openZoom) - _zoom) *
        math.min(1, dt * (secret ? 8 : 3));

    if (_mode == FilmWallMode.suspense && _now - _landedAt > 1.5) {
      _reveal();
    }

    if (_mode == FilmWallMode.rolling) {
      _travel(dt);
    } else {
      // Before the pointer arrives, the eye wanders on its own.
      final target = _pointer ??
          (_still
              ? _size.center(Offset.zero)
              : Offset(_size.width * (.5 + .3 * math.sin(_now * .6)),
                  _size.height * (.5 + .25 * math.sin(_now * .93))));
      // A spring that trails the pointer a little and settles softly.
      _velocity += ((target - _lens) * 120 - _velocity * 19) * dt;
      _lens += _velocity * dt;
    }
    final speed = _velocity.distance;
    if (speed > 90 && _now - _lastRipple > .13) {
      _ripple((speed / 1400).clamp(.15, 1.0));
    }
    _frame.value++;
  }

  void _travel(double dt) {
    // Friction: fast at first, then a slow glide.
    _velocity *= math.exp(-.62 * dt);
    var next = _lens + _velocity * dt;
    final m = _radius * .2;
    var hit = false;
    if (next.dx < m || next.dx > _size.width - m) {
      _velocity = Offset(-_velocity.dx, _velocity.dy);
      next = Offset(next.dx.clamp(m, _size.width - m), next.dy);
      hit = true;
    }
    if (next.dy < m || next.dy > _size.height - m) {
      _velocity = Offset(_velocity.dx, -_velocity.dy);
      next = Offset(next.dx, next.dy.clamp(m, _size.height - m));
      hit = true;
    }
    _lens = next;
    if (hit) _ripple(1);
    if (_velocity.distance < 70) _land(_lens);
  }

  void _ripple(double strength) {
    _lastRipple = _now;
    _ripples.add((at: _lens, born: _now, strength: strength));
    if (_ripples.length > 6) _ripples.removeAt(0);
  }

  // The same layout as the shader's, to know which cover is where.
  double _bend(Offset p) =>
      .6 * math.sin(p.dx / (_tile.width * 9)) +
      .3 * math.sin(p.dx / (_tile.width * 3.7) + p.dy / (_tile.height * 4));

  double _column(double x, int row) {
    final wx = x / _tile.width + (row * .618034) % 1 * 7;
    return wx + .3 * math.sin(wx * 2.1 + row);
  }

  Film _filmOf(int col, int row) =>
      _wall[(col * 7 + row * 53) % _slots % _wall.length];

  Offset _centreOf(int col, int row, Offset near) {
    var p = near;
    for (var i = 0; i < 12; i++) {
      p = Offset(
        p.dx + (col + .5 - _column(p.dx, row)) * _tile.width * .6,
        (row + .5 - _bend(p)) * _tile.height,
      );
    }
    return p;
  }

  /// Settles on the cover nearest [at] and holds its breath.
  void _land(Offset at) {
    final row = (at.dy / _tile.height + _bend(at)).floor();
    var col = _column(at.dx, row).floor();
    // Picking again never gives the film just shown.
    for (var i = 0;
        i < 40 && _filmOf(col, row).imdbId == _previous && _wall.length > 1;
        i++) {
      col++;
    }
    _winner = _filmOf(col, row);
    _pointer = _centreOf(col, row, at);
    _landedAt = _now;
    _set(FilmWallMode.suspense);
    if (_still) _reveal();
  }

  void _reveal() {
    final film = _winner!;
    _previous = film.imdbId;
    _ripple(1);
    _set(FilmWallMode.picked);
    HapticFeedback.mediumImpact();
    widget.onPicked(film);
  }

  void _press(Offset p) {
    if (_mode != FilmWallMode.free) return;
    _held = true;
    _pointer = p;
  }

  void _move(Offset p) {
    if (_mode == FilmWallMode.free) _pointer = p;
  }

  /// Letting go picks the cover under the finger.
  void _release(Offset p) {
    if (!_held || _mode != FilmWallMode.free) return;
    _held = false;
    _land(p);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      if (_size != box.biggest) {
        if (_size.isEmpty) _lens = box.biggest.center(Offset.zero);
        _size = box.biggest;
      }
      return MouseRegion(
        cursor: SystemMouseCursors.precise,
        onHover: (e) => _move(e.localPosition),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _press(e.localPosition),
          onPointerMove: (e) => _move(e.localPosition),
          onPointerUp: (e) => _release(e.localPosition),
          onPointerCancel: (_) => _held = false,
          child: CustomPaint(size: Size.infinite, painter: _WallPainter(this)),
        ),
      );
    });
  }
}

class _WallPainter extends CustomPainter {
  _WallPainter(this.wall) : super(repaint: wall._frame);

  final FilmWallState wall;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = wall._program;
    final atlas = wall._atlas;
    final small = wall._small;
    if (shader == null || atlas == null || small == null) return;
    var i = 0;
    void set(double v) => shader.setFloat(i++, v);
    set(size.width);
    set(size.height);
    set(wall._lens.dx);
    set(wall._lens.dy);
    set(wall._radius);
    set(wall._zoom);
    set(wall._tile.width);
    set(wall._tile.height);
    set(FilmWallState._slots.toDouble());
    set(FilmWallState._atlasCols.toDouble());
    set((FilmWallState._slots / FilmWallState._atlasCols).ceilToDouble());
    for (var n = 0; n < 6; n++) {
      // No waves for those who asked for less motion.
      final r = !wall._still && n < wall._ripples.length
          ? wall._ripples[n]
          : null;
      set(r?.at.dx ?? 0);
      set(r?.at.dy ?? 0);
      set(r == null ? 0 : wall._now - r.born);
      set(r?.strength ?? 0);
    }
    final speed = wall._velocity.distance;
    final pull = speed < 1
        ? Offset.zero
        : wall._velocity / speed * math.min(1, speed / 900);
    set(pull.dx);
    set(pull.dy);
    set(wall._still ? 0 : wall._now);
    shader.setImageSampler(0, atlas);
    shader.setImageSampler(1, small);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_WallPainter old) => true;
}
