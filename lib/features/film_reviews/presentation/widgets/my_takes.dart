import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/composer_parts.dart';
import '../../data/review_repository.dart';
import '../../data/take_actions_repository.dart';
import '../../domain/take.dart';
import '../open_take.dart';
import 'people_takes.dart' show TakeMeta, TakeReplies;
import 'take_actions.dart';
import 'take_heart.dart';
import 'take_photo.dart';

/// What the viewer wrote about a film, the newest first, with what can still
/// be done about each: for a day the words can change, and always it can be
/// put away or deleted. What was put away folds up under the others.
class MyTakes extends StatefulWidget {
  const MyTakes({
    super.key,
    required this.takes,
    required this.film,
    required this.onChanged,
    required this.onReload,
    this.reviews,
    this.actions,
  });

  final List<Take> takes;
  final Film film;

  /// A take as it is after a change.
  final ValueChanged<Take> onChanged;

  /// One was deleted, or its own page was open and may have changed it.
  final VoidCallback onReload;
  final ReviewRepository? reviews;
  final TakeActionsRepository? actions;

  @override
  State<MyTakes> createState() => _MyTakesState();
}

class _MyTakesState extends State<MyTakes> {
  /// The archived ones are out.
  bool _archive = false;

  /// Counts down what is left of a take's first day.
  Timer? _minute;

  static int _newestFirst(Take a, Take b) {
    final (at, bt) = (a.createdAt, b.createdAt);
    final byTime = at == null || bt == null ? 0 : bt.compareTo(at);
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  }

  void _watchTheClock() {
    final counting = widget.takes
        .any((take) => take.editableUntil != null && take.isEditable);
    if (!counting) {
      _minute?.cancel();
      _minute = null;
    } else {
      _minute ??= Timer.periodic(
          const Duration(minutes: 1), (_) => setState(_watchTheClock));
    }
  }

  @override
  void initState() {
    super.initState();
    _watchTheClock();
  }

  @override
  void didUpdateWidget(MyTakes old) {
    super.didUpdateWidget(old);
    _watchTheClock();
  }

  @override
  void dispose() {
    _minute?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = [
      for (final take in widget.takes)
        if (!take.isArchived) take,
    ]..sort(_newestFirst);
    final archived = [
      for (final take in widget.takes)
        if (take.isArchived) take,
    ]..sort(_newestFirst);
    Widget row(Take take) => _MyTake(
          key: ValueKey('my-take-${take.id}'),
          take: take,
          film: widget.film,
          reviews: widget.reviews,
          actions: widget.actions,
          onChanged: widget.onChanged,
          onReload: widget.onReload,
        );
    return IosGrow(
      child: Column(
        key: const ValueKey('film-my-takes'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, take) in shown.indexed) ...[
            if (i > 0) const ComposerLine(above: 6, below: 12),
            row(take),
          ],
          if (archived.isNotEmpty) ...[
            if (shown.isNotEmpty) const ComposerLine(above: 6, below: 4),
            ArchiveLine(
              text: l10n.takesArchived(archived.length),
              open: _archive,
              onTap: () => setState(() => _archive = !_archive),
            ),
            if (_archive) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(l10n.takesArchivedNote,
                    style: HomeLook.text(13, color: HomeLook.muted)),
              ),
              for (final (i, take) in archived.indexed) ...[
                if (i > 0) const ComposerLine(above: 6, below: 12),
                row(take),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

/// How many takes were put away; opens them.
class ArchiveLine extends StatelessWidget {
  const ArchiveLine(
      {super.key, required this.text, required this.open, required this.onTap});

  final String text;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: CalmTap(
          key: const ValueKey('my-takes-archived'),
          onTap: onTap,
          radius: 8,
          selected: open,
          builder: (context, hovered) {
            final color = hovered ? HomeLook.ink : HomeLook.muted;
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(platformIcon(context, BootstrapIcons.archive),
                      size: 17, color: color),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(text,
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: color)),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: motionDuration(context, HomeLook.open),
                    child: Icon(
                        platformIcon(context, BootstrapIcons.chevron_down),
                        size: 13,
                        color: color),
                  ),
                ],
              ),
            );
          },
        ),
      );
}

/// One of the viewer's takes: when, the words, what it got back, and the three
/// things to do with it.
class _MyTake extends StatefulWidget {
  const _MyTake({
    super.key,
    required this.take,
    required this.film,
    required this.onChanged,
    required this.onReload,
    this.reviews,
    this.actions,
  });

