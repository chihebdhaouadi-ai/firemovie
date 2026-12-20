import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../core/widgets/scroll_exit_effect.dart' show ExitInset;
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/presentation/widgets/take_heart.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../../movie_lists/presentation/widgets/movie_list_card.dart';
import '../../../profile/views/widgets/profile_layout.dart' show ProfileTabBar;
import '../../bloc/home_bloc.dart';
import '../../bloc/home_screen_event.dart';
import '../../bloc/home_screen_state.dart';
import '../../data/home_models.dart';
import '../home_navigation.dart';
import '../widgets/feed_take_card.dart';
import '../widgets/film_tile.dart';
import '../widgets/latest_articles_section.dart';
import '../widgets/take_summary_card.dart';
import '../widgets/pro_promo_card.dart';

/// Which takes the wide You page lists.
enum YouFeed { forYou, friends, trending }

/// Centre width from which the page gets its own side column.
const youWideSideColumnWidth = 900.0;

/// The You page on wide windows (web, desktop), in the spirit of a social
/// home: a banner for the film friends watched most, For you / Friends /
/// Trending tabs over friends' lists and a grid of take cards, and a side
/// column, pinned while the feed scrolls, with the FilmSage Pro banner and
/// the latest articles.
class YouTabWide extends StatefulWidget {
  const YouTabWide({
    super.key,
    required this.state,
    this.reviews,
    this.headerBottom,
    this.listRepository,
  });

  final HomeLoaded state;

  /// Where friends' lists come from; the API when left out.
  final MovieListRepository? listRepository;

  final ReviewRepository? reviews;

  /// Bottom of the page's pinned header at a scroll offset. The feed switch
  /// sticks just under it; under the viewport's top edge when left out.
  final ExitInset? headerBottom;

  @override
  State<YouTabWide> createState() => _YouTabWideState();
}

class _YouTabWideState extends State<YouTabWide> {
  late final ReviewRepository _reviews =
      widget.reviews ?? ApiReviewRepository();

  /// Friends' takes: the banner and the Friends tab share one load.
  late final Future<List<FeedItem>> _friends = _reviews.fetchFriendTakes();

  /// The Explore feed, most hearted and discussed first.
  late final Future<List<FeedItem>> _trending =
      _reviews.fetchExploreFeed().then(_byBuzz);

  YouFeed _feed = YouFeed.forYou;

  /// Friends' lists, mixed into the grid of every tab between the takes.
  /// One load for all tabs; a failed load just leaves the takes.
  late final MovieListRepository _listRepository =
      widget.listRepository ?? ApiMovieListRepository();
  List<MovieList> _friendLists = const [];

  @override
  void initState() {
    super.initState();
    _loadFriendLists();
  }

  Future<void> _loadFriendLists() async {
    try {
      final lists = await _listRepository.fetchFriends();
      if (mounted) setState(() => _friendLists = lists);
    } catch (_) {
      // Keep whatever was shown; the takes do not depend on the lists.
    }
  }

