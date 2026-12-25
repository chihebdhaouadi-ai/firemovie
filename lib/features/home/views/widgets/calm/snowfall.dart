import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_palette.dart';

/// Snow falling over [child], the top bar: specks far away, small flakes, and
/// now and then a large one out of focus close by. They melt before they
/// reach the bar's lower edge, and let every tap through.
///
/// Drawn 20 times a second from a timer, not at the screen's own rate, so the
/// page behind stays cheap. Still while the bar is covered or the app is in
/// the background, and gone when the device asks for reduced motion.
class Snowfall extends StatefulWidget {
  const Snowfall({super.key, required this.child});

  final Widget child;

  /// Tests that wait for the page to settle turn it off.
  @visibleForTesting
  static bool enabled = true;

  @override
  State<Snowfall> createState() => _SnowfallState();
}

class _SnowfallState extends State<Snowfall> {
  static const _frame = Duration(milliseconds: 50);

  /// Seconds of snow so far. Starts well in, so the bar is already full.
  final ValueNotifier<double> _time = ValueNotifier(60);
  late final AppLifecycleListener _life;
  Timer? _timer;
  bool _inFront = true;
  bool _uncovered = true;

  bool get _wanted => Snowfall.enabled && calmMotion(_frame) != Duration.zero;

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

  void _run() {
    if (!(_wanted && _inFront && _uncovered)) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer.periodic(
      _frame,
      (_) => _time.value += _frame.inMilliseconds / 1000,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _life.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_wanted) return widget.child;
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
                      _time,
                      // White does not show on paper; a cold grey does.
                      themed(const Color(0xFFFFFFFF), const Color(0xFF6F8798)),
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
  _SnowPainter(this.time, this.color) : super(repaint: time);

  final ValueNotifier<double> time;
  final Color color;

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
      final near = i % 24 == 11;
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
      final alpha = (near ? .16 : (flake ? .62 : .5) - .2 * kind) * melt;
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
  bool shouldRepaint(_SnowPainter old) => old.color != color;
}
