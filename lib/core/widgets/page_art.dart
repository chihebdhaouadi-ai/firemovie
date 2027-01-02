import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../motion.dart';
import '../theme/home_look.dart';

/// The colours of a picture, large and soft, behind the top of a wide page: a
/// film's poster, someone's portrait. They thin out into the page below.
///
/// The picture is read a few points wide and stretched, which blurs it for
/// nothing: a real blur of this size is drawn anew with every frame.
class PageArt extends StatelessWidget {
  const PageArt({super.key, required this.url, this.ground});

  /// Nothing is drawn without one.
  final String? url;

  /// What it thins out into: the page, unless it lies on a card or a sheet.
  final Color? ground;

  static const _points = 24;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: AnimatedSwitcher(
          duration: motionDuration(context, const Duration(milliseconds: 600)),
          child: url == null || url.isEmpty
              ? const SizedBox.expand()
              : _Colours(key: ValueKey(url), url: url, ground: ground),
        ),
      ),
    );
  }
}

class _Colours extends StatelessWidget {
  const _Colours({super.key, required this.url, this.ground});

  final String url;
  final Color? ground;

  @override
  Widget build(BuildContext context) {
    final page = ground ?? HomeLook.background;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        // It ends just before the page's colour over it does: where the two
        // share an edge, a line of the picture shines through.
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Image(
            image: ResizeImage(
              kIsWeb
                  ? NetworkImage(url) as ImageProvider
                  : CachedNetworkImageProvider(url),
              width: PageArt._points,
            ),
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.4),
            filterQuality: FilterQuality.high,
            // Words are read on it: a white poster gets no brighter than this,
            // and in the light theme a black one no darker.
            color: dark ? const Color(0xFFB0B0B0) : const Color(0xFF484848),
            colorBlendMode: dark ? BlendMode.darken : BlendMode.lighten,
            frameBuilder: (context, child, frame, atOnce) => AnimatedOpacity(
              opacity: frame == null && !atOnce ? 0 : 1,
              duration:
                  motionDuration(context, const Duration(milliseconds: 900)),
              curve: Curves.easeOut,
              child: child,
            ),
            errorBuilder: (_, __, ___) => const SizedBox.expand(),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                // Words are read on it: it stays a shade of the page.
                page.withValues(alpha: dark ? .56 : .74),
                page.withValues(alpha: dark ? .6 : .8),
                page.withValues(alpha: dark ? .84 : .94),
                page,
              ],
              stops: const [0, .4, .78, 1],
            ),
          ),
        ),
      ],
    );
  }
}
