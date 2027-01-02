import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import 'package:film_wise_mobile/core/layout/window_size.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../../core/widgets/shimmer_loading.dart';
import '../../../../movie_lists/data/movie_list.dart';
import '../../../../movie_lists/data/movie_list_repository.dart';
import '../../../../movie_lists/presentation/create_movie_list_screen.dart';
import '../../../../movie_lists/presentation/movie_list_screen.dart';
import '../calm/calm_controls.dart';
import '../calm/calm_poster.dart' show PosterRow;

/// The lists the viewer made. The ones they saved are on their profile.
class ListShelf extends StatefulWidget {
  const ListShelf({super.key, this.repository});

  /// The real API when left out.
  final MovieListRepository? repository;

  @override
  State<ListShelf> createState() => _ListShelfState();
}

class _ListShelfState extends State<ListShelf> {
  late final _repository = widget.repository ?? ApiMovieListRepository();
  List<MovieList>? _mine;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final mine = await _repository.fetchMine();
      if (!mounted) return;
      setState(() {
        _mine = mine;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    unawaited(_load());
  }

  Future<void> _create() async {
    final created =
        await Navigator.of(context, rootNavigator: true).push<MovieList>(
      CreateMovieListScreen.route(repository: _repository),
    );
    if (created != null && mounted) unawaited(_load());
  }

  Future<void> _open(MovieList list) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MovieListScreen(list: list, repository: _repository),
      ),
    );
    // Hearts, comments, an edit or a delete may have changed it.
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = _mine;
    if (_failed && mine == null) {
      return CalmEmpty(
        text: l10n.listLoadFailed,
        action: l10n.homeSectionErrorRetry,
        onAction: _retry,
      );
    }
    if (mine == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 24),
        child: ShimmerLoading(LoadingShape.posters, count: 1),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mine.isEmpty)
          CalmEmpty(
            text: l10n.listsEmptyMine,
            action: l10n.listNew,
            onAction: _create,
          )
        else ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmPill(
              key: const Key('new-movie-list'),
              icon: BootstrapIcons.plus_lg,
              text: l10n.listNew,
              tone: CalmPillTone.soft,
              small: WindowSizeClass.of(context).hasSideNav,
              onTap: _create,
            ),
          ),
          const SizedBox(height: 20),
          ListWall(lists: mine, showOwner: false, onOpen: _open),
        ],
      ],
    );
  }
}

/// Lists side by side: their covers, name and size.
class ListWall extends StatelessWidget {
  const ListWall({
    super.key,
    required this.lists,
    required this.showOwner,
    required this.onOpen,
  });

  final List<MovieList> lists;
  final bool showOwner;
  final ValueChanged<MovieList> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final glass =
              isGlassLook(context) && WindowSizeClass.of(context).hasSideNav;
          final gap = glass ? 20.0 : 28.0;
          // Covers need the width: one list across on phones.
          final columns = (constraints.maxWidth / 300).floor().clamp(1, 3);
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: glass ? 20 : 36,
            children: [
              for (final list in lists)
                SizedBox(
                  // Rounding must not push the last one to a new row.
                  width: width - .01,
                  child: _ListTile(
                    list: list,
                    showOwner: showOwner,
                    onTap: () => onOpen(list),
                  ),
                ),
            ],
          );
        },
      );
}

class _ListTile extends StatelessWidget {
  const _ListTile({
    required this.list,
    required this.showOwner,
    required this.onTap,
  });

  final MovieList list;
  final bool showOwner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final facts = [
      l10n.listFilmCount(list.filmCount),
      if (showOwner) l10n.listBy(list.owner.username),
    ].join(', ');
    return CalmTap(
      key: ValueKey('shelf-list-${list.id}'),
      onTap: onTap,
      radius: 24,
      label: '${list.name}, $facts',
      builder: (context, hovered) => _onGround(
        context,
        hovered: hovered,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosterRow(posters: list.posters, total: list.filmCount),
            const SizedBox(height: 10),
            // The size stands beside the name, as on the lists in Explore.
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    list.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.title(17),
                  ),
                ),
                const SizedBox(width: 10),
                Text(l10n.listFilmCount(list.filmCount),
                    style: HomeLook.text(13, color: HomeLook.muted)),
              ],
            ),
            if (showOwner) ...[
              const SizedBox(height: 3),
              Text(l10n.listBy(list.owner.username),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(13, color: HomeLook.muted)),
            ],
          ],
        ),
      ),
    );
  }

  /// A card on wide windows of the glass look.
  Widget _onGround(
    BuildContext context, {
    required bool hovered,
    required Widget child,
  }) =>
      isGlassLook(context) && WindowSizeClass.of(context).hasSideNav
          ? CalmLift(
              lifted: hovered,
              radius: 24,
              by: 1.02,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: hovered ? HomeLook.cardHover : HomeLook.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: HomeLook.line),
                ),
                child: child,
              ),
            )
          : child;
}
