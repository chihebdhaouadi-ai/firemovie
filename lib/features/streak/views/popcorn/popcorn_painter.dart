import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'popcorn_pile.dart';

/// The bucket's own colours: the same in both themes, as a real one.
abstract final class PopcornColors {
  static const red = Color(0xFFD93A32);
  static const butter = Color(0xFFFFD45E);
  static const cream = Color(0xFFFFF2D6);

  /// The dark of a cinema, and words on butter and cream.
  static const wine = Color(0xFF231316);
}

/// What every piece is put together from, drawn once: a lobe lit from above
/// and its shadow.
abstract final class _Sprites {
  static const cell = 96.0;
  static ui.Image? _image;

  static ui.Image get image => _image ??= _draw();

  static ui.Image _draw() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const middle = Offset(cell / 2, cell / 2);
    const round = cell / 2 - 2;
    canvas.drawCircle(
      middle,
      round,
      Paint()
        ..shader = ui.Gradient.radial(
          middle,
          round,
          const [
            Color(0xFFFFFFFB),
            Color(0xFFFFF9E6),
            Color(0xFFFEEBC0),
            Color(0xFFF2CB80),
            Color(0xFFD9A24C),
          ],
          const [0, .36, .72, .92, 1],
          TileMode.clamp,
          null,
          const Offset(cell / 2 - 13, cell / 2 - 15),
          0,
        ),
    );
    const shade = Offset(cell * 1.5, cell / 2);
    canvas.drawCircle(
      shade,
      cell / 2,
      Paint()
        ..shader = ui.Gradient.radial(shade, cell / 2, const [
          Color(0xB36B3D0A),
          Color(0x6B6B3D0A),
          Color(0x006B3D0A),
        ], const [
          0,
          .62,
          1
        ]),
    );
    return recorder
        .endRecording()
        .toImageSync((cell * 2).toInt(), cell.toInt());
  }
}

/// How a piece has popped: its lobes, back to front, as (x, y, half width) of
/// a piece that is 1 from its middle to its edge.
const _shapes = [
  [
    (-.42, .22, .54),
    (.44, .20, .53),
    (-.18, -.42, .55),
    (.34, -.32, .52),
    (.02, .06, .56),
  ],
  [
    (-.46, -.14, .52),
    (.08, .44, .56),
    (.42, -.20, .56),
    (-.10, -.46, .46),
    (.0, .0, .52),
  ],
  [
    (.44, .14, .55),
    (-.34, .36, .52),
    (-.42, -.26, .54),
    (.14, -.46, .52),
    (.05, .04, .58),
  ],
  [
    (.0, -.48, .54),
    (-.48, .08, .52),
    (.47, .06, .53),
    (.02, .42, .52),
  ],
  [
    (-.34, -.28, .60),
    (.38, -.22, .57),
    (.04, .38, .60),
  ],
];

/// Cream, butter and a little toasted.
const _tones = [
  Color(0xFFFFFFFF),
  Color(0xFFFFFAEB),
  Color(0xFFFFF2CC),
  Color(0xFFFFE7A3),
];

Color _asItIs(Color color) => color;

