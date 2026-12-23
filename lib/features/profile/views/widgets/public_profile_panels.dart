import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show openOverview;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../home/views/widgets/collections/list_shelf.dart' show ListWall;
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../data/public_profile_content.dart';
import 'profile_takes.dart';

/// Someone else's films and lists, their five favourites first.
class PublicProfileCollections extends StatelessWidget {
  const PublicProfileCollections(
      {super.key,
      required this.content,
      this.movieLists,
      this.showTopFive = true});

  final PublicProfileContent content;
  final MovieListRepository? movieLists;
  final bool showTopFive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = showTopFive
        ? content.shelves[HomeList.top5] ?? const <Film>[]
        : const <Film>[];
    final parts = [
      if (top.isNotEmpty)
        _Shelf(
          key: const ValueKey('profile-top5'),
          title: l10n.profileTopFive,
          films: top.take(5).toList(),
          ranked: true,
        ),
      for (final (kind, title) in [
        (HomeList.watched, l10n.homeWatchedTitle),
        (HomeList.watchlist, l10n.homeWatchlistTitle),
      ])
        if (content.shelves[kind] ?? const <Film>[] case final films
            when films.isNotEmpty)
          _Shelf(key: ValueKey('shelf-$kind'), title: title, films: films),
      if (content.lists.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilmHeading(l10n.profileFilterLists),
            ListWall(
              lists: content.lists,
              showOwner: false,
              onOpen: (list) => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => MovieListScreen(
                    list: list,
                    repository: movieLists ?? ApiMovieListRepository(),
                  ),
                ),
              ),
            ),
          ],
        ),
    ];
    if (parts.isEmpty) return CalmEmpty(text: l10n.profileTheirNoFilms);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, part) in parts.indexed) ...[
          if (i > 0) const SizedBox(height: 40),
          part,
        ],
      ],
    );
  }
}

/// One row of films, and the rest of them on request.
class _Shelf extends StatefulWidget {
  const _Shelf({
    super.key,
    required this.title,
    required this.films,
    this.ranked = false,
  });

  final String title;
  final List<Film> films;

  /// The order is theirs: every film shows, with its place.
  final bool ranked;

  @override
  State<_Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<_Shelf> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final films = widget.films;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = PosterWall.columnsFor(constraints.maxWidth);
        // Two short rows on phones, one long one elsewhere.
        final few = columns < 5 ? columns * 2 : columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilmHeading(
              widget.ranked ? widget.title : '${widget.title} ${films.length}',
              trailing: widget.ranked || films.length <= few
                  ? null
                  : CalmPill(
                      text: _all ? l10n.filmShowLessTakes : l10n.overviewSeeAll,
                      onTap: () => setState(() => _all = !_all),
                    ),
            ),
            PosterWall(
              films: [
                for (final (i, film)
                    in (_all || widget.ranked ? films : films.take(few))
                        .indexed)
                  WallFilm(
                    id: film.imdbId,
                    title: film.displayTitle,
                    posterUrl: film.posterUrl,
                    position: widget.ranked ? i + 1 : null,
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
        );
      },
    );
  }
}

class PublicProfileTakes extends StatelessWidget {
  const PublicProfileTakes({super.key, required this.content, this.reviews});

  final PublicProfileContent content;
  final ReviewRepository? reviews;

  @override
  Widget build(BuildContext context) => content.takes.isEmpty
      ? CalmEmpty(text: context.l10n.profileTheirNoTakes)
      : ProfileTakes(
          items: content.takes,
          reviews: reviews ?? ApiReviewRepository(),
        );
}
