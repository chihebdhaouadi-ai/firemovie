import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../find/data/find_repository.dart';
import '../../../find/data/movie.dart';
import '../../../find/data/suggestion.dart';
import '../../../find/views/find_route_args.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../profile/views/widgets/my_takes_section.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/home_screen_event.dart';
import '../../bloc/home_screen_state.dart';
import '../../data/home_models.dart';
import '../random_pick_screen.dart';
import '../home_navigation.dart';
import '../widgets/calm/calm_controls.dart';
import '../widgets/calm/subject_search.dart';
import '../widgets/collections/film_shelf.dart';
import '../widgets/collections/list_shelf.dart';
import '../widgets/collections/top_five.dart';

/// What the lower part of one's own films shows.
enum CollectionShelf { watched, watchlist, takes, lists }

/// The first tab of one's own profile: five favourite films, then one shelf
/// at a time of everything else.
class FilmsTab extends StatefulWidget {
  const FilmsTab({
    super.key,
    required this.state,
    this.reviews,
    this.movieLists,
    this.finder,
  });

  final HomeLoaded state;

  /// Finds a film to add to the favourites; the real API when left out.
  final FindRepository? finder;

  final ReviewRepository? reviews;

  /// Where the lists load from; the real API when left out.
  final MovieListRepository? movieLists;

  @override
  State<FilmsTab> createState() => _FilmsTabState();
}

class _FilmsTabState extends State<FilmsTab> {
  CollectionShelf _shelf = CollectionShelf.watched;

  /// The favourites have a cross each.
  bool _editing = false;

  /// The field that finds another favourite is open.
  bool _finding = false;
  late final _finder = widget.finder ?? FindRepository();

  List<Film> get _favorites => switch (_section(HomeList.top5)) {
        SectionContent(:final films) => films,
        _ => const [],
      };

  void _addFavorite(Suggestion found) {
    setState(() => _finding = false);
    if (found is! FilmSuggestion) return;
    final film = Film(
      imdbId: found.film.id,
      title: found.film.title,
      posterUrl: found.film.posterUrl,
    );
    if (_favorites.any((other) => other.imdbId == film.imdbId)) return;
    context.read<HomeBloc>().add(HomeFilmAdded(HomeList.top5, film));
  }

  SectionState _section(HomeList list) =>
      widget.state.sections[list] ?? const SectionLoading();

  void _retry(HomeList list) =>
      context.read<HomeBloc>().add(HomeSectionRetryRequested(list));

  String _name(AppLocalizations l10n, CollectionShelf shelf) {
    String counted(String name, HomeList list) => switch (_section(list)) {
          SectionContent(:final films) when films.isNotEmpty =>
            '$name ${films.length}',
          _ => name,
        };
    return switch (shelf) {
      CollectionShelf.watched =>
        counted(l10n.homeWatchedTitle, HomeList.watched),
      CollectionShelf.watchlist =>
        counted(l10n.homeWatchlistTitle, HomeList.watchlist),
      CollectionShelf.lists => l10n.profileFilterLists,
      CollectionShelf.takes => l10n.profileStatReviews,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final favorites = _favorites;
    final editing = _editing && favorites.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FavoritesHeading(
          trailing: favorites.isEmpty
              ? null
              : CalmPill(
                  key: const ValueKey('top5-edit'),
                  text: editing ? l10n.exploreFilterDone : l10n.collectionsEdit,
                  label: editing ? null : l10n.homeEditList(l10n.homeTop5Title),
                  tone: editing ? CalmPillTone.accent : CalmPillTone.soft,
                  small: wide,
                  height: 40,
                  onTap: () => setState(() {
                    _editing = !editing;
                    _finding = false;
                  }),
                ),
        ),
        TopFive(
          state: _section(HomeList.top5),
          onRetry: () => _retry(HomeList.top5),
          onAdd: (_) => setState(() => _finding = true),
          onRemove: editing
              ? (film) => context
                  .read<HomeBloc>()
                  .add(HomeFilmRemoved(HomeList.top5, film))
              : null,
          onOpen: (film) => openOverview(context, film),
        ),
        if (_finding)
          _FavoriteFinder(
            finder: _finder,
            onPicked: _addFavorite,
            onClose: () => setState(() => _finding = false),
          ),
        SizedBox(height: wide ? 40 : 32),
        CalmTabs<CollectionShelf>(
          // Under the tabs of the profile.
          tone: CalmTabsTone.quiet,
          values: CollectionShelf.values,
          selected: _shelf,
          label: (shelf) => _name(l10n, shelf),
          keyOf: (shelf) => 'shelf-${shelf.name}',
          onSelected: (shelf) => setState(() => _shelf = shelf),
        ),
        const SizedBox(height: 18),
        KeyedSubtree(key: ValueKey(_shelf), child: _content(l10n)),
      ],
    );
  }

  Widget _content(AppLocalizations l10n) => switch (_shelf) {
        CollectionShelf.watched => _films(
            HomeList.watched,
            AddTarget.watched,
            emptyText: l10n.collectionsWatchedEmpty,
          ),
        CollectionShelf.watchlist => _films(
            HomeList.watchlist,
            AddTarget.watchlist,
            emptyText: l10n.collectionsWatchlistEmpty,
          ),
        CollectionShelf.lists => ListShelf(repository: widget.movieLists),
        CollectionShelf.takes => MyTakesSection(reviews: widget.reviews),
      };

  Widget _films(
    HomeList list,
    AddTarget target, {
    required String emptyText,
  }) =>
      FilmShelf(
        state: _section(list),
        emptyText: emptyText,
        onRetry: () => _retry(list),
        onAdd: () => openFind(context, args: FindFilmRouteArgs(target: target)),
        onOpen: (film) => openOverview(context, film),
        onRandom: () => openRandomPick(context, list: list),
      );
}

/// Finds a film for a free place under the favourites, without leaving them.
class _FavoriteFinder extends StatelessWidget {
  const _FavoriteFinder({
    required this.finder,
    required this.onPicked,
    required this.onClose,
  });

  final FindRepository finder;
  final ValueChanged<Suggestion> onPicked;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => CalmReveal(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            // As wide as the five films over it.
            constraints: const BoxConstraints(maxWidth: 716),
            child: Padding(
              key: const ValueKey('top5-finder'),
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SubjectSearch(
                      finder: finder,
                      hint: context.l10n.favoritesFind,
                      filmsOnly: true,
                      autofocus: true,
                      onPicked: onPicked,
                    ),
                  ),
                  const SizedBox(width: 4),
                  CalmPill(
                    key: const ValueKey('top5-finder-close'),
                    icon: BootstrapIcons.x_lg,
                    iconColor: HomeLook.muted,
                    label: context.l10n.homeComposerCancel,
                    tooltip: context.l10n.homeComposerCancel,
                    onTap: onClose,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
