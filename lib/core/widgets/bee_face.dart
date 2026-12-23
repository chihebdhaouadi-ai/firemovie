import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../motion.dart';

/// What the bee does with its eyes.
enum BeeEyes { open, shut, peek }

/// Something from the film world for the bee to wear.
enum BeeProp {
  none,
  glasses3d,
  shades,
  patch,
  beret,
  crown,
  headphones,
  bowTie
}

/// The bee of the logo, drawn so it can look around and dress up.
///
/// The eyes follow [look] (-1 to 1 each way) and [eyes]; both glide unless the
/// device asks for less motion.
class BeeFace extends StatelessWidget {
  const BeeFace({
    super.key,
    required this.size,
    required this.color,
    required this.eyeColor,
    this.look = Offset.zero,
    this.eyes = BeeEyes.open,
    this.prop = BeeProp.none,
  });

  /// Height; the bee is a little narrower.
  final double size;
  final Color color;
  final Color eyeColor;
  final Offset look;
  final BeeEyes eyes;
  final BeeProp prop;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 220);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: look),
        duration: calmMotion(duration),
        curve: Curves.easeOut,
        builder: (context, look, _) => TweenAnimationBuilder<Offset>(
          // How far each eye is open: dx the first, dy the second.
          tween: Tween(
            end: switch (eyes) {
              BeeEyes.open => const Offset(1, 1),
              BeeEyes.shut => Offset.zero,
              BeeEyes.peek => const Offset(0, 1),
            },
          ),
          duration: calmMotion(duration),
          curve: Curves.easeOut,
          builder: (context, open, _) => CustomPaint(
            size:
                Size(size * BeePainter.box.width / BeePainter.box.height, size),
            painter: BeePainter(
              color: color,
              eyeColor: eyeColor,
              look: look,
              open: open,
              prop: prop,
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the bee in the logo's own coordinates: the head's centre is 0,0.
class BeePainter extends CustomPainter {
  const BeePainter({
    required this.color,
    required this.eyeColor,
    this.look = Offset.zero,
    this.open = const Offset(1, 1),
    this.prop = BeeProp.none,
  });

  final Color color;
  final Color eyeColor;
  final Offset look;
  final Offset open;
  final BeeProp prop;

  /// The logo's bee with a little room for what it wears.
  static const box = Rect.fromLTRB(-140, -200, 140, 128);

  static const _ink = Color(0xFF14110F);
  static const _paper = Color(0xFFFBFAF7);
  static const _red = Color(0xFFD8433B);
  static const _cyan = Color(0xFF2FA9C4);
  static const _gold = Color(0xFFE9B44C);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / box.width, size.height / box.height)
      ..translate(-box.left, -box.top);
    _head(canvas);
    _eyes(canvas);
    _wear(canvas);
    canvas.restore();
  }

  void _head(Canvas canvas) {
    final antennae = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(42 * side, -80)
          ..cubicTo(44 * side, -118, 66 * side, -152, 92 * side, -182),
        antennae,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, -98)
        ..cubicTo(64, -98, 118, -58, 118, -2)
        ..cubicTo(118, 54, 66, 98, 0, 98)
        ..cubicTo(-66, 98, -118, 54, -118, -2)
        ..cubicTo(-118, -58, -64, -98, 0, -98)
        ..close(),
      Paint()..color = color,
    );
  }

  void _eyes(Canvas canvas) {
    final paint = Paint()..color = eyeColor;
    final shift = Offset(look.dx * 20, look.dy * 16);
    for (final (x, open) in [(-48.0, open.dx), (48.0, open.dy)]) {
      final center = Offset(x, -1) + shift;
      if (open < .2) {
        // Shut: a soft curve, as if asleep.
        canvas.drawPath(
          Path()
            ..moveTo(center.dx - 22, center.dy - 4)
            ..quadraticBezierTo(
                center.dx, center.dy + 20, center.dx + 22, center.dy - 4),
          Paint()
            ..color = eyeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 34, height: 66 * open),
        paint,
      );
    }
  }

  void _wear(Canvas canvas) {
    final ink = Paint()..color = _ink;
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    RRect lens(double x, double w, double h, double r) =>
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, -2), width: w, height: h),
          Radius.circular(r),
        );
    switch (prop) {
      case BeeProp.none:
        break;
      case BeeProp.glasses3d:
        canvas
          ..drawLine(
              const Offset(-116, -12), const Offset(116, -12), line(_ink, 14))
          ..drawRRect(lens(-50, 96, 78, 12), ink)
          ..drawRRect(lens(50, 96, 78, 12), ink)
          ..drawRRect(lens(-50, 72, 54, 6), Paint()..color = _red)
          ..drawRRect(lens(50, 72, 54, 6), Paint()..color = _cyan);
      case BeeProp.shades:
        canvas.drawLine(
            const Offset(-116, -22), const Offset(116, -22), line(_ink, 13));
        for (final x in const [-50.0, 50.0]) {
          canvas
            ..drawRRect(lens(x, 88, 76, 30), ink)
            ..drawLine(Offset(x - 22, -10), Offset(x - 6, -26),
                line(_paper.withValues(alpha: .55), 7));
        }
      case BeeProp.patch:
        canvas
          ..drawLine(
              const Offset(-104, -52), const Offset(96, 58), line(_ink, 9))
          ..drawOval(
              Rect.fromCenter(
                  center: const Offset(-48, -8), width: 76, height: 84),
              ink);
      case BeeProp.beret:
        canvas
          ..drawLine(
              const Offset(6, -150), const Offset(14, -170), line(_red, 11))
          ..drawPath(
              Path()
                ..moveTo(-96, -76)
                ..cubicTo(-142, -132, -40, -164, 22, -152)
                ..cubicTo(92, -140, 134, -104, 96, -76)
                ..cubicTo(40, -96, -40, -96, -96, -76)
                ..close(),
              Paint()..color = _red);
      case BeeProp.crown:
        canvas
          ..drawPath(
              Path()
                ..moveTo(-58, -84)
                ..lineTo(-70, -158)
                ..lineTo(-32, -126)
                ..lineTo(0, -172)
                ..lineTo(32, -126)
                ..lineTo(70, -158)
                ..lineTo(58, -84)
                ..quadraticBezierTo(0, -104, -58, -84)
                ..close(),
              Paint()..color = _gold)
          ..drawCircle(const Offset(0, -118), 8, Paint()..color = _red);
      case BeeProp.headphones:
        canvas.drawArc(const Rect.fromLTRB(-122, -128, 122, 116), math.pi,
            math.pi, false, line(_ink, 15));
        for (final x in const [-119.0, 119.0]) {
          canvas
            ..drawRRect(
                RRect.fromRectAndRadius(
                    Rect.fromCenter(
                        center: Offset(x, 4), width: 38, height: 84),
                    const Radius.circular(18)),
                ink)
            ..drawRRect(
                RRect.fromRectAndRadius(
                    Rect.fromCenter(
                        center: Offset(x, 4), width: 12, height: 44),
                    const Radius.circular(6)),
                Paint()..color = _red);
        }
      case BeeProp.bowTie:
        final red = Paint()..color = _red;
        for (final side in const [-1.0, 1.0]) {
          canvas.drawPath(
              Path()
                ..moveTo(0, 100)
                ..lineTo(58 * side, 74)
                ..quadraticBezierTo(68 * side, 100, 58 * side, 126)
                ..close(),
              red);
        }
        canvas.drawCircle(
            const Offset(0, 100), 14, Paint()..color = const Color(0xFF9E2C26));
    }
  }

  @override
  bool shouldRepaint(BeePainter old) =>
      old.color != color ||
      old.eyeColor != eyeColor ||
      old.look != look ||
      old.open != open ||
      old.prop != prop;
}

/// The bee on a round background, as a profile picture.
class BeePortrait extends StatelessWidget {
  const BeePortrait({
    super.key,
    required this.size,
    required this.background,
    this.prop = BeeProp.none,
  });

  final double size;
  final Color background;
  final BeeProp prop;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipOval(
          child: CustomPaint(
            size: Size.square(size),
            painter: _PortraitPainter(background, prop),
          ),
        ),
      );

  /// The picture as a square PNG, for the server.
  static Future<Uint8List> png({
    required Color background,
    required BeeProp prop,
    int side = 512,
  }) async {
    final recorder = ui.PictureRecorder();
    _PortraitPainter(background, prop)
        .paint(Canvas(recorder), Size.square(side.toDouble()));
    final picture = recorder.endRecording();
    final image = await picture.toImage(side, side);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.background, this.prop);

  final Color background;
  final BeeProp prop;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final height = size.height * .66;
    final width = height * BeePainter.box.width / BeePainter.box.height;
    canvas
      ..save()
      ..translate((size.width - width) / 2, size.height * .15);
    BeePainter(
      color: BeePainter._paper,
      eyeColor: background,
      prop: prop,
    ).paint(canvas, Size(width, height));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PortraitPainter old) =>
      old.background != background || old.prop != prop;
}
