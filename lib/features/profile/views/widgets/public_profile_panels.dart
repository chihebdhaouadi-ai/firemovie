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

enum _Part { watched, watchlist, lists }

/// Someone else's collections, laid out as your own: their five favourites,
/// then one shelf at a time of what they watched, want to watch and listed.
class PublicProfileCollections extends StatefulWidget {
  const PublicProfileCollections(
      {super.key,
      required this.content,
      this.movieLists,
      this.showTopFive = true});

  final PublicProfileContent content;
  final MovieListRepository? movieLists;
  final bool showTopFive;

  @override
  State<PublicProfileCollections> createState() =>
      _PublicProfileCollectionsState();
}

class _PublicProfileCollectionsState extends State<PublicProfileCollections> {
  _Part? _chosen;

  List<Film> _films(HomeList kind) =>
      widget.content.shelves[kind] ?? const <Film>[];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = widget.showTopFive ? _films(HomeList.top5) : const <Film>[];
    final watched = _films(HomeList.watched);
    final watchlist = _films(HomeList.watchlist);
    final lists = widget.content.lists;
    final parts = [
      if (watched.isNotEmpty) _Part.watched,
      if (watchlist.isNotEmpty) _Part.watchlist,
      if (lists.isNotEmpty) _Part.lists,
    ];
    if (parts.isEmpty && top.isEmpty) {
      return CalmEmpty(text: l10n.profileTheirNoFilms);
    }
    final part = parts.contains(_chosen) ? _chosen : parts.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (top.isNotEmpty)
          _Shelf(
            key: const ValueKey('profile-top5'),
            title: l10n.profileTopFive,
            films: top.take(5).toList(),
            ranked: true,
          ),
        if (part != null) ...[
          if (top.isNotEmpty) const SizedBox(height: 40),
          CalmTabs<_Part>(
            values: parts,
            selected: part,
            label: (part) => switch (part) {
              _Part.watched => '${l10n.homeWatchedTitle} ${watched.length}',
              _Part.watchlist =>
                '${l10n.homeWatchlistTitle} ${watchlist.length}',
              _Part.lists => '${l10n.profileFilterLists} ${lists.length}',
            },
            keyOf: (part) => 'profile-part-${part.name}',
            onSelected: (part) => setState(() => _chosen = part),
          ),
          const SizedBox(height: 18),
          switch (part) {
            _Part.watched =>
              _Shelf(key: const ValueKey('shelf-watched'), films: watched),
            _Part.watchlist =>
              _Shelf(key: const ValueKey('shelf-watchlist'), films: watchlist),
            _Part.lists => ListWall(
                lists: lists,
                showOwner: false,
                onOpen: (list) => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => MovieListScreen(
                      list: list,
                      repository: widget.movieLists ?? ApiMovieListRepository(),
                    ),
                  ),
                ),
              ),
          },
        ],
      ],
    );
  }
}

/// A few rows of films, and the rest of them on request.
class _Shelf extends StatefulWidget {
  const _Shelf({
    super.key,
    this.title,
    required this.films,
    this.ranked = false,
  });

  /// Left out under a tab that says it.
  final String? title;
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
        final few = columns * (columns < 5 ? 3 : 2);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.title case final title?) FilmHeading(title),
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
            if (!widget.ranked && films.length > few)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Center(
                  child: CalmPill(
                    key: const ValueKey('shelf-more'),
                    text: _all ? l10n.filmShowLessTakes : l10n.overviewSeeAll,
                    tone: CalmPillTone.soft,
                    onTap: () => setState(() => _all = !_all),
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
      : TakesByDay(
          items: content.takes,
          reviews: reviews ?? ApiReviewRepository(),
        );
}