/// Draws [kernels] in one go, each [half] as wide as it is from its middle.
void _paintPopcorn(
  Canvas canvas,
  List<Kernel> kernels, {
  required double half,
  Color Function(Color) seen = _asItIs,
}) {
  if (kernels.isEmpty) return;
  const cell = _Sprites.cell;
  final sprites = kernels.fold(
      0, (all, one) => all + 1 + _shapes[one.shape % _shapes.length].length);
  final placed = Float32List(sprites * 4);
  final from = Float32List(sprites * 4);
  final tints = Int32List(sprites);
  var at = 0;
  void put(double x, double y, double half, int column, Color tint) {
    final scale = half * 2 / cell;
    final i = at * 4;
    placed
      ..[i] = scale
      ..[i + 1] = 0
      ..[i + 2] = x - half
      ..[i + 3] = y - half;
    from
      ..[i] = column * cell
      ..[i + 1] = 0
      ..[i + 2] = (column + 1) * cell
      ..[i + 3] = cell;
    tints[at++] = tint.toARGB32();
  }

  final shadow = seen(const Color(0xFFFFFFFF));
  for (final kernel in kernels) {
    final wide = half * kernel.size;
    final tone = seen(_tones[kernel.tone % _tones.length]);
    final cos = math.cos(kernel.turn), sin = math.sin(kernel.turn);
    put(kernel.x + wide * .06, kernel.y + wide * .2, wide * 1.12, 1, shadow);
    for (final (x, y, lobe) in _shapes[kernel.shape % _shapes.length]) {
      put(
        kernel.x + (x * cos - y * sin) * wide,
        kernel.y + (x * sin + y * cos) * wide,
        lobe * wide,
        0,
        tone,
      );
    }
  }
  canvas.drawRawAtlas(
    _Sprites.image,
    placed,
    from,
    tints,
    BlendMode.modulate,
    null,
    Paint()..filterQuality = FilterQuality.medium,
  );
}

/// Draws a bucket with its popcorn: see-through, so the day it is on can be
/// read from outside, with the red stripes of the cinema's.
class PopcornPainter extends CustomPainter {
  PopcornPainter({
    required this.pile,
    required this.height,
    required this.foot,
    required this.dark,
    this.waiting,
    this.grounded = true,
    this.faint = false,
  }) : super(repaint: Listenable.merge([pile, if (waiting != null) waiting]));

  final PopcornPile pile;

  /// Of the bucket, from its foot to its rim.
  final double height;

  /// The middle of its foot.
  final Offset foot;
  final bool dark;

  /// Today's piece, which hovers over the bucket until the day counts; it goes
  /// up and down with this.
  final Animation<double>? waiting;

  /// It stands on something, and casts a shadow there.
  final bool grounded;

  /// A day that is still to come.
  final bool faint;

