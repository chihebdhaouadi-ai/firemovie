import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';

/// Something that happened, as the calendar shows it: when, and the cover of
/// the film it was about, if any.
typedef CalendarMark = ({DateTime at, String? posterUrl});

/// Switches between the list and the calendar.
class CalendarSwitch extends StatelessWidget {
  const CalendarSwitch({
    super.key,
    required this.calendar,
    required this.onChanged,
  });

  final bool calendar;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget choice(bool value, IconData icon, String label) => CalmPill(
          key: ValueKey(value ? 'view-calendar' : 'view-list'),
          icon: icon,
          label: label,
          tooltip: label,
          tone: calendar == value ? CalmPillTone.soft : CalmPillTone.plain,
          selected: calendar == value,
          height: 40,
          onTap: () => onChanged(value),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        choice(false, BootstrapIcons.list_ul, l10n.viewAsList),
        const SizedBox(width: 4),
        choice(true, BootstrapIcons.calendar3, l10n.viewAsCalendar),
      ],
    );
  }
}

/// The day in a word when it is near, and its date.
(String, String?) dayName(BuildContext context, DateTime day) {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toString();
  final now = DateTime.now();
  // By the calendar: a day with a clock change is not 24 hours long.
  final ago = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(day.year, day.month, day.day))
      .inDays;
  final date = day.year == now.year || ago < 7
      ? DateFormat.MMMMd(locale).format(day)
      : DateFormat.yMMMMd(locale).format(day);
  return switch (ago) {
    <= 0 => (l10n.activityToday, date),
    1 => (l10n.notificationsTimeYesterday, date),
    < 7 => (
        toBeginningOfSentenceCase(DateFormat.EEEE(locale).format(day)),
        date
      ),
    _ => (date, null),
  };
}

/// A month at a time, each day wearing the cover of a film from it. The
/// picked day's story stands beside it, or under it on phones.
class DayCalendar extends StatefulWidget {
  const DayCalendar({
    super.key,
    required this.latest,
    required this.load,
    required this.day,
    this.earliest,
  });

  /// The newest thing there is: its month opens first.
  final DateTime latest;

  /// The oldest, when known: no need to look before it.
  final DateTime? earliest;

  /// Everything in the month starting at the given day, newest first.
  final FutureOr<List<CalendarMark>> Function(DateTime month) load;

  /// What happened on a day.
  final Widget Function(BuildContext context, DateTime day) day;

  @override
  State<DayCalendar> createState() => _DayCalendarState();
}

