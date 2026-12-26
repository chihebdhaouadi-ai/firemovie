import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/routing/app_address.dart';
import '../../../../core/routing/linked_pages.dart';
import '../../../../core/show_spoilers.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show openOverview;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../data/friend_activity.dart';
import '../../data/profile_repository.dart';
import 'day_calendar.dart';
import 'profile_loading.dart';

/// A friend's days with films: what they watched, wrote and liked, with the
/// films you both know on top. On your own profile, what your friends see.
class FriendActivity extends StatefulWidget {
  const FriendActivity({
    super.key,
    required this.userId,
    required this.username,
    required this.repository,
    this.isOwn = false,
  });

  final int userId;
  final String username;
  final ProfileRepository repository;
  final bool isOwn;

  @override
  State<FriendActivity> createState() => _FriendActivityState();
}

class _FriendActivityState extends State<FriendActivity> {
  ActivityPage? _first;
  List<ActivityItem> _items = const [];
  String? _next;
  bool _loading = false;
  bool _failed = false;
  bool _calendar = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// The first page, or the one after what is there.
  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page =
          await widget.repository.fetchActivity(widget.userId, before: _next);
      if (!mounted) return;
      setState(() {
        _first ??= page;
        _items = [..._items, ...page.items];
        _next = page.next;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = _first;
    if (first == null) {
      return _failed
          ? CalmEmpty(
              text: l10n.homeSectionErrorTitle,
              action: l10n.profileRetry,
              onAction: _load,
            )
          : const ProfileLoading();
    }
    if (_items.isEmpty) {
      return CalmEmpty(
        text: widget.isOwn
            ? l10n.activityEmptyOwn
            : l10n.activityEmpty(widget.username),
      );
    }
    final days = activityDays(_items);
    return ValueListenableBuilder<bool>(
      valueListenable: ShowSpoilers.current,
      builder: (context, showSpoilers, _) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          return Column(
            key: const ValueKey('friend-activity'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    if (widget.isOwn) ...[
                      Icon(BootstrapIcons.people,
                          size: 16, color: HomeLook.muted),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: widget.isOwn
                          ? Text(l10n.activityOwnNote,
                              style: HomeLook.text(15, color: HomeLook.muted))
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 12),
                    CalendarSwitch(
                      calendar: _calendar,
                      onChanged: (value) => setState(() => _calendar = value),
                    ),
                  ],
                ),
              ),
              if (_calendar)
                DayCalendar(
                  latest: _items.first.at,
                  earliest: _next == null ? _items.last.at : null,
                  load: (month) => widget.repository
                      .fetchActivityMonth(widget.userId, month),
                  day: (context, day) => _DayStory(
                    day: day,
                    userId: widget.userId,
                    repository: widget.repository,
                    showSpoilers: showSpoilers,
                  ),
                ),
              if (!_calendar &&
                  !widget.isOwn &&
                  first.sharedFilms.isNotEmpty) ...[
                FilmHeading(l10n.activityShared(first.sharedCount)),
                _SharedFilms(films: first.sharedFilms),
                const SizedBox(height: 40),
              ],
              if (!_calendar)
                for (final (i, day) in days.indexed) ...[
                  if (i > 0)
                    Divider(
                        height: wide ? 57 : 49,
                        thickness: 1,
                        color: HomeLook.line),
                  _Day(
                    day: day,
                    wide: wide,
                    personId: widget.userId,
                    showSpoilers: showSpoilers,
                  ),
                ],
              if (!_calendar && _next != null)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Center(
                    child: CalmPill(
                      key: const ValueKey('activity-older'),
                      text: _failed ? l10n.profileRetry : l10n.activityOlder,
                      tone: CalmPillTone.soft,
                      onTap: _loading ? null : _load,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// All of one day, asked for when the calendar opens it.
class _DayStory extends StatefulWidget {
  const _DayStory({
    required this.day,
    required this.userId,
    required this.repository,
    required this.showSpoilers,
  });

  final DateTime day;
  final int userId;
  final ProfileRepository repository;
  final bool showSpoilers;

  @override
  State<_DayStory> createState() => _DayStoryState();
}

class _DayStoryState extends State<_DayStory> {
  late Future<List<ActivityItem>> _items = _ask();

  Future<List<ActivityItem>> _ask() =>
      widget.repository.fetchActivityDay(widget.userId, widget.day);

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _items,
        builder: (context, answer) {
          final l10n = context.l10n;
          if (answer.connectionState != ConnectionState.done) {
            return const ProfileLoading();
          }
          if (answer.hasError) {
            return CalmEmpty(
              text: l10n.homeSectionErrorTitle,
              action: l10n.profileRetry,
              onAction: () => setState(() => _items = _ask()),
            );
          }
          final days = activityDays(answer.data ?? const []);
          if (days.isEmpty) return CalmEmpty(text: l10n.calendarNothing);
          return CalmReveal(
            child: _Day(
              day: days.first,
              wide: false,
              personId: widget.userId,
              showSpoilers: widget.showSpoilers,
            ),
          );
        },
      );
}

/// The films two friends have in common, laid over each other like tickets
/// kept from evenings out.
class _SharedFilms extends StatelessWidget {
  const _SharedFilms({required this.films});

  final List<Film> films;

  static const _height = 150.0;
  static const _width = _height * 2 / 3;

  /// Enough of each cover to know the film and to hit it.
  static const _leastShown = 52.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final room = constraints.maxWidth - _width;
          final count =
              math.min(films.length, 1 + (room / _leastShown).floor());
          final step =
              count < 2 ? 0.0 : math.min(_width + 12, room / (count - 1));
          return SizedBox(
            height: _height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (i, film) in films.take(count).indexed)
                  PositionedDirectional(
                    start: i * step,
                    top: 0,
                    width: _width,
                    height: _height,
                    child: CalmTap(
                      key: ValueKey('shared-${film.imdbId}'),
                      onTap: () => openOverview(context, film),
                      radius: 10,
                      label: film.displayTitle,
                      builder: (context, hovered) => CalmLift(
                        lifted: hovered,
                        // The page's colour round each keeps them apart.
                        child: Container(
                          decoration: BoxDecoration(
                            color: HomeLook.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(2),
                          child: CalmPoster(
                            title: film.displayTitle,
                            url: film.posterUrl,
                            radius: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.wide,
    required this.personId,
    required this.showSpoilers,
  });

  final ActivityDay day;
  final bool wide;

  /// Whose activity this is.
  final int personId;
  final bool showSpoilers;

  @override
  Widget build(BuildContext context) {
    final (name, date) = dayName(context, day.day);
    final title = Semantics(
      header: true,
      child: Text(name,
          style: HomeLook.text(17,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.3,
              tracking: -.01)),
    );
    final under = date == null
        ? null
        : Text(date,
            style: HomeLook.text(14, color: HomeLook.muted, height: 1.4));
    final groups = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, group) in day.groups.indexed) ...[
          if (i > 0) const SizedBox(height: 22),
          if (group.first.kind.isFilm)
            _Films(items: group)
          else
            // The film's cover stays near the words about it.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _Words(
                  item: group.first,
                  personId: personId,
                  showSpoilers: showSpoilers,
                ),
              ),
            ),
        ],
      ],
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 168,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, if (under != null) under],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(child: groups),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [title, if (under != null) under],
        ),
        const SizedBox(height: 16),
        groups,
      ],
    );
  }
}

