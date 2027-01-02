import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/theme/home_look.dart';

/// Ties a poster in a row or a card to the film page it opens, on iPhone: the
/// poster itself grows into the top of the page. The tag is one of a kind,
/// since a film can be on a page more than once.
Object? iosPosterTag(BuildContext context, String filmId) =>
    IosMotion.on(context) ? (filmId, identityHashCode(context)) : null;

/// A poster on its way: its corners straighten and its foot fades into the
/// page as it opens, and the other way round.
///
/// On a wide window it lands as a poster again, with [corner]s of its own.
HeroFlightShuttleBuilder iosPosterFlight(String? url, {double corner = 0}) =>
    (context, animation, direction, from, to) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final open = animation.value.clamp(0.0, 1.0);
            final page = HomeLook.background;
            return ClipRRect(
              borderRadius: BorderRadius.circular(12 + (corner - 12) * open),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child!,
                  if (corner == 0)
                    Opacity(
                      opacity: open,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              page.withValues(alpha: 0),
                              page.withValues(alpha: .8),
                              page,
                            ],
                            stops: const [.42, .76, 1],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
          child: url == null || url.isEmpty
              ? ColoredBox(color: HomeLook.soft)
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  fadeInDuration: Duration.zero,
                  placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                  errorWidget: (_, __, ___) => ColoredBox(color: HomeLook.soft),
                ),
        );

/// [child] tied to its film page by [tag]; [child] alone without one.
class IosPosterHero extends StatelessWidget {
  const IosPosterHero({
    super.key,
    required this.tag,
    required this.url,
    required this.child,
  });

  final Object? tag;
  final String? url;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (tag) {
        null => child,
        final tag => Hero(
            tag: tag,
            flightShuttleBuilder: iosPosterFlight(url),
            child: child,
          ),
      };
}
