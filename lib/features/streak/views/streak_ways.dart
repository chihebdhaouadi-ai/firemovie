import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../find/data/movie.dart' show AddTarget;
import '../../find/views/find_film_screen.dart';
import '../../find/views/find_route_args.dart';
import '../../home/data/explore_feed.dart' show ExploreKind;
import '../../home/views/explore_link.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import 'popcorn/popcorn_painter.dart';

/// The three things that fill a day.
enum StreakWay { react, comment, log }

/// Goes where [way] is done: the posts, the discussions, or the search that
/// puts a film on Watched.
void openWay(BuildContext context, StreakWay way) {
  switch (way) {
    case StreakWay.react:
      openExplore(context);
    case StreakWay.comment:
      openExplore(context, kind: ExploreKind.topics);
    case StreakWay.log:
      final pages =
          AppRouterScope.maybeOf(context)?.pages ?? Navigator.of(context);
      unawaited(pages.push(FindFilmScreen.route(
          const FindFilmRouteArgs(target: AddTarget.watched))));
  }
}

/// React, Comment, Log: three buttons side by side, a picture and a word each.
class WayCards extends StatelessWidget {
  const WayCards({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      spacing: 10,
      children: [
        for (final (way, icon, word, spoken) in [
          (
            StreakWay.react,
            BootstrapIcons.heart,
            l10n.streakReact,
            '${l10n.streakReact} ${l10n.streakReactBody}'
          ),
          (
            StreakWay.comment,
            BootstrapIcons.chat,
            l10n.streakComment,
            '${l10n.streakComment} ${l10n.streakCommentBody}'
          ),
          (
            StreakWay.log,
            BootstrapIcons.eye,
            l10n.streakLog,
            '${l10n.streakLog} ${l10n.streakLogBody}'
          ),
        ])
          Expanded(
            child: CalmTap(
              key: ValueKey('streak-way-${way.name}'),
              onTap: () => Navigator.of(context).pop(way),
              radius: 18,
              label: spoken,
              tooltip: spoken,
              builder: (context, hovered) => AnimatedContainer(
                duration: calmMotion(HomeLook.hover),
                padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
                decoration: BoxDecoration(
                  color: hovered ? HomeLook.fillHover : HomeLook.fill,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(platformIcon(context, icon),
                        size: 25,
                        color: dark
                            ? PopcornColors.butter
                            : const Color(0xFFC22F28)),
                    const SizedBox(height: 7),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        word,
                        maxLines: 1,
                        style: HomeLook.text(15,
                            weight: FontWeight.w500,
                            color: HomeLook.ink,
                            height: 1.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
