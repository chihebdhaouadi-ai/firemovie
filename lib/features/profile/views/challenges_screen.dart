import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/recent_searches_store.dart';
import '../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../home/data/home_repository.dart';
import '../../home/views/home_navigation.dart' show openChallenges;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../social/data/social_repository.dart';
import '../data/challenge_repository.dart';
import '../data/profile_repository.dart';
import 'challenge_screen.dart';
import 'widgets/challenge_card.dart';
import 'widgets/challenge_friend.dart';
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
    this.profiles,
    this.home,
    this.recent,
    this.social,
  });

  /// Whom you can challenge; the real API when left out.
  final SocialRepository? social;

  /// Where challenges load from; the real API when left out.
  final ChallengeRepository? repository;

  /// Passed on to a challenge's page.
  final ProfileRepository? profiles;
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
          profiles: widget.profiles,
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
      messenger.showSnackBar(SnackBar(content: Text(l10n.challengeFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
      body: SafeArea(
        top: !canPop,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, canPop ? 8 : 24, 20, 56),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PageWidth.page),
              child: LayoutBuilder(builder: (context, constraints) {
                final beside = constraints.maxWidth >= 860;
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

  Widget _top(AppLocalizations l10n, {required bool roomy}) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Large text puts the button under the title.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 8,
          children: [
            CalmPageTitle(l10n.homeCollectionsTitle),
            // Wide windows have the games in the side bar.
            if (!WindowSizeClass.of(context).hasSideNav)
              CalmPill(
                key: const ValueKey('collections-challenges'),
                icon: BootstrapIcons.controller,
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
          style: HomeLook.text(17, color: HomeLook.muted, height: 1.4),
        ),
      ],
    );
    final create = CalmPill(
      key: const Key('challenge-new'),
      icon: BootstrapIcons.trophy,
      text: l10n.challengeFriend,
      tone: CalmPillTone.accent,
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
        const SizedBox(height: 20),
        ChallengeSearch(
          controller: _search,
          known: [..._mine, ...?_curated],
          found: const [],
          searching: false,
          recent: widget.recent,
          onTyped: _onTyped,
          onSearch: _onSearch,
          onOpen: (challenge) => _open(challenge.key, challenge: challenge),
        ),
        if (_query.isEmpty) ...[
          const SizedBox(height: 10),
          // On one line; phones move it.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: CalmTabs<ChallengeFilter>(
              values: [
                for (final filter in ChallengeFilter.values)
                  // A server that has none yet.
                  if (filter != ChallengeFilter.actors ||
                      (_curated ?? const []).any((c) => c.group == 'actors'))
                    filter,
              ],
              selected: _filter,
              keyOf: (filter) => 'challenges-filter-${filter.name}',
              label: (filter) => switch (filter) {
                ChallengeFilter.all => l10n.challengesFilterAll,
                ChallengeFilter.films => l10n.challengeFilms,
                ChallengeFilter.actors => l10n.collectionsActors,
                ChallengeFilter.directors => l10n.statsDirectors,
                ChallengeFilter.studios => l10n.collectionsStudios,
                ChallengeFilter.joined => l10n.challengesFilterJoined,
                ChallengeFilter.completed => l10n.challengesFilterCompleted,
              },
              // Not kinds, but where you stand with them.
              iconOf: (filter) => switch (filter) {
                ChallengeFilter.joined => BootstrapIcons.person_check,
                ChallengeFilter.completed => BootstrapIcons.check_circle,
                _ => null,
              },
              onSelected: (filter) => setState(() => _filter = filter),
            ),
          ),
        ],
      ],
    );
  }

  Widget _activityList(AppLocalizations l10n, int most) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilmHeading(l10n.challengesActivityTitle),
          ChallengeActivity(
            events: _activity.take(most).toList(),
            named: true,
            onOpen: (event) => _open(event.challenge),
          ),
        ],
      );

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
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: ShimmerLoading(LoadingShape.posters),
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
      if (going.isNotEmpty) (l10n.challengesGroupContinue, _cards(going)),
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
            if (index > 0) const SizedBox(height: 44),
            if (title != null) FilmHeading(title),
            content,
          ],
        ],
      );

  /// One kind of sagas: a first row of them, and the rest on request.
  Widget _sagas(String group, String name, List<WatchChallenge> sagas) =>
      LayoutBuilder(builder: (context, constraints) {
        final l10n = context.l10n;
        final whole = _whole.contains(group);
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
                        onTap: () => setState(() =>
                            whole ? _whole.remove(group) : _whole.add(group)),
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

  static int _columns(double width) => (width / 340).floor().clamp(1, 3);

  Widget _cards(List<WatchChallenge> challenges, {bool invited = false}) =>
      LayoutBuilder(builder: (context, constraints) {
        final columns = _columns(constraints.maxWidth);
        if (challenges.length == 1 && columns > 1) {
          return _card(challenges.single, invited: invited, beside: true);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var row = 0; row < challenges.length; row += columns) ...[
              if (row > 0) const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = row; i < row + columns; i++) ...[
                    if (i > row) const SizedBox(width: 32),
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
    final card = ChallengeCard(
      key: ValueKey('challenge-${challenge.key}'),
      challenge: challenge,
      beside: beside,
      onTap: () => _open(challenge.key, challenge: challenge),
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
