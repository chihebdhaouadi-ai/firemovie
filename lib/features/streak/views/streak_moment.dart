import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/streak_state.dart';
import '../data/streak.dart';
import 'popcorn/popcorn_bucket.dart';
import 'popcorn/popcorn_painter.dart';

/// Shows what just happened to the bucket, over any page: a capsule of glass
/// that comes down from the top with the bucket in it, and goes by itself.
///
/// Today's popcorn pops where the person [touched] and flies in. A bucket that
/// spills lets its popcorn fall down the page.
class StreakMomentLayer extends StatefulWidget {
  const StreakMomentLayer({
    super.key,
    required this.moment,
    required this.onOpen,
    required this.onGone,
    this.touched,
  });

  final StreakMoment moment;
  final Offset? touched;

  /// The capsule was tapped.
  final VoidCallback onOpen;
  final VoidCallback onGone;

  @override
  State<StreakMomentLayer> createState() => _StreakMomentLayerState();
}

class _StreakMomentLayerState extends State<StreakMomentLayer>
    with TickerProviderStateMixin {
  late final _in = AnimationController(
      vsync: this,
      duration: IosMotion.enter,
      reverseDuration: const Duration(milliseconds: 260));
  late final _arrived = CurvedAnimation(
      parent: _in, curve: IosMotion.spring, reverseCurve: Curves.easeIn);
  late final _flight = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 980));
  final _bucket = GlobalKey();
  Timer? _stay;
  bool _ready = false;
  bool _flies = false;

  /// How long there is to read it.
  Duration get _length => switch (widget.moment) {
        BucketFilled() => const Duration(milliseconds: 4600),
        _ => const Duration(seconds: 8),
      };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    if (motionEnabled(context)) {
      _in.forward();
      if (widget.moment is BucketFilled && widget.touched != null) {
        _flies = true;
        _flight.forward().whenComplete(() {
          if (mounted) setState(() => _flies = false);
        });
      }
    } else {
      _in.value = 1;
    }
    _wait();
  }

  void _wait() {
    _stay?.cancel();
    _stay = Timer(_length, _leave);
  }

  Future<void> _leave() async {
    _stay?.cancel();
    if (motionEnabled(context)) await _in.reverse();
    if (mounted) widget.onGone();
  }

  void _open() {
    _stay?.cancel();
    widget.onOpen();
  }

  @override
  void dispose() {
    _stay?.cancel();
    _arrived.dispose();
    _in.dispose();
    _flight.dispose();
    super.dispose();
  }

  /// The mouth of the bucket, which may still be on its way down.
  Offset? _mouth() {
    final box = _bucket.currentContext?.findRenderObject();
    final layer = context.findRenderObject();
    if (box is! RenderBox || layer is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset(box.size.width / 2, box.size.height * .2),
        ancestor: layer);
  }

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    final insets = MediaQuery.viewPaddingOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        PositionedDirectional(
          top: insets.top + (wide ? 18 : 8),
          start: wide ? null : 12,
          end: wide ? 20 : 12,
          child: Align(
            alignment: wide ? AlignmentDirectional.topEnd : Alignment.topCenter,
            child: AnimatedBuilder(
              animation: _arrived,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, -120 * (1 - _arrived.value)),
                child: Opacity(
                  opacity: _in.value.clamp(0.0, 1.0),
                  child: child,
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _Capsule(
                  moment: widget.moment,
                  bucket: _bucket,
                  // The piece that flies comes first.
                  delay: _flies
                      ? const Duration(milliseconds: 860)
                      : const Duration(milliseconds: 560),
                  onTap: _open,
                  onHold: (held) => held ? _stay?.cancel() : _wait(),
                  onDismiss: () => unawaited(_leave()),
                ),
              ),
            ),
          ),
        ),
        if (_flies)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _FlightPainter(
                    flight: _flight, from: widget.touched!, to: _mouth),
              ),
            ),
          ),
      ],
    );
  }
}

/// The words of a moment.
({String title, String body}) momentWords(
        AppLocalizations l10n, StreakMoment moment) =>
    switch (moment) {
      BucketFilled(days: Streak.full) => (
          title: l10n.streakFull,
          body: l10n.streakDayNumber(Streak.full),
        ),
      BucketFilled(:final days) => (
          title: l10n.streakDayNumber(days),
          body: days < Streak.full
              ? l10n.streakMoreShort(Streak.full - days)
              : l10n.streakSafe,
        ),
      BucketAtRisk(:final days) => (
          title: l10n.streakAtRisk,
          body: l10n.streakAtRiskBody(days),
        ),
      BucketSpilled(:final days) => (
          title: l10n.streakSpilled,
          body: l10n.streakSpilledBody(days),
        ),
    };