  Future<void> _openList(MovieList list) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            MovieListScreen(list: list, repository: _listRepository),
      ),
    );
    // Hearts, comments, a save, an edit or a delete may have changed it.
    if (mounted) await _loadFriendLists();
  }

  _GridLists get _gridLists => _GridLists(
        lists: _friendLists,
        repository: _listRepository,
        onOpen: _openList,
      );

  /// Sticky switch: where its slot sits in the main column, and how far it
  /// is pushed down to stay under the header once the page scrolls past it.
  final _mainKey = GlobalKey();
  final _slotKey = GlobalKey();

  /// Ties the switch to its slot in the column: Flutter keeps it on the
  /// slot's painted position every frame, whatever loads above it.
  final _slotLink = LayerLink();
  ScrollPosition? _position;

  /// Height of the switch's slot (the 44 pt pills and their padding) and of
  /// the strip above and below it once it sticks.
  static const _switchHeight = 55.0;
  static const _stripPadding = 10.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) setState(() => _position = position);
  }

  /// Difference between where the reveal offset puts the slot and where it
  /// really is in the viewport. The reveal offset already allows for pinned
  /// headers above (Home's header), so it is off by their height. Measured
  /// after a layout, when both are from the same frame.
  double _revealCorrection = 0;

  void _calibrate() {
    if (!mounted) return;
    final main = _mainKey.currentContext?.findRenderObject() as RenderBox?;
    final slot = _slotKey.currentContext?.findRenderObject() as RenderBox?;
    final position = _position;
    final scrollable =
        Scrollable.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (main == null ||
        slot == null ||
        scrollable == null ||
        position == null ||
        !position.hasPixels ||
        !main.attached ||
        !slot.attached) {
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(main);
    if (viewport == null) return;
    final computed = viewport.getOffsetToReveal(main, 0).offset +
        slot.localToGlobal(Offset.zero, ancestor: main).dy -
        position.pixels;
    final actual = slot.localToGlobal(Offset.zero, ancestor: scrollable).dy;
    _revealCorrection = actual - computed;
  }

  /// How far the switch is pushed down at the current scroll offset to stay
  /// just under the header, never past the end of the feed. Read fresh from
  /// the layout and the scroll offset each frame: nothing is stored, so it
  /// can't go stale when the banner or the cards load.
  double _stickAt(ScrollPosition? position) {
    final main = _mainKey.currentContext?.findRenderObject() as RenderBox?;
    final slot = _slotKey.currentContext?.findRenderObject() as RenderBox?;
    if (position == null ||
        !position.hasPixels ||
        main == null ||
        slot == null ||
        !main.attached ||
        !slot.attached ||
        !main.hasSize) {
      return 0;
    }
    final viewport = RenderAbstractViewport.maybeOf(main);
    if (viewport == null) return 0;
    // Where the main column starts in the scrolled content; independent of
    // the current offset.
    final mainTop = viewport.getOffsetToReveal(main, 0).offset;
    final slotTop = slot.localToGlobal(Offset.zero, ancestor: main).dy;
    final slotInViewport =
        mainTop + slotTop - position.pixels + _revealCorrection;
    final pin =
        (widget.headerBottom?.call(position.pixels) ?? 0) + _stripPadding;
    final maxStick = math.max(0.0, main.size.height - slotTop - _switchHeight);
    return (pin - slotInViewport).clamp(0.0, maxStick);
  }

  /// Smallest height the pinned side column is given on a short window.
  static const _sideMinHeight = 420.0;

  /// How far the side column is pushed down to stay just under the header
  /// (never past the end of the feed), and how tall it is: from where it
  /// shows to the bottom of the window. Read fresh each frame, like
  /// [_stickAt].
  ({double shift, double height}) _sidePin(ScrollPosition? position) {
    final tokens = context.tokens;
    final fallback = math.max(
        _sideMinHeight, MediaQuery.sizeOf(context).height - tokens.spaceLg * 2);
    final main = _mainKey.currentContext?.findRenderObject() as RenderBox?;
    if (position == null ||
        !position.hasPixels ||
        !position.hasViewportDimension ||
        main == null ||
        !main.attached ||
        !main.hasSize) {
      return (shift: 0, height: fallback);
    }
    final viewport = RenderAbstractViewport.maybeOf(main);
    if (viewport == null) return (shift: 0, height: fallback);
    final mainTop = viewport.getOffsetToReveal(main, 0).offset;
    final topInViewport = mainTop - position.pixels + _revealCorrection;
    final pin =
        (widget.headerBottom?.call(position.pixels) ?? 0) + tokens.spaceLg;
    final shown = math.max(topInViewport, pin);
    final height = math.max(
      _sideMinHeight,
      position.viewportDimension - shown - tokens.spaceLg,
    );
    final maxShift = math.max(0.0, main.size.height - height);
    return (
      shift: (pin - topInViewport).clamp(0.0, maxShift),
      height: height,
    );
  }

  static List<FeedItem> _byBuzz(List<FeedItem> items) {
    int buzz(FeedItem item) => heartCount(item.take) + item.take.commentCount;
    return [...items]..sort((a, b) => buzz(b).compareTo(buzz(a)));
  }

  void _select(YouFeed feed) {
    setState(() => _feed = feed);
    // Back to the top of the new list if the switch was stuck.
    final position = _position;
    final stick = _stickAt(position);
    if (stick > 0 && position != null) {
      final target = position.pixels - stick;
      position.jumpTo(target.clamp(0.0, position.maxScrollExtent));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final withSide = constraints.maxWidth >= youWideSideColumnWidth;
        // Calibrate after this layout, while nothing is scrolling.
        WidgetsBinding.instance.addPostFrameCallback((_) => _calibrate());
        final position = _position;
        final main = Stack(
          key: _mainKey,
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FriendsHero(
                  friends: _friends,
                  onSeeTakes: () => _select(YouFeed.friends),
                ),
                SizedBox(height: tokens.spaceLg),
                // The switch's place in the page; it is drawn on top (below)
                // so cards scroll under it once it sticks.
                CompositedTransformTarget(
                  link: _slotLink,
                  child: SizedBox(key: _slotKey, height: _switchHeight),
                ),
                SizedBox(height: tokens.spaceLg),
                _feedGrid(context),
              ],
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              top: 0,
              // Follows the slot; only a translate moves it while scrolling.
              child: CompositedTransformFollower(
                link: _slotLink,
                showWhenUnlinked: false,
                offset: const Offset(0, -_stripPadding),
                child: AnimatedBuilder(
                  animation: position ?? const AlwaysStoppedAnimation(0),
                  child: _FeedTabs(selected: _feed, onSelected: _select),
                  builder: (context, child) {
                    final stick = _stickAt(position);
                    return Transform.translate(
                      offset: Offset(0, stick),
                      child: _StickyStrip(
                        stuck: stick > 0,
                        padding: _stripPadding,
                        child: child!,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
        if (!withSide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              main,
              SizedBox(height: tokens.spaceXl),
              const _SideColumn(),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: main),
            SizedBox(width: tokens.spaceXl),
            SizedBox(
              width: 340,
              // Stays put while the feed scrolls: pushed down by the scroll
              // offset once its top reaches the header, and as tall as the
              // window below it.
              child: AnimatedBuilder(
                animation: position ?? const AlwaysStoppedAnimation(0),
                builder: (context, _) {
                  final (:shift, :height) = _sidePin(position);
                  return Transform.translate(
                    offset: Offset(0, shift),
                    child: SizedBox(
                      height: height,
                      child: const _SideColumn(fill: true),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _feedGrid(BuildContext context) {
    final l10n = context.l10n;
    switch (_feed) {
      case YouFeed.forYou:
        return switch (widget.state.feed) {
          FeedLoading() => const _GridLoading(),
          FeedEmpty() => _GridMessage(text: l10n.homeFeedEmpty),
          FeedError() => _GridMessage(
              text: l10n.homeSectionErrorTitle,
              action: l10n.homeSectionErrorRetry,
              onAction: () =>
                  context.read<HomeBloc>().add(const HomeFeedRetryRequested()),
            ),
          FeedContent(:final items) => _TakeGrid(
              key: const ValueKey('you-grid-forYou'),
              items: items,
              scope: 'you-wide-forYou',
              reviews: _reviews,
              lists: _gridLists,
            ),
        };
      case YouFeed.friends:
        return _FutureGrid(
          key: const ValueKey('you-grid-friends'),
          future: _friends,
          scope: 'you-wide-friends',
          empty: l10n.homeFriendsReviewsEmpty,
          reviews: _reviews,
          lists: _gridLists,
        );
      case YouFeed.trending:
        return _FutureGrid(
          key: const ValueKey('you-grid-trending'),
          future: _trending,
          scope: 'you-wide-trending',
          empty: l10n.homeFeedEmpty,
          reviews: _reviews,
          lists: _gridLists,
        );
    }
  }
}

/// The banner: the film most friends took lately, a line from one of them,
/// their faces and a way to read all their takes. Hidden until friends have
/// posted something.
class _FriendsHero extends StatelessWidget {
  const _FriendsHero({required this.friends, required this.onSeeTakes});

  final Future<List<FeedItem>> friends;
  final VoidCallback onSeeTakes;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FeedItem>>(
      future: friends,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <FeedItem>[];
        if (items.isEmpty) return const SizedBox.shrink();
        // Group by film; the film with the most different friends leads.
        final byFilm = <String, List<FeedItem>>{};
        for (final item in items) {
          (byFilm[item.film.imdbId] ??= []).add(item);
        }
        int people(List<FeedItem> group) =>
            group.map((item) => item.take.authorId).toSet().length;
        final groups = byFilm.values.toList()
          ..sort((a, b) => people(b).compareTo(people(a)));
        final lead = groups.first;
        final authors = <int, FeedItem>{
          for (final item in lead) item.take.authorId: item,
        }.values.toList();
        final quote = lead
            .map((item) => item.take.body.trim())
            .firstWhere((body) => body.isNotEmpty, orElse: () => '');
        return _HeroBanner(
          film: lead.first.film,
          friendCount: authors.length,
          quote: quote,
          faces: authors.take(3).toList(),
          posters: [for (final group in groups.take(3)) group.first.film],
          onSeeTakes: onSeeTakes,
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.film,
    required this.friendCount,
    required this.quote,
    required this.faces,
    required this.posters,
    required this.onSeeTakes,
  });

  final Film film;
  final int friendCount;
  final String quote;
  final List<FeedItem> faces;
  final List<Film> posters;
  final VoidCallback onSeeTakes;

  /// A faint pearl sheen, brightest behind the posters: the banner is a
  /// picture with white type on it, not a themed surface.
  static const _gradient = [
    Color.fromARGB(14, 255, 255, 255),
    Color.fromARGB(4, 255, 255, 255),
    Color.fromARGB(22, 255, 255, 255),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final showPosters = constraints.maxWidth >= 640 && posters.isNotEmpty;
        return Container(
          key: const ValueKey('you-hero'),
          constraints: const BoxConstraints(minHeight: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: _gradient,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if (showPosters)
                PositionedDirectional(
                  end: tokens.spaceXl,
                  top: 0,
                  bottom: 0,
                  width: math.min(360, constraints.maxWidth * .38),
                  child: _PosterFan(films: posters),
                ),
              Padding(
                padding: EdgeInsets.all(tokens.spaceXl),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: showPosters
                        ? constraints.maxWidth * .55
                        : double.infinity,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.youHeroFriendsWatched(friendCount).toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: tokens.spaceSm),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => openOverview(context, film),
                          child: Text(
                            film.displayTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppFonts.display,
                              color: Colors.white,
                              fontSize: 40,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (quote.isNotEmpty) ...[
                        SizedBox(height: tokens.spaceSm),
                        Text(
                          '“$quote”',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xF2FFFFFF),
                            fontSize: 20,
                            height: 1.35,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      SizedBox(height: tokens.spaceLg),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Faces(items: faces),
                          SizedBox(width: tokens.spaceMd),
                          FilledButton(
                            onPressed: onSeeTakes,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF1A1814),
                              minimumSize: const Size(0, 48),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: Text(l10n.youHeroSeeTakes),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Overlapping friend faces, each wearing their frame.
class _Faces extends StatelessWidget {
  const _Faces({required this.items});

  final List<FeedItem> items;

  @override
  Widget build(BuildContext context) {
    const size = 44.0;
    const step = 30.0;
    return SizedBox(
      width: size + step * (items.length - 1),
      height: size,
      child: Stack(
        children: [
          for (final (i, item) in items.indexed)
            PositionedDirectional(
              start: i * step,
              child: TakeAvatar(
                name: item.take.authorName,
                url: item.take.authorAvatarUrl,
                frame: item.take.authorFrame,
                size: size,
              ),
            ),
        ],
      ),
    );
  }
}

/// Up to three posters fanned like cards in a hand.
class _PosterFan extends StatelessWidget {
  const _PosterFan({required this.films});

  final List<Film> films;

  @override
  Widget build(BuildContext context) {
    const angles = [-.14, .0, .14];
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.min(constraints.maxHeight * .78, 210.0);
        final width = height * 2 / 3;
        final step = width * .72;
        final count = films.length;
        final total = width + step * (count - 1);
        final left = (constraints.maxWidth - total) / 2;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, film) in films.indexed)
              Positioned(
                left: left + i * step,
                top: (constraints.maxHeight - height) / 2 +
                    (i == 1 && count == 3 ? -8 : 8),
                child: Transform.rotate(
                  angle: count == 1 ? 0 : angles[i + (3 - count) ~/ 2],
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0x66FFFFFF),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: FilmPoster(
                      film: film,
                      width: width,
                      height: height,
                      radius: 14,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Behind the switch once it sticks: the page colour and a hairline, so the
/// cards scrolling underneath don't show through.
class _StickyStrip extends StatelessWidget {
  const _StickyStrip({
    required this.stuck,
    required this.padding,
    required this.child,
  });

  final bool stuck;
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('you-feed-switch'),
      decoration: BoxDecoration(
        color: stuck ? AppColors.background : Colors.transparent,
        border:
            stuck ? Border(bottom: BorderSide(color: LuxeColors.hair)) : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: padding),
        child: child,
      ),
    );
  }
}

/// For you, Friends and Trending: the same icon-led strip as the profile's
/// tabs and the film page's, across the feed column.
class _FeedTabs extends StatelessWidget {
  const _FeedTabs({required this.selected, required this.onSelected});

  final YouFeed selected;
  final ValueChanged<YouFeed> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ProfileTabBar(
      key: const ValueKey('you-feed-tabs'),
      labels: [
        for (final feed in YouFeed.values)
          switch (feed) {
            YouFeed.forYou => l10n.youTabForYou,
            YouFeed.friends => l10n.homeTabFriends,
            YouFeed.trending => l10n.youTabTrending,
          },
      ],
      icons: [
        for (final feed in YouFeed.values)
          switch (feed) {
            YouFeed.forYou => BootstrapIcons.stars,
            YouFeed.friends => BootstrapIcons.people,
            YouFeed.trending => BootstrapIcons.graph_up_arrow,
          },
      ],
      selected: YouFeed.values.indexOf(selected),
      onChanged: (i) => onSelected(YouFeed.values[i]),
      alwaysShowLabels: true,
    );
  }
}

class _FutureGrid extends StatelessWidget {
  const _FutureGrid({
    super.key,
    required this.future,
    required this.scope,
    required this.empty,
    required this.reviews,
    required this.lists,
  });

  final Future<List<FeedItem>> future;
  final String scope;
  final String empty;
  final ReviewRepository reviews;
  final _GridLists lists;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FeedItem>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _GridMessage(text: context.l10n.homeSectionErrorTitle);
        }
        final items = snapshot.data;
        if (items == null) return const _GridLoading();
        if (items.isEmpty && lists.lists.isEmpty) {
          return _GridMessage(text: empty);
        }
        return _TakeGrid(
          items: items,
          scope: scope,
          reviews: reviews,
          lists: lists,
        );
      },
    );
  }
}

/// Friends' lists a grid mixes in with its takes, and how to open one.
class _GridLists {
  const _GridLists({
    required this.lists,
    required this.repository,
    required this.onOpen,
  });

  final List<MovieList> lists;
  final MovieListRepository repository;
  final void Function(MovieList list) onOpen;
}

/// Takes, posts and friends' lists in one loop: columns of their own height,
/// filled left to right in turn, like a masonry board. A list follows every
/// [_takesPerList] takes; lists left over go at the end.
class _TakeGrid extends StatelessWidget {
  const _TakeGrid({
    super.key,
    required this.items,
    required this.scope,
    required this.reviews,
    required this.lists,
  });

  final List<FeedItem> items;
  final String scope;
  final ReviewRepository reviews;
  final _GridLists lists;

  static const _takesPerList = 4;

  List<Widget> _cards() {
    final cards = <Widget>[];
    var next = 0;
    Widget listCard(MovieList list) => MovieListCard(
          key: ValueKey('$scope-list-${list.id}'),
          list: list,
          repository: lists.repository,
          onTap: () => lists.onOpen(list),
        );
    for (var i = 0; i < items.length; i++) {
      cards.add(FeedTakeCard(
        key: ValueKey('$scope-${items[i].take.id}'),
        item: items[i],
        heroScope: scope,
        reviews: reviews,
      ));
      if ((i + 1) % _takesPerList == 0 && next < lists.lists.length) {
        cards.add(listCard(lists.lists[next++]));
      }
    }
    for (; next < lists.lists.length; next++) {
      cards.add(listCard(lists.lists[next]));
    }
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final gap = tokens.spaceMd;
    final cards = _cards();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cards stay around 360–520 pt wide: a third column once the
        // feed has the room.
        final columns = constraints.maxWidth >= 1080
            ? 3
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) SizedBox(width: gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = c; i < cards.length; i += columns)
                      Padding(
                        padding: EdgeInsets.only(bottom: gap),
                        child: cards[i],
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GridLoading extends StatelessWidget {
  const _GridLoading();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: LinearProgressIndicator(
          color: AppColors.accentGlow,
          backgroundColor: AppColors.surfaceRaised,
        ),
      );
}

class _GridMessage extends StatelessWidget {
  const _GridMessage({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 15),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}

/// The FilmSage Pro banner over the latest articles, laid out for the
/// narrow column: stacked, never a sideways carousel cut off at the window's
/// edge. Friends' lists live in the feed itself.
///
/// With [fill] it takes the height it is given (pinned beside the feed): the
/// banner gets 70% of it and the articles the rest, scrolling on their own
/// if they don't fit.
class _SideColumn extends StatelessWidget {
  const _SideColumn({this.fill = false});

  final bool fill;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final articles = LatestArticlesSection(
      title: context.l10n.homeLatestArticlesTitle,
      stacked: true,
    );
    if (!fill) {
      return Column(
        key: const ValueKey('you-side-column'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProPromoCard(),
          SizedBox(height: tokens.spaceXl),
          articles,
        ],
      );
    }
    return Column(
      key: const ValueKey('you-side-column'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(flex: 7, child: ProPromoCard(fill: true)),
        SizedBox(height: tokens.spaceLg),
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            key: const ValueKey('you-side-articles'),
            child: articles,
          ),
        ),
      ],
    );
  }
}
