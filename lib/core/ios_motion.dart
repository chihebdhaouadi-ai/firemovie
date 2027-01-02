import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:lottie/lottie.dart';

import 'motion.dart';
import 'widgets/ios_glass.dart';

/// How a spring moves, for the implicit animations: it leaves at once, slows
/// down for long, and with [bounce] goes a little past the end and back.
class SpringCurve extends Curve {
  const SpringCurve({this.bounce = 0});

  /// 0 for none; Apple's own springs are between .15 and .3.
  final double bounce;

  /// What is left of the way at the end, before the curve snaps to it.
  static const _rest = .001;

  @override
  double transformInternal(double t) {
    final damping = 1 - bounce;
    if (damping >= 1) {
      const speed = 9.2;
      return 1 - math.exp(-speed * t) * (1 + speed * t);
    }
    final speed = -math.log(_rest) / damping;
    final turn = speed * math.sqrt(1 - damping * damping);
    return 1 -
        math.exp(-damping * speed * t) *
            (math.cos(turn * t) + damping * speed / turn * math.sin(turn * t));
  }
}

/// The iPhone app's motion: one set of springs and lengths, so everything
/// moves as if it had the same weight.
abstract final class IosMotion {
  /// For what a finger did: a button let go, a tab chosen.
  static const spring = SpringCurve(bounce: .2);

  /// For what comes and goes by itself.
  static const smooth = SpringCurve();

  static const press = Duration(milliseconds: 110);
  static const release = Duration(milliseconds: 420);
  static const move = Duration(milliseconds: 520);
  static const enter = Duration(milliseconds: 520);

  /// Between two things that arrive together.
  static const stagger = Duration(milliseconds: 45);

  static bool on(BuildContext context) =>
      isGlassLook(context) && motionEnabled(context);
}

/// Sinks a little under the finger and springs back.
class IosPress extends StatelessWidget {
  const IosPress({
    super.key,
    required this.pressed,
    required this.width,
    required this.child,
  });

  final bool pressed;

  /// Of what is pressed: a wide card needs less than a small button to be
  /// felt.
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: pressed ? (width > 200 ? .975 : .93) : 1,
        duration: motionDuration(
            context, pressed ? IosMotion.press : IosMotion.release),
        curve: pressed ? Curves.easeOut : IosMotion.spring,
        child: child,
      );
}

/// Rises into place and fades in when it is first shown; [index] lets a list
/// arrive one after the other. Only in the iPhone and iPad app.
class IosAppear extends StatefulWidget {
  const IosAppear({
    super.key,
    this.index = 0,
    this.play = true,
    this.rise = 18,
    this.afterPage = false,
    required this.child,
  });

  final int index;

  /// Read once: false for what was only scrolled to.
  final bool play;
  final double rise;

  /// Waits until the page itself has come in, for what a poster on its way
  /// up would cover.
  final bool afterPage;
  final Widget child;

  /// Past the fold nobody waits for its turn.
  static const _last = 7;

  @override
  State<IosAppear> createState() => _IosAppearState();
}

class _IosAppearState extends State<IosAppear>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double> _shown = kAlwaysCompleteAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null || !widget.play || !IosMotion.on(context)) return;
    final wait = IosMotion.stagger * math.min(widget.index, IosAppear._last);
    final whole = wait + IosMotion.enter;
    final controller =
        _controller = AnimationController(vsync: this, duration: whole);
    _shown = CurvedAnimation(
      parent: controller,
      curve: Interval(wait.inMicroseconds / whole.inMicroseconds, 1,
          curve: IosMotion.smooth),
    );
    final route = widget.afterPage ? ModalRoute.of(context) : null;
    if (route == null) {
      controller.forward();
      return;
    }
    // In its first frame a page passes for open: that is when it is measured
    // for the poster's way there.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final page = route.animation;
      if (page == null || page.isCompleted) {
        controller.forward();
      } else {
        _page = page..addStatusListener(_onPage);
      }
    });
  }

  Animation<double>? _page;

  void _onPage(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _page?.removeStatusListener(_onPage);
    _controller?.forward();
  }

  @override
  void dispose() {
    _page?.removeStatusListener(_onPage);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _shown,
        child: AnimatedBuilder(
          animation: _shown,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, widget.rise * (1 - _shown.value)),
            child: child,
          ),
          child: widget.child,
        ),
      );
}

/// Fades a page of the tab bar in each time it is chosen, from slightly
/// smaller, as the system's tabs do.
class IosTabFade extends StatefulWidget {
  const IosTabFade({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  State<IosTabFade> createState() => _IosTabFadeState();
}

class _IosTabFadeState extends State<IosTabFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 360), value: 1);
  late final _shown =
      CurvedAnimation(parent: _controller, curve: IosMotion.smooth);

  @override
  void didUpdateWidget(IosTabFade old) {
    super.didUpdateWidget(old);
    if (!widget.visible || old.visible) return;
    if (IosMotion.on(context)) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _shown,
        child: ScaleTransition(
          scale: Tween<double>(begin: .985, end: 1).animate(_shown),
          child: widget.child,
        ),
      );
}

