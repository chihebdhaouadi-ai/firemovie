import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../l10n_context.dart';

/// The app's name, as people see it.
const brandName = 'BFilm';

/// Whether the bee moves. It does on the web too, where most of the app
/// stands still, and stops for people who ask their device for less motion.
/// Tests switch it off, because a loop never settles.
abstract final class BrandMotion {
  static bool enabled = true;

  static bool get on =>
      enabled &&
      !WidgetsBinding
          .instance.platformDispatcher.accessibilityFeatures.disableAnimations;
}

/// The BFilm logo: the name. Where there is no room for it, the bee stands in,
/// alive: it breathes, blinks and looks left and right.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.height = 38,
    this.dark,
    this.nameless = false,
  });

  /// The bee fills it; the letters are about 70% of it, in the middle.
  final double height;

  /// On a dark surface. The theme decides when left out.
  final bool? dark;

  /// Only the bee, for narrow places.
  final bool nameless;

  /// The drawings are 1319 by 480; these parts have the ink.
  static const _drawing = Size(1319, 480);
  static const _name = Rect.fromLTRB(370, 128, 1259, 432);
  static const _bee = Rect.fromLTRB(56, 88, 324, 392);

  @override
  Widget build(BuildContext context) {
    final dark = this.dark ?? Theme.of(context).brightness == Brightness.dark;
    final part = nameless ? _bee : _name;
    final scale = height / part.height;
    final art = Lottie.asset(
      'assets/lottie/bfilm_${nameless ? 'bee' : 'logo'}_'
      '${dark ? 'dark' : 'light'}.json',
      animate: nameless && BrandMotion.on,
      // It is always on screen: half the frames look the same and cost less.
      frameRate: const FrameRate(30),
      fit: BoxFit.fill,
    );
    return Semantics(
      label: brandName,
      image: true,
      child: ExcludeSemantics(
        // The name reads left to right in every language.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: part.width * scale,
            height: height,
            child: Stack(
              // The glow reaches a little further than the logo.
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -part.left * scale,
                  top: -part.top * scale,
                  width: _drawing.width * scale,
                  height: _drawing.height * scale,
                  child: art,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The BFilm loader: the bee inside a turning ring of film frames. For pages
/// and blocks that wait; inside buttons and fields a small circle reads
/// better.
class BeeLoader extends StatelessWidget {
  const BeeLoader({super.key, this.size = 88, this.dark});

  final double size;

  /// On a dark surface. The theme decides when left out.
  final bool? dark;

  @override
  Widget build(BuildContext context) {
    final dark = this.dark ?? Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: context.l10n.overviewLoading,
      child: ExcludeSemantics(
        child: Lottie.asset(
          'assets/lottie/bfilm_loader_${dark ? 'dark' : 'light'}.json',
          width: size,
          height: size,
          animate: BrandMotion.on,
        ),
      ),
    );
  }
}
