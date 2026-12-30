import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../../../core/widgets/shimmer_loading.dart';
import '../../data/home_models.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/post_look.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/data/take_actions_repository.dart';
import '../../../film_reviews/presentation/topic_detail_screen.dart';
import '../../../find/data/explore_choice.dart';
import '../../../find/data/find_repository.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../data/explore_feed.dart';
import '../widgets/calm/calm_controls.dart';
import '../widgets/calm/calm_posts.dart';
import '../widgets/calm/explore_filter.dart';
import '../widgets/calm/explore_side.dart';
import '../widgets/explore_movie_list_card.dart';
import '../widgets/explore_take_card.dart';
import '../../../../core/widgets/under_top_bar.dart';

/// Takes and community lists in one feed, newest first; older ones load as
/// the reader scrolls. On wide windows it fills the page, so the mouse wheel
/// works anywhere on it, and offers filters by kind.
class ExploreTab extends StatefulWidget {
  const ExploreTab({
    super.key,
    this.reviews,
    this.movieLists,
    this.refreshRevision = 0,
    this.showCommunityLists = false,
    this.bottomPadding = 0,
    this.header,
    this.columnWidth,
    this.side,
    this.topRevision = 0,
    this.postRevision = 0,
    this.actions,
    this.onRecent,
    this.finder,
    this.filterOpen,
    this.shelf,
  });

  /// Films between the first posts, while the feed shows everything.
  final Widget? shelf;

  /// Looks up the film or person to filter by; the real API when left out.
  final FindRepository? finder;

  /// Opens and closes the filter from outside, where the button is not in
  /// the feed (phones).
  final ValueNotifier<bool>? filterOpen;

  /// Told the newest posts of every kind each time they are read.
  final ValueChanged<List<FeedItem>>? onRecent;

  /// Stays beside the posts on wide windows, [ExploreSide.width] wide.
  final Widget? side;

  /// Changes to bring the top of the page back into view.
  final int topRevision;

  /// Changes when the viewer posted: every kind shows again, from the top, so
  /// the new post is there whatever the filter was.
  final int postRevision;

  /// Reads a post again after its page closes; the real API when left out.
  final TakeActionsRepository? actions;

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;
  final int refreshRevision;
  final bool showCommunityLists;

  /// Space under the last post so it can scroll clear of the nav bar.
  final double bottomPadding;

  /// Scrolls away above the posts (wide windows).
  final Widget? header;

  /// Keeps the posts this wide, centred in the full-width page. Null fills
  /// the width given (phones).
  final double? columnWidth;

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  late final ReviewRepository _repository =
      widget.reviews ?? ApiReviewRepository();
  late final MovieListRepository _movieListsRepository =
      widget.movieLists ?? ApiMovieListRepository();
  final _scroll = ScrollController();

  ExploreKind _kind = ExploreKind.all;

  /// Only posts and lists that go with this.
  ExploreFilter _narrowed = const ExploreFilter();

  /// For the filter; asked for when it first opens.
  ExploreChoices? _choices;
  String? _choicesLanguage;
  late final _finder = widget.finder ?? FindRepository();
  late final ValueNotifier<bool> _filterOpen =
      widget.filterOpen ?? ValueNotifier(false);
  late ExploreFeed _feed = _newFeed();

  /// Null until the first page arrives.
  List<ExploreEntry>? _entries;
  bool _failed = false;
  bool _loadingMore = false;
  bool _moreFailed = false;

  /// The feed being read for the first time or again; answers for an older
  /// one are dropped.
  ExploreFeed? _opening;
  int _threadRevision = 0;

  bool get _wide => widget.columnWidth != null;

  final _headerKey = GlobalKey();
  final _kindsKey = GlobalKey();

  /// The kinds stay under the top bar once the page's heading has scrolled
  /// away. A new kind or filter chosen there starts with its posts under
  /// them, not back at the heading.
  bool _stuck = false;

  /// How far the heading reaches: from here on the kinds are stuck.
  double get _headerHeight => _heightOf(_headerKey);

  static double _heightOf(GlobalKey key) =>
      (key.currentContext?.findRenderObject() as RenderBox?)?.size.height ?? 0;

