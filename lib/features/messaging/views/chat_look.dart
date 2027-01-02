import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/ios_glass.dart';

/// The colours of a chat: sage paper with film drawings, white (or dark)
/// bubbles from others and green ones of mine.
abstract final class ChatLook {
  static Color get paperTop =>
      themed(const Color(0xFF18261C), const Color(0xFFE6EDD9));
  static Color get paperBottom =>
      themed(const Color(0xFF0B130E), const Color(0xFFC9DCCB));
  static Color get drawing =>
      themed(const Color(0x14A9C6B1), const Color(0x1F41604B));

  static Color get theirs =>
      themed(const Color(0xFF1D211E), const Color(0xFFFFFFFF));
  static Color get mine =>
      themed(const Color(0xFF2C4937), const Color(0xFFDDF1D9));

  /// The small print inside my bubbles, over [mine].
  static Color get mineQuiet =>
      themed(const Color(0xFFA9C6B1), const Color(0xFF41604B));

  /// Bars that float over the paper: the name, the message field.
  static Color get bar =>
      themed(const Color(0xF2161A17), const Color(0xF7FFFFFF));

  /// Small words straight on the paper: days, "New messages".
  static Color get chip =>
      themed(const Color(0xB3000000), const Color(0x8C2F4A38));
  static const onChip = Color(0xFFFFFFFF);

  static Color get danger =>
      themed(const Color(0xFFF0806F), const Color(0xFFB3402F));

  /// Behind the letter of someone without a picture.
  static const face = Color(0xFF41604B);

  static const barRadius = 26.0;
  static const bubbleRadius = 16.0;

  /// Rounder on iPhone, as its own messages are.
  static const iosBubbleRadius = 20.0;
}

/// A bar or round button floating over the paper.
class ChatBar extends StatelessWidget {
  const ChatBar({super.key, required this.child, this.radius});

  final Widget child;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final glass = isGlassLook(context);
    final round = BorderRadius.circular(radius ?? ChatLook.barRadius);
    final bar = Material(
      color: glass ? ChatLook.bar.withValues(alpha: .7) : ChatLook.bar,
      shape: RoundedRectangleBorder(
        borderRadius: round,
        side: BorderSide(color: HomeLook.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    if (!glass) return bar;
    return ClipRRect(
      borderRadius: round,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: bar,
      ),
    );
  }
}

/// A few words straight on the paper, such as the day.
class ChatChip extends StatelessWidget {
  const ChatChip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: ChatLook.chip,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: HomeLook.text(13,
                weight: FontWeight.w500, color: ChatLook.onChip, height: 1.35),
          ),
        ),
      );
}

/// The paper behind a chat, drawn over with tickets, reels, clappers,
/// popcorn, stars, 3D glasses and bees.
class ChatPaper extends StatelessWidget {
  const ChatPaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [ChatLook.paperTop, ChatLook.paperBottom],
                  ),
                ),
                child: CustomPaint(painter: _Drawings(ChatLook.drawing)),
              ),
            ),
          ),
          child,
        ],
      );
}

class _Drawings extends CustomPainter {
  _Drawings(this.color);

  final Color color;

  static const _step = 74.0;

  static final List<Path> _all = [
    _ticket(),
    _reel(),
    _clapper(),
    _popcorn(),
    _star(),
    _glasses(),
    _bee(),
  ];

  /// Each fits a 30 by 30 square around the middle.
  static Path _ticket() => Path()
    ..moveTo(-15, -8)
    ..lineTo(15, -8)
    ..lineTo(15, -3)
    ..arcToPoint(const Offset(15, 3),
        radius: const Radius.circular(3), clockwise: false)
    ..lineTo(15, 8)
    ..lineTo(-15, 8)
    ..lineTo(-15, 3)
    ..arcToPoint(const Offset(-15, -3),
        radius: const Radius.circular(3), clockwise: false)
    ..close()
    ..moveTo(6, -5)
    ..lineTo(6, -2)
    ..moveTo(6, 2)
    ..lineTo(6, 5);

  static Path _reel() {
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 13))
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 1.5));
    for (var i = 0; i < 5; i++) {
      path.addOval(Rect.fromCircle(
          center: Offset.fromDirection(i * 2 * math.pi / 5 - math.pi / 2, 7.5),
          radius: 2.8));
    }
    return path;
  }

  static Path _clapper() => Path()
    ..addRRect(RRect.fromRectAndRadius(
        const Rect.fromLTRB(-13, -3, 13, 12), const Radius.circular(3)))
    ..moveTo(-13, -4)
    ..lineTo(12, -11)
    ..moveTo(-7, -5.6)
    ..lineTo(-5, -3)
    ..moveTo(0, -7.6)
    ..lineTo(2, -3)
    ..moveTo(7, -9.6)
    ..lineTo(9, -3);

  static Path _popcorn() => Path()
    ..moveTo(-10, -3)
    ..lineTo(-7, 13)
    ..lineTo(7, 13)
    ..lineTo(10, -3)
    ..close()
    ..moveTo(-3.5, -3)
    ..lineTo(-2.5, 13)
    ..moveTo(3.5, -3)
    ..lineTo(2.5, 13)
    ..addArc(Rect.fromCircle(center: const Offset(-6, -6), radius: 4),
        math.pi * .8, math.pi * 1.1)
    ..addArc(Rect.fromCircle(center: const Offset(0, -9), radius: 4.5), math.pi,
        math.pi)
    ..addArc(Rect.fromCircle(center: const Offset(6, -6), radius: 4),
        math.pi * 1.1, math.pi * 1.1);

  static Path _star() {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final at =
          Offset.fromDirection(i * math.pi / 5 - math.pi / 2, i.isEven ? 9 : 4);
      i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
    }
    return path..close();
  }

  static Path _glasses() => Path()
    ..addRRect(RRect.fromRectAndRadius(
        const Rect.fromLTRB(-14, -5, -2, 5), const Radius.circular(3)))
    ..addRRect(RRect.fromRectAndRadius(
        const Rect.fromLTRB(2, -5, 14, 5), const Radius.circular(3)))
    ..moveTo(-2, -1)
    ..lineTo(2, -1);

  static Path _bee() => Path()
    ..addOval(const Rect.fromLTRB(-9, -5, 9, 7))
    ..moveTo(-2, -4.6)
    ..lineTo(-2, 6.6)
    ..moveTo(3, -4.4)
    ..lineTo(3, 6.4)
    ..addOval(const Rect.fromLTRB(-7, -13, 0, -4.5))
    ..addOval(const Rect.fromLTRB(0, -13, 7, -4.5));

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final random = math.Random(11);
    var last = -1;
    canvas.clipRect(Offset.zero & size);
    for (var row = 0; row * _step < size.height + _step; row++) {
      for (var column = 0; column < 40; column++) {
        // Always draws all 40 numbers, so a wider window adds drawings and
        // moves none.
        final turn = random.nextDouble() * 1.2 - .6;
        final dx = random.nextDouble() * 18 - 9;
        final dy = random.nextDouble() * 18 - 9;
        var which = random.nextInt(_all.length);
        if (which == last) which = (which + 1) % _all.length;
        last = which;
        final x = column * _step + (row.isOdd ? _step / 2 : 0) + dx;
        if (x > size.width + 20) continue;
        canvas
          ..save()
          ..translate(x, row * _step + 30 + dy)
          ..rotate(turn)
          ..drawPath(_all[which], pen)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Drawings old) => old.color != color;
}