  static const _rim = PopcornPile.rim, _foot = PopcornPile.foot;
  static const _footRound = .04;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(foot.dx + pile.drift * height, foot.dy)
      ..scale(height);
    if (grounded) _shadow(canvas);
    _bucket(canvas, _back);
    final small = pile.small;
    _popcorn(canvas, [
      for (final kernel in pile.kernels)
        if (!kernel.out) kernel
    ]);
    _bucket(canvas, small ? _smallFront : _front);
    final out = [
      for (final kernel in pile.kernels)
        if (kernel.out) kernel
    ]..sort((a, b) => a.depth.compareTo(b.depth));
    if (out.isNotEmpty) _popcorn(canvas, out);
    if (waiting case final waiting?) _hovering(canvas, waiting.value);
    canvas.restore();
  }

  /// Draws [part] where the bucket stands, leans or lies.
  void _bucket(Canvas canvas, void Function(Canvas) part) {
    final lean = pile.lean;
    final edge = lean >= 0 ? _foot : -_foot;
    canvas
      ..save()
      ..translate(edge, 0)
      ..rotate(lean)
      ..translate(-edge, 0)
      ..scale(1 + pile.squash * .5, 1 - pile.squash);
    part(canvas);
    canvas.restore();
  }

  void _shadow(Canvas canvas) {
    final lying = (pile.lean / PopcornPile.lying).clamp(0.0, 1.0);
    final middle = ui.lerpDouble(0, _foot + .46, lying)!;
    final wide = ui.lerpDouble(.37, .62, lying)!;
    final at = Rect.fromCenter(
        center: Offset(middle, .012), width: wide * 2, height: .1);
    canvas.drawOval(
      at,
      Paint()
        ..color = Color(dark ? 0x73000000 : 0x2E4A2A12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .035),
    );
  }

  static final _rimOval = Rect.fromCenter(
      center: const Offset(0, -1), width: _rim * 2, height: .14);
  static final _footOval = Rect.fromCenter(
      center: const Offset(0, -_footRound),
      width: _foot * 2,
      height: _footRound * 2);

  /// The bucket's outline, open at the top.
  static final _sides = Path()
    ..moveTo(-_rim, -1)
    ..lineTo(-_foot, -_footRound)
    ..arcTo(_footOval, math.pi, -math.pi, false)
    ..lineTo(_rim, -1);

  static final _whole = Path.from(_sides)
    ..arcTo(_rimOval, 0, -math.pi, false)
    ..close();

  Color _seen(Color color) =>
      faint ? color.withValues(alpha: color.a * .34) : color;

  /// The glass and the far side of the rim.
  void _back(Canvas canvas) {
    canvas.drawPath(
      _whole,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -1),
          Offset.zero,
          dark
              ? const [Color(0x2EFFF2D6), Color(0x14FFF2D6)]
              : const [Color(0xF2FFFBF2), Color(0xCCFFF3DC)],
        ),
    );
    _ring(canvas, far: true);
  }

  /// The rim, rolled over: a ring that is thickest at the front.
  void _ring(Canvas canvas, {required bool far}) {
    final small = pile.small;
    final outer = Rect.fromCenter(
        center: const Offset(0, -.995),
        width: (_rim + (small ? .055 : .035)) * 2,
        height: small ? .25 : .205);
    final inner = Rect.fromCenter(
        center: Offset(0, small ? -1.025 : -1.016),
        width: (_rim - (small ? .045 : .03)) * 2,
        height: small ? .09 : .094);
    final shine = far
        ? ui.Gradient.linear(
            const Offset(-_rim, 0),
            const Offset(_rim, 0),
            [
              _seen(const Color(0xFFA82620)),
              _seen(const Color(0xFF8E1E1A)),
              _seen(const Color(0xFF7C1815)),
            ],
            const [0, .5, 1],
          )
        : _paint(_rim + .04);
    canvas
      ..save()
      ..clipRect(far
          ? const Rect.fromLTRB(-1, -2, 1, -1)
          : const Rect.fromLTRB(-1, -1.002, 1, 0))
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(outer)
          ..addOval(inner),
        Paint()..shader = shine,
      )
      ..restore();
  }

  /// Red as it is lit: brightest a little left of the middle.
  Shader _paint(double half) => ui.Gradient.linear(
        Offset(-half, 0),
        Offset(half, 0),
        [
          _seen(const Color(0xFFB92B25)),
          _seen(const Color(0xFFEF5348)),
          _seen(PopcornColors.red),
          _seen(const Color(0xFFC22F28)),
          _seen(const Color(0xFF93201B)),
        ],
        const [0, .2, .5, .8, 1],
      );

  /// One printed stripe. It follows the bucket, which is wider at the top.
  static Path _stripe(double at, double half, double top) {
    double x(double side, double up) =>
        (at + side * half) * (_foot + (_rim - _foot) * up) / _foot;
    double y(double x) =>
        -_footRound +
        _footRound * math.sqrt(math.max(0, 1 - x * x / (_foot * _foot)));
    return Path()
      ..moveTo(x(-1, 0), y(at - half))
      ..lineTo(x(-1, top), -top)
      ..arcToPoint(Offset(x(1, top), -top),
          radius: Radius.circular((x(1, top) - x(-1, top)) / 2))
      ..lineTo(x(1, 0), y(at + half))
      ..close();
  }

  static final _stripes = [
    for (final at in [-.175, 0.0, .175]) _stripe(at, .029, .33),
  ];

  /// The same stripes, hardly there, all the way up to the rim.
  static final _tall = [
    for (final at in [-.175, 0.0, .175]) _stripe(at, .029, .97),
  ];

  void _front(Canvas canvas) {
    for (final stripe in _tall) {
      canvas.drawPath(
        stripe,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -.3),
            const Offset(0, -1),
            [
              _seen(PopcornColors.red.withValues(alpha: .3)),
              _seen(PopcornColors.red.withValues(alpha: .07)),
            ],
          ),
      );
    }
    for (final stripe in _stripes) {
      canvas.drawPath(stripe, Paint()..shader = _paint(_foot));
    }
    _shine(canvas);
    canvas.drawPath(
      _sides,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .05
        ..strokeJoin = StrokeJoin.round
        ..shader = _paint(_rim),
    );
    _ring(canvas, far: false);
    _gleam(canvas);
  }

  void _smallFront(Canvas canvas) {
    for (final stripe in _stripes) {
      canvas.drawPath(stripe, Paint()..color = _seen(PopcornColors.red));
    }
    canvas.drawPath(
      _sides,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .085
        ..strokeJoin = StrokeJoin.round
        ..shader = _paint(_rim),
    );
    _ring(canvas, far: false);
  }

  /// Light along the near side of the rim.
  void _gleam(Canvas canvas) => canvas.drawArc(
        Rect.fromCenter(
            center: const Offset(0, -1.006), width: _rim * 2, height: .135),
        math.pi * .1,
        math.pi * .8,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .013
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(
            const Offset(-_rim, 0),
            const Offset(_rim, 0),
            [
              _seen(const Color(0x00FFFFFF)),
              _seen(const Color(0xA6FFFFFF)),
              _seen(const Color(0x00FFFFFF)),
            ],
            const [.04, .3, .9],
          ),
      );

  static final _streak = Path()
    ..moveTo(-.385, -.9)
    ..lineTo(-.31, -.9)
    ..lineTo(-.215, -.16)
    ..lineTo(-.25, -.14)
    ..close();

  /// Light on the glass.
  void _shine(Canvas canvas) {
    canvas
      ..drawPath(
        _streak,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -.9),
            const Offset(0, -.16),
            [
              _seen(Color(dark ? 0x59FFFFFF : 0x99FFFFFF)),
              const Color(0x00FFFFFF),
            ],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .008),
      )
      ..drawLine(
        const Offset(.385, -.88),
        const Offset(.3, -.34),
        Paint()
          ..strokeWidth = .012
          ..strokeCap = StrokeCap.round
          ..color = _seen(Color(dark ? 0x40FFFFFF : 0x80FFFFFF)),
      );
  }

  void _popcorn(Canvas canvas, List<Kernel> kernels) => _paintPopcorn(
        canvas,
        kernels,
        // Larger than the room they take, so they overlap.
        half: pile.radius * (pile.small ? 1.3 : 1.5),
        seen: _seen,
      );

  void _hovering(Canvas canvas, double up) {
    final at = Offset(0, -1.24 - .05 * up);
    canvas.drawCircle(
      at,
      .2,
      Paint()
        ..shader = ui.Gradient.radial(at, .2, [
          PopcornColors.butter.withValues(alpha: dark ? .32 : .5),
          PopcornColors.butter.withValues(alpha: 0),
        ]),
    );
    _popcorn(canvas, [
      Kernel(at.dx, at.dy, shape: 1, tone: 1, size: 1.35, turn: .3 + up * .12),
    ]);
  }

  @override
  bool shouldRepaint(PopcornPainter old) =>
      old.pile != pile ||
      old.height != height ||
      old.foot != foot ||
      old.dark != dark ||
      old.waiting != waiting ||
      old.faint != faint;
}

/// Draws one piece in a square as wide as [wide].
void paintPiece(
  Canvas canvas,
  double wide, {
  int shape = 0,
  int tone = 0,
  double turn = 0,
}) =>
    _paintPopcorn(
      canvas,
      [
        Kernel(wide / 2, wide / 2,
            shape: shape, tone: tone, size: 1, turn: turn),
      ],
      half: wide * .48,
    );

/// One piece of popcorn, for a day that counts.
class PopcornPiece extends StatelessWidget {
  const PopcornPiece({
    super.key,
    required this.size,
    this.shape = 0,
    this.tone = 0,
    this.turn = 0,
  });

  final double size;
  final int shape;
  final int tone;
  final double turn;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size), painter: _PiecePainter(shape, tone, turn));
}

class _PiecePainter extends CustomPainter {
  const _PiecePainter(this.shape, this.tone, this.turn);

  final int shape;
  final int tone;
  final double turn;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPiece(canvas, size.width, shape: shape, tone: tone, turn: turn);

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.shape != shape || old.tone != tone || old.turn != turn;
}
