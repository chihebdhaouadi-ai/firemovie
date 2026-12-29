import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/movie.dart' show ServerFailure;
import '../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';
import '../../home/views/home_navigation.dart' show filmPage;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../data/challenge_repository.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';
import 'challenge_editor_screen.dart';
import 'profile_screen.dart';
import 'widgets/challenge_card.dart';
import 'widgets/challenge_track.dart';
import 'widgets/watch_challenge_card.dart' show challengeCopy;
import '../../home/views/widgets/calm/page_bar.dart';

/// One watch challenge: what it is, the race with everyone standing at the
/// number of films they have watched, the films, and what people did.
class ChallengeScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.challenge(challengeKey);

  const ChallengeScreen({
    super.key,
    required this.challengeKey,
    this.initial,
    this.repository,
    this.profiles,
    this.home,
    this.social,
  });

  final String challengeKey;

  /// What is already known of it, shown while the rest loads.
  final WatchChallenge? initial;

  /// The real API when left out.
  final ChallengeRepository? repository;
  final ProfileRepository? profiles;
  final HomeRepository? home;
  final SocialRepository? social;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

enum _Action { edit, delete, leave }

class _ChallengeScreenState extends State<ChallengeScreen> {
  late final ChallengeRepository _repository =
      widget.repository ?? ChallengeRepository();
  late final ProfileRepository _profiles =
      widget.profiles ?? ProfileRepository();
  late final HomeRepository _home = widget.home ?? ApiHomeRepository();

  late WatchChallenge? _challenge = widget.initial;
  List<ChallengeMember> _members = const [];
  List<ChallengeEvent> _activity = const [];
  UserProfile? _me;
  bool _gone = false;
  bool _failed = false;
  bool _busy = false;

  /// Whether the race shows you and your friends, or everyone in it.
  bool _friendsOnly = true;

  /// Only a race with friends and others has two sides to show.
  bool get _canNarrow =>
      _members.any((member) => member.isFriend) &&
      _members.any((member) => !member.isFriend && !member.isMe);

