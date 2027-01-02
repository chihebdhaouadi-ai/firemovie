import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/ios_motion.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/row_ends.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/recent_searches_store.dart';
import '../../find/views/widgets/film/film_facts.dart'
    show FilmHeading, FilmPanel;
import '../../home/data/home_repository.dart';
import '../../home/views/home_navigation.dart' show openChallenges;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../social/data/social_repository.dart';
import '../data/challenge_repository.dart';
import 'challenge_screen.dart';
import 'widgets/challenge_card.dart';
import 'widgets/challenge_friend.dart';
import 'widgets/challenge_ios_card.dart';
import 'widgets/challenge_search.dart';
import 'widgets/saga_groups.dart';

/// Which challenges the page lists.
enum ChallengeFilter {
  all,
  films,
  actors,
  directors,
  studios,
  joined,
  completed
}

/// Collections: sagas, actors, directors and studios to watch with friends:
/// those you were invited to and those you are in, then the rest. Challenges people made themselves only show to those
/// already in them. Wide windows show what the others in your challenges did
/// beside them; phones a few lines of it.
class ChallengesScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.collections;

  const ChallengesScreen({
    super.key,
    this.repository,
    this.home,
    this.recent,
    this.social,
  });

  /// Whom you can challenge; the real API when left out.
  final SocialRepository? social;

  /// Where challenges load from; the real API when left out.
  final ChallengeRepository? repository;

  /// Passed on to a challenge's page.
  final HomeRepository? home;

  /// What was searched for here before; kept on the device.
  final RecentSearchesStore? recent;

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  late final ChallengeRepository _repository =
      widget.repository ?? ChallengeRepository();
  final _search = TextEditingController();

  /// Null until loaded.
  List<WatchChallenge>? _curated;
  List<WatchChallenge> _mine = const [];
  List<ChallengeEvent> _activity = const [];
  bool _failed = false;
  ChallengeFilter _filter = ChallengeFilter.all;

  /// The kinds of sagas shown whole rather than their best known.
  final _whole = <String>{};

  /// What the page shows results for: the words chosen, while the field may
  /// already hold others.
  String _query = '';

  String get _typed => _search.text.trim();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    // Extra: the page is complete without it.
    unawaited(_repository.activity().then((events) {
      if (mounted) setState(() => _activity = events);
    }).catchError((Object _) {}));
    try {
      final [curated, mine] = await Future.wait([
        _repository.fetchAll(),
        _repository.fetchMine(),
      ]);
      if (!mounted) return;
      setState(() {
        _curated = curated;
        _mine = mine;
      });
    } catch (_) {
      // Coming back to the page, what it showed is better than an error.
      if (mounted && _curated == null) setState(() => _failed = true);
    }
  }

  void _onTyped(String _) => setState(() {
        if (_typed.isEmpty) _query = '';
      });

  /// Shows the page's results for what is typed.
  void _onSearch() => setState(() => _query = _typed);

  Future<void> _open(String key, {WatchChallenge? challenge}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChallengeScreen(
          challengeKey: key,
          initial: challenge,
          repository: _repository,
          home: widget.home,
        ),
      ),
    );
    if (!mounted) return;
    unawaited(_load());
  }

  Future<void> _challenge() =>
      challengeFriend(context, repository: _repository, social: widget.social);

  Future<void> _answer(WatchChallenge challenge, {required bool join}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      if (join) {
        await _repository.join(challenge.key);
        if (mounted) await _open(challenge.key, challenge: challenge);
      } else {
        await _repository.decline(challenge.key);
        if (mounted) await _load();
      }
    } catch (_) {
      messenger.toastFailed(l10n.challengeFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ios = isGlassPhone(context);
    // Beside the side bar there is nothing to go back to.
    final canPop = Navigator.of(context).canPop() &&
        !WindowSizeClass.of(context).hasSideNav;
    return Scaffold(
      backgroundColor: HomeLook.background,
      // The title is in the page; the bar only carries Back.
      appBar: canPop
          ? AppBar(
              backgroundColor: HomeLook.background,
              surfaceTintColor: Colors.transparent,
            )
          : null,
      body: _under(
        canPop: canPop,
        ios: ios,
        builder: (context, inset) => SingleChildScrollView(
          keyboardDismissBehavior: ios
              ? ScrollViewKeyboardDismissBehavior.onDrag
              : ScrollViewKeyboardDismissBehavior.manual,
          padding: EdgeInsets.fromLTRB(
              ios ? 16 : 20,
              canPop
                  ? 8
                  : ios
                      ? 16
                      : 24 + inset,
              ios ? 16 : 20,
              ios ? 24 + MediaQuery.paddingOf(context).bottom : 56),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PageWidth.page),
              child: LayoutBuilder(builder: (context, constraints) {
                // Rows of cards take the whole width; what friends do is one of
                // them.
                final beside = constraints.maxWidth >= 860 && !_glassWide;
                final side =
                    _query.isEmpty && _activity.isNotEmpty && _curated != null;
                final list = _list(l10n, showActivity: side && !beside);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _top(l10n, roomy: constraints.maxWidth >= 560),
                    const SizedBox(height: 28),
                    if (side && beside)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: list),
                          const SizedBox(width: 56),
                          SizedBox(width: 280, child: _activityList(l10n, 8)),
                        ],
                      )
                    else
                      list,
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  /// Windows with a side panel in the glass look: collections stand in rows
  /// across the page, as on a television.
  bool get _glassWide =>
      isGlassLook(context) && WindowSizeClass.of(context).hasSideNav;

  Widget _under({
    required bool canPop,
    required bool ios,
    required Widget Function(BuildContext context, double inset) builder,
  }) =>
      _glassWide
          ? UnderTopBar(builder: builder)
          : SafeArea(
              top: !canPop,
              // The iPhone's floating bar has the page running on beneath it.
              bottom: !ios,
              child: Builder(builder: (context) => builder(context, 0)),
            );

  Widget _top(AppLocalizations l10n, {required bool roomy}) {
    final ios = isGlassPhone(context);
    final heading = Column(
      // The iPhone has the games at the end of the title's line.
      crossAxisAlignment:
          ios ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: [
        // Large text puts the button under the title.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 8,
          children: [
            if (ios)
              IosTitle(l10n.homeCollectionsTitle)
            else
              CalmPageTitle(l10n.homeCollectionsTitle),
            // Wide windows have the games in the side bar.
            if (!WindowSizeClass.of(context).hasSideNav)
              CalmPill(
                key: const ValueKey('collections-challenges'),
                icon: iosIcon(context, CupertinoIcons.game_controller_solid,
                    BootstrapIcons.controller),
                iconColor: ios ? HomeLook.accent : null,
                text: l10n.navChallenges,
                tone: CalmPillTone.soft,
                height: 40,
                onTap: () => openChallenges(context),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.challengesLead,
          style:
              HomeLook.text(ios ? 15 : 17, color: HomeLook.muted, height: 1.4),
        ),
      ],
    );
    final create = CalmPill(
      key: const Key('challenge-new'),
      icon:
          iosIcon(context, CupertinoIcons.person_2_fill, BootstrapIcons.trophy),
      text: l10n.challengeFriend,
      tone: isGlassLook(context) ? CalmPillTone.ink : CalmPillTone.accent,
      height: ios
          ? 46
          : _glassWide
              ? 48
              : 44,
      expand: !roomy,
      onTap: _challenge,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (roomy)
          Row(
            children: [
              Expanded(child: heading),
              const SizedBox(width: 20),
              create,
            ],
          )
        else ...[
          heading,
          const SizedBox(height: 16),
          create,
        ],
        SizedBox(height: _glassWide ? 28 : 20),
        if (_glassWide && roomy)
          // One line: what to show, and the way to a certain one.
          Row(
            children: [
              Expanded(
                child: _query.isEmpty
                    ? _filters(l10n, ios: ios)
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 24),
              SizedBox(width: 380, child: _finder()),
            ],
          )
        else ...[
          _finder(),
          if (_query.isEmpty) ...[
            const SizedBox(height: 10),
            _filters(l10n, ios: ios),
          ],
        ],
      ],
    );
  }

  Widget _finder() => ChallengeSearch(
        controller: _search,
        known: [..._mine, ...?_curated],
        found: const [],
        searching: false,
        recent: widget.recent,
        onTyped: _onTyped,
        onSearch: _onSearch,
        onOpen: (challenge) => _open(challenge.key, challenge: challenge),
      );

  Widget _filters(AppLocalizations l10n, {required bool ios}) {
    final values = [
      for (final filter in ChallengeFilter.values)
        // A server that has none yet.
        if (filter != ChallengeFilter.actors ||
            (_curated ?? const []).any((c) => c.group == 'actors'))
          filter,
    ];
    String keyOf(ChallengeFilter filter) => 'challenges-filter-${filter.name}';
    String label(ChallengeFilter filter) => switch (filter) {
          ChallengeFilter.all => l10n.challengesFilterAll,
          ChallengeFilter.films => l10n.challengeFilms,
          ChallengeFilter.actors => l10n.collectionsActors,
          ChallengeFilter.directors => l10n.statsDirectors,
          ChallengeFilter.studios => l10n.collectionsStudios,
          ChallengeFilter.joined => l10n.challengesFilterJoined,
          ChallengeFilter.completed => l10n.challengesFilterCompleted,
        };
    void choose(ChallengeFilter filter) => setState(() => _filter = filter);
    if (ios) {
      return IosChips<ChallengeFilter>(
        values: values,
        selected: _filter,
        keyOf: keyOf,
        label: label,
        onSelected: choose,
      );
    }
    // On one line; phones move it.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: CalmTabs<ChallengeFilter>(
        values: values,
        selected: _filter,
        keyOf: keyOf,
        label: label,
        // Not kinds, but where you stand with them.
        iconOf: (filter) => switch (filter) {
          ChallengeFilter.joined => BootstrapIcons.person_check,
          ChallengeFilter.completed => BootstrapIcons.check_circle,
          _ => null,
        },
        onSelected: choose,
      ),
    );
  }

  Widget _activityList(AppLocalizations l10n, int most) {
    Widget events(List<ChallengeEvent> events) => ChallengeActivity(
          events: events,
          named: true,
          onOpen: (event) => _open(event.challenge),
        );
    final shown = _activity.take(_glassWide ? 6 : most).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.challengesActivityTitle),
        if (_glassWide)
          Container(
            decoration: FilmPanel.look,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            // Side by side when there are enough for it.
            child: shown.length < 4
                ? events(shown)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: events([
                        for (final (index, event) in shown.indexed)
                          if (index.isEven) event,
                      ])),
                      const SizedBox(width: 48),
                      Expanded(
                          child: events([
                        for (final (index, event) in shown.indexed)
                          if (index.isOdd) event,
                      ])),
                    ],
                  ),
          )
        else
          events(shown),
      ],
    );
  }

  Widget _list(AppLocalizations l10n, {required bool showActivity}) {
    final curated = _curated;
    if (_failed) {
      return CalmEmpty(
        text: l10n.challengesLoadFailed,
        action: l10n.homeSectionErrorRetry,
        onAction: _load,
      );
    }
    if (curated == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ShimmerLoading(
            isGlassLook(context) ? LoadingShape.shelves : LoadingShape.posters),
      );
    }
    if (_query.isNotEmpty) return _results(l10n, curated);

    final all = [..._mine, ...curated];
    final kind = switch (_filter) {
      ChallengeFilter.actors => 'actors',
      ChallengeFilter.directors => 'directors',
      ChallengeFilter.studios => 'studios',
      _ => null,
    };
    if (kind != null) {
      return _cards([
        for (final c in curated)
          if (c.group == kind) c,
      ]);
    }
    if (_filter == ChallengeFilter.films) {
      final sagas = [
        for (final c in curated)
          if (!makerGroups.contains(c.group)) c,
      ];
      return _grouped([
        for (final group in sagaGroups(sagas).entries)
          (
            null,
            _sagas(group.key, sagaGroupName(l10n, group.key), group.value),
          ),
      ]);
    }
    if (_filter != ChallengeFilter.all) {
      final shown = [
        for (final c in all)
          if (switch (_filter) {
            ChallengeFilter.joined => c.joined,
            _ => c.completed && !c.invited,
          })
            c,
      ];
      if (shown.isNotEmpty) return _cards(shown);
      return CalmEmpty(
        text: _filter == ChallengeFilter.joined
            ? l10n.challengesNothingJoined
            : l10n.challengesNothingDone,
      );
    }

    final invited = [
      for (final c in _mine)
        if (c.invited) c,
    ];
    final going = [
      for (final c in all)
        // Films seen by chance do not count: everyone has some of a saga.
        if (c.joined && !c.completed && !c.invited) c,
    ];
    final rest = [
      for (final c in curated)
        if (!c.joined && !c.completed) c,
    ];
    final done = [
      for (final c in all)
        if (c.completed && !c.invited) c,
    ];
    final groups = [
      if (invited.isNotEmpty)
        (l10n.challengesGroupInvites, _cards(invited, invited: true)),
      if (going.isNotEmpty)
        (
          l10n.challengesGroupContinue,
          isGlassLook(context) ? _shelf(going) : _cards(going),
        ),
      if (showActivity) (null, _activityList(l10n, 3)),
      for (final group in _makersFirst(sagaGroups(rest)))
        (
          null,
          _sagas(group.key, sagaGroupName(l10n, group.key), group.value),
        ),
      if (done.isNotEmpty)
        (null, _sagas('done', l10n.challengesFilterCompleted, done)),
    ];
    return _grouped(groups);
  }

  /// People and studios are a few kinds among many, so they do not wait at
  /// the end of the page. In the order of the tabs.
  static Iterable<MapEntry<String, List<WatchChallenge>>> _makersFirst(
          Map<String, List<WatchChallenge>> groups) =>
      [
        for (final maker in makerGroups)
          if (groups[maker] case final sagas?) MapEntry(maker, sagas),
        for (final entry in groups.entries)
          if (!makerGroups.contains(entry.key)) entry,
      ];

  Widget _grouped(List<(String?, Widget)> groups) => Column(
        key: const ValueKey('tour-sagas'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (title, content)) in groups.indexed) ...[
            if (index > 0)
              SizedBox(
                  height: isGlassPhone(context)
                      ? 34
                      : _glassWide
                          ? 52
                          : 44),
            IosAppear(
              index: index,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null) FilmHeading(title),
                  content,
                ],
              ),
            ),
          ],
        ],
      );

  /// One kind of sagas: a first row of them, and the rest on request.
  Widget _sagas(String group, String name, List<WatchChallenge> sagas) =>
      LayoutBuilder(builder: (context, constraints) {
        final l10n = context.l10n;
        final whole = _whole.contains(group);
        void toggle() =>
            setState(() => whole ? _whole.remove(group) : _whole.add(group));
        // A row to go through; its name opens it as a list.
        if (isGlassLook(context) && !whole && name.isNotEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilmHeading(
                name,
                key: ValueKey('sagas-more-$group'),
                onTap: sagas.length > 1 ? toggle : null,
              ),
              _shelf(sagas),
            ],
          );
        }
        // Whole rows, however many columns [_cards] makes of the width.
        final few = _columns(constraints.maxWidth) == 2 ? 4 : 3;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (name.isNotEmpty)
              FilmHeading(
                name,
                trailing: sagas.length <= few
                    ? null
                    : CalmPill(
                        key: ValueKey('sagas-more-$group'),
                        text: whole
                            ? l10n.filmShowLessTakes
                            : '${l10n.overviewSeeAll} ${sagas.length}',
                        onTap: toggle,
                      ),
              ),
            _cards(whole || name.isEmpty ? sagas : sagas.take(few).toList()),
          ],
        );
      });

  Widget _results(AppLocalizations l10n, List<WatchChallenge> curated) {
    final shown =
        searchChallenges([..._mine, ...curated], l10n: l10n, query: _query);
    if (shown.isNotEmpty) return _cards(shown);
    return CalmEmpty(
      key: const Key('challenges-empty'),
      text: l10n.challengesNothingFound(_query),
    );
  }

  /// Cards side by side, built as they come into view.
  Widget _shelf(List<WatchChallenge> challenges) {
    final large = !isGlassPhone(context);
    // One alone has the width to itself.
    if (challenges.length == 1) return _cards(challenges);
    return _Shelf(
      // Another row when what it holds changes.
      key: ValueKey('shelf-${challenges.first.key}-${challenges.length}'),
      height: ChallengeIosCard.shelfHeight(context, challenges, large: large),
      artHeight: large ? 206 : null,
      gap: large ? 20 : 12,
      width: large
          ? ChallengeIosCard.largeWidth
          : math.min(ChallengeIosCard.shelfWidth,
              MediaQuery.sizeOf(context).width - 72),
      count: challenges.length,
      card: (index) => _card(challenges[index], invited: false),
    );
  }

  int _columns(double width) => _glassWide
      ? (width / 400).floor().clamp(2, 4)
      : (width / 340).floor().clamp(1, 3);

  Widget _cards(List<WatchChallenge> challenges, {bool invited = false}) =>
      LayoutBuilder(builder: (context, constraints) {
        final columns = _columns(constraints.maxWidth);
        if (challenges.length == 1 && columns > 1 && !_glassWide) {
          return _card(challenges.single, invited: invited, beside: true);
        }
        final gap = _glassWide ? 20.0 : 32.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var row = 0; row < challenges.length; row += columns) ...[
              if (row > 0)
                SizedBox(
                    height: isGlassPhone(context)
                        ? 16
                        : _glassWide
                            ? 20
                            : 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = row; i < row + columns; i++) ...[
                    if (i > row) SizedBox(width: gap),
                    Expanded(
                      child: i < challenges.length
                          ? _card(challenges[i], invited: invited)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      });

  Widget _card(
    WatchChallenge challenge, {
    required bool invited,
    bool beside = false,
  }) {
    final l10n = context.l10n;
    final key = ValueKey('challenge-${challenge.key}');
    void open() => _open(challenge.key, challenge: challenge);
    final Widget card = isGlassLook(context)
        ? ChallengeIosCard(
            key: key,
            challenge: challenge,
            large: !isGlassPhone(context),
            onTap: open,
          )
        : ChallengeCard(
            key: key,
            challenge: challenge,
            beside: beside,
            onTap: open,
          );
    if (!invited) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            CalmPill(
              key: ValueKey('challenge-accept-${challenge.key}'),
              text: l10n.challengeJoin,
              tone: CalmPillTone.accent,
              onTap: () => _answer(challenge, join: true),
            ),
            CalmPill(
              key: ValueKey('challenge-decline-${challenge.key}'),
              text: l10n.challengeDecline,
              onTap: () => _answer(challenge, join: false),
            ),
          ],
        ),
      ],
    );
  }
}

/// A row of cards of one size that goes on sideways.
class _Shelf extends StatefulWidget {
  const _Shelf({
    super.key,
    required this.height,
    required this.width,
    required this.gap,
    required this.count,
    required this.card,
    this.artHeight,
  });

  final double height;

  /// Of the pictures on top of the cards.
  final double? artHeight;

  /// Of one card.
  final double width;
  final double gap;
  final int count;
  final Widget Function(int index) card;

  @override
  State<_Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<_Shelf> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        child: RowEnds(
          controller: _scroll,
          artHeight: widget.artHeight,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            // Runs on to the edges of the screen.
            clipBehavior: Clip.none,
            itemCount: widget.count,
            separatorBuilder: (_, __) => SizedBox(width: widget.gap),
            itemBuilder: (context, index) =>
                SizedBox(width: widget.width, child: widget.card(index)),
          ),
        ),
      );
}