  void _keepKinds() =>
      _stuck = _scroll.hasClients && _scroll.offset > _headerHeight;

  /// To the start of the posts: under the kinds while they are stuck.
  void _toFirstPost() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_stuck ? math.min(_scroll.offset, _headerHeight) : 0);
  }

  /// The filter opens at the head of the posts; from further down it has to
  /// be brought into view.
  void _showFilter() {
    if (!_filterOpen.value || !_scroll.hasClients) return;
    if (_scroll.offset > _headerHeight) _scroll.jumpTo(_headerHeight);
  }

  @override
  void initState() {
    super.initState();
    _filterOpen
      ..addListener(_loadChoices)
      ..addListener(_showFilter);
    _scroll.addListener(_placeSide);
    _placeSideSoon();
    unawaited(_open(_feed));
  }

  /// Where the column beside the posts starts: under the line of the kinds,
  /// which move up with the page and stop under the top bar. Null until
  /// measured.
  final _sideTop = ValueNotifier<double?>(null);

  void _placeSide() => _sideTop.value = _heightOf(_kindsKey) +
      math.max(0, _headerHeight - (_scroll.hasClients ? _scroll.offset : 0));

  void _placeSideSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _placeSide();
      });

  /// Without them the search still finds films and people.
  Future<void> _loadChoices() async {
    final language = Localizations.localeOf(context).languageCode;
    if (!_filterOpen.value || _choicesLanguage == language) return;
    _choicesLanguage = language;
    try {
      final choices = await _finder.fetchExploreChoices(language);
      if (mounted && _choicesLanguage == language) {
        setState(() => _choices = choices);
      }
    } catch (_) {
      // Opening the filter again tries again.
      _choicesLanguage = null;
    }
  }

  @override
  void didUpdateWidget(covariant ExploreTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showCommunityLists != widget.showCommunityLists &&
        !widget.showCommunityLists &&
        _kind == ExploreKind.lists) {
      _kind = ExploreKind.all;
    }
    final posted = oldWidget.postRevision != widget.postRevision;
    if (posted && (_kind != ExploreKind.all || !_narrowed.isEmpty)) {
      _kind = ExploreKind.all;
      _narrowed = const ExploreFilter();
      _entries = null;
    }
    if (posted ||
        oldWidget.refreshRevision != widget.refreshRevision ||
        oldWidget.showCommunityLists != widget.showCommunityLists) {
      unawaited(_open(_newFeed()));
    }
    if ((posted || oldWidget.topRevision != widget.topRevision) &&
        _scroll.hasClients) {
      _toTop();
    }
  }

  /// Glides over the last stretch only: a long feed would take its time.
  void _toTop() {
    _stuck = false;
    const glide = 900.0;
    final time = calmMotion(const Duration(milliseconds: 320));
    if (_scroll.offset > glide) _scroll.jumpTo(glide);
    if (time == Duration.zero) return _scroll.jumpTo(0);
    unawaited(_scroll.animateTo(0, duration: time, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _filterOpen
      ..removeListener(_loadChoices)
      ..removeListener(_showFilter);
    if (widget.filterOpen == null) _filterOpen.dispose();
    _scroll.dispose();
    _sideTop.dispose();
    super.dispose();
  }

  ExploreFeed _newFeed() => ExploreFeed(
        reviews: _repository,
        lists: widget.showCommunityLists ? _movieListsRepository : null,
        kind: _kind,
        subject: _narrowed.feedSubject,
      );

  /// Reads [feed] from its newest entry. What is on screen stays until the
  /// answer comes, and stays put when there is nothing new above it.
  Future<void> _open(ExploreFeed feed) async {
    _opening = feed;
    try {
      final first = await feed.next();
      if (!mounted || _opening != feed) return;
      if (feed.kind == ExploreKind.all && feed.subject == null) {
        widget.onRecent?.call([
          for (final entry in first)
            if (entry is TakeEntry) entry.item,
        ]);
      }
      final shown = _entries;
      final start = shown?.take(first.length).map((entry) => entry.key);
      final nothingNew = shown != null &&
          shown.length > first.length &&
          _feed.kind == feed.kind &&
          _feed.subject == feed.subject &&
          first.isNotEmpty &&
          listEquals([...?start], [for (final entry in first) entry.key]);
      final sameEntries = shown != null &&
          listEquals([for (final entry in shown) entry.key],
              [for (final entry in first) entry.key]);
      setState(() {
        _failed = false;
        if (nothingNew) {
          _entries = [...first, ...shown.skip(first.length)];
          return;
        }
        _feed = feed;
        _entries = first;
        _loadingMore = false;
        _moreFailed = false;
      });
      if (!nothingNew && !sameEntries) _toFirstPost();
    } catch (_) {
      if (!mounted || _opening != feed) return;
      // Posts already on screen are worth more than an error page.
      setState(() => _failed = _entries == null);
    }
  }

  void _reload() {
    if (_failed) setState(() => _failed = false);
    unawaited(_open(_newFeed()));
  }

  void _show(ExploreKind kind) {
    if (kind == _kind) return;
    _keepKinds();
    setState(() {
      _kind = kind;
      _entries = null;
      _failed = false;
    });
    unawaited(_open(_newFeed()));
  }

  void _narrow(ExploreFilter filter) {
    _keepKinds();
    setState(() {
      _narrowed = filter;
      _entries = null;
      _failed = false;
    });
    unawaited(_open(_newFeed()));
  }

  Future<void> _loadMore() async {
    final feed = _feed;
    if (!mounted || _loadingMore || feed.done || _entries == null) return;
    setState(() {
      _loadingMore = true;
      _moreFailed = false;
    });
    try {
      final more = await feed.next();
      if (!mounted || feed != _feed) return;
      setState(() {
        _loadingMore = false;
        _entries = [...?_entries, ...more];
      });
    } catch (_) {
      if (!mounted || feed != _feed) return;
      setState(() {
        _loadingMore = false;
        _moreFailed = true;
      });
    }
  }

  void _remove(String key) => setState(() => _entries = [
        for (final entry in _entries ?? const <ExploreEntry>[])
          if (entry.key != key) entry,
      ]);

  Future<void> _openThread(TakeEntry entry) async {
    final item = entry.item;
    // The discussion's own page, with an address. The feed stays where it is,
    // so Back returns to the same post.
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          item: item,
          repository: _repository,
          onDeleted: () => _remove(entry.key),
        ),
      ),
    );
    await _refreshPost(entry);
    // The cards read their replies again; the feed itself keeps its place.
    if (mounted) setState(() => _threadRevision++);
  }

  /// A card's fresh copy, so its page opens with the same heart and votes.
  void _keep(TakeEntry entry, Take take) => setState(() => _entries = [
        for (final shown in _entries ?? const <ExploreEntry>[])
          shown.key == entry.key
              ? TakeEntry(FeedItem(film: entry.item.film, take: take))
              : shown,
      ]);

  /// Hearts, votes, replies or an edit may have changed it on its page.
  Future<void> _refreshPost(TakeEntry entry) async {
    try {
      final fresh = await (widget.actions ?? ApiTakeActionsRepository())
          .fetchTake(entry.item.take.id);
      if (!mounted) return;
      setState(() => _entries = [
            for (final shown in _entries ?? const <ExploreEntry>[])
              shown.key == entry.key ? TakeEntry(fresh) : shown,
          ]);
    } catch (_) {
      // The copy in the feed still reads fine.
    }
  }

  Future<void> _openList(ListEntry entry) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MovieListScreen(
          list: entry.list,
          repository: _movieListsRepository,
        ),
      ),
    );
    // Hearts, comments, an edit or a delete may have changed it.
    try {
      final list = await _movieListsRepository.fetchList(entry.list.id);
      if (!mounted) return;
      setState(() => _entries = [
            for (final shown in _entries ?? const <ExploreEntry>[])
              shown.key == entry.key ? ListEntry(list) : shown,
          ]);
    } catch (_) {
      if (mounted) _reload();
    }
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
            onPressed: _reload,
            child: Text(l10n.homeSectionErrorRetry),
          ),
        ],
      ),
    );
  }

  Widget _entry(BuildContext context, ExploreEntry entry) => switch (entry) {
        TakeEntry(:final item) when _wide => CalmPost(
            key: ValueKey('explore-card-${item.take.id}'),
            item: item,
            reviews: _repository,
            onOpen: () => unawaited(_openThread(entry)),
            onRemoved: () => _remove(entry.key),
            onChanged: (take) => _keep(entry, take),
          ),
        TakeEntry(:final item) => ExploreTakeCard(
            key: ValueKey('explore-card-${item.take.id}'),
            item: item,
            repository: _repository,
            threadRevision: _threadRevision,
            onOpenThread: () => _openThread(entry),
            onRemoved: () => _remove(entry.key),
            onChanged: (take) => _keep(entry, take),
          ),
        ListEntry(:final list) => ExploreMovieListCard(
            key: ValueKey('explore-list-card-${list.id}'),
            list: list,
            repository: _movieListsRepository,
            onOpenList: () => _openList(entry),
            onRemoved: () => _remove(entry.key),
          ),
      };

  Widget _emptyState(BuildContext context) {
    final l10n = context.l10n;
    if (!_narrowed.isEmpty) {
      final alone = _narrowed.service == null && _narrowed.company == null
          ? _narrowed.subject
          : null;
      return Align(
        alignment: Alignment.topCenter,
        child: CalmEmpty(
          text: alone == null
              ? l10n.exploreFilterNoMatch
              : l10n.exploreFilterNothing(alone.name),
          action: l10n.exploreFilterShowAll,
          onAction: () => _narrow(const ExploreFilter()),
        ),
      );
    }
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
            _kind == ExploreKind.all
                ? l10n.exploreCaughtUp
                : l10n.exploreFilterEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
        ],
      ),
    );
  }

  Widget _error(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.homeSectionErrorTitle, textAlign: TextAlign.center),
          TextButton(
            onPressed: _reload,
            child: Text(l10n.homeSectionErrorRetry),
          ),
        ],
      ),
    );
  }

  /// Under the last post: older ones on their way, a failed try, or the end.
  Widget _footer(BuildContext context) {
    final l10n = context.l10n;
    if (_moreFailed) {
      return Padding(
        key: const ValueKey('explore-more-failed'),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(l10n.exploreMoreFailed,
                textAlign: TextAlign.center,
                style: TextStyle(color: LuxeColors.muted)),
            TextButton(
              onPressed: () => unawaited(_loadMore()),
              child: Text(l10n.homeSectionErrorRetry),
            ),
          ],
        ),
      );
    }
    if (_feed.done) {
      if (!_wide) return const SizedBox.shrink();
      return Padding(
        key: const ValueKey('explore-end'),
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Text(
          l10n.exploreCaughtUp,
          textAlign: TextAlign.center,
          style: TextStyle(color: LuxeColors.muted, fontSize: 15),
        ),
      );
    }
    // Built only once it is near the screen: time for the next page.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
    return const Padding(
      key: ValueKey('explore-loading-more'),
      padding: EdgeInsets.symmetric(vertical: 12),
      child: ShimmerLoading(LoadingShape.posts, count: 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    final instead = entries == null
        ? (_failed ? _error(context) : const ShimmerLoading(LoadingShape.posts))
        : entries.isEmpty
            ? (_feed.listsFailed
                ? Center(child: _listLoadError(context))
                : _emptyState(context))
            : null;
    if (!_wide) {
      return _posts(
        context,
        entries ?? const [],
        EdgeInsetsDirectional.zero,
        instead: instead,
      );
    }
    return UnderTopBar(
      builder: (context, inset) => _columns(context, entries, instead, inset),
    );
  }

  /// The posts and the column beside them; both start [inset] down, under
  /// the shell's see-through bar.
  Widget _columns(
    BuildContext context,
    List<ExploreEntry>? entries,
    Widget? instead,
    double inset,
  ) {
    final side = widget.side;
    return LayoutBuilder(builder: (context, constraints) {
      final least = side == null ? 0.0 : _sideGap + ExploreSide.width;
      final free =
          math.max(0.0, constraints.maxWidth - widget.columnWidth! - least);
      // A little further from the posts where the window has the room.
      final out = side == null
          ? 0.0
          : math.min(_sideOut, math.max(0.0, free - 2 * _postReach));
      final beside = least + out;
      // Posts and column stand in the middle together.
      final start = (free - out) / 2;
      final posts = _posts(
        context,
        entries ?? const [],
        EdgeInsetsDirectional.only(start: start, end: start + beside),
        instead: instead,
        inset: inset,
      );
      if (side == null) return posts;
      return Stack(
        fit: StackFit.expand,
        children: [
          posts,
          PositionedDirectional(
            end: start,
            top: 0,
            bottom: 0,
            width: ExploreSide.width,
            child: ValueListenableBuilder<double?>(
              valueListenable: _sideTop,
              builder: (context, top, child) => Visibility(
                visible: top != null,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: Padding(
                  padding: EdgeInsets.only(top: inset + (top ?? 0)),
                  child: child,
                ),
              ),
              // The wheel over it moves the posts, unless it is taller than
              // the window and scrolls itself.
              child: Listener(
                onPointerSignal: (event) {
                  if (event is! PointerScrollEvent) return;
                  GestureBinding.instance.pointerSignalResolver.register(event,
                      (_) {
                    if (_scroll.hasClients) {
                      _scroll.position.pointerScroll(event.scrollDelta.dy);
                    }
                  });
                },
                child: ClipRect(
                  clipper: const _BelowTheLine(),
                  child: SingleChildScrollView(
                    primary: false,
                    clipBehavior: Clip.none,
                    // Its first title is level with the top of the first post.
                    padding: const EdgeInsets.only(top: 32, bottom: 24),
                    child: side,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  /// The open filter, then what it is set to.
  Widget _filter() => Padding(
        padding: EdgeInsets.symmetric(horizontal: _wide ? 0 : 16),
        child: ValueListenableBuilder<bool>(
          valueListenable: _filterOpen,
          builder: (context, open, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              open
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: CalmReveal(
                        child: ExploreFilterPanel(
                          finder: _finder,
                          choices: _choices,
                          filter: _narrowed,
                          onChanged: _narrow,
                          onDone: () => _filterOpen.value = false,
                          onFound: (filter) {
                            _filterOpen.value = false;
                            _narrow(filter);
                          },
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              if (open ? _narrowed.subject != null : !_narrowed.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: ExploreFilterChips(
                    filter: _narrowed,
                    onChanged: _narrow,
                    subjectOnly: open,
                  ),
                ),
            ],
          ),
        ),
      );

  /// Few enough that the films show without scrolling far; posts are taller
  /// on wide windows.
  int get _postsBeforeShelf => WindowSizeClass.of(context).hasSideNav ? 1 : 2;

  /// Between the posts and the column beside them, and how much further out
  /// that goes on windows with room.
  static const _sideGap = 56.0;
  static const _sideOut = 30.0;

  /// How far a post's ground reaches past its words, on each side.
  static const _postReach = 16.0;

  /// What is not a post keeps the posts' margins and distances.
  Widget _inColumn(Widget child) => _wide
      ? Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: _postReach, vertical: _PostGround.above * 2),
          child: child,
        )
      : child;

  Widget _posts(
    BuildContext context,
    List<ExploreEntry> entries,
    EdgeInsetsDirectional column, {
    Widget? instead,
    double inset = 0,
  }) {
    final lead = _feed.listsFailed ? 1 : 0;
    final shelf =
        _kind == ExploreKind.all && _narrowed.isEmpty ? widget.shelf : null;
    // Under the first posts, or the last of fewer.
    final shelfAt = shelf == null || entries.isEmpty
        ? null
        : lead + math.min(_postsBeforeShelf, entries.length);
    final rows = lead + entries.length + (shelfAt == null ? 0 : 1);
    // The entry a row holds; the shelf moves the ones under it down.
    int entryAt(int row) =>
        row - lead - (shelfAt != null && row > shelfAt ? 1 : 0);
    final header = widget.header;
    final feed = CustomScrollView(
      key: const ValueKey('explore-feed'),
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      scrollCacheExtent: const ScrollCacheExtent.pixels(900),
      slivers: [
        // Holds the top bar's place, so the kinds stop under it.
        if (inset > 0) PinnedHeaderSliver(child: SizedBox(height: inset)),
        if (header != null)
          SliverPadding(
            padding: column,
            sliver: SliverToBoxAdapter(
              child: NotificationListener<SizeChangedLayoutNotification>(
                // The composer opens in it.
                onNotification: (_) {
                  _placeSideSoon();
                  return false;
                },
                child: SizeChangedLayoutNotifier(
                  child: KeyedSubtree(key: _headerKey, child: header),
                ),
              ),
            ),
          ),
        if (_wide)
          SliverLayoutBuilder(
            builder: (context, constraints) => PinnedHeaderSliver(
                child: NotificationListener<SizeChangedLayoutNotification>(
              // The subtypes of topics open in it.
              onNotification: (_) {
                _placeSideSoon();
                return false;
              },
              child: SizeChangedLayoutNotifier(
                  child: KeyedSubtree(
                key: _kindsKey,
                child: DecoratedBox(
                  key: const ValueKey('explore-kinds'),
                  decoration: BoxDecoration(
                    color: HomeLook.background,
                    border: Border(
                      bottom: BorderSide(
                        // Only over posts.
                        color: constraints.overlap > 0 ||
                                constraints.scrollOffset > 0
                            ? HomeLook.line
                            : HomeLook.line.withValues(alpha: 0),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: column,
                    child: _Filters(
                      selected: _kind,
                      withLists: widget.showCommunityLists,
                      onSelected: _show,
                      filterOpen: _filterOpen,
                      filters: _narrowed.count,
                    ),
                  ),
                ),
              )),
            )),
          ),
        SliverPadding(
          padding: column,
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: _filter(),
            ),
          ),
        ),
        if (instead != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              // In the posts' column, not across the side one.
              padding: column.add(
                  EdgeInsets.symmetric(vertical: _entries == null ? 0 : 48)),
              child: instead,
            ),
          ),
        // Room to stay under the kinds while the next posts load.
        if (instead != null && _stuck)
          SliverToBoxAdapter(child: SizedBox(height: _headerHeight)),
        if (instead == null)
          SliverPadding(
            padding: _wide
                ? EdgeInsetsDirectional.only(
                    start: column.start - _postReach,
                    end: column.end - _postReach,
                    bottom: widget.bottomPadding)
                : column.add(EdgeInsets.only(bottom: widget.bottomPadding)),
            sliver: SliverList.separated(
              itemCount: rows + 1,
              separatorBuilder: (_, index) => index == rows - 1
                  // Nothing divides the last post from the footer.
                  ? const SizedBox.shrink()
                  : _wide
                      ? Divider(
                          height: 1,
                          thickness: 1,
                          indent: _postReach,
                          endIndent: _postReach,
                          color: PostLook.divider)
                      : const _PostGap(),
              itemBuilder: (context, index) {
                if (index < lead) return _inColumn(_listLoadError(context));
                if (index == rows) return _inColumn(_footer(context));
                if (index == shelfAt) return _inColumn(shelf!);
                final entry = entries[entryAt(index)];
                if (!_wide) return _entry(context, entry);
                return _PostGround(
                  key: ValueKey('explore-ground-${entry.key}'),
                  onTap: () => unawaited(switch (entry) {
                    final TakeEntry take => _openThread(take),
                    final ListEntry list => _openList(list),
                  }),
                  child: _entry(context, entry),
                );
              },
            ),
          ),
      ],
    );
    // Phones pull down for newer posts; elsewhere opening Explore reads them.
    if (WindowSizeClass.of(context).hasSideNav) return feed;
    return RefreshIndicator(
      color: HomeLook.accent,
      backgroundColor: HomeLook.card,
      edgeOffset: inset,
      onRefresh: () => _open(_newFeed()),
      child: feed,
    );
  }
}

/// What a post lies on. It lights up under the mouse, and a click anywhere
/// on it opens the post; its buttons keep their own.
class _PostGround extends StatefulWidget {
  const _PostGround({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  static const above = 8.0;

  @override
  State<_PostGround> createState() => _PostGroundState();
}

class _PostGroundState extends State<_PostGround> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Screen readers have the words and the replies for this.
          excludeFromSemantics: true,
          onTap: widget.onTap,
          child: Stack(
            children: [
              // A little inside the lines above and below it.
              Positioned.fill(
                top: _PostGround.above,
                bottom: _PostGround.above,
                child: AnimatedContainer(
                  duration: calmMotion(HomeLook.hover),
                  decoration: BoxDecoration(
                    color: _hovered
                        ? HomeLook.hovered
                        : HomeLook.hovered.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: _ExploreTabState._postReach),
                child: widget.child,
              ),
            ],
          ),
        ),
      );
}

/// Keeps a side column taller than the window under the line of the kinds
/// when it scrolls. What lights up in it still reaches past its sides.
class _BelowTheLine extends CustomClipper<Rect> {
  const _BelowTheLine();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
      -ExploreSide.width, 0, size.width + ExploreSide.width, size.height);

  @override
  bool shouldReclip(_BelowTheLine oldClipper) => false;
}

/// The two kinds of post and lists, as quiet words in a row; topics open
/// their subtypes under them.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.selected,
    required this.withLists,
    required this.onSelected,
    required this.filterOpen,
    required this.filters,
  });

  final ExploreKind selected;
  final bool withLists;
  final ValueChanged<ExploreKind> onSelected;
  final ValueNotifier<bool> filterOpen;

  /// How many things are chosen.
  final int filters;

  static String _label(AppLocalizations l10n, ExploreKind kind) =>
      switch (kind) {
        ExploreKind.all => l10n.exploreFilterAll,
        ExploreKind.takes => l10n.exploreFilterReviews,
        ExploreKind.topics => l10n.exploreFilterTopics,
        ExploreKind.questions => l10n.exploreFilterQuestions,
        ExploreKind.discussions => l10n.exploreFilterDiscussions,
        ExploreKind.polls => l10n.exploreFilterPolls,
        ExploreKind.scenes => l10n.exploreFilterScenes,
        ExploreKind.lists => l10n.exploreFilterLists,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                  child: CalmTabs<ExploreKind>(
                key: const ValueKey('explore-filters'),
                values: [
                  ExploreKind.all,
                  ExploreKind.takes,
                  ExploreKind.topics,
                  if (withLists) ExploreKind.lists,
                ],
                selected: selected.isTopic ? ExploreKind.topics : selected,
                label: (kind) => _label(l10n, kind),
                keyOf: (kind) => 'explore-filter-${kind.name}',
                onSelected: onSelected,
              )),
              const SizedBox(width: 12),
              ListenableBuilder(
                listenable: filterOpen,
                builder: (context, _) => CalmPill(
                  key: const ValueKey('explore-filter-button'),
                  icon: filters > 0
                      ? BootstrapIcons.funnel_fill
                      : BootstrapIcons.funnel,
                  // The smallest phones keep the kinds on one line.
                  text: MediaQuery.sizeOf(context).width < 370
                      ? null
                      : l10n.exploreFilter,
                  label: filters > 0
                      ? '${l10n.exploreFilter}, $filters'
                      : l10n.exploreFilter,
                  badge: filters,
                  tone: CalmPillTone.outline,
                  height: 40,
                  selected: filterOpen.value || filters > 0,
                  onTap: () => filterOpen.value = !filterOpen.value,
                ),
              ),
            ],
          ),
          if (selected.isTopic) ...[
            const SizedBox(height: 12),
            CalmReveal(
              child: Wrap(
                key: const ValueKey('explore-topic-kinds'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in ExploreKind.topicKinds)
                    CalmPill(
                      key: ValueKey('explore-topic-${kind.name}'),
                      text: kind == ExploreKind.topics
                          ? l10n.exploreTopicsAll
                          : _label(l10n, kind),
                      tone: CalmPillTone.outline,
                      height: 38,
                      selected: kind == selected,
                      onTap: () => onSelected(kind),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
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