  final Take take;
  final Film film;
  final ValueChanged<Take> onChanged;
  final VoidCallback onReload;
  final ReviewRepository? reviews;
  final TakeActionsRepository? actions;

  @override
  State<_MyTake> createState() => _MyTakeState();
}

class _MyTakeState extends State<_MyTake> {
  /// Something is being done about it.
  bool _busy = false;

  Future<void> _while(Future<void> Function() task) async {
    if (_busy) return;
    setState(() => _busy = true);
    await task();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _edit() => editTake(context,
      take: widget.take,
      film: widget.film,
      onEdited: widget.onChanged,
      actions: widget.actions);

  Future<void> _archive({required bool archived}) => archiveTake(context,
      take: widget.take,
      archived: archived,
      onChanged: widget.onChanged,
      actions: widget.actions);

  Future<void> _delete() async {
    if (await confirmDeleteTake(context,
        take: widget.take,
        film: widget.film,
        actions: widget.actions ?? ApiTakeActionsRepository())) {
      widget.onReload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final take = widget.take;
    final away = take.isArchived;
    final left = away ? null : takeEditLeft(l10n, take);
    final item = FeedItem(film: widget.film, take: take);
    Future<void> open({bool atReplies = false}) async {
      await openTakePage(context, item,
          reviews: widget.reviews, atReplies: atReplies);
      if (mounted) widget.onReload();
    }

    Widget pill(String key, IconData icon, String text, VoidCallback onTap,
            {required bool words}) =>
        CalmPill(
          key: ValueKey('my-take-$key-${take.id}'),
          icon: icon,
          text: words ? text : null,
          label: words ? null : text,
          tooltip: words ? null : text,
          tone: CalmPillTone.soft,
          height: 36,
          onTap: _busy ? null : onTap,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TakeMeta(take: take),
                  if (take.spoiler)
                    Text(l10n.composerSpoilers,
                        style: HomeLook.text(13, color: HomeLook.muted)),
                  if (left != null)
                    Text(left,
                        key: ValueKey('my-take-left-${take.id}'),
                        style: HomeLook.text(13, color: HomeLook.accent)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox.square(
              dimension: 32,
              child: TakeTopActions(
                key: ValueKey('people-take-menu-${take.id}'),
                take: take,
                film: widget.film,
                vertical: true,
                reviews: widget.reviews,
                actions: widget.actions,
                onEdited: widget.onChanged,
                onDeleted: widget.onReload,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (take.imageUrl case final url?) ...[
          TakePhoto(url: url),
          const SizedBox(height: 10),
        ],
        CalmTap(
          key: ValueKey('my-take-words-${take.id}'),
          onTap: () => unawaited(open()),
          radius: 8,
          sinks: false,
          builder: (context, _) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.reviewQuote(take.body.trim()),
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(17,
                  color: away ? HomeLook.muted : HomeLook.ink, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(builder: (context, constraints) {
          final words = constraints.maxWidth >= 480;
          return Row(
            children: [
              // Its heart stands under the words, not its touch area.
              Transform.translate(
                offset: Offset(
                    Directionality.of(context) == TextDirection.rtl ? 6 : -6,
                    0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TakeHeart(take: take, reviews: widget.reviews),
                    TakeReplies(
                        take: take,
                        onTap: () => unawaited(open(atReplies: true))),
                  ],
                ),
              ),
              const Spacer(),
              if (!away && take.isEditable) ...[
                pill('edit', BootstrapIcons.pencil, l10n.takeActionEdit,
                    () => unawaited(_while(_edit)),
                    words: words),
                const SizedBox(width: 8),
              ],
              // Not with a server that has no archive.
              if (take.archived != null) ...[
                pill(
                    'archive',
                    away
                        ? BootstrapIcons.arrow_counterclockwise
                        : BootstrapIcons.archive,
                    away ? l10n.takeActionUnarchive : l10n.takeActionArchive,
                    () => unawaited(_while(() => _archive(archived: !away))),
                    words: words),
                const SizedBox(width: 8),
              ],
              pill('delete', BootstrapIcons.trash, l10n.takeActionDelete,
                  () => unawaited(_while(_delete)),
                  words: words),
            ],
          );
        }),
      ],
    );
  }
}
