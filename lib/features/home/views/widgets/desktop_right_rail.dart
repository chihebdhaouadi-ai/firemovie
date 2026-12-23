import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import 'latest_articles_section.dart';
import 'popular_this_week_section.dart';
import 'upcoming_films_section.dart';

/// The column beside every page but Explore on wide windows: films popular
/// this week, what comes out soon and the latest articles. It scrolls on its
/// own, so the page and the rail move independently.
class DesktopRightRail extends StatelessWidget {
  const DesktopRightRail({super.key});

  static const width = 320.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final films = [
      PopularThisWeekSection(title: l10n.homePopularThisWeekTitle),
      SizedBox(height: tokens.spaceLg),
      UpcomingFilmsSection(title: l10n.homeUpcomingThisMonthTitle),
      SizedBox(height: tokens.spaceLg),
      LatestArticlesSection(
        title: l10n.homeLatestArticlesTitle,
        stacked: true,
      ),
    ];
    return Container(
      key: const ValueKey('desktop-right-rail'),
      width: width,
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: LuxeColors.hair)),
      ),
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.spaceLg),
          children: films,
        ),
      ),
    );
  }
}
