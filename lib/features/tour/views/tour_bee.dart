import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/motion.dart';
import '../../../core/widgets/brand.dart';

/// The logo's bee head with some depth: it sways in 3D, blinks, looks at what
/// it is explaining and moves its mouth while [talking].
class TourBee extends StatefulWidget {
  const TourBee({
    super.key,
    required this.size,
    this.talking = false,
    this.look = Offset.zero,
  });

  final double size;
  final bool talking;

  /// Where the eyes and the head turn, -1 to 1 each way.
  final Offset look;

  @override
  State<TourBee> createState() => _TourBeeState();
}

class _TourBeeState extends State<TourBee> with SingleTickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));

  bool get _moves =>
      BrandMotion.enabled && calmMotion(_clock.duration!) != Duration.zero;

  @override
  void initState() {
    super.initState();
    if (_moves) _clock.repeat();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, _) {
          final t = _clock.value * 2 * math.pi;
          final speaking = widget.talking && _moves;
          // Syllables: quick, never quite the same twice in a row.
          final mouth = speaking
              ? (math.sin(t * 17).abs() * .7 + math.sin(t * 7).abs() * .3)
              : 0.0;
          final blink = (_clock.value > .92 && _clock.value < .955) ? .08 : 1.0;
          final nod = speaking ? math.sin(t * 8) * .07 : 0.0;
          final turn = widget.look.dx * .38 + math.sin(t) * .16;
          final tilt = -widget.look.dy * .22 + nod;
          return Transform.translate(
            offset: Offset(0, math.sin(t * 2) * widget.size * .035),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0016)
                ..rotateX(tilt)
                ..rotateY(turn),
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _HeadPainter(
                  dark: dark,
                  look: widget.look,
                  turn: turn,
                  blink: blink,
                  mouth: mouth,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeadPainter extends CustomPainter {
  const _HeadPainter({
    required this.dark,
    required this.look,
    required this.turn,
    required this.blink,
    required this.mouth,
  });

  final bool dark;
  final Offset look;
  final double turn;
  final double blink;
  final double mouth;

  @override
  void paint(Canvas canvas, Size size) {
    // The logo's own coordinates: the head's centre is 0,0.
    final scale = size.width / 300;
    canvas
      ..translate(size.width / 2, size.height * .62)
      ..scale(scale);
    final body = dark ? const Color(0xFFFFFFFF) : const Color(0xFF141414);
    final shade = dark ? const Color(0xFFB9C4DA) : const Color(0xFF000000);
    final shine = dark ? const Color(0xFFFFFFFF) : const Color(0xFF5B5B57);
    final ink = dark ? const Color(0xFF0A0A09) : const Color(0xFFFFFFFF);

    final head = Path()
      ..moveTo(0, -98)
      ..cubicTo(64, -98, 118, -58, 118, -2)
      ..cubicTo(118, 54, 66, 98, 0, 98)
      ..cubicTo(-66, 98, -118, 54, -118, -2)
      ..cubicTo(-118, -58, -64, -98, 0, -98)
      ..close();

    canvas.drawPath(
      head,
      Paint()
        ..color = const Color(0xFF2F6BFF).withValues(alpha: .55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34),
    );

    // Antennae sit behind, so they move against the turn.
    final antennae = Paint()
      ..color = body
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    final back = -turn * 34;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(42 * side, -80)
          ..cubicTo(44 * side + back * .4, -118, 66 * side + back, -152,
              92 * side + back, -178 - mouth * 8),
        antennae,
      );
    }

    // A thick edge, then the lit face.
    canvas.drawPath(head.shift(Offset(-turn * 26, 7)), Paint()..color = shade);
    canvas.drawPath(
      head,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-.35 + turn, -.5),
          radius: 1.05,
          colors: [shine, body, Color.lerp(body, shade, .55)!],
          stops: const [0, .55, 1],
        ).createShader(const Rect.fromLTRB(-118, -98, 118, 98)),
    );

    // The face is nearer than the head, so it moves with the turn.
    final face = Offset(turn * 30 + look.dx * 8, look.dy * 12);
    final eye = Paint()..color = ink;
    for (final x in const [-48.0, 48.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -12) + face,
          width: 34,
          height: 62 * blink,
        ),
        eye,
      );
    }
    final lips = Offset(0, 46) + face;
    if (mouth > .08) {
      canvas.drawOval(
        Rect.fromCenter(
            center: lips, width: 40 - mouth * 8, height: 6 + mouth * 32),
        eye,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(lips.dx - 18, lips.dy - 3)
          ..quadraticBezierTo(lips.dx, lips.dy + 13, lips.dx + 18, lips.dy - 3),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_HeadPainter old) =>
      old.dark != dark ||
      old.look != look ||
      old.turn != turn ||
      old.blink != blink ||
      old.mouth != mouth;
}
