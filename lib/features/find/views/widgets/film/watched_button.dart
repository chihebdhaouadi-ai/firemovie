import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/ios_icons.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/ios_motion.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/shimmer_loading.dart';
import '../../../../home/views/widgets/calm/calm_controls.dart';
import '../../../data/lists_repository.dart';

/// Marks a film as watched; on a watched film it opens what can be done about
/// that: see when it was, or take it off the list. Seeing it once more has a
/// button of its own ([RewatchButton]).
class WatchedButton extends StatefulWidget {
  const WatchedButton({
    super.key,
    required this.watched,
    required this.times,
    required this.expand,
    required this.onAdd,
    required this.onHistory,
    required this.onRemove,
    this.height = 44,
    this.builder,
  });

  final bool watched;
  final int times;
  final bool expand;

  /// As the buttons beside it.
  final double height;

  /// Null while the list is being saved.
  final VoidCallback? onAdd;
  final VoidCallback onHistory;
  final VoidCallback onRemove;

  /// Draws the button, for pages whose buttons are not pills.
  final Widget Function(BuildContext context, VoidCallback? onTap)? builder;

  @override
  State<WatchedButton> createState() => _WatchedButtonState();
}

class _WatchedButtonState extends State<WatchedButton> {
  final _menu = MenuController();

  void _toggleMenu() => _menu.isOpen ? _menu.close() : _menu.open();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final watched = widget.watched;
    final onAdd = widget.onAdd;
    final onTap = onAdd == null
        ? null
        : watched
            ? _toggleMenu
            : onAdd;
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, 8),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(HomeLook.raised),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: HomeLook.line),
          ),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      ),
      menuChildren: [
        _item('history', BootstrapIcons.clock_history, l10n.filmWatchHistory,
            widget.onHistory),
        _item('remove', BootstrapIcons.x_lg, l10n.filmRemoveWatched,
            widget.onRemove),
      ],
      child: widget.builder?.call(context, onTap) ??
          CalmPill(
            key: const ValueKey('film-watched'),
            icon: watched ? BootstrapIcons.eye_fill : BootstrapIcons.eye,
            text: watched && widget.times > 1
                ? '${l10n.homeWatchedTitle} · ${widget.times}×'
                : l10n.homeWatchedTitle,
            tone: watched ? CalmPillTone.accent : CalmPillTone.soft,
            selected: watched,
            height: widget.height,
            expand: widget.expand,
            onTap: onTap,
          ),
    );
  }

  Widget _item(String key, IconData icon, String text, VoidCallback onTap) =>
      MenuItemButton(
        key: ValueKey('film-watched-$key'),
        onPressed: onTap,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(220, 44)),
          padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 14)),
          overlayColor:
              WidgetStatePropertyAll(HomeLook.ink.withValues(alpha: .07)),
          shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
        leadingIcon: Icon(icon, size: 17, color: HomeLook.ink),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(text,
              style: HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.ink)),
        ),
      );
}

/// Logs that the film was seen once more. It stands right under Watched and is
/// as wide; its arrows go round once for each time.
class RewatchButton extends StatefulWidget {
  const RewatchButton({
    super.key,
    required this.times,
    required this.onTap,
    this.height = 38,
    this.fresh = false,
  });

  /// How often the film was seen.
  final int times;

  /// Null while one is being saved.
  final VoidCallback? onTap;
  final double height;

  /// Lit up, the first time it is there at all.
  final bool fresh;

  @override
  State<RewatchButton> createState() => _RewatchButtonState();
}

class _RewatchButtonState extends State<RewatchButton> {
  int _turns = 0;

  @override
  void didUpdateWidget(RewatchButton old) {
    super.didUpdateWidget(old);
    if (widget.times > old.times) _turns++;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = widget.fresh ? HomeLook.accent : HomeLook.ink;
    return CalmTap(
      onTap: widget.onTap,
      radius: widget.height / 2,
      label: l10n.filmLogRewatch,
      tooltip: l10n.filmLogRewatch,
      builder: (context, hovered) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        constraints: BoxConstraints(minHeight: widget.height),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: widget.fresh
              ? HomeLook.accent.withValues(alpha: hovered ? .28 : .2)
              : hovered
                  ? HomeLook.fillHover
                  : HomeLook.fill,
          borderRadius: BorderRadius.circular(widget.height / 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedRotation(
              turns: _turns.toDouble(),
              duration:
                  motionDuration(context, const Duration(milliseconds: 620)),
              curve: IosMotion.smooth,
              child: Icon(platformIcon(context, BootstrapIcons.arrow_repeat),
                  size: 16, color: color),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.filmRewatch,
                  maxLines: 1,
                  style:
                      HomeLook.text(14, weight: FontWeight.w500, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A line about the film on the watched list.
class WatchedNote extends StatelessWidget {
  const WatchedNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => CalmReveal(
        child: Text(
          text,
          key: const ValueKey('film-watched-note'),
          style: HomeLook.text(13, color: HomeLook.muted),
        ),
      );
}

/// Each time the film was watched, the last one first.
Future<void> showWatchHistory(
  BuildContext context, {
  required Future<WatchLog> Function() load,
}) =>
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: HomeLook.card,
      constraints: const BoxConstraints(maxWidth: 420),
      builder: (_) => _WatchHistory(load: load),
    );

class _WatchHistory extends StatefulWidget {
  const _WatchHistory({required this.load});

  final Future<WatchLog> Function() load;

  @override
  State<_WatchHistory> createState() => _WatchHistoryState();
}

class _WatchHistoryState extends State<_WatchHistory> {
  late Future<WatchLog> _log = widget.load();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Semantics(
              header: true,
              child: Text(l10n.filmWatchHistory, style: HomeLook.heading),
            ),
          ),
          Flexible(
            child: FutureBuilder(
              future: _log,
              builder: (context, answer) {
                if (answer.hasError) {
                  return CalmEmpty(
                    text: l10n.homeSectionErrorTitle,
                    action: l10n.homeSectionErrorRetry,
                    onAction: () => setState(() {
                      _log = widget.load();
                    }),
                  );
                }
                final dates = answer.data?.dates;
                if (dates == null) {
                  return const ShimmerLoading(LoadingShape.rows, count: 2);
                }
                return ListView.builder(
                  key: const ValueKey('film-watch-history'),
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  itemCount: dates.length,
                  itemBuilder: (context, i) =>
                      _row(context, dates[i], first: i == dates.length - 1),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, DateTime at, {required bool first}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(first ? BootstrapIcons.eye : BootstrapIcons.arrow_repeat,
                size: 17, color: HomeLook.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                first ? context.l10n.filmFirstWatch : context.l10n.filmRewatch,
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.ink),
              ),
            ),
            const SizedBox(width: 12),
            Text(MaterialLocalizations.of(context).formatShortDate(at),
                style: HomeLook.text(15, color: HomeLook.muted)),
          ],
        ),
      );
}
