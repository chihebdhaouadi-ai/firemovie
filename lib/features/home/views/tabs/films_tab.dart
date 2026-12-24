import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/sign_in_prompt.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/widgets/scroll_exit_effect.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../find/data/movie.dart';
import '../../../find/views/find_route_args.dart';
import '../../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/home_screen_event.dart';
import '../../bloc/home_screen_state.dart';
import '../../data/home_models.dart';
import '../edit_film_list_screen.dart';
import '../home_navigation.dart';
import '../widgets/calm/calm_controls.dart';
import '../widgets/collections/film_shelf.dart';
import '../widgets/collections/list_shelf.dart';
import '../widgets/collections/top_five.dart';
import '../widgets/take_list_section.dart';

/// What the lower part of Collections shows.
enum CollectionShelf { watched, watchlist, lists, takes }

/// Collections: the top 5, then one shelf at a time of everything else.
class FilmsTab extends StatefulWidget {
  const FilmsTab({
    super.key,
    required this.state,
    required this.exitInset,
    this.reviews,
    this.signedIn = true,
    this.movieLists,
  });

  final HomeLoaded state;

  /// Pinned header height; the top 5 blurs and narrows once it passes it.
  final ExitInset exitInset;
  final ReviewRepository? reviews;

  /// Lists belong to an account, so guests see a sign-in prompt.
  final bool signedIn;

  /// Where the lists load from; the real API when left out.
  final MovieListRepository? movieLists;

  @override
  State<FilmsTab> createState() => _FilmsTabState();
}

class _FilmsTabState extends State<FilmsTab> {
  CollectionShelf _shelf = CollectionShelf.watched;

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
      CollectionShelf.lists => l10n.myListsTitle,
      CollectionShelf.takes => l10n.homeMyTakesTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!widget.signedIn) {
      return ScrollExitEffect(
        exitInset: widget.exitInset,
        child: SignInPrompt(
          title: l10n.authGuestPromptTitle,
          body: l10n.authGuestPromptBody,
          reason: l10n.authReasonHome,
        ),
      );
    }
    final wide = WindowSizeClass.of(context).hasSideNav;
    final hasTop5 = switch (_section(HomeList.top5)) {
      SectionContent(:final films) => films.isNotEmpty,
      _ => false,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          CalmPageTitle(l10n.homeCollectionsTitle)
        else
          // Large text puts the button under the title.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              CalmPageTitle(l10n.homeCollectionsTitle),
              // Wide windows have challenges in the side bar.
              CalmPill(
                key: const ValueKey('collections-challenges'),
                icon: BootstrapIcons.trophy,
                text: l10n.navChallenges,
                tone: CalmPillTone.soft,
                height: 40,
                onTap: () => openChallenges(context),
              ),
            ],
          ),
        SizedBox(height: wide ? 28 : 20),
        ScrollExitEffect(
          exitInset: widget.exitInset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              FilmHeading(
                l10n.homeTop5Title,
                trailing: hasTop5
                    ? CalmPill(
                        key: const ValueKey('top5-edit'),
                        text: l10n.collectionsEdit,
                        label: l10n.homeEditList(l10n.homeTop5Title),
                        tone: CalmPillTone.soft,
                        height: 40,
                        onTap: () => openEditFilmList(
                          context,
                          list: HomeList.top5,
                          title: l10n.homeTop5Title,
                        ),
                      )
                    : null,
              ),
              TopFive(
                state: _section(HomeList.top5),
                onRetry: () => _retry(HomeList.top5),
                onAdd: (slot) => openFind(
                  context,
                  args: FindFilmRouteArgs(target: AddTarget.top5, slot: slot),
                ),
                onOpen: (film) => openOverview(context, film),
              ),
            ],
          ),
        ),
        SizedBox(height: wide ? 48 : 36),
        CalmTabs<CollectionShelf>(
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
            title: l10n.homeWatchedTitle,
            emptyText: l10n.collectionsWatchedEmpty,
          ),
        CollectionShelf.watchlist => _films(
            HomeList.watchlist,
            AddTarget.watchlist,
            title: l10n.homeWatchlistTitle,
            emptyText: l10n.collectionsWatchlistEmpty,
            random: true,
          ),
        CollectionShelf.lists => ListShelf(repository: widget.movieLists),
        CollectionShelf.takes => TakeListSection(
            emptyMessage: l10n.homeMyTakesEmpty,
            load: (repository) => repository.fetchMyTakes(),
            reviews: widget.reviews,
          ),
      };

  Widget _films(
    HomeList list,
    AddTarget target, {
    required String title,
    required String emptyText,
    bool random = false,
  }) =>
      FilmShelf(
        state: _section(list),
        emptyText: emptyText,
        editLabel: context.l10n.homeEditList(title),
        onRetry: () => _retry(list),
        onAdd: () => openFind(context, args: FindFilmRouteArgs(target: target)),
        onEdit: () => openEditFilmList(context, list: list, title: title),
        onOpen: (film) => openOverview(context, film),
        onRandom: random ? () => openRandomPick(context, list: list) : null,
      );
}
