import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/show_spoilers.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../home/views/widgets/calm/calm_posts.dart'
    show hasFilm, openPost, subjectName, topicIcon;
import '../../../home/views/widgets/take_summary_card.dart'
    show absoluteApiUrl, relativeTakeTime;
import '../../data/profile_stats.dart' show takeReactions;
import 'day_calendar.dart';

/// Someone's takes as a list, or by the day they were written.
class TakesByDay extends StatefulWidget {
  const TakesByDay({super.key, required this.items, required this.reviews});

  final List<FeedItem> items;
  final ReviewRepository reviews;

  @override
  State<TakesByDay> createState() => _TakesByDayState();
}

class _TakesByDayState extends State<TakesByDay> {
  bool _calendar = false;

  static DateTime? _at(FeedItem item) => item.take.createdAt?.toLocal();

  @override
  Widget build(BuildContext context) {
    final dated = [
      for (final item in widget.items)
        if (_at(item) != null) item,
    ]..sort((a, b) => _at(b)!.compareTo(_at(a)!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dated.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: CalendarSwitch(
              calendar: _calendar,
              onChanged: (value) => setState(() => _calendar = value),
            ),
          ),
        if (!_calendar || dated.isEmpty)
          ProfileTakes(items: widget.items, reviews: widget.reviews)
        else ...[
          const SizedBox(height: 16),
          DayCalendar(
            latest: _at(dated.first)!,
            earliest: _at(dated.last),
            load: (_) => [
              for (final item in dated)
                (
                  at: _at(item)!,
                  posterUrl: hasFilm(item) ? item.film.posterUrl : null,
                ),
            ],
            day: (context, day) => _story(context, dated, day),
          ),
        ],
      ],
    );
  }

  Widget _story(BuildContext context, List<FeedItem> dated, DateTime day) {
    final (name, date) = dayName(context, day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(name,
                  style: HomeLook.text(17,
                      weight: FontWeight.w600, color: HomeLook.ink)),
            ),
            if (date != null)
              Text(date, style: HomeLook.text(14, color: HomeLook.muted)),
          ],
        ),
        ProfileTakes(
          items: [
            for (final item in dated)
              if (DateUtils.isSameDay(_at(item), day)) item,
          ],
          reviews: widget.reviews,
        ),
      ],
    );
  }
}

/// Someone's takes and topics: their words, with the film they are about
/// beside them. Two columns with the room for them.
class ProfileTakes extends StatelessWidget {
  const ProfileTakes({
    super.key,
    required this.items,
    required this.reviews,
    this.showAuthor = false,
  });

  final List<FeedItem> items;
  final ReviewRepository reviews;

  /// Names the writer, where they are not all the same person's.
  final bool showAuthor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 760 ? 2 : 1;
          Widget row(int index) => _TakeRow(
                key: ValueKey('profile-take-${items[index].take.id}'),
                item: items[index],
                reviews: reviews,
                showAuthor: showAuthor,
              );
          // Read across, newest first.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) const SizedBox(width: 48),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = column; i < items.length; i += columns)
                        row(i),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      );
}

class _TakeRow extends StatelessWidget {
  const _TakeRow({
    super.key,
    required this.item,
    required this.reviews,
    required this.showAuthor,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final bool showAuthor;

  static const _posterWidth = 76.0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: ShowSpoilers.current,
        builder: (context, showSpoilers, _) =>
            _row(context, showSpoilers: showSpoilers),
      );

  Widget _row(BuildContext context, {required bool showSpoilers}) {
    final l10n = context.l10n;
    final take = item.take;
    final covered = take.spoiler && !take.isMine && !showSpoilers;
    final title = take.title.trim();
    final body = take.body.trim();
    final lead = covered
        ? l10n.spoilerAlert
        : title.isNotEmpty
            ? title
            : body;
    final more = covered || title.isEmpty ? '' : body;
    final subject = subjectName(item);
    final picture = [
      if (hasFilm(item)) item.film.posterUrl,
      absoluteApiUrl(take.person?.photoUrl),
      take.imageUrl,
    ].firstWhere((url) => url != null && url.isNotEmpty, orElse: () => null);
    final about = [
      if (subject.isNotEmpty) subject,
      if (showAuthor) l10n.listBy(take.authorName),
    ].join(', ');
    final hearts = takeReactions(take);
    return CalmTap(
      onTap: () => unawaited(openPost(context, item, reviews)),
      radius: 12,
      builder: (context, hovered) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _posterWidth,
              height: _posterWidth * 1.5,
              child: CalmLift(
                lifted: hovered,
                child: picture == null && subject.isEmpty
                    ? Container(
                        decoration: BoxDecoration(
                          color: HomeLook.soft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(topicIcon(take.tag),
                            size: 24, color: HomeLook.muted),
                      )
                    : CalmPoster(title: subject, url: picture, radius: 8),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lead,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(18,
                        weight: covered ? FontWeight.w500 : FontWeight.w600,
                        color: covered ? HomeLook.muted : HomeLook.ink,
                        height: 1.35,
                        tracking: -.01),
                  ),
                  if (more.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(more,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15, height: 1.45)),
                  ],
                  if (about.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(14,
                            weight: FontWeight.w500, color: HomeLook.muted)),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      if (hearts > 0)
                        _fact(BootstrapIcons.heart, '$hearts',
                            l10n.profileStatsReactionCount(hearts)),
                      if (take.commentCount > 0)
                        _fact(BootstrapIcons.chat, '${take.commentCount}',
                            l10n.homeReplies(take.commentCount)),
                      if (take.createdAt case final at?)
                        Text(relativeTakeTime(context, at),
                            style: HomeLook.text(13, color: HomeLook.muted)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fact(IconData icon, String count, String label) => Semantics(
        label: label,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: HomeLook.muted),
            const SizedBox(width: 5),
            Text(count, style: HomeLook.text(13, color: HomeLook.muted)),
          ],
        ),
      );
}
