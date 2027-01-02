import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import 'widgets/collection_quotes.dart';
import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/glass_segments.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/movie.dart' show ServerFailure;
import '../../find/views/widgets/film/film_facts.dart'
    show FilmHeading, FilmPanel;
import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';
import '../../home/views/home_navigation.dart' show filmPage;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../find/views/widgets/film_ios_hero.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/calm/poster_fan.dart';
import '../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../data/challenge_repository.dart';
import 'challenge_editor_screen.dart';
import 'profile_screen.dart';
import 'widgets/challenge_card.dart';
import 'widgets/challenge_track.dart';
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
    this.home,
    this.social,
  });

  final String challengeKey;

  /// What is already known of it, shown while the rest loads.
  final WatchChallenge? initial;

  /// The real API when left out.
  final ChallengeRepository? repository;
  final HomeRepository? home;
  final SocialRepository? social;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

enum _Action { edit, delete, leave }

class _ChallengeScreenState extends State<ChallengeScreen> {
  /// The name has scrolled away, so the iPhone's bar shows it.
  final _named = ValueNotifier(false);

  late final ChallengeRepository _repository =
      widget.repository ?? ChallengeRepository();
  late final HomeRepository _home = widget.home ?? ApiHomeRepository();

  late WatchChallenge? _challenge = widget.initial;
  List<ChallengeMember> _members = const [];
  List<ChallengeEvent> _activity = const [];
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
  void dispose() {
    _named.dispose();
    super.dispose();
  }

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

  void _say(
    String message, {
    ToastKind kind = ToastKind.done,
    IconData? icon,
    ToastAction? action,
  }) {
    ScaffoldMessenger.of(context)
        .toast(message, kind: kind, icon: icon, action: action);
  }