/// Films watched, wanted or loved most on one day.
class _Films extends StatelessWidget {
  const _Films({required this.items});

  final List<ActivityItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, label) = switch (items.first.kind) {
      ActivityKind.watchlist => (
          BootstrapIcons.bookmark,
          l10n.activityWatchlist
        ),
      ActivityKind.topFive => (BootstrapIcons.trophy, l10n.activityTopFive),
      _ => (BootstrapIcons.eye, l10n.activityWatched(items.length)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Action(icon: icon, text: label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 16,
          children: [
            for (final item in items)
              if (item.film case final film?) _film(context, item, film),
          ],
        ),
      ],
    );
  }

  Widget _film(BuildContext context, ActivityItem item, Film film) {
    final l10n = context.l10n;
    final feeling = item.feelings.firstOrNull;
    return SizedBox(
      width: 100,
      child: CalmTap(
        key: ValueKey('activity-${item.kind.apiValue}-${item.id}'),
        onTap: () => openOverview(context, film),
        radius: 8,
        label: [
          film.displayTitle,
          for (final feeling in item.feelings) reactionLabel(l10n, feeling),
          if (item.seen) l10n.activitySeenToo,
        ].join(', '),
        builder: (context, hovered) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: CalmLift(
                lifted: hovered,
                child: CalmPoster(
                    title: film.displayTitle, url: film.posterUrl, radius: 8),
              ),
            ),
            const SizedBox(height: 8),
            Text(film.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(14,
                    weight: FontWeight.w600, color: HomeLook.ink, height: 1.3)),
            if (feeling != null)
              Text(reactionLabel(l10n, feeling),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      HomeLook.text(13, color: HomeLook.muted, height: 1.45)),
            if (item.seen)
              Text(l10n.activitySeenToo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(13,
                      weight: FontWeight.w600,
                      color: HomeLook.accent,
                      height: 1.45)),
          ],
        ),
      ),
    );
  }
}

