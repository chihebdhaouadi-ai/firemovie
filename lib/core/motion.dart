import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Motion policy for the app: everything may move, on the web as in the apps,
/// unless the device or the browser asks for reduced motion. Then screens
/// appear in their final state.
///
/// Ask this, not `MediaQuery.disableAnimationsOf`: on the web that is always
/// on, for the pictures' sake ([stillPictures]).
bool motionEnabled(BuildContext context) => kIsWeb
    ? !WidgetsBinding
        .instance.platformDispatcher.accessibilityFeatures.disableAnimations
    : !MediaQuery.disableAnimationsOf(context);

/// What `MediaQuery.disableAnimations` has to be for pictures to last: a
/// moving `Image` reads its picture again whenever its page comes back, and
/// in a browser the picture is gone by then and stays black. A still one
/// keeps what it has.
bool stillPictures(BuildContext context) =>
    kIsWeb || MediaQuery.disableAnimationsOf(context);

/// Whether content reacts to scrolling (sections fading and narrowing under
/// the header, the header collapsing, the inbox row shrinking). Off by default
/// on web because mouse-wheel-driven effects can stutter; the Home story header
/// opts in at phone widths.
const bool scrollEffectsEnabled = !kIsWeb;

/// [duration] when motion is on, [Duration.zero] when it is off.
Duration motionDuration(BuildContext context, Duration duration) =>
    motionEnabled(context) ? duration : Duration.zero;

/// [duration] for small answers to something the person did, where there is no
/// context at hand to ask [motionEnabled].
Duration calmMotion(Duration duration) => WidgetsBinding
        .instance.platformDispatcher.accessibilityFeatures.disableAnimations
    ? Duration.zero
    : duration;
