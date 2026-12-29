import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Motion policy for the app.
///
/// The web build shows no motion: page changes, tab slides, tap bounces,
/// looping glows and Lottie bursts are all skipped, so screens appear in
/// their final state. Mobile keeps its
/// animations unless the OS asks for reduced motion
/// (`MediaQuery.disableAnimations`).
bool motionEnabled(BuildContext context) =>
    !kIsWeb && !MediaQuery.disableAnimationsOf(context);

/// Whether content reacts to scrolling (sections fading and narrowing under
/// the header, the header collapsing, the inbox row shrinking). Off by default
/// on web because mouse-wheel-driven effects can stutter; the Home story header
/// opts in at phone widths.
const bool scrollEffectsEnabled = !kIsWeb;

/// [duration] when motion is on, [Duration.zero] when it is off.
Duration motionDuration(BuildContext context, Duration duration) =>
    motionEnabled(context) ? duration : Duration.zero;

/// [duration] for the calm wide Home, which moves on the web too: short,
/// answers something the person did, and is off when their device or browser
/// asks for reduced motion. Read from the platform because the app turns
/// `MediaQuery.disableAnimations` on for the whole web build.
Duration calmMotion(Duration duration) => WidgetsBinding
        .instance.platformDispatcher.accessibilityFeatures.disableAnimations
    ? Duration.zero
    : duration;

/// Route builder that shows the new page at once (used on web).
class NoMotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const NoMotionPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}
