import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../home/views/widgets/calm/calm_poster.dart' show PosterRow;
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/section_header.dart';
import '../../../profile/views/widgets/profile_tile_overlay.dart';
import '../../data/movie_list.dart';
import '../../data/movie_list_repository.dart';
import '../create_movie_list_screen.dart';
import '../movie_list_screen.dart';
import 'movie_list_card.dart';

/// Whose lists a [MovieListsSection] shows.
enum MovieListsOwner { mine, friends, saved }

/// A row of posted lists. "My lists" starts with a card to make a new one
/// and always shows; "Friends' lists" hides itself until a friend posts one,
/// and "Saved lists" (on your profile) until you save one.
class MovieListsSection extends StatefulWidget {
  const MovieListsSection({
    super.key,
    required this.owner,
    this.repository,
    this.bottomGap = 0,
    this.profileGrid = false,
    this.gridHeader = false,
    this.maxItems,
  });

  final MovieListsOwner owner;
  final MovieListRepository? repository;

  /// Space under the section, only while it shows (Friends' lists hides
  /// itself when empty, and takes its gap with it).
  final double bottomGap;

  /// Uses the compact poster mosaic shown on profile collection tabs.
  final bool profileGrid;

  /// With [profileGrid]: the section's title and hint above the grid (a
  /// side column), as the carousel has.
  final bool gridHeader;

  /// At most this many lists (all when left out).
  final int? maxItems;

  @override
  State<MovieListsSection> createState() => _MovieListsSectionState();
}

class _MovieListsSectionState extends State<MovieListsSection> {
  late final MovieListRepository _repository =
      widget.repository ?? ApiMovieListRepository();
  List<MovieList>? _lists;
  bool _failed = false;

  bool get _mine => widget.owner == MovieListsOwner.mine;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final lists = switch (widget.owner) {
        MovieListsOwner.mine => await _repository.fetchMine(),
        MovieListsOwner.friends => await _repository.fetchFriends(),
        MovieListsOwner.saved => await _repository.fetchSaved(),
      };
      if (!mounted) return;
      setState(() {
        _lists = lists;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  Future<void> _create() async {
    final created =
        await Navigator.of(context, rootNavigator: true).push<MovieList>(
      CreateMovieListScreen.route(repository: _repository),
    );
    if (created != null && mounted) unawaited(_load());
  }

  Future<void> _open(MovieList list, {bool atComments = false}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MovieListScreen(
          list: list,
          repository: _repository,
          openAtComments: atComments,
        ),
      ),
    );
    // Hearts, comments, a save, an edit or a delete may have changed it.
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lists = _lists;
    if (!_mine && (_failed || lists == null || lists.isEmpty)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomGap),
      child: _content(l10n, lists),
    );
  }

  String _title(AppLocalizations l10n) => switch (widget.owner) {
        MovieListsOwner.mine => l10n.myListsTitle,
        MovieListsOwner.friends => l10n.friendsListsTitle,
        MovieListsOwner.saved => l10n.savedListsTitle,
      };

  String _hint(AppLocalizations l10n) => switch (widget.owner) {
        MovieListsOwner.mine => l10n.myListsHint,
        MovieListsOwner.friends => l10n.friendsListsHint,
        MovieListsOwner.saved => l10n.savedListsHint,
      };

  Widget _content(AppLocalizations l10n, List<MovieList>? lists) {
    final cap = widget.maxItems;
    if (cap != null && lists != null && lists.length > cap) {
      lists = lists.take(cap).toList();
    }
    if (widget.profileGrid) {
      final itemCount = (lists?.length ?? 0) + (_mine ? 1 : 0);
      final shown = lists;
      final grid = KeyedSubtree(
        key: Key(switch (widget.owner) {
          MovieListsOwner.mine => 'my-lists',
          MovieListsOwner.friends => 'friends-lists',
          MovieListsOwner.saved => 'saved-lists',
        }),
        child: _failed
            ? Text(l10n.listLoadFailed,
                style: TextStyle(color: LuxeColors.muted))
            : LayoutBuilder(
                builder: (context, _) {
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: itemCount,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                      childAspectRatio: 2 / 3,
                    ),
                    itemBuilder: (context, index) {
                      if (_mine && index == 0) {
                        return _ProfileNewListTile(
                          onTap: _create,
                          showHint: lists != null && lists.isEmpty,
                        );
                      }
                      final list = shown![_mine ? index - 1 : index];
                      return ProfileListTile(
                        list: list,
                        onTap: () => _open(list),
                      );
                    },
                  );
                },
              ),
      );
      if (!widget.gridHeader) return grid;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: _title(l10n),
            subtitle: _hint(l10n),
          ),
          const SizedBox(height: 10),
          grid,
        ],
      );
    }

    return Column(
      key: Key(switch (widget.owner) {
        MovieListsOwner.mine => 'my-lists',
        MovieListsOwner.friends => 'friends-lists',
        MovieListsOwner.saved => 'saved-lists',
      }),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: _title(l10n), subtitle: _hint(l10n)),
        const SizedBox(height: 10),
        if (_failed)
          Text(l10n.listLoadFailed, style: TextStyle(color: LuxeColors.muted))
        else
          SizedBox(
            height: movieListCardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.hardEdge,
              itemCount: (lists?.length ?? 0) + (_mine ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, i) {
                if (_mine && i == 0) {
                  return _NewListCard(
                    onTap: _create,
                    showHint: lists != null && lists.isEmpty,
                  );
                }
                final list = lists![_mine ? i - 1 : i];
                return MovieListCard(
                  list: list,
                  repository: _repository,
                  onTap: () => _open(list),
                  onComment: isGlassPhone(context)
                      ? () => _open(list, atComments: true)
                      : null,
                );
              },
            ),
          ),
      ],
    );
  }
}

class ProfileListTile extends StatelessWidget {
  const ProfileListTile({super.key, required this.list, required this.onTap});

  final MovieList list;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${list.name}, ${context.l10n.listFilmCount(list.filmCount)}',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        key: Key('profile-list-${list.id}'),
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) => ProfileTileOverlay(
              likes: list.likes,
              comments: list.comments,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PosterRow(posters: list.posters),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xE6000000)],
                        stops: [.48, 1],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          list.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.listFilmCount(list.filmCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFD8D8D8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )),
        ),
      ),
    );
  }
}

class _ProfileNewListTile extends StatelessWidget {
  const _ProfileNewListTile({required this.onTap, required this.showHint});

  final VoidCallback onTap;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.listNew,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('new-movie-list'),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: LuxeColors.hair, width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(BootstrapIcons.plus_lg, size: 30, color: LuxeColors.muted),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.listNew,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          color: LuxeColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (showHint) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.listsEmptyMine,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: LuxeColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewListCard extends StatelessWidget {
  const _NewListCard({required this.onTap, required this.showHint});

  final VoidCallback onTap;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.listNew,
      // The tap area is excluded below; keep its action for screen readers.
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        key: const Key('new-movie-list'),
        onTap: onTap,
        // Same frame and height as a list card beside it: the dashed-in
        // artwork slot lines up with their poster grids, the label with
        // their titles.
        child: SizedBox(
          width: showHint ? 220 : 150,
          height: movieListCardHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: LuxeColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LuxeColors.hair),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: movieListCardWidth * .47,
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LuxeColors.hair, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(BootstrapIcons.plus_lg,
                            size: 28, color: LuxeColors.text),
                        if (showHint) ...[
                          const SizedBox(height: 10),
                          Text(
                            l10n.listsEmptyMine,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: LuxeColors.muted, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.listNew,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LuxeColors.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.3,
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
