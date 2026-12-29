import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../home/data/home_models.dart' show Film;
import '../../home/views/home_navigation.dart' show openOverview;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../data/movie.dart';

/// All films of one row of the film page, such as Similar Films.
class FilmsLikeScreen extends StatelessWidget {
  const FilmsLikeScreen({super.key, required this.title, required this.films});

  final String title;
  final List<Movie> films;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, wide ? 16 : 4, 20, 56),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                key: const ValueKey('films-like-all'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CalmPill(
                      key: const ValueKey('films-like-back'),
                      icon: AppIcons.backFor(context),
                      label: l10n.overviewBack,
                      tooltip: l10n.overviewBack,
                      onTap: () => Navigator.maybePop(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CalmPageTitle(title),
                  const SizedBox(height: 24),
                  PosterWall(
                    small: true,
                    films: [
                      for (final film in films)
                        WallFilm(
                          id: film.id,
                          title: film.title,
                          posterUrl: film.posterUrl,
                        ),
                    ],
                    onOpen: (film) => openOverview(
                      context,
                      Film(
                        imdbId: film.id,
                        title: film.title,
                        posterUrl: film.posterUrl,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
