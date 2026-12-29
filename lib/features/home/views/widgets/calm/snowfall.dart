import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_palette.dart';

/// The one clock of everything that snows, so two of them cost the page no
/// more drawings than one.
class _SnowClock extends ValueNotifier<double> {
  // Starts well in, so the snow is already there.
  _SnowClock() : super(60);

  static final instance = _SnowClock();

  Timer? _timer;
  int _watched = 0;

  void start() {
    _watched++;
    _timer ??= Timer.periodic(
      SnowTime.frame,
      (_) => value += SnowTime.frame.inMilliseconds / 1000,
    );
  }

  void stop() {
    if (--_watched > 0) return;
    _timer?.cancel();
    _timer = null;
  }
}

/// Seconds of snow for a widget that moves with it. Stands still while the
/// widget is covered or the app is in the background.
mixin SnowTime<T extends StatefulWidget> on State<T> {
  static const frame = Duration(milliseconds: 50);

  final ValueNotifier<double> snowTime =
      ValueNotifier(_SnowClock.instance.value);
  late final AppLifecycleListener _life;
  bool _running = false;
  bool _inFront = true;
  bool _uncovered = true;

  /// Off in tests that wait for the page to settle, and when the device asks
  /// for reduced motion.
  bool get snowing => Snowfall.enabled && calmMotion(frame) != Duration.zero;

  void _tick() => snowTime.value = _SnowClock.instance.value;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onStateChange: (state) {
      _inFront = state == AppLifecycleState.resumed ||
          state == AppLifecycleState.inactive;
      _run();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _uncovered = TickerMode.valuesOf(context).enabled;
    _run();
  }

  void _run([bool gone = false]) {
    final run = !gone && snowing && _inFront && _uncovered;
    if (run == _running) return;
    _running = run;
    if (run) {
      _SnowClock.instance
        ..addListener(_tick)
        ..start();
    } else {
      _SnowClock.instance
        ..removeListener(_tick)
        ..stop();
    }
  }

  @override
  void dispose() {
    _run(true);
    _life.dispose();
    snowTime.dispose();
    super.dispose();
  }
}

/// Snow falling over [child], the top bar: specks far away, small flakes, and
/// now and then a large one out of focus close by. They melt before they
/// reach the bar's lower edge, and let every tap through.
///
/// Drawn 20 times a second from a timer, not at the screen's own rate, so the
/// page behind stays cheap. Still while the bar is covered or the app is in
/// the background, and gone when the device asks for reduced motion.
class Snowfall extends StatefulWidget {
  const Snowfall({super.key, required this.child, this.color, this.appear = 0});

  final Widget child;

  /// Of the snow, where the ground does not follow light and dark.
  final Color? color;

  /// How far a flake falls before it is fully there, for snow that starts in
  /// the middle of a picture instead of at its edge.
  final double appear;

  /// Tests that wait for the page to settle turn it off.
  @visibleForTesting
  static bool enabled = true;

  @override
  State<Snowfall> createState() => _SnowfallState();
}

class _SnowfallState extends State<Snowfall> with SnowTime {
  @override
  Widget build(BuildContext context) {
    if (!snowing) return widget.child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: ClipRect(
                  child: CustomPaint(
                    key: const ValueKey('snowfall'),
                    painter: _SnowPainter(
                      snowTime,
                      widget.color ??
                          // White does not show on paper; a cold grey does.
                          themed(
                              const Color(0xFFFFFFFF), const Color(0xFF6F8798)),
                      widget.appear,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.time, this.color, this.appear) : super(repaint: time);

  final ValueNotifier<double> time;
  final Color color;
  final double appear;

  /// Width of bar for each flake.
  static const _spacing = 20.0;

  /// A steady value from 0 to 1 for flake [i], its [part] and its fall [n].
  static double _pick(int i, int part, [int n = 0]) {
    final v = math.sin(i * 127.1 + part * 311.7 + n * 74.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final count = (size.width / _spacing).ceil();
    for (var i = 0; i < count; i++) {
      final kind = _pick(i, 0);
      // In a small picture a flake this large is only a smudge.
      final near = appear == 0 && i % 24 == 11;
      final flake = near || kind > .55;
      final radius = near
          ? 8 + 2 * _pick(i, 1)
          : flake
              ? 2.6 + 1.6 * _pick(i, 1)
              : .7 + .7 * _pick(i, 1);
      // Closer ones fall faster.
      final speed = near ? 20.0 : (flake ? 11 : 7) + 6 * _pick(i, 2);
      final path = size.height + 2 * radius;
      final fallen = time.value * speed + _pick(i, 3) * path;
      final n = fallen ~/ path;
      final y = fallen % path - radius;
      // Each fall starts somewhere else, so no flake has a lane of its own.
      final x = _pick(i, 4, n) * size.width +
          math.sin(time.value * .6 + i) * (near ? 7 : 4);
      final melt = 1 - Curves.easeIn.transform((y / size.height).clamp(0, 1));
      final come = appear > 0 ? (y / appear).clamp(0.0, 1.0) : 1.0;
      final alpha = (near ? .16 : (flake ? .62 : .5) - .2 * kind) * melt * come;
      if (alpha < .02) continue;

      final at = Offset(x, y);
      if (!flake) {
        canvas.drawCircle(
          at,
          radius,
          Paint()..color = color.withValues(alpha: alpha),
        );
        continue;
      }
      final turn = i + time.value * (i.isEven ? .25 : -.25);
      if (near) {
        // Three soft strokes on top of each other read as out of focus.
        for (final width in const [5.5, 3.6, 2.0]) {
          _star(canvas, at, radius, turn, width, alpha);
        }
      } else {
        _star(canvas, at, radius, turn, 1.1, alpha);
      }
    }
  }

  void _star(Canvas canvas, Offset at, double radius, double turn, double width,
      double alpha) {
    final path = Path();
    for (var arm = 0; arm < 3; arm++) {
      final to = Offset.fromDirection(turn + arm * math.pi / 3, radius);
      path
        ..moveTo(at.dx - to.dx, at.dy - to.dy)
        ..lineTo(at.dx + to.dx, at.dy + to.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = color.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_SnowPainter old) =>
      old.color != color || old.appear != appear;
}
