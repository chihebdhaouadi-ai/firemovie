import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import 'popular_this_week_section.dart';
import 'pro_promo_card.dart';
import 'upcoming_films_section.dart';

/// The column beside a feed on wide windows, like Reddit's sidebar or
/// Letterboxd's: films popular this week and what comes out soon. On
/// Explore the FilmSage Pro banner takes the top 70% and the films share the
/// rest. It scrolls on its own, so the feed and the rail move independently.
class DesktopRightRail extends StatelessWidget {
  const DesktopRightRail({
    super.key,
    this.signedIn = true,
    this.showPro = false,
  });

  /// Guests get only what the server shows them: upcoming films.
  final bool signedIn;

  /// Tops the column with the FilmSage Pro banner (the Explore page): the
  /// banner gets 70% of the window's height and the films the rest,
  /// scrolling on their own.
  final bool showPro;

  static const width = 320.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final films = [
      if (signedIn) ...[
        PopularThisWeekSection(title: l10n.homePopularThisWeekTitle),
        SizedBox(height: tokens.spaceLg),
      ],
      UpcomingFilmsSection(title: l10n.homeUpcomingThisMonthTitle),
    ];
    return Container(
      key: const ValueKey('desktop-right-rail'),
      width: width,
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: LuxeColors.hair)),
      ),
      child: SafeArea(
        child: showPro
            ? Padding(
                padding: EdgeInsets.all(tokens.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(flex: 7, child: ProPromoCard(fill: true)),
                    SizedBox(height: tokens.spaceLg),
                    Expanded(
                      flex: 3,
                      child: ListView(
                        key: const ValueKey('desktop-right-rail-films'),
                        padding: EdgeInsets.zero,
                        children: films,
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: EdgeInsets.all(tokens.spaceLg),
                children: films,
              ),
      ),
    );
  }
}
