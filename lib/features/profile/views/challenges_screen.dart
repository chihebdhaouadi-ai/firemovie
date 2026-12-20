import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/game_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';
import '../../overview/views/movie_overview_screen.dart';
import '../data/challenge_repository.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';
import 'widgets/challenge_list_widgets.dart';
import 'widgets/watch_challenge_card.dart';

/// Which challenges the page lists.
enum ChallengeFilter { all, inProgress, completed, notStarted, trending }

/// Applies the search text and [filter] to [challenges]. Search matches the
/// localised title, blurb and reward, and the films' titles, ignoring case.
/// Trending keeps everything but sorts by joins this week, then all time.
List<WatchChallenge> filterChallenges(
  List<WatchChallenge> challenges, {
  required AppLocalizations l10n,
  required ChallengeFilter filter,
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  bool matches(WatchChallenge c) {
    if (q.isEmpty) return true;
    final copy = challengeCopy(l10n, c.key);
    return [
      copy.title,
      copy.blurb,
      copy.reward,
      for (final film in c.films) film.title,
    ].any((text) => text.toLowerCase().contains(q));
  }

  bool kept(WatchChallenge c) => switch (filter) {
        ChallengeFilter.all || ChallengeFilter.trending => true,
        ChallengeFilter.inProgress => c.inProgress,
        ChallengeFilter.completed => c.completed,
        ChallengeFilter.notStarted => c.notStarted,
      };

  final result = [
    for (final c in challenges)
      if (kept(c) && matches(c)) c,
  ];
  if (filter == ChallengeFilter.trending) {
    result.sort((a, b) {
      final recent = b.recentJoins.compareTo(a.recentJoins);
      return recent != 0 ? recent : b.participants.compareTo(a.participants);
    });
  }
  return result;
}

/// Every watch challenge in one place.
///
/// A header with the filters and a search field, then the challenges in
/// three groups: Continue (the first one you're part-way through is the
/// featured card), Start something new, and Completed. Trending lists them
/// by joins this week instead. Each challenge shows your photo in a ring
/// that fills as you watch, and its posters: tapping a poster marks the
/// film watched (with Undo). Opened from the side bar on wide windows and
/// from the SAGE menu from 600 pt.
class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({
    super.key,
    this.repository,
    this.profiles,
    this.home,
  });

  /// Where challenges load from; the real API when left out.
  final ChallengeRepository? repository;

  /// Your profile, for the photo in each ring and the equipped frame.
  final ProfileRepository? profiles;

  /// Your watched list, which poster taps add to and remove from.
  final HomeRepository? home;

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  late final ChallengeRepository _repository =
      widget.repository ?? ChallengeRepository();
  late final ProfileRepository _profiles =
      widget.profiles ?? ProfileRepository();
  late final HomeRepository _home = widget.home ?? ApiHomeRepository();
  final TextEditingController _search = TextEditingController();

  List<WatchChallenge>? _challenges;
  UserProfile? _me;
  bool _failed = false;
  ChallengeFilter _filter = ChallengeFilter.all;

  /// Films whose watched state is being saved; taps on them wait.
  final Set<String> _saving = {};

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    // The profile only decorates the rings; challenges load without it.
    unawaited(_profiles.fetchMe().then((me) {
      if (mounted) setState(() => _me = me);
    }).catchError((Object _) {}));
    try {
      final challenges = await _repository.fetchAll();
      if (mounted) setState(() => _challenges = challenges);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  WatchChallenge? _current(String key) {
    for (final c in _challenges ?? const <WatchChallenge>[]) {
      if (c.key == key) return c;
    }
    return null;
  }

  void _replace(WatchChallenge updated) {
    final list = _challenges;
    if (list == null || !mounted) return;
    setState(() {
      _challenges = [for (final c in list) c.key == updated.key ? updated : c];
    });
  }

  Future<void> _refresh(String key) async {
    try {
      _replace(await _repository.fetch(key));
    } catch (_) {
      // Keep what the page shows; the next visit reloads it.
    }
  }

  void _say(String message, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      action: action,
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _join(WatchChallenge challenge) async {
    final l10n = context.l10n;
    try {
      _replace(await _repository.join(challenge.key));
      _say(l10n.challengeJoined(challenge.toQueue));
    } catch (_) {
      _say(l10n.challengeJoinFailed);
    }
  }

  /// Marks [film] watched, or not watched when it already is. The page
  /// changes at once and goes back if the server refuses.
  Future<void> _toggleFilm(String key, ChallengeFilm film) async {
    final before = _current(key);
    if (before == null || !_saving.add(film.filmId)) return;
    final l10n = context.l10n;
    final watch = !film.watched;
    final reward = challengeCopy(l10n, key).reward;
    _replace(before.withFilmWatched(film.filmId, watch));
    final target = Film(
      imdbId: film.filmId,
      title: film.title,
      posterUrl: film.posterUrl,
    );
    try {
      if (watch) {
        await _home.add(HomeList.watched, target);
      } else {
        await _home.remove(HomeList.watched, target);
      }
    } catch (_) {
      _saving.remove(film.filmId);
      _replace(before);
      if (mounted) _say(l10n.challengesMarkFailed);
      return;
    }
    await _refresh(key);
    _saving.remove(film.filmId);
    if (!mounted) return;
    final now = _current(key);
    if (watch && !before.completed && (now?.completed ?? false)) {
      _say(l10n.challengesFrameUnlockedNamed(reward));
      return;
    }
    _say(
      watch
          ? l10n.challengesMarkedWatched(film.title)
          : l10n.challengesUnmarkedWatched(film.title),
      action: SnackBarAction(
        label: l10n.challengesUndo,
        onPressed: () => _toggleFilm(key, film.withWatched(watch)),
      ),
    );
  }

  /// Opens the next film's page; it may be marked watched there.
  Future<void> _continue(String key, ChallengeFilm film) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MovieOverviewScreen(
          film: Film(
            imdbId: film.filmId,
            title: film.title,
            posterUrl: film.posterUrl,
          ),
        ),
      ),
    );
    await _refresh(key);
  }

  /// Equips a won frame straight away; reverts if the server refuses.
  Future<void> _equip(String frame) async {
    final me = _me;
    if (me == null || me.equippedFrame == frame) return;
    final failed = context.l10n.frameUpdateFailed;
    setState(() => _me = me.withEquippedFrame(frame));
    try {
      await _profiles.setEquippedFrame(frame);
    } catch (_) {
      if (!mounted) return;
      setState(() => _me = me);
      _say(failed);
    }
  }

  void _open(WatchChallenge challenge) {
    final me = _me;
    unawaited(showWatchChallengeSheet(
      context,
      challenge: challenge,
      repository: _repository,
      initial: _initial(me),
      avatarUrl: me?.avatarUrl,
      equippedFrame: me?.equippedFrame ?? '',
      onEquip: _equip,
      onChanged: _replace,
    ));
  }

  static String _initial(UserProfile? me) {
    final name = me?.username ?? '';
    return name.isEmpty ? '' : name.substring(0, 1);
  }

  ChallengeActions _actionsFor(WatchChallenge c) => ChallengeActions(
        onOpen: () => _open(c),
        onStart: () => _join(c),
        onContinue: (film) => _continue(c.key, film),
        onEquip: () => _equip(c.frame),
        onToggleFilm: (film) => _toggleFilm(c.key, film),
      );

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AppColors.background,
      // The page title lives in the content; the bar only carries Back when
      // the page was pushed (the SAGE menu).
      appBar: canPop
          ? AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
            )
          : null,
      body: SafeArea(
        top: !canPop,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            // A readable column on wide windows.
            constraints: const BoxConstraints(maxWidth: 900),
            child: LayoutBuilder(builder: (context, box) {
              final narrow = box.maxWidth < 720;
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  narrow ? 16 : 20,
                  narrow ? 8 : 24,
                  narrow ? 16 : 20,
                  56,
                ),
                children: [
                  _Header(
                    narrow: narrow,
                    search: _search,
                    filter: _filter,
                    onFilter: (f) => setState(() => _filter = f),
                  ),
                  const SizedBox(height: 20),
                  ..._results(context),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final all = _challenges;

    if (_failed) {
      return [
        const SizedBox(height: 32),
        Text(
          l10n.challengesLoadFailed,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
        SizedBox(height: tokens.spaceMd),
        Center(
          child: GameButton(
            label: l10n.profileRetry,
            style: GameButtonStyle.blue,
            onPressed: _load,
          ),
        ),
      ];
    }
    if (all == null) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    final shown = filterChallenges(
      all,
      l10n: l10n,
      filter: _filter,
      query: _search.text,
    );
    if (shown.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Text(
            l10n.challengesNoMatchHint,
            key: const Key('challenges-empty'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ];
    }

    final me = _me;
    Widget row(WatchChallenge c, {bool recent = false}) => ChallengeRow(
          challenge: c,
          equipped: me?.equippedFrame == c.frame,
          actions: _actionsFor(c),
          avatarUrl: me?.avatarUrl,
          initial: _initial(me),
          showRecentJoins: recent,
        );

    // Trending keeps its own order: one flat list, most joined first.
    if (_filter == ChallengeFilter.trending) {
      return [for (final c in shown) row(c, recent: true)];
    }

    final inProgress = [
      for (final c in shown)
        if (c.inProgress) c
    ];
    final fresh = [
      for (final c in shown)
        if (c.notStarted) c
    ];
    final done = [
      for (final c in shown)
        if (c.completed) c
    ];
    final out = <Widget>[];
    if (inProgress.isNotEmpty) {
      final hero = inProgress.first;
      out.add(ChallengeHero(
        challenge: hero,
        equipped: me?.equippedFrame == hero.frame,
        actions: _actionsFor(hero),
        avatarUrl: me?.avatarUrl,
        initial: _initial(me),
      ));
      if (inProgress.length > 1) {
        out.add(_GroupTitle(l10n.challengesGroupContinue));
        out.addAll(inProgress.skip(1).map(row));
      }
    }
    if (fresh.isNotEmpty) {
      out.add(_GroupTitle(l10n.challengesGroupNew));
      out.addAll(fresh.map(row));
    }
    if (done.isNotEmpty) {
      out.add(_GroupTitle(l10n.challengesFilterCompleted));
      out.addAll(done.map(row));
    }
    return out;
  }
}

String _filterLabel(AppLocalizations l10n, ChallengeFilter filter) =>
    switch (filter) {
      ChallengeFilter.all => l10n.challengesFilterAll,
      ChallengeFilter.inProgress => l10n.challengesFilterInProgress,
      ChallengeFilter.completed => l10n.challengesFilterCompleted,
      ChallengeFilter.notStarted => l10n.challengesFilterNotStarted,
      ChallengeFilter.trending => l10n.challengesFilterTrending,
    };

/// Title and intro, then the filters and search: beside the title on wide
/// windows, under it on narrow ones (filters scroll sideways there).
class _Header extends StatelessWidget {
  const _Header({
    required this.narrow,
    required this.search,
    required this.filter,
    required this.onFilter,
  });

  final bool narrow;
  final TextEditingController search;
  final ChallengeFilter filter;
  final ValueChanged<ChallengeFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.challengesTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
            ),
          ),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            l10n.challengesIntro,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
    final field = TextField(
      key: const Key('challenges-search'),
      controller: search,
      textInputAction: TextInputAction.search,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        hintText: l10n.challengesSearchHint,
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
        prefixIcon:
            Icon(BootstrapIcons.search, size: 15, color: AppColors.textMuted),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 28, minHeight: 40),
        suffixIcon: search.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.challengesClearSearch,
                icon: const Icon(BootstrapIcons.x_lg, size: 14),
                onPressed: search.clear,
              ),
        border: UnderlineInputBorder(
          borderSide:
              BorderSide(color: AppColors.textPrimary.withValues(alpha: .12)),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide:
              BorderSide(color: AppColors.textPrimary.withValues(alpha: .12)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF4F7CFF), width: 1.5),
        ),
      ),
    );
    final chips = _FilterBar(selected: filter, onChanged: onFilter);

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 12),
          field,
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: chips,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: title),
            const SizedBox(width: 16),
            SizedBox(width: 240, child: field),
          ],
        ),
        const SizedBox(height: 14),
        Align(alignment: AlignmentDirectional.centerStart, child: chips),
      ],
    );
  }
}

/// Quiet pill filters: muted text, the chosen one inverted.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onChanged});

  final ChallengeFilter selected;
  final ValueChanged<ChallengeFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final f in ChallengeFilter.values)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Semantics(
              button: true,
              selected: f == selected,
              child: Material(
                color: f == selected
                    ? AppColors.textPrimary
                    : AppColors.transparent,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('challenges-filter-${f.name}'),
                  onTap: () => onChanged(f),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    child: Text(
                      _filterLabel(l10n, f),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: f == selected
                            ? AppColors.background
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 2),
        child: Semantics(
          header: true,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: .4,
            ),
          ),
        ),
      );
}
