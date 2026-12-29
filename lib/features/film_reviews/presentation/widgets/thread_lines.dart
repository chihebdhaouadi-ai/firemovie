import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/home_look.dart';

/// The lines of a thread beside one reply: they come from under the photo of
/// whoever is answered, curve into the photo of each answer and end at the
/// last one.
///
/// Distances are from the reply's start edge and top.
class ThreadLines extends CustomPainter {
  ThreadLines({
    this.passing = const [],
    this.into,
    this.goesOn = false,
    this.photoStart = 0,
    this.photoMiddle = 0,
    this.stem,
    this.stemTop = 0,
    required this.direction,
    // Thin lines need more light on black.
  }) : color = themed(const Color(0x3DFFFFFF), HomeLook.line);

  /// Lines of threads further up that go by on their way down.
  final List<double> passing;

  /// The line this reply hangs on; null at the top level.
  final double? into;

  /// More answers hang on [into] below this one.
  final bool goesOn;

  /// Where this reply's photo begins, and its middle from the top.
  final double photoStart;
  final double photoMiddle;

  /// The line to this reply's own answers, from [stemTop] down.
  final double? stem;
  final double stemTop;

  final TextDirection direction;
  final Color color;

  static const width = 1.5;
  static const _curve = 12.0;

  /// Air between a line and a photo.
  static const gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // One path, so nothing gets darker where lines meet.
    final path = Path();
    void down(double x, double from, double to) => path
      ..moveTo(x, from)
      ..lineTo(x, to);
    for (final x in passing) {
      down(x, 0, size.height);
    }
    if (into case final x?) {
      final bend = photoMiddle - _curve;
      down(x, 0, goesOn ? size.height : bend);
      path
        ..moveTo(x, bend)
        ..arcToPoint(Offset(x + _curve, photoMiddle),
            radius: const Radius.circular(_curve), clockwise: false);
      final end = photoStart - gap;
      if (end > x + _curve) path.lineTo(end, photoMiddle);
    }
    if (stem case final x?) down(x, stemTop, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(ThreadLines old) =>
      old.passing.join(',') != passing.join(',') ||
      old.into != into ||
      old.goesOn != goesOn ||
      old.photoStart != photoStart ||
      old.photoMiddle != photoMiddle ||
      old.stem != stem ||
      old.stemTop != stemTop ||
      old.direction != direction ||
      old.color != color;
}
