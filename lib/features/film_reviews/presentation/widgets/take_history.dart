import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/take_summary_card.dart'
    show relativeTakeTime;
import '../../data/take_actions_repository.dart';
import '../../domain/take.dart';

/// Says that a take was changed, and opens what it said before. Nothing on a
/// take that never was.
class TakeEditedMark extends StatelessWidget {
  const TakeEditedMark({super.key, required this.take, this.actions});

  final Take take;

  /// Where the history is read; the real API when left out.
  final TakeActionsRepository? actions;

  @override
  Widget build(BuildContext context) {
    if (!take.edited) return const SizedBox.shrink();
    final l10n = context.l10n;
    return CalmTap(
      key: ValueKey('take-edited-${take.id}'),
      onTap: () => showTakeHistory(context, take: take, actions: actions),
      radius: 6,
      tooltip: l10n.takeHistory,
      builder: (context, hovered) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          l10n.takeEditedMark,
          style: HomeLook.text(13,
                  weight: FontWeight.w500,
                  color: hovered ? HomeLook.ink : HomeLook.muted)
              .copyWith(
            decoration: TextDecoration.underline,
            decorationColor: hovered ? HomeLook.ink : HomeLook.muted,
          ),
        ),
      ),
    );
  }
}

/// Every version of [take], the words of now first.
Future<void> showTakeHistory(
  BuildContext context, {
  required Take take,
  TakeActionsRepository? actions,
}) =>
    showAppSheet<void>(
      context: context,
      backgroundColor: HomeLook.card,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _TakeHistory(
          take: take, actions: actions ?? ApiTakeActionsRepository()),
    );

class _TakeHistory extends StatefulWidget {
  const _TakeHistory({required this.take, required this.actions});

  final Take take;
  final TakeActionsRepository actions;

  @override
  State<_TakeHistory> createState() => _TakeHistoryState();
}

class _TakeHistoryState extends State<_TakeHistory> {
  late Future<List<TakeVersion>> _versions = _load();

  Future<List<TakeVersion>> _load() => widget.actions.history(widget.take.id);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            key: const ValueKey('take-history'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.takeHistory,
                    style: HomeLook.text(20,
                        weight: FontWeight.w600, color: HomeLook.ink)),
              ),
              const SizedBox(height: 20),
              _version(l10n.takeHistoryNow, widget.take.body, now: true),
              FutureBuilder<List<TakeVersion>>(
                future: _versions,
                builder: (context, snapshot) {
                  final versions = snapshot.data;
                  if (snapshot.hasError) {
                    return CalmEmpty(
                      text: l10n.takeHistoryFailed,
                      action: l10n.homeSectionErrorRetry,
                      onAction: () => setState(() {
                        _versions = _load();
                      }),
                    );
                  }
                  if (versions == null) {
                    return const ShimmerLoading(LoadingShape.posts, count: 1);
                  }
                  if (versions.isEmpty) {
                    return Text(l10n.takeHistoryNone,
                        style: HomeLook.text(15,
                            color: HomeLook.muted, height: 1.45));
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final version in versions)
                        _version(relativeTakeTime(context, version.writtenAt),
                            version.body),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// When it said this, and what.
  Widget _version(String when, String body, {bool now = false}) => Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsetsDirectional.only(start: 14),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
                width: 2, color: now ? HomeLook.accent : HomeLook.line),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(when,
                style: HomeLook.text(13,
                    weight: FontWeight.w500,
                    color: now ? HomeLook.accent : HomeLook.muted)),
            const SizedBox(height: 4),
            SelectableText(body.trim(),
                style: HomeLook.text(17,
                    color: now ? HomeLook.ink : HomeLook.body, height: 1.5)),
          ],
        ),
      );
}