class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.moment,
    required this.bucket,
    required this.delay,
    required this.onTap,
    required this.onHold,
    required this.onDismiss,
  });

  final StreakMoment moment;
  final Key bucket;
  final Duration delay;
  final VoidCallback onTap;
  final ValueChanged<bool> onHold;
  final VoidCallback onDismiss;

  static const _height = 46.0;
  static const _room = Size(66, 72);

  @override
  Widget build(BuildContext context) {
    final words = momentWords(context.l10n, moment);
    final level = math.min(moment.days, Streak.full);
    return Semantics(
      container: true,
      liveRegion: true,
      button: true,
      label: '${words.title}. ${words.body}',
      onTap: onTap,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onHold(true),
        onExit: (_) => onHold(false),
        child: GestureDetector(
          key: const ValueKey('streak-moment'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onVerticalDragEnd: (drag) {
            if ((drag.primaryVelocity ?? 0) < -60) onDismiss();
          },
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              // What falls out of the bucket falls out of the capsule too.
              clipBehavior: Clip.none,
              children: [
                GlassSurface(
                  radius: 36,
                  dense: true,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                        _room.width + 16, 13, 24, 13),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 46),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            words.title,
                            style: HomeLook.text(17,
                                weight: FontWeight.w600,
                                color: HomeLook.ink,
                                height: 1.25),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            words.body,
                            style: HomeLook.text(14,
                                color: HomeLook.body, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: PopcornBucket(
                      key: bucket,
                      level: level,
                      from: switch (moment) {
                        BucketFilled() => level - 1,
                        BucketSpilled() => level,
                        BucketAtRisk() => null,
                      },
                      mood: switch (moment) {
                        BucketFilled() => BucketMood.calm,
                        BucketAtRisk() => BucketMood.shaky,
                        BucketSpilled() => BucketMood.spilled,
                      },
                      delay: delay,
                      height: _height,
                      size: _room,
                      margin: 7,
                      grounded: false,
                      bottomless: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One kernel pops under the finger, hangs there for a moment and flies into
/// the bucket.
class _FlightPainter extends CustomPainter {
  _FlightPainter({required this.flight, required this.from, required this.to})
      : super(repaint: flight);

  final Animation<double> flight;
  final Offset from;
  final Offset? Function() to;

  static const _pop = Interval(0, .34, curve: SpringCurve(bounce: .45));
  static const _fly = Interval(.3, 1, curve: Curves.easeInOutCubic);

  @override
  void paint(Canvas canvas, Size size) {
    final end = to();
    if (end == null) return;
    final t = flight.value;
    final popped = _pop.transform(t), flown = _fly.transform(t);
    // Up first, then over and down into it.
    final start = from.translate(0, -26 * popped);
    final top =
        Offset(_between(start.dx, end.dx, .5), math.min(start.dy, end.dy) - 70);
    final at = Offset(
      _curve(start.dx, top.dx, end.dx, flown),
      _curve(start.dy, top.dy, end.dy, flown),
    );
    final wide = _between(38, 15, flown) * popped;
    if (wide <= 0) return;
    // The burst as it pops.
    final burst = (t / .3).clamp(0.0, 1.0);
    if (burst < 1) {
      final paint = Paint()
        ..color = PopcornColors.butter.withValues(alpha: 1 - burst)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 7; i++) {
        final angle = math.pi * 2 * i / 7 - math.pi / 2;
        final way = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(from + way * (14 + 18 * burst),
            from + way * (19 + 26 * burst), paint);
      }
    }
    canvas
      ..save()
      ..translate(at.dx - wide / 2, at.dy - wide / 2);
    paintPiece(canvas, wide, shape: 2, tone: 1, turn: flown * 7);
    canvas.restore();
  }

  static double _between(double a, double b, double t) => a + (b - a) * t;

  static double _curve(double a, double b, double c, double t) =>
      (1 - t) * (1 - t) * a + 2 * (1 - t) * t * b + t * t * c;

  @override
  bool shouldRepaint(_FlightPainter old) => old.from != from;
}
