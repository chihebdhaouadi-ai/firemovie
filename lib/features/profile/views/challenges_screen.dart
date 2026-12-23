import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../home/data/home_repository.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../data/challenge_repository.dart';
import '../data/profile_repository.dart';
import 'challenge_editor_screen.dart';
import 'challenge_screen.dart';
import 'widgets/challenge_card.dart';
import 'widgets/watch_challenge_card.dart' show challengeCopy;

/// Which challenges the page lists.
enum ChallengeFilter { all, joined, mine, completed }

/// Those of [challenges] that [query] finds: every word must be in the name,
/// text, reward, maker or a film. Says which film when only that matched.
/// The server does the same for the challenges of others.
List<WatchChallenge> searchChallenges(
  List<WatchChallenge> challenges, {
  required AppLocalizations l10n,
  required String query,
}) {
  final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
  final found = <WatchChallenge>[];
  for (final c in challenges) {
    final copy = c.isCurated ? challengeCopy(l10n, c.key) : null;
    final shown = [
      challengeName(l10n, c),
      copy?.blurb,
      copy?.reward,
      c.description,
      c.owner?.username,
    ].nonNulls.join(' ').toLowerCase();
    final hidden = [
      for (final word in words)
        if (!shown.contains(word)) word,
    ];
    if (hidden.isEmpty) {
      found.add(c);
      continue;
    }
    for (final film in c.films) {
      if (hidden.every(film.title.toLowerCase().contains)) {
        found.add(c.withMatch(film.title));
        break;
      }
    }
  }
  return found;
}

