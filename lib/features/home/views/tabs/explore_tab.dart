import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../data/home_models.dart';
import '../widgets/explore_thread_sheet.dart';
import '../widgets/explore_movie_list_card.dart';
import '../widgets/explore_take_card.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({
    super.key,
    this.reviews,
    this.movieLists,
    this.refreshRevision = 0,
    this.showCommunityLists = false,
    this.bottomPadding = 0,
  });

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;
  final int refreshRevision;
  final bool showCommunityLists;

  /// Space under the last post so it can scroll clear of the nav bar.
  final double bottomPadding;

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  late final ReviewRepository _repository =
      widget.reviews ?? ApiReviewRepository();
  late final MovieListRepository _movieListsRepository =
      widget.movieLists ?? ApiMovieListRepository();
  late Future<_ExploreData> _items = _loadItems();

  @override
  void didUpdateWidget(covariant ExploreTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision ||
        oldWidget.showCommunityLists != widget.showCommunityLists) {
      _items = _loadItems();
    }
  }

  Future<_ExploreData> _loadItems() async {
    final takesFuture = _repository.fetchExploreFeed();
    final listsFuture = _loadCommunityLists();
    final takes = await takesFuture;
    final lists = await listsFuture;
    var order = 0;
    final entries = <_ExploreEntry>[
      for (final item in takes) _TakeExploreEntry(item, order++),
      for (final list in lists.items) _MovieListExploreEntry(list, order++),
    ]..sort(_compareEntries);
    return _ExploreData(entries: entries, listsFailed: lists.failed);
  }

  Future<_CommunityListsResult> _loadCommunityLists() async {
    if (!widget.showCommunityLists) return const _CommunityListsResult();
    try {
      return _CommunityListsResult(
        items: await _movieListsRepository.fetchExplore(),
      );
    } catch (_) {
      return const _CommunityListsResult(failed: true);
    }
  }

  void _retry() {
    setState(() {
      _items = _loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<_ExploreData>(
      future: _items,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.homeSectionErrorTitle, textAlign: TextAlign.center),
                TextButton(
                  onPressed: _retry,
                  child: Text(l10n.homeSectionErrorRetry),
                ),
              ],
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return _ExploreFeed(
          entries: data.entries,
          listsFailed: data.listsFailed,
          repository: _repository,
          movieListsRepository: _movieListsRepository,
          onReload: _retry,
          bottomPadding: widget.bottomPadding,
        );
      },
    );
  }
}

/// Takes and community lists in one chronological feed.
class _ExploreFeed extends StatefulWidget {
  const _ExploreFeed({
    required this.entries,
    required this.listsFailed,
    required this.repository,
    required this.movieListsRepository,
    required this.onReload,
    required this.bottomPadding,
  });

  final List<_ExploreEntry> entries;
  final bool listsFailed;
  final ReviewRepository repository;
  final MovieListRepository movieListsRepository;
  final VoidCallback onReload;
  final double bottomPadding;

  @override
  State<_ExploreFeed> createState() => _ExploreFeedState();
}

class _ExploreFeedState extends State<_ExploreFeed> {
  final _scroll = ScrollController();
  int _threadRevision = 0;

  @override
  void didUpdateWidget(_ExploreFeed oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldKeys = [for (final entry in oldWidget.entries) entry.key];
    final newKeys = [for (final entry in widget.entries) entry.key];
    if (!listEquals(oldKeys, newKeys) && _scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openThread(FeedItem item) async {
    await showExploreThreadSheet(
      context,
      item: item,
      repository: widget.repository,
    );
    if (!mounted) return;
    setState(() => _threadRevision++);
    widget.onReload();
  }

  Future<void> _openList(MovieList list) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MovieListScreen(
          list: list,
          repository: widget.movieListsRepository,
        ),
      ),
    );
    if (!mounted) return;
    widget.onReload();
  }

  Widget _listLoadError(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.all(context.tokens.spaceLg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.listLoadFailed,
              style: TextStyle(color: LuxeColors.muted),
            ),
          ),
          TextButton(
            onPressed: widget.onReload,
            child: Text(l10n.homeSectionErrorRetry),
          ),
        ],
      ),
    );
  }

  Widget _entry(BuildContext context, _ExploreEntry entry) => switch (entry) {
        _TakeExploreEntry(:final item) => ExploreTakeCard(
            key: ValueKey('explore-card-${item.take.id}'),
            item: item,
            repository: widget.repository,
            threadRevision: _threadRevision,
            onOpenThread: () => _openThread(item),
            onRemoved: widget.onReload,
          ),
        _MovieListExploreEntry(:final list) => ExploreMovieListCard(
            list: list,
            repository: widget.movieListsRepository,
            onOpenList: () => _openList(list),
          ),
      };

  Widget _emptyState(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            BootstrapIcons.check_all,
            size: tokens.iconLarge,
            color: AppColors.textMuted,
          ),
          SizedBox(height: tokens.spaceMd),
          Text(
            l10n.exploreCaughtUp,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty) {
      return widget.listsFailed
          ? Center(child: _listLoadError(context))
          : _emptyState(context);
    }

    return ListView.separated(
      key: const ValueKey('explore-feed'),
      controller: _scroll,
      padding: EdgeInsets.only(bottom: widget.bottomPadding),
      itemCount: widget.entries.length + (widget.listsFailed ? 1 : 0),
      separatorBuilder: (_, __) => const _PostGap(),
      itemBuilder: (context, index) {
        if (widget.listsFailed && index == 0) {
          return _listLoadError(context);
        }
        return _entry(
          context,
          widget.entries[index - (widget.listsFailed ? 1 : 0)],
        );
      },
    );
  }
}

class _ExploreData {
  const _ExploreData({required this.entries, required this.listsFailed});

  final List<_ExploreEntry> entries;
  final bool listsFailed;
}

class _CommunityListsResult {
  const _CommunityListsResult({
    this.items = const [],
    this.failed = false,
  });

  final List<MovieList> items;
  final bool failed;
}

sealed class _ExploreEntry {
  const _ExploreEntry(this.createdAt, this.order);

  final DateTime? createdAt;
  final int order;
  String get key;
}

class _TakeExploreEntry extends _ExploreEntry {
  _TakeExploreEntry(this.item, int order) : super(item.take.createdAt, order);

  final FeedItem item;

  @override
  String get key => 'take-${item.take.id}';
}

class _MovieListExploreEntry extends _ExploreEntry {
  _MovieListExploreEntry(this.list, int order) : super(list.createdAt, order);

  final MovieList list;

  @override
  String get key => 'list-${list.id}';
}

int _compareEntries(_ExploreEntry a, _ExploreEntry b) {
  final aDate =
      a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  final bDate =
      b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  final byDate = bDate.compareTo(aDate);
  return byDate != 0 ? byDate : a.order.compareTo(b.order);
}

/// The space between two posts: a band a shade darker than the page, edged
/// by hairlines, so every post reads as its own block.
class _PostGap extends StatelessWidget {
  const _PostGap();

  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('explore-post-gap'),
        height: 12,
        decoration: BoxDecoration(
          color: themed(const Color(0xFF08090B), const Color(0xFFDCD4C6)),
          border: Border.symmetric(
            horizontal: BorderSide(color: LuxeColors.hair),
          ),
        ),
      );
}
