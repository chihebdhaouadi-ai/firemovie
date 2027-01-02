import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/routing/app_address.dart';
import '../../../../core/routing/linked_pages.dart';
import '../../../../core/show_spoilers.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show openOverview;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../data/friend_activity.dart';
import '../../data/profile_repository.dart';
import 'day_calendar.dart';
import 'profile_loading.dart';
import '../../../../core/widgets/ios_glass.dart';

/// A friend's days with films on a calendar: what they watched, wrote and
/// liked. On your own profile, what your friends see.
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
  /// The newest things, to know where the calendar opens.
  ActivityPage? _first;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final page = await widget.repository.fetchActivity(widget.userId);
      if (mounted) setState(() => _first = page);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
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
    final done = _done(first.items);
    if (done.isEmpty && first.next == null) {
      return CalmEmpty(
        text: widget.isOwn
            ? l10n.activityEmptyOwn
            : l10n.activityEmpty(widget.username),
      );
    }
    return ValueListenableBuilder<bool>(
      valueListenable: ShowSpoilers.current,
      builder: (context, showSpoilers, _) => Column(
        key: const ValueKey('friend-activity'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.isOwn)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                children: [
                  Icon(BootstrapIcons.people, size: 16, color: HomeLook.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.activityOwnNote,
                        style: HomeLook.text(15, color: HomeLook.muted)),
                  ),
                ],
              ),
            ),
          DayCalendar(
            latest: (done.isEmpty ? first.items : done).first.at,
            earliest: first.next == null ? done.last.at : null,
            load: (month) =>
                widget.repository.fetchActivityMonth(widget.userId, month),
            day: (context, day) => _DayStory(
              day: day,
              userId: widget.userId,
              repository: widget.repository,
              showSpoilers: showSpoilers,
            ),
          ),
        ],
      ),
    );
  }
}

/// Without the films only put aside for later: those are in Collections.
List<ActivityItem> _done(List<ActivityItem> items) => [
      for (final item in items)
        if (item.kind != ActivityKind.watchlist) item,
    ];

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
          final days = activityDays(_done(answer.data ?? const []));
          if (days.isEmpty) return CalmEmpty(text: l10n.calendarNothing);
          return CalmReveal(
            child: _Day(
              day: days.first,
              personId: widget.userId,
              showSpoilers: widget.showSpoilers,
            ),
          );
        },
      );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.personId,
    required this.showSpoilers,
  });

  final ActivityDay day;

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
            style: HomeLook.text(15, color: HomeLook.muted, height: 1.4));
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
          runSpacing: 18,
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
      width: 76,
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
            const SizedBox(height: 6),
            Text(film.displayTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(12,
                    weight: FontWeight.w500, color: HomeLook.ink, height: 1.3)),
            if (feeling != null)
              Text(reactionLabel(l10n, feeling),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      HomeLook.text(12, color: HomeLook.muted, height: 1.45)),
            if (item.seen)
              Text(l10n.activitySeenToo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(12,
                      weight: FontWeight.w500,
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
                        muted: said.isNotEmpty,
                        // In the glass look the card lights up instead.
                        underline: hovered && !isGlassLook(context),
                        lines: 2),
                ],
                if (about.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15, color: HomeLook.muted)),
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
        style: HomeLook.text(muted ? 15 : 17,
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
                style: HomeLook.text(15,
                    weight: FontWeight.w500,
                    color: HomeLook.muted,
                    height: 1.4)),
          ),
        ],
      );
}