/// Every watch challenge: those you were invited to and those you are in,
/// then the curated ones that win a frame and the public ones people made.
/// Searching looks through all of them. Wide windows show what the others in
/// your challenges did beside them; phones a few lines of it.
class ChallengesScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.challenges;

  const ChallengesScreen({
    super.key,
    this.repository,
    this.profiles,
    this.home,
  });

  /// Where challenges load from; the real API when left out.
  final ChallengeRepository? repository;

  /// Passed on to a challenge's page.
  final ProfileRepository? profiles;
  final HomeRepository? home;

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  late final ChallengeRepository _repository =
      widget.repository ?? ChallengeRepository();
  final _search = TextEditingController();
  Timer? _debounce;

  /// Null until loaded.
  List<WatchChallenge>? _curated;
  List<WatchChallenge> _mine = const [];
  List<WatchChallenge> _public = const [];
  List<ChallengeEvent> _activity = const [];
  bool _failed = false;
  ChallengeFilter _filter = ChallengeFilter.all;

  /// What the server found for [_foundFor]; null while it looks.
  List<WatchChallenge>? _found;
  String _foundFor = '';

  String get _query => _search.text.trim();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _debounce?.cancel();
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
      final [curated, mine, public] = await Future.wait([
        _repository.fetchAll(),
        _repository.fetchMine(),
        _repository.browse(),
      ]);
      if (!mounted) return;
      setState(() {
        _curated = curated;
        _mine = mine;
        _public = public;
      });
    } catch (_) {
      // Coming back to the page, what it showed is better than an error.
      if (mounted && _curated == null) setState(() => _failed = true);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    setState(() {});
    final query = _query;
    if (query.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 300), () => _find(query));
  }

  Future<void> _find(String query) async {
    List<WatchChallenge> found;
    try {
      found = await _repository.browse(query);
    } catch (_) {
      // Yours and the curated ones are still searched here.
      found = const [];
    }
    if (!mounted || query != _query) return;
    setState(() {
      _found = found;
      _foundFor = query;
    });
  }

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
    if (_query.isNotEmpty) unawaited(_find(_query));
  }

  Future<void> _create() async {
    final made =
        await Navigator.of(context, rootNavigator: true).push<WatchChallenge>(
      ChallengeEditorScreen.route(repository: _repository),
    );
    if (made != null && mounted) await _open(made.key, challenge: made);
  }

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
              constraints: const BoxConstraints(maxWidth: 1080),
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
        CalmPageTitle(l10n.challengesTitle),
        const SizedBox(height: 8),
        Text(
          l10n.challengesLead,
          style: HomeLook.text(16, color: HomeLook.muted, height: 1.4),
        ),
      ],
    );
    final create = CalmPill(
      key: const Key('challenge-new'),
      icon: BootstrapIcons.plus_lg,
      text: l10n.challengeNew,
      tone: CalmPillTone.accent,
      expand: !roomy,
      onTap: _create,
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
        TextField(
          key: const Key('challenges-search'),
          controller: _search,
          onChanged: _onSearch,
          textInputAction: TextInputAction.search,
          style: HomeLook.text(16, color: HomeLook.ink),
          decoration: authFieldDecoration(
            context,
            hint: l10n.challengesFind,
            icon: BootstrapIcons.search,
            suffix: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.challengesClearSearch,
                    icon: Icon(BootstrapIcons.x_lg,
                        size: 16, color: HomeLook.muted),
                    onPressed: () {
                      _search.clear();
                      _onSearch('');
                    },
                  ),
          ),
        ),
        if (_query.isEmpty) ...[
          const SizedBox(height: 10),
          CalmTabs<ChallengeFilter>(
            values: ChallengeFilter.values,
            selected: _filter,
            keyOf: (filter) => 'challenges-filter-${filter.name}',
            label: (filter) => switch (filter) {
              ChallengeFilter.all => l10n.challengesFilterAll,
              ChallengeFilter.joined => l10n.challengesFilterJoined,
              ChallengeFilter.mine => l10n.challengesFilterMine,
              ChallengeFilter.completed => l10n.challengesFilterCompleted,
            },
            onSelected: (filter) => setState(() => _filter = filter),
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
        padding: EdgeInsets.only(top: 48),
        child: Center(child: BeeLoader()),
      );
    }
    if (_query.isNotEmpty) return _results(l10n, curated);

    final all = [..._mine, ...curated];
    if (_filter != ChallengeFilter.all) {
      final shown = [
        for (final c in all)
          if (switch (_filter) {
            ChallengeFilter.joined => c.joined,
            ChallengeFilter.mine => c.isMine,
            _ => c.completed && !c.invited,
          })
            c,
      ];
      if (shown.isNotEmpty) return _cards(shown);
      return switch (_filter) {
        ChallengeFilter.mine => CalmEmpty(
            text: l10n.challengesNothingMine,
            action: l10n.challengeNew,
            onAction: _create,
          ),
        ChallengeFilter.joined => CalmEmpty(text: l10n.challengesNothingJoined),
        _ => CalmEmpty(text: l10n.challengesNothingDone),
      };
    }

    final invited = [
      for (final c in _mine)
        if (c.invited) c,
    ];
    final going = [
      for (final c in all)
        if (c.inProgress && !c.invited) c,
    ];
    final frames = [
      for (final c in curated)
        if (c.notStarted) c,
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
      if (frames.isNotEmpty) (l10n.challengesGroupFrames, _cards(frames)),
      (
        l10n.challengesGroupPeople,
        _public.isEmpty
            ? CalmEmpty(
                text: l10n.challengesPeopleEmpty,
                action: l10n.challengeNew,
                onAction: _create,
              )
            : _cards(_public),
      ),
      if (done.isNotEmpty) (l10n.challengesFilterCompleted, _cards(done)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, (title, content)) in groups.indexed) ...[
          if (index > 0) const SizedBox(height: 44),
          if (title != null) FilmHeading(title),
          content,
        ],
      ],
    );
  }

  /// Yours and the curated ones at once, the others when the server answers.
  Widget _results(AppLocalizations l10n, List<WatchChallenge> curated) {
    final here =
        searchChallenges([..._mine, ...curated], l10n: l10n, query: _query);
    final keys = {for (final c in here) c.key};
    final searching = _foundFor != _query;
    final shown = [
      ...here,
      // The last answer stays while the next one is on its way.
      for (final c in _found ?? const <WatchChallenge>[])
        if (!searching && keys.add(c.key)) c,
    ];
    if (shown.isNotEmpty) return _cards(shown);
    if (searching) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(child: BeeLoader()),
      );
    }
    return CalmEmpty(
      key: const Key('challenges-empty'),
      text: l10n.challengesNothingFound(_query),
      action: l10n.challengeNew,
      onAction: _create,
    );
  }

  Widget _cards(List<WatchChallenge> challenges, {bool invited = false}) =>
      LayoutBuilder(builder: (context, constraints) {
        final columns = (constraints.maxWidth / 340).floor().clamp(1, 3);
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