class _DayCalendarState extends State<DayCalendar> {
  late DateTime _month = DateTime(widget.latest.year, widget.latest.month);
  final _known = <DateTime, Map<int, List<CalendarMark>>>{};
  int? _picked;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final month = _month;
    if (_failed) setState(() => _failed = false);
    if (!_known.containsKey(month)) {
      try {
        final answer = widget.load(month);
        // What is at hand shows with the first frame.
        final marks = answer is List<CalendarMark> ? answer : await answer;
        final days = <int, List<CalendarMark>>{};
        for (final mark in marks) {
          if (mark.at.year == month.year && mark.at.month == month.month) {
            days.putIfAbsent(mark.at.day, () => []).add(mark);
          }
        }
        _known[month] = days;
      } catch (_) {
        if (mounted && month == _month) setState(() => _failed = true);
        return;
      }
    }
    if (!mounted || month != _month) return;
    // The month's last busy day, so there is something to read at once.
    setState(() => _picked = _known[month]!.keys.fold<int?>(
        null, (last, day) => last == null || day > last ? day : last));
  }

  void _turn(int by) {
    setState(() {
      _month = DateTime(_month.year, _month.month + by);
      _picked = null;
    });
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final beside = constraints.maxWidth >= 820;
          final calendar = _calendar(context);
          final story = _story(context);
          if (beside) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 420, child: calendar),
                const SizedBox(width: 48),
                Expanded(child: story),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: calendar,
                ),
              ),
              const SizedBox(height: 28),
              story,
            ],
          );
        },
      );

  Widget _story(BuildContext context) {
    final l10n = context.l10n;
    if (_failed) {
      return CalmEmpty(
        text: l10n.homeSectionErrorTitle,
        action: l10n.profileRetry,
        onAction: _load,
      );
    }
    final days = _known[_month];
    if (days == null) return const SizedBox(height: 120);
    final picked = _picked;
    if (picked == null) return CalmEmpty(text: l10n.calendarNothing);
    final day = DateTime(_month.year, _month.month, picked);
    return KeyedSubtree(
      key: ValueKey('calendar-story-${day.month}-$picked'),
      child: widget.day(context, day),
    );
  }

  Widget _calendar(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final material = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final days = _known[_month] ?? const <int, List<CalendarMark>>{};
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final start = material.firstDayOfWeekIndex;
    // DateTime counts from Monday as 1, the localizations from Sunday as 0.
    final before = (DateTime(_month.year, _month.month).weekday - start) % 7;
    final weeks = ((before + count) / 7).ceil();
    final earliest = widget.earliest;
    final canBack = earliest == null ||
        _month.isAfter(DateTime(earliest.year, earliest.month));
    final canForward = _month.isBefore(DateTime(now.year, now.month));

    Widget cell(int index) {
      final day = index - before + 1;
      if (day < 1 || day > count) return const SizedBox.shrink();
      final date = DateTime(_month.year, _month.month, day);
      return _DayCell(
        date: date,
        marks: days[day] ?? const [],
        picked: _picked == day,
        today: date == DateTime(now.year, now.month, now.day),
        onTap: () => setState(() => _picked = day),
      );
    }

    return Column(
      key: const ValueKey('day-calendar'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  toBeginningOfSentenceCase(
                      DateFormat.yMMMM(locale).format(_month)),
                  style: HomeLook.text(18,
                      weight: FontWeight.w600, color: HomeLook.ink),
                ),
              ),
            ),
            CalmPill(
              key: const ValueKey('calendar-back'),
              icon: BootstrapIcons.chevron_left,
              label: material.previousMonthTooltip,
              tooltip: material.previousMonthTooltip,
              height: 40,
              onTap: canBack ? () => _turn(-1) : null,
            ),
            CalmPill(
              key: const ValueKey('calendar-forward'),
              icon: BootstrapIcons.chevron_right,
              label: material.nextMonthTooltip,
              tooltip: material.nextMonthTooltip,
              height: 40,
              onTap: canForward ? () => _turn(1) : null,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    material.narrowWeekdays[(start + i) % 7],
                    textAlign: TextAlign.center,
                    style: HomeLook.text(13, color: HomeLook.muted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: AspectRatio(
                        aspectRatio: .78, child: cell(week * 7 + i)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.marks,
    required this.picked,
    required this.today,
    required this.onTap,
  });

  final DateTime date;
  final List<CalendarMark> marks;
  final bool picked;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final number = NumberFormat.decimalPattern(locale).format(date.day);
    if (marks.isEmpty) {
      return Center(
        child: Text(number,
            style: HomeLook.text(14,
                weight: today ? FontWeight.w700 : FontWeight.w400,
                color: today ? HomeLook.accent : HomeLook.muted)),
      );
    }
    final poster = marks
        .map((mark) => mark.posterUrl)
        .where((url) => url != null && url.isNotEmpty)
        .firstOrNull;
    final onPicture = poster != null;
    return CalmTap(
      key: ValueKey('calendar-day-${date.day}'),
      onTap: onTap,
      radius: 8,
      selected: picked,
      label: '${DateFormat.MMMMd(locale).format(date)}, ${marks.length}',
      builder: (context, hovered) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(8),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: picked
              ? Border.all(color: HomeLook.accent, width: 3)
              : hovered
                  ? Border.all(color: HomeLook.muted, width: 2)
                  : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (poster != null) ...[
              CalmPoster(title: '', url: poster, radius: 0),
              // Keeps the numbers readable on any cover.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xB3000000), Color(0x26000000)],
                  ),
                ),
              ),
            ],
            PositionedDirectional(
              top: 4,
              start: 6,
              child: Text(number,
                  style: HomeLook.text(13,
                      weight: FontWeight.w700,
                      color: onPicture
                          ? Colors.white
                          : today
                              ? HomeLook.accent
                              : HomeLook.ink,
                      height: 1.2)),
            ),
            if (marks.length > 1)
              PositionedDirectional(
                bottom: 4,
                end: 4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: HomeLook.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                      NumberFormat.decimalPattern(locale).format(marks.length),
                      style: HomeLook.text(11,
                          weight: FontWeight.w700,
                          color: HomeLook.onAccent,
                          height: 1.3)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