/// A picture at the top of a page: it grows when the page is pulled down, and
/// falls behind a little when it is scrolled away.
class IosStretch extends StatelessWidget {
  const IosStretch({super.key, required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || !IosMotion.on(context)) {
      return SizedBox(height: height, child: child);
    }
    return SizedBox(
      height: height,
      child: Flow(
        delegate: _StretchDelegate(position),
        clipBehavior: Clip.none,
        children: [child],
      ),
    );
  }
}

/// Moves the picture as it is painted. Building it again on every step would
/// lay the page out again, and a page that is laid out while it is pulled
/// down jumps back to its top.
class _StretchDelegate extends FlowDelegate {
  _StretchDelegate(this.position) : super(repaint: position);

  final ScrollPosition position;

  static const _lag = .3;

  @override
  void paintChildren(FlowPaintingContext context) {
    final moved = position.hasPixels ? position.pixels : 0.0;
    final size = context.size;
    final Matrix4 matrix;
    if (moved < 0) {
      final scale = (size.height - moved) / size.height;
      matrix = Matrix4.translationValues(size.width * (1 - scale) / 2, moved, 0)
        ..scaleByDouble(scale, scale, 1, 1);
    } else {
      matrix = Matrix4.translationValues(0, moved * _lag, 0);
    }
    context.paintChild(0, transform: matrix);
  }

  @override
  bool shouldRepaint(_StretchDelegate old) => old.position != position;
}

/// Lets a stretched picture out over the top of its place, and keeps one that
/// lags behind from running out below it.
class OpenTopClip extends CustomClipper<Rect> {
  const OpenTopClip();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -2000, size.width * 2, size.height);

  @override
  bool shouldReclip(OpenTopClip old) => false;
}

/// A small burst around [child] each time [on] turns true: a like, a film
/// marked watched. Drawn by Lottie, in [color].
class IosBurst extends StatefulWidget {
  const IosBurst({
    super.key,
    required this.on,
    required this.color,
    required this.size,
    required this.child,
  });

  final bool on;
  final Color color;

  /// Across the burst; it reaches past [child] on all sides.
  final double size;
  final Widget child;

  static const asset = 'assets/lottie/ios_burst.json';

  @override
  State<IosBurst> createState() => _IosBurstState();
}

class _IosBurstState extends State<IosBurst>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void didUpdateWidget(IosBurst old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on && IosMotion.on(context)) {
      _controller.forward(from: 0);
    } else if (!widget.on && old.on) {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isGlassLook(context)) return widget.child;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _controller,
          // Nothing to load or draw until something is liked.
          builder: (context, _) => !_controller.isAnimating
              ? const SizedBox.shrink()
              : Positioned(
                  width: widget.size,
                  height: widget.size,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Lottie.asset(
                        IosBurst.asset,
                        controller: _controller,
                        delegates: LottieDelegates(values: [
                          ValueDelegate.color(const ['**'],
                              value: widget.color),
                          ValueDelegate.strokeColor(const ['**'],
                              value: widget.color),
                        ]),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Grows and shrinks with [child], its upper edge in place. With less motion
/// it has the new size at once: `AnimatedSize` cannot do that in no time.
class IosGrow extends StatelessWidget {
  const IosGrow({super.key, required this.child, this.onEnd});

  final Widget child;

  /// Once it has its new size. Not called with less motion.
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) => motionEnabled(context)
      ? AnimatedSize(
          duration: IosMotion.release,
          curve: IosMotion.smooth,
          alignment: Alignment.topCenter,
          onEnd: onEnd,
          child: child,
        )
      : child;
}

/// Lets [child] out from under what is over it, and back again. By its own share
/// of the height: where the sides move at the same time, a size that is animated
/// by what it was would never settle.
class IosUnfold extends ImplicitlyAnimatedWidget {
  const IosUnfold({
    super.key,
    required this.open,
    required this.child,
    required super.duration,
    super.onEnd,
  }) : super(curve: IosMotion.smooth);

  final bool open;
  final Widget child;

  @override
  AnimatedWidgetBaseState<IosUnfold> createState() => _IosUnfoldState();
}

class _IosUnfoldState extends AnimatedWidgetBaseState<IosUnfold> {
  Tween<double>? _share;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) => _share = visitor(
        _share,
        widget.open ? 1.0 : 0.0,
        (value) => Tween<double>(begin: value as double),
      ) as Tween<double>?;

  @override
  Widget build(BuildContext context) {
    final share = _share?.evaluate(animation) ?? 0;
    if (share == 0) return const SizedBox(width: double.infinity);
    return ClipRect(
      // Nothing is cut off once it is open: a focus ring reaches out of it.
      clipBehavior: share == 1 ? Clip.none : Clip.hardEdge,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: share,
        child: Opacity(opacity: share, child: widget.child),
      ),
    );
  }
}

