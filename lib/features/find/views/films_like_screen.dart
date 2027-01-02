import 'package:flutter/material.dart';

import '../../../core/widgets/ios_glass.dart';
import '../../home/data/home_models.dart' show Film;
import '../../home/views/home_navigation.dart' show openOverview;

import '../../home/views/widgets/calm/calm_poster.dart';
import '../data/movie.dart';
import '../../home/views/widgets/calm/titled_page.dart';

/// All films of one row of the film page, such as Similar Films.
class FilmsLikeScreen extends StatelessWidget {
  const FilmsLikeScreen({super.key, required this.title, required this.films});

  final String title;
  final List<Movie> films;

  @override
  Widget build(BuildContext context) => TitledPage(
        title: title,
        backKey: const ValueKey('films-like-back'),
        art: isGlassLook(context) ? films.firstOrNull?.posterUrl : null,
        slivers: [
          SliverToBoxAdapter(
            child: PosterWall(
              key: const ValueKey('films-like-all'),
              small: !isGlassLook(context),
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
          ),
        ],
      );
}