  /// Runs [work] once at a time and says so when it fails.
  Future<bool> _try(Future<void> Function() work) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await work();
      return true;
    } catch (_) {
      if (mounted) {
        _say(context.l10n.challengeFailed, kind: ToastKind.failed);
      }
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
      _say(l10n.challengesMarkFailed, kind: ToastKind.failed);
      return;
    }
    _saving.remove(filmId);
    if (!mounted) return;
    final finished = watch && (_challenge?.completed ?? false);
    _say(
      finished
          ? l10n.challengeCompleted
          : watch
              ? l10n.challengesMarkedWatched(film.title)
              : l10n.challengesUnmarkedWatched(film.title),
      kind: watch ? ToastKind.done : ToastKind.removed,
      icon: finished ? BootstrapIcons.trophy : null,
      action: finished
          ? null
          : ToastAction(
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
    final wide = WindowSizeClass.of(context).hasSideNav || _glassWide;
    final challenge = _gone ? null : _challenge;
    final menu = challenge != null && (challenge.isMine || challenge.joined)
        ? IconButton(
            key: const Key('challenge-menu'),
            tooltip: l10n.challengeMenu,
            onPressed: () => _openMenu(challenge),
            icon: Icon(
                platformIcon(context, BootstrapIcons.three_dots_vertical),
                size: 22,
                color: HomeLook.ink),
          )
        : const SizedBox.square(dimension: 44);
    if (challenge != null && !_failed && isGlassPhone(context)) {
      return _iosPage(l10n, challenge);
    }
    final glass = _glassWide;
    return Scaffold(
      backgroundColor: HomeLook.background,
      appBar: wide
          ? null
          : AppBar(
              backgroundColor: HomeLook.background,
              surfaceTintColor: Colors.transparent,
              actions: [menu, const SizedBox(width: 4)],
            ),
      body: _under(
        art: challenge?.films.firstOrNull?.posterUrl,
        builder: (context, inset) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              20,
              (glass ? topOf(context, inset) : inset) + (wide ? 16 : 4),
              20,
              56),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PageWidth.page),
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
                    SizedBox(height: glass ? PageBar.gap : 12),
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
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ShimmerLoading(isGlassRoomy(context)
                          ? LoadingShape.hero
                          : LoadingShape.page),
                    )
                  else
                    _content(l10n, challenge, wide: wide),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Windows with a side panel in the glass look: it stands over the colours
  /// of its first film, with the first few held like cards.
  bool get _glassWide => isGlassRoomy(context);

  Widget _under({
    required String? art,
    required Widget Function(BuildContext context, double inset) builder,
  }) =>
      _glassWide
          ? UnderTopBar(art: art, artHeight: 680, builder: builder)
          : builder(context, 0);

  /// iPhone: its films across the top, fading into the race.
  Widget _iosPage(AppLocalizations l10n, WatchChallenge challenge) {
    final name = challengeName(l10n, challenge);
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: NotificationListener<ScrollNotification>(
        onNotification: (note) {
          if (note.metrics.axis == Axis.vertical) {
            _named.value = note.metrics.pixels > _iosArt * .8;
          }
          return false;
        },
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: 48 + MediaQuery.viewPaddingOf(context).bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _iosHero(l10n, challenge, name),
                  Padding(
                    // On the hero's own edges.
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: _content(l10n, challenge, wide: false),
                  ),
                ],
              ),
            ),
            IosPageBar(
              title: name,
              shown: _named,
              leading: GlassButton(
                key: const ValueKey('challenge-back'),
                icon: AppIcons.backFor(context),
                label: l10n.overviewBack,
                onTap: () => Navigator.maybePop(context),
              ),
              trailing: [
                if (challenge.isMine || challenge.joined)
                  GlassButton(
                    key: const Key('challenge-menu'),
                    icon: platformIcon(context, AppIcons.more),
                    label: l10n.challengeMenu,
                    onTap: () => _openMenu(challenge),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const _iosArt = 340.0;

  Widget _iosHero(
      AppLocalizations l10n, WatchChallenge challenge, String name) {
    final owner = challenge.owner;
    // Whole posters: two rows of three when there are enough films.
    final films = challenge.films;
    final rows = films.length >= 6 ? 2 : 1;
    final across = rows == 2 ? 3 : films.length.clamp(1, 2);
    return FilmIosHero(
      height: _iosArt,
      poster: ExcludeSemantics(
        child: Column(
          children: [
            for (var row = 0; row < rows; row++)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final film in films.skip(row * across).take(across))
                      Expanded(
                        child: CalmPoster(
                            title: film.title, url: film.posterUrl, radius: 0),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      // Join beside the title, or under a long one.
      title: Wrap(
        spacing: 14,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: HomeLook.text(
                name.length > 24 ? 22 : 28,
                weight: FontWeight.w600,
                color: HomeLook.ink,
                height: 1.1,
                tracking: -.035,
              ),
            ),
          ),
          if (!challenge.joined) _joinButton(l10n, height: 40),
        ],
      ),
      details: [
        if (CollectionLine.has(challenge))
          CollectionLine(challenge, size: 16, centered: true),
        if (owner != null)
          CalmTap(
            key: const Key('challenge-owner'),
            onTap: () => _openUser(owner),
            radius: 10,
            builder: (context, _) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChallengeFace(user: owner, size: 28),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.listBy(owner.username),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.ink),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    platformIcon(
                        context,
                        challenge.isPrivate
                            ? BootstrapIcons.lock_fill
                            : BootstrapIcons.globe2),
                    size: 16,
                    color: HomeLook.muted,
                    semanticLabel: challenge.isPrivate
                        ? l10n.challengePrivate
                        : l10n.challengePublic,
                  ),
                ],
              ),
            ),
          ),
      ],
      primary: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!challenge.joined)
            Text(l10n.challengeJoinNote,
                textAlign: TextAlign.center,
                style: HomeLook.text(13, color: HomeLook.muted, height: 1.4)),
          // Its maker fills it with friends.
          if (challenge.isMine) ...[
            if (!challenge.joined) const SizedBox(height: 14),
            CalmPill(
              key: const Key('challenge-share'),
              icon: BootstrapIcons.person_plus,
              text: l10n.challengeInvite,
              tone: challenge.joined ? CalmPillTone.ink : CalmPillTone.soft,
              height: 46,
              expand: true,
              onTap: () => _share(challenge),
            ),
          ],
        ],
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
          // The title and a line about it stand right over the race; the
          // iPhone has them on the films above.
          if (_glassWide && constraints.maxWidth >= 860) ...[
            Row(
              children: [
                Expanded(child: _header(l10n, challenge, wide: wide)),
                const SizedBox(width: 40),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: PosterFan(
                    films: [
                      for (final film in challenge.films.take(3))
                        WallFilm(
                          id: film.filmId,
                          title: film.title,
                          posterUrl: film.posterUrl,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 44),
          ] else if (!isGlassPhone(context)) ...[
            _header(l10n, challenge, wide: wide),
            const SizedBox(height: 24),
          ],
          _glassWide
              ? Container(
                  decoration: FilmPanel.look,
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                  child: _race(l10n, challenge),
                )
              : _race(l10n, challenge),
          SizedBox(height: _glassWide ? 52 : 40),
          if (constraints.maxWidth >= 860)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: films),
                SizedBox(width: _glassWide ? PageWidth.gap : 56),
                SizedBox(
                    width: _glassWide
                        ? math.min(PageWidth.side, constraints.maxWidth * .34)
                        : 300,
                    child: _people(l10n, challenge)),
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

  /// How far everyone is, and between whom to look.
  Widget _race(AppLocalizations l10n, WatchChallenge challenge) {
    final said = Text(
      [
        l10n.challengeProgress(challenge.watched, challenge.total),
        if (challenge.participants > 0)
          l10n.challengesJoinedCount(challenge.participants),
      ].join(', '),
      style: _glassWide
          ? HomeLook.text(18, weight: FontWeight.w600, color: HomeLook.ink)
          : HomeLook.text(15, color: HomeLook.muted),
    );
    String label(bool friends) =>
        friends ? l10n.challengeFriends : l10n.privacyEveryone;
    String keyOf(bool friends) => friends ? 'race-friends' : 'race-everyone';
    void choose(bool friends) => setState(() => _friendsOnly = friends);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_glassWide) ...[
          Row(
            children: [
              Expanded(child: said),
              if (_canNarrow)
                GlassSegments<bool>(
                  values: const [true, false],
                  selected: _friendsOnly,
                  label: label,
                  keyOf: keyOf,
                  onSelected: choose,
                ),
            ],
          ),
          const SizedBox(height: 16),
        ] else if (_canNarrow) ...[
          PageTabs<bool>(
            values: const [true, false],
            selected: _friendsOnly,
            label: label,
            keyOf: keyOf,
            onSelected: choose,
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
        if (!_glassWide) ...[const SizedBox(height: 10), said],
      ],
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

  /// Joins; beside the title in every collection.
  Widget _joinButton(AppLocalizations l10n, {required double height}) =>
      CalmPill(
        key: const Key('challenge-join'),
        text: l10n.challengeJoin,
        tone: isGlassLook(context) ? CalmPillTone.ink : CalmPillTone.accent,
        height: height,
        onTap: _busy ? null : _join,
      );

  Widget _header(
    AppLocalizations l10n,
    WatchChallenge challenge, {
    required bool wide,
  }) {
    final name = challengeName(l10n, challenge);
    final owner = challenge.owner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: _glassWide ? 24 : 18,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                name,
                style: HomeLook.text(
                  _glassWide
                      ? (name.length > 34
                          ? 38
                          : name.length > 18
                              ? 48
                              : 58)
                      : wide
                          ? (name.length > 28 ? 24 : 32)
                          : (name.length > 24 ? 20 : 24),
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.08,
                  tracking: -.035,
                ),
              ),
            ),
            // No higher than the title's own line.
            if (!challenge.joined)
              _joinButton(l10n,
                  height: _glassWide
                      ? 48
                      : wide
                          ? 38
                          : 36),
          ],
        ),
        if (CollectionLine.has(challenge)) ...[
          SizedBox(height: _glassWide ? 14 : 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: CollectionLine(challenge, size: _glassWide ? 20 : 16),
          ),
        ],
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
                            weight: FontWeight.w500,
                            color: hovered ? HomeLook.accent : HomeLook.ink),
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
                    platformIcon(
                        context,
                        challenge.isPrivate
                            ? BootstrapIcons.lock_fill
                            : BootstrapIcons.globe2),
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
        // Its maker fills it with friends.
        if (challenge.isMine) ...[
          const SizedBox(height: 20),
          CalmPill(
            key: const Key('challenge-share'),
            icon: BootstrapIcons.person_plus,
            text: l10n.challengeInvite,
            tone: _glassWide && challenge.joined
                ? CalmPillTone.ink
                : CalmPillTone.soft,
            height: _glassWide ? 48 : 44,
            onTap: () => _share(challenge),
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
          child: IosBurst(
            on: watched,
            color: HomeLook.accent,
            size: 84,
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
                platformIcon(context, BootstrapIcons.check_lg),
                size: 15,
                color: watched
                    ? HomeLook.onAccent
                    : Colors.white.withValues(alpha: hovered ? 1 : .55),
              ),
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
        _part(l10n.challengeFriends, [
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
            ..._together([
              for (final member in friends)
                _member(l10n, member, of(member), challenge.total),
            ]),
        ]),
        SizedBox(height: _glassWide ? 16 : 32),
        if (others.isNotEmpty) ...[
          _part(
            l10n.challengePeople,
            _together([
              for (final member in others.take(10))
                _member(l10n, member, of(member), challenge.total),
            ]),
          ),
          SizedBox(height: _glassWide ? 16 : 32),
        ],
        _part(l10n.challengeActivity, [
          if (_activity.isEmpty)
            Text(l10n.challengeActivityEmpty,
                style: HomeLook.text(15, color: HomeLook.muted, height: 1.45))
          else
            ChallengeActivity(
              events: _activity.take(20).toList(),
              onOpen: (event) => _openUser(event.user),
            ),
        ]),
      ],
    );
  }

  /// A titled part of the column beside the films: a card on wide windows.
  Widget _part(String title, List<Widget> children) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_glassWide) ...[
          FilmPanel.heading(title),
          const SizedBox(height: 10),
        ] else
          FilmHeading(title),
        ...children,
      ],
    );
    return _glassWide
        ? Container(
            decoration: FilmPanel.look,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
            child: column,
          )
        : column;
  }

  /// People as they stand on the page, or on one ground on iPhone.
  List<Widget> _together(List<Widget> people) =>
      isGlassPhone(context) ? [IosGroup(indent: 62, children: people)] : people;

  /// Someone in it, and how far they are.
  Widget _member(AppLocalizations l10n, ChallengeMember member, int watched,
          int total) =>
      CalmTap(
        key: ValueKey('challenge-member-${member.user.id}'),
        onTap: () => _openUser(member.user),
        radius: 10,
        builder: (context, hovered) => Padding(
          padding: isGlassPhone(context)
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
              : const EdgeInsets.symmetric(vertical: 6),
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