  /// Films whose watched state is being saved; taps on them wait.
  final Set<String> _saving = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final challenge = await _repository.fetch(widget.challengeKey);
      if (!mounted) return;
      // A film still being saved is ahead of this answer.
      if (_saving.isEmpty) setState(() => _challenge = challenge);
      if (challenge.completed && challenge.frame.isNotEmpty && _me == null) {
        unawaited(_profiles.fetchMe().then((me) {
          if (mounted) setState(() => _me = me);
        }).catchError((Object _) {}));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _gone = error is ServerFailure && error.code == 'challenge_not_found';
        _failed = !_gone && _challenge == null;
      });
      return;
    }
    await _loadPeople();
  }

  Future<void> _loadPeople() async {
    try {
      final (members, activity) = await (
        _repository.members(widget.challengeKey),
        _repository.activity(widget.challengeKey),
      ).wait;
      if (!mounted) return;
      setState(() {
        _members = members;
        _activity = activity;
      });
    } catch (_) {
      // The films stay usable; the next visit asks again.
    }
  }

  void _say(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        action: action,
        behavior: SnackBarBehavior.floating,
      ));
  }

  /// Runs [work] once at a time and says so when it fails.
  Future<bool> _try(Future<void> Function() work) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await work();
      return true;
    } catch (_) {
      if (mounted) _say(context.l10n.challengeFailed);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final queued = _challenge?.toQueue ?? 0;
    final joined = await _try(() async {
      final challenge = await _repository.join(widget.challengeKey);
      if (mounted) setState(() => _challenge = challenge);
    });
    if (!joined || !mounted) return;
    if (queued > 0) _say(context.l10n.challengeJoined(queued));
    await _loadPeople();
  }

  Future<bool> _sure(String question, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(question),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.listCancel),
            ),
            TextButton(
              key: const Key('challenge-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _openMenu(WatchChallenge challenge) async {
    final l10n = context.l10n;
    Widget row(BuildContext context, _Action action, IconData icon,
            String label) =>
        ListTile(
          key: Key('challenge-${action.name}'),
          leading: Icon(icon, size: 20, color: HomeLook.ink),
          title: Text(label,
              style: HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.ink)),
          onTap: () => Navigator.of(context).pop(action),
        );
    final action = await showAppSheet<_Action>(
      menu: true,
      context: context,
      backgroundColor: HomeLook.card,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (challenge.isMine) ...[
              row(context, _Action.edit, BootstrapIcons.pencil,
                  l10n.challengeEdit),
              row(context, _Action.delete, BootstrapIcons.trash3,
                  l10n.challengeDelete),
            ] else
              row(context, _Action.leave, BootstrapIcons.box_arrow_right,
                  l10n.challengeLeave),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _Action.edit:
        final edited = await Navigator.of(context, rootNavigator: true)
            .push<WatchChallenge>(
          ChallengeEditorScreen.route(
              repository: _repository, editing: challenge),
        );
        if (edited == null || !mounted) return;
        setState(() => _challenge = edited);
        await _loadPeople();
      case _Action.delete:
        if (!await _sure(l10n.challengeDeleteConfirm, l10n.challengeDelete)) {
          return;
        }
        if (!mounted) return;
        final navigator = Navigator.of(context);
        if (await _try(() => _repository.delete(challenge.key))) {
          navigator.pop();
        }
      case _Action.leave:
        if (!await _sure(l10n.challengeLeaveConfirm, l10n.challengeLeave)) {
          return;
        }
        if (await _try(() => _repository.leave(challenge.key)) && mounted) {
          await _load();
        }
    }
  }

  Future<void> _share(WatchChallenge challenge) {
    final l10n = context.l10n;
    final name = challengeName(l10n, challenge);
    return showShareSheet(
      context,
      name: name,
      social: widget.social,
      note: l10n.challengeRemindNote,
      send: (recipientIds, message) => _repository.share(
        challenge.key,
        recipientIds: recipientIds,
        title: name,
        message: message,
      ),
    );
  }

  /// Marks a film watched, or not watched when it already is. The page
  /// changes at once and goes back if the server refuses.
  Future<void> _toggle(String filmId) async {
    final before = _challenge;
    final film = before?.films.where((f) => f.filmId == filmId).firstOrNull;
    if (before == null || film == null || !_saving.add(filmId)) return;
    final l10n = context.l10n;
    final watch = !film.watched;
    setState(() => _challenge = before.withFilmWatched(filmId, watch));
    // Watching one of its films is taking part. Before the film is marked,
    // so that it counts as watched in here.
    final joins = watch && !before.joined;
    final target =
        Film(imdbId: filmId, title: film.title, posterUrl: film.posterUrl);
    try {
      if (joins) await _repository.join(widget.challengeKey);
      await (watch
          ? _home.add(HomeList.watched, target)
          : _home.remove(HomeList.watched, target));
    } catch (_) {
      _saving.remove(filmId);
      if (!mounted) return;
      // Only this film: another may have been marked meanwhile.
      setState(() => _challenge = _challenge?.withFilmWatched(filmId, !watch));
      _say(l10n.challengesMarkFailed);
      return;
    }
    _saving.remove(filmId);
    if (!mounted) return;
    final finished = watch && (_challenge?.completed ?? false);
    _say(
      finished
          ? before.frame.isEmpty
              ? l10n.challengeCompleted
              : l10n.challengesFrameUnlockedNamed(
                  challengeCopy(l10n, before.key).reward)
          : watch
              ? l10n.challengesMarkedWatched(film.title)
              : l10n.challengesUnmarkedWatched(film.title),
      action: finished
          ? null
          : SnackBarAction(
              label: l10n.challengesUndo,
              onPressed: () => _toggle(filmId),
            ),
    );
    if (_saving.isEmpty) {
      await _load();
    } else if (joins) {
      await _loadPeople();
    }
  }

  Future<void> _openFilm(String id, String title, String? posterUrl) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            filmPage(Film(imdbId: id, title: title, posterUrl: posterUrl)),
      ),
    );
    // It may have been marked watched there.
    if (mounted) await _load();
  }

  void _openUser(SocialUser user) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(userId: user.id),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final challenge = _gone ? null : _challenge;
    final menu = challenge != null && (challenge.isMine || challenge.joined)
        ? IconButton(
            key: const Key('challenge-menu'),
            tooltip: l10n.challengeMenu,
            onPressed: () => _openMenu(challenge),
            icon: Icon(BootstrapIcons.three_dots_vertical,
                size: 22, color: HomeLook.ink),
          )
        : const SizedBox.square(dimension: 44);
    return Scaffold(
      backgroundColor: HomeLook.background,
      appBar: wide
          ? null
          : AppBar(
              backgroundColor: HomeLook.background,
              surfaceTintColor: Colors.transparent,
              actions: [menu, const SizedBox(width: 4)],
            ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, wide ? 16 : 4, 20, 56),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide) ...[
                  PageBar(
                    back: const PageBack(key: ValueKey('challenge-back')),
                    actions: [
                      if (challenge != null &&
                          (challenge.isMine || challenge.joined))
                        PageMenu(
                          key: const Key('challenge-menu'),
                          label: l10n.challengeMenu,
                          onTap: () => _openMenu(challenge),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (_gone)
                  CalmEmpty(text: l10n.linkGone)
                else if (_failed)
                  CalmEmpty(
                    text: l10n.challengeLoadFailed,
                    action: l10n.homeSectionErrorRetry,
                    onAction: _load,
                  )
                else if (challenge == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: ShimmerLoading(LoadingShape.page),
                  )
                else
                  _content(l10n, challenge, wide: wide),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    AppLocalizations l10n,
    WatchChallenge challenge, {
    required bool wide,
  }) {
    final films = Column(
      key: const ValueKey('tour-films'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.challengeFilms),
        PosterWall(
          films: [
            for (final film in challenge.films)
              WallFilm(
                id: film.filmId,
                title: film.title,
                posterUrl: film.posterUrl,
              ),
          ],
          onOpen: (film) => _openFilm(film.id, film.title, film.posterUrl),
          cornerOf: (film) => _check(l10n, challenge, film),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (challenge.challengedBy case final friend?
              when !challenge.completed) ...[
            _dared(l10n, friend),
            const SizedBox(height: 24),
          ],
          _header(l10n, challenge, wide: wide),
          const SizedBox(height: 32),
          if (_canNarrow) ...[
            CalmTabs<bool>(
              values: const [true, false],
              selected: _friendsOnly,
              label: (friends) =>
                  friends ? l10n.challengeFriends : l10n.privacyEveryone,
              keyOf: (friends) => friends ? 'race-friends' : 'race-everyone',
              onSelected: (friends) => setState(() => _friendsOnly = friends),
            ),
            const SizedBox(height: 14),
          ],
          KeyedSubtree(
            key: const ValueKey('tour-track'),
            child: ChallengeTrack(
              total: challenge.total,
              watched: challenge.watched,
              members: _canNarrow && _friendsOnly
                  ? [
                      for (final member in _members)
                        if (member.isFriend || member.isMe) member,
                    ]
                  : _members,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            [
              l10n.challengeProgress(challenge.watched, challenge.total),
              if (challenge.participants > 0)
                l10n.challengesJoinedCount(challenge.participants),
            ].join(', '),
            style: HomeLook.text(15, color: HomeLook.muted),
          ),
          const SizedBox(height: 40),
          if (constraints.maxWidth >= 860)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: films),
                const SizedBox(width: 56),
                SizedBox(width: 300, child: _people(l10n, challenge)),
              ],
            )
          else ...[
            films,
            const SizedBox(height: 40),
            _people(l10n, challenge),
          ],
        ],
      ),
    );
  }

  /// Who sent it, and the way to stop the reminders.
  Widget _dared(AppLocalizations l10n, SocialUser friend) => Container(
        key: const ValueKey('challenge-from'),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color: HomeLook.accent.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            TakeAvatar(name: friend.username, url: friend.avatarUrl, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(l10n.challengeFrom(friend.username),
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink)),
            ),
            CalmPill(
              key: const ValueKey('challenge-no-reminders'),
              text: l10n.challengeNoReminders,
              onTap: _busy
                  ? null
                  : () async {
                      final done = await _try(
                          () => _repository.decline(widget.challengeKey));
                      if (done && mounted) await _load();
                    },
            ),
          ],
        ),
      );

  Widget _header(
    AppLocalizations l10n,
    WatchChallenge challenge, {
    required bool wide,
  }) {
    final name = challengeName(l10n, challenge);
    final owner = challenge.owner;
    // What its maker wrote; the app's own say it all in their name.
    final about = challenge.description;
    final next = challenge.nextFilm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 18,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                name,
                style: HomeLook.text(
                  wide
                      ? (name.length > 28 ? 24 : 32)
                      : (name.length > 24 ? 20 : 24),
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.08,
                  tracking: -.035,
                ),
              ),
            ),
            // As high as the title's own line.
            if (!challenge.joined)
              CalmPill(
                key: const Key('challenge-join'),
                text: l10n.challengeJoin,
                tone: CalmPillTone.accent,
                height: wide ? 38 : 36,
                onTap: _busy ? null : _join,
              ),
          ],
        ),
        if (owner != null) const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (owner != null)
              CalmTap(
                key: const Key('challenge-owner'),
                onTap: () => _openUser(owner),
                radius: 10,
                builder: (context, hovered) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChallengeFace(user: owner, size: 32),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.listBy(owner.username),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15,
                                weight: FontWeight.w500, color: HomeLook.ink)
                            .copyWith(
                                decoration:
                                    hovered ? TextDecoration.underline : null),
                      ),
                    ),
                  ],
                ),
              ),
            if (owner != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    challenge.isPrivate
                        ? BootstrapIcons.lock_fill
                        : BootstrapIcons.globe2,
                    size: 14,
                    color: HomeLook.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    challenge.isPrivate
                        ? l10n.challengePrivate
                        : l10n.challengePublic,
                    style: HomeLook.text(15, color: HomeLook.muted),
                  ),
                ],
              ),
          ],
        ),
        if (about.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(about,
                style: HomeLook.text(17, color: HomeLook.body, height: 1.5)),
          ),
        ],
        if (challenge.isMine || (challenge.joined && next != null)) ...[
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (challenge.joined && next != null)
                CalmPill(
                  key: const Key('challenge-continue'),
                  text: l10n.challengesContinueWith(next.title),
                  tone: CalmPillTone.accent,
                  onTap: () =>
                      _openFilm(next.filmId, next.title, next.posterUrl),
                ),
              // Its maker fills it with friends.
              if (challenge.isMine)
                CalmPill(
                  key: const Key('challenge-share'),
                  icon: BootstrapIcons.person_plus,
                  text: l10n.challengeInvite,
                  tone: CalmPillTone.soft,
                  onTap: () => _share(challenge),
                ),
            ],
          ),
        ],
        if (!challenge.joined) ...[
          const SizedBox(height: 10),
          Text(l10n.challengeJoinNote,
              style: HomeLook.text(15, color: HomeLook.muted, height: 1.4)),
        ],
      ],
    );
  }

  Widget _check(
      AppLocalizations l10n, WatchChallenge challenge, WallFilm film) {
    final watched =
        challenge.films.any((f) => f.filmId == film.id && f.watched);
    final label = watched
        ? l10n.challengeUnmark(film.title)
        : l10n.challengeMark(film.title);
    return CalmTap(
      key: ValueKey('challenge-check-${film.id}'),
      onTap: () => _toggle(film.id),
      radius: 22,
      label: label,
      tooltip: label,
      selected: watched,
      builder: (context, hovered) => SizedBox.square(
        dimension: 44,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: watched
                  ? HomeLook.accent
                  : Color(hovered ? 0xE6000000 : 0x99000000),
              border: Border.all(
                color: watched ? HomeLook.onAccent : Colors.white,
                width: 1.5,
              ),
            ),
            child: Icon(
              BootstrapIcons.check_lg,
              size: 15,
              color: watched
                  ? HomeLook.onAccent
                  : Colors.white.withValues(alpha: hovered ? 1 : .55),
            ),
          ),
        ),
      ),
    );
  }

  /// Who takes part, furthest first, and what they did.
  Widget _people(AppLocalizations l10n, WatchChallenge challenge) {
    int of(ChallengeMember m) => m.isMe ? challenge.watched : m.watched;
    final members = [..._members]..sort((a, b) => of(b).compareTo(of(a)));
    final friends = [
      for (final member in members)
        if (member.isFriend) member,
    ];
    final others = [
      for (final member in members)
        if (!member.isFriend) member,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.challengeFriends),
        if (friends.isEmpty) ...[
          Text(l10n.challengeNoFriends,
              style: HomeLook.text(15, color: HomeLook.muted, height: 1.45)),
          // A private one is its maker's to pass on.
          if (challenge.isMine || !challenge.isPrivate) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CalmPill(
                key: const Key('challenge-ask-friends'),
                icon: BootstrapIcons.trophy,
                text: l10n.challengeFriend,
                tone: CalmPillTone.soft,
                onTap: () => _share(challenge),
              ),
            ),
          ],
        ] else
          for (final member in friends)
            _member(l10n, member, of(member), challenge.total),
        const SizedBox(height: 32),
        if (others.isNotEmpty) ...[
          FilmHeading(l10n.challengePeople),
          for (final member in others.take(10))
            _member(l10n, member, of(member), challenge.total),
          const SizedBox(height: 32),
        ],
        FilmHeading(l10n.challengeActivity),
        if (_activity.isEmpty)
          Text(l10n.challengeActivityEmpty,
              style: HomeLook.text(15, color: HomeLook.muted, height: 1.45))
        else
          ChallengeActivity(
            events: _activity.take(20).toList(),
            onOpen: (event) => _openUser(event.user),
          ),
      ],
    );
  }

  /// Someone in it, and how far they are.
  Widget _member(AppLocalizations l10n, ChallengeMember member, int watched,
          int total) =>
      CalmTap(
        key: ValueKey('challenge-member-${member.user.id}'),
        onTap: () => _openUser(member.user),
        radius: 10,
        builder: (context, hovered) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              ChallengeFace(user: member.user, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  member.isMe ? l10n.challengeYou : member.user.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$watched/$total',
                style: HomeLook.text(15,
                    weight: FontWeight.w500,
                    color: watched == total ? HomeLook.accent : HomeLook.muted),
              ),
            ],
          ),
        ),
      );
}