/// Something written, answered or liked: what they did, then the words.
class _Words extends StatelessWidget {
  const _Words({
    required this.item,
    required this.personId,
    required this.showSpoilers,
  });

  final ActivityItem item;
  final int personId;
  final bool showSpoilers;

  (IconData, String) _action(AppLocalizations l10n, ActivitySubject subject) {
    String whose(String mine, String own, String Function(String) theirs) =>
        // First, as on your own profile their post is yours as well.
        subject.ownerId == personId
            ? own
            : subject.isMine
                ? mine
                : theirs(subject.owner);
    return switch (item.kind) {
      ActivityKind.comment => (
          BootstrapIcons.chat,
          whose(l10n.activityRepliedYours, l10n.activityRepliedOwn,
              l10n.activityReplied),
        ),
      ActivityKind.like => (
          BootstrapIcons.heart,
          whose(l10n.activityLikedYours, '', l10n.activityLiked),
        ),
      ActivityKind.list => (BootstrapIcons.collection, l10n.activityListMade),
      ActivityKind.listComment => (
          BootstrapIcons.chat,
          whose(l10n.activityListRepliedYours, l10n.activityListRepliedOwn,
              l10n.activityListReplied),
        ),
      ActivityKind.listLike => (
          BootstrapIcons.heart,
          whose(l10n.activityListLikedYours, '', l10n.activityListLiked),
        ),
      _ => (BootstrapIcons.pencil, l10n.activityPosted),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final post = item.post;
    final subject = post ?? item.list;
    if (subject == null) return const SizedBox.shrink();
    final (icon, action) = _action(l10n, subject);
    final covered = subject.spoiler && !subject.isMine && !showSpoilers;
    final title = subject.title.trim();
    final body = subject.body.trim();
    final name = title.isNotEmpty ? title : body;
    final said = item.text.trim();
    final film = item.film;
    final about = post == null
        ? l10n.listFilmCount(subject.films)
        : [
            if (subject.about.isNotEmpty) subject.about,
            if (film != null) film.displayTitle,
          ].join(', ');
    return CalmTap(
      key: ValueKey('activity-${item.kind.apiValue}-${item.id}'),
      onTap: () => _open(context, subject, isPost: post != null),
      radius: 10,
      builder: (context, hovered) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Action(icon: icon, text: action),
                const SizedBox(height: 4),
                if (covered)
                  _line(l10n.spoilerAlert, muted: true)
                else ...[
                  // Their own words lead; what they answered comes after.
                  if (said.isNotEmpty) _line(said, lines: 4),
                  if (name.isNotEmpty)
                    _line(name,
                        muted: said.isNotEmpty, underline: hovered, lines: 2),
                ],
                if (about.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(14, color: HomeLook.muted)),
                  ),
              ],
            ),
          ),
          if (film != null) ...[
            const SizedBox(width: 16),
            SizedBox(
              width: 48,
              height: 72,
              child: CalmPoster(
                  title: film.displayTitle, url: film.posterUrl, radius: 6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _line(
    String text, {
    bool muted = false,
    bool underline = false,
    int lines = 1,
  }) =>
      Text(
        text,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        style: HomeLook.text(muted ? 15 : 16,
                weight: muted ? FontWeight.w400 : FontWeight.w600,
                color: muted ? HomeLook.muted : HomeLook.ink,
                height: 1.4)
            .copyWith(decoration: underline ? TextDecoration.underline : null),
      );

  void _open(BuildContext context, ActivitySubject subject,
      {required bool isPost}) {
    final page = pageForAddress(Uri.parse(
        isPost ? AppAddress.take(subject.id) : AppAddress.list(subject.id)));
    if (page == null) return;
    unawaited(Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => page)));
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(icon, size: 14, color: HomeLook.muted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: HomeLook.text(14,
                    weight: FontWeight.w500,
                    color: HomeLook.muted,
                    height: 1.4)),
          ),
        ],
      );
}
