import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/shimmer_loading.dart';
import '../../../../home/views/widgets/calm/calm_controls.dart';
import '../../../data/lists_repository.dart';

/// Marks a film as watched; on a watched film it opens what can be done about
/// that: log a rewatch, see when it was, or take it off the list.
class WatchedButton extends StatefulWidget {
  const WatchedButton({
    super.key,
    required this.watched,
    required this.times,
    required this.expand,
    required this.onAdd,
    required this.onOpened,
    required this.onAgain,
    required this.onHistory,
    required this.onRemove,
  });

  final bool watched;
  final int times;
  final bool expand;

  /// Null while the list is being saved.
  final VoidCallback? onAdd;
  final VoidCallback onOpened;
  final VoidCallback onAgain;
  final VoidCallback onHistory;
  final VoidCallback onRemove;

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
    return MenuAnchor(
      controller: _menu,
      onOpen: widget.onOpened,
      alignmentOffset: const Offset(0, 8),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(HomeLook.soft),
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
        _item('again', BootstrapIcons.arrow_repeat, l10n.filmLogRewatch,
            widget.onAgain),
        _item('history', BootstrapIcons.clock_history, l10n.filmWatchHistory,
            widget.onHistory),
        _item('remove', BootstrapIcons.x_lg, l10n.filmRemoveWatched,
            widget.onRemove),
      ],
      child: CalmPill(
        key: const ValueKey('film-watched'),
        icon: watched ? BootstrapIcons.eye_fill : BootstrapIcons.eye,
        text: watched && widget.times > 1
            ? '${l10n.homeWatchedTitle} · ${widget.times}×'
            : l10n.homeWatchedTitle,
        tone: watched ? CalmPillTone.accent : CalmPillTone.soft,
        selected: watched,
        expand: widget.expand,
        onTap: onAdd == null
            ? null
            : watched
                ? _toggleMenu
                : onAdd,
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

/// A line under the Watched button.
class WatchedNote extends StatelessWidget {
  const WatchedNote(this.text, {super.key, this.bright = false});

  final String text;

  /// Something to do, rather than something to know.
  final bool bright;

  @override
  Widget build(BuildContext context) => CalmReveal(
        child: Padding(
          key: const ValueKey('film-watched-note'),
          padding: const EdgeInsets.only(top: 10),
          child: Text(text,
              style: HomeLook.text(13,
                  color: bright ? HomeLook.accent : HomeLook.muted)),
        ),
      );
}

/// Says that a rewatch was logged, and takes it back.
class RewatchLogged extends StatelessWidget {
  const RewatchLogged({super.key, required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CalmReveal(
      child: Container(
        key: const ValueKey('film-rewatch-logged'),
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsetsDirectional.only(start: 18, end: 6),
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(l10n.filmRewatchLogged,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink)),
              ),
            ),
            CalmTap(
              key: const ValueKey('film-rewatch-undo'),
              onTap: onUndo,
              radius: 18,
              builder: (context, hovered) => ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      l10n.challengesUndo,
                      style: HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.accent)
                          .copyWith(
                              decoration:
                                  hovered ? TextDecoration.underline : null),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
