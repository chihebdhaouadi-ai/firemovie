import 'package:flutter/material.dart';

import '../ios_motion.dart';
import '../motion.dart';

/// A poster or a card under the mouse: it comes closer on a spring, leans a
/// little towards the pointer and catches some light there, as on a
/// television's home screen. Fingers do not hover, so phones never see it.
class GlassLift extends StatefulWidget {
  const GlassLift({
    super.key,
    required this.lifted,
    this.by = 1.05,
    this.radius = 12,
    required this.child,
  });

  /// Usually what `CalmTap` calls hovered.
  final bool lifted;

  /// How much larger it gets; less for what is already large.
  final double by;

  /// Of the corners, for the shadow and the light.
  final double radius;
  final Widget child;

  @override
  State<GlassLift> createState() => _GlassLiftState();
}

class _GlassLiftState extends State<GlassLift> {
  /// Where the pointer is on it, from -1 to 1 each way.
  final _at = ValueNotifier(Offset.zero);

  /// The most it leans, in radians.
  static const _lean = .07;

  void _moved(PointerEvent event) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    _at.value = Offset(
      (event.localPosition.dx / size.width * 2 - 1).clamp(-1, 1),
      (event.localPosition.dy / size.height * 2 - 1).clamp(-1, 1),
    );
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moves = motionEnabled(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      opaque: false,
      hitTestBehavior: HitTestBehavior.translucent,
      onHover: moves ? _moved : null,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.lifted ? 1 : 0),
        duration: moves ? const Duration(milliseconds: 420) : Duration.zero,
        curve: widget.lifted ? IosMotion.spring : IosMotion.smooth,
        child: widget.child,
        // The same tree whether it is lifted or not, so pictures in it stay.
        builder: (context, up, child) => ValueListenableBuilder<Offset>(
          valueListenable: _at,
          child: child,
          builder: (context, at, child) => TweenAnimationBuilder<Offset>(
            // Follows the pointer softly instead of sticking to it.
            tween: Tween(end: moves ? at : Offset.zero),
            duration: const Duration(milliseconds: 160),
            child: child,
            builder: (context, at, child) =>
                _lifted(child!, up, at, dark: dark),
          ),
        ),
      ),
    );
  }

  Widget _lifted(Widget child, double up, Offset at, {required bool dark}) {
    final corners = BorderRadius.circular(widget.radius);
    // A spring goes a little past its end; light and shadow do not.
    final shown = up.clamp(0.0, 1.0);
    final size = 1 + (widget.by - 1) * up;
    return Transform(
      alignment: Alignment.center,
      transform: up == 0
          ? Matrix4.identity()
          : (Matrix4.identity()
            ..setEntry(3, 2, .0012)
            ..rotateX(-at.dy * _lean * up)
            ..rotateY(at.dx * _lean * up)
            ..scaleByDouble(size, size, 1, 1)),
      child: DecoratedBox(
        decoration: shown == 0
            ? const BoxDecoration()
            : BoxDecoration(
                borderRadius: corners,
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, (dark ? .6 : .26) * shown),
                    blurRadius: 34,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            if (shown > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: corners,
                      gradient: RadialGradient(
                        center: Alignment(at.dx, at.dy),
                        radius: 1.1,
                        colors: [
                          Color.fromRGBO(255, 255, 255, .16 * shown),
                          const Color(0x00FFFFFF),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// [GlassLift] for what is only looked at: a page's own poster.
class HoverLift extends StatefulWidget {
  const HoverLift({
    super.key,
    this.by = 1.03,
    this.radius = 12,
    required this.child,
  });

  final double by;
  final double radius;
  final Widget child;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        opaque: false,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GlassLift(
          lifted: _over,
          by: widget.by,
          radius: widget.radius,
          child: widget.child,
        ),
      );
}
