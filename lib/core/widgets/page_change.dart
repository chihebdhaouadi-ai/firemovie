import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../ios_motion.dart';
import '../layout/window_size.dart';
import '../motion.dart';

/// How one page of the web app gives way to the next. Phones: the new page
/// comes a short way in from the side it is opened from. Wide windows, where
/// a page changes beside the side bar: it settles into place while it fades
/// in, and nothing slides across the whole window.
class WebPageTransitionsBuilder extends PageTransitionsBuilder {
  const WebPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 240);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      motionEnabled(context)
          ? _PageChange(animation: animation, child: child)
          : child;
}

/// Set while the app follows the browser's own Back or Forward. Phones slide
/// the page away by themselves for a swipe: ours would play a second time.
abstract final class BrowserStep {
  static bool running = false;

  static bool get playsItself =>
      running &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);
}

class _PageChange extends StatefulWidget {
  const _PageChange({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_PageChange> createState() => _PageChangeState();
}

class _PageChangeState extends State<_PageChange> {
  late CurvedAnimation _shown = _curve();

  /// Decided when the page starts to leave, and kept until it is gone.
  bool _gone = false;

  CurvedAnimation _curve() => CurvedAnimation(
        parent: widget.animation,
        curve: IosMotion.smooth,
        reverseCurve: Curves.easeInCubic,
      );

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(_PageChange old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation) return;
    old.animation.removeStatusListener(_onStatus);
    widget.animation.addStatusListener(_onStatus);
    _shown.dispose();
    _shown = _curve();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.reverse || !BrowserStep.playsItself) return;
    setState(() => _gone = true);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) return const SizedBox.expand();
    final wide = WindowSizeClass.of(context).hasSideNav;
    final side = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return FadeTransition(
      opacity: _shown,
      child: AnimatedBuilder(
        animation: _shown,
        builder: (context, child) {
          final left = 1 - _shown.value;
          return Transform.translate(
            offset: wide ? Offset(0, 18 * left) : Offset(side * 36 * left, 0),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