/// Unfolds [child] as soon as it is there: what was pressed grows into it.
class IosOpening extends StatefulWidget {
  const IosOpening({super.key, required this.child});

  final Widget child;

  @override
  State<IosOpening> createState() => _IosOpeningState();
}

class _IosOpeningState extends State<IosOpening> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _open = true);
    });
  }

  @override
  Widget build(BuildContext context) => IosUnfold(
        open: _open || !motionEnabled(context),
        duration: motionDuration(context, IosMotion.move),
        child: widget.child,
      );
}

/// A sheet that comes up as the system's do.
AnimationStyle? iosSheetMotion(BuildContext context) => IosMotion.on(context)
    ? const AnimationStyle(
        duration: Duration(milliseconds: 460),
        reverseDuration: Duration(milliseconds: 260),
        curve: IosMotion.smooth,
        reverseCurve: Curves.easeInCubic,
      )
    : null;

/// Springs [child] a little each time [on] changes: a new hat on the bee, a
/// film put in its place.
class IosPop extends StatefulWidget {
  const IosPop(
      {super.key, required this.on, this.from = .88, required this.child});

  final Object? on;

  /// How small it starts.
  final double from;
  final Widget child;

  @override
  State<IosPop> createState() => _IosPopState();
}

class _IosPopState extends State<IosPop> with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: IosMotion.move, value: 1);
  late final _scale = CurvedAnimation(
      parent: _controller, curve: const SpringCurve(bounce: .35));

  @override
  void didUpdateWidget(IosPop old) {
    super.didUpdateWidget(old);
    if (widget.on != old.on && IosMotion.on(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: Tween<double>(begin: widget.from, end: 1).animate(_scale),
        child: widget.child,
      );
}

/// Shakes its head when [count] goes up, as a wrong passcode does.
class IosShake extends StatefulWidget {
  const IosShake({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<IosShake> createState() => _IosShakeState();
}

class _IosShakeState extends State<IosShake>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 460), value: 1);

  @override
  void didUpdateWidget(IosShake old) {
    super.didUpdateWidget(old);
    if (widget.count <= old.count || !isGlassLook(context)) return;
    HapticFeedback.mediumImpact();
    if (IosMotion.on(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          return Transform.translate(
            offset: Offset(10 * math.sin(t * math.pi * 6) * (1 - t), 0),
            child: child,
          );
        },
        child: widget.child,
      );
}

/// One question after another on the same page: the answered one leaves to one
/// side, the next springs in from the other. The two are never there together,
/// so they can share their fields.
class IosStepTurn extends StatefulWidget {
  const IosStepTurn({
    super.key,
    required this.step,
    this.onTurn,
    required this.child,
  });

  /// Higher is further on.
  final int step;

  /// Between the two, while nothing is seen.
  final VoidCallback? onTurn;
  final Widget child;

  @override
  State<IosStepTurn> createState() => _IosStepTurnState();
}

class _IosStepTurnState extends State<IosStepTurn>
    with TickerProviderStateMixin {
  late final _out = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 130))
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _swap();
    });
  late final _in =
      AnimationController(vsync: this, duration: IosMotion.enter, value: 1);
  late final _arrived = CurvedAnimation(parent: _in, curve: IosMotion.smooth);

  late Widget _shown = widget.child;
  late int _step = widget.step;
  bool _leaving = false;
  bool _forward = true;

  @override
  void didUpdateWidget(IosStepTurn old) {
    super.didUpdateWidget(old);
    if (_leaving) return;
    if (widget.step == _step) {
      _shown = widget.child;
    } else if (!IosMotion.on(context)) {
      _step = widget.step;
      _shown = widget.child;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => mounted ? widget.onTurn?.call() : null);
    } else {
      _forward = widget.step > _step;
      _leaving = true;
      _out.forward(from: 0);
    }
  }

  void _swap() {
    setState(() {
      _leaving = false;
      _step = widget.step;
      _shown = widget.child;
    });
    _out.value = 0;
    _in.forward(from: 0);
    widget.onTurn?.call();
  }

  @override
  void dispose() {
    _out.dispose();
    _arrived.dispose();
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = (Directionality.of(context) == TextDirection.ltr ? 1 : -1) *
        (_forward ? 1 : -1);
    return IgnorePointer(
      ignoring: _leaving,
      child: AnimatedBuilder(
        animation: Listenable.merge([_out, _arrived]),
        builder: (context, child) => Opacity(
          opacity: (_leaving ? 1 - _out.value : _arrived.value).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(
                side *
                    (_leaving
                        ? -28 * Curves.easeIn.transform(_out.value)
                        : 56 * (1 - _arrived.value)),
                0),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_step), child: _shown),
      ),
    );
  }
}
