import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../data/browse_repository.dart';
import 'browse_films_screen.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/titled_page.dart';

/// Step 1 of Browse by year: pick a year, grouped by decade, newest first.
/// Step 2 is [BrowseFilmsScreen] for that year.
class BrowseYearsScreen extends StatelessWidget {
  const BrowseYearsScreen({super.key, this.repository, this.now});

  final BrowseRepository? repository;

  /// Overridable clock for tests.
  final DateTime? now;

  static const firstYear = 1920;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Next year too: release dates for many of its films are already known.
    final lastYear = (now ?? DateTime.now()).year + 1;
    final decades = [
      for (var d = lastYear - lastYear % 10; d >= firstYear; d -= 10) d,
    ];

    return TitledPage(
      title: l10n.browseYearsTitle,
      slivers: [
        SliverList.builder(
          itemCount: decades.length,
          itemBuilder: (context, index) {
            final decade = decades[index];
            final years = [
              for (var y = decade + 9; y >= decade; y--)
                if (y <= lastYear && y >= firstYear) y,
            ];
            return Padding(
              padding: const EdgeInsets.only(bottom: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilmHeading(l10n.browseDecade('$decade')),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final year in years)
                        CalmPill(
                          text: '$year',
                          tone: CalmPillTone.soft,
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => BrowseFilmsScreen(
                                title: '$year',
                                year: year,
                                repository: repository,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
