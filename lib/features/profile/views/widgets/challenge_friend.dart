import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/brand.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../../social/data/social_repository.dart';
import '../../data/challenge_repository.dart';
import 'challenge_card.dart' show challengeName;

/// Picks a saga, then the friends to challenge with it. They hear of it in
/// the chat and their notifications, and are reminded until they finish.
Future<void> challengeFriend(
  BuildContext context, {
  required ChallengeRepository repository,
  SocialRepository? social,
}) async {
  final l10n = context.l10n;
  final picked = await showAppSheet<WatchChallenge>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: HomeLook.card,
    builder: (_) => _SagaSheet(repository: repository),
  );
  if (picked == null || !context.mounted) return;
  final name = challengeName(l10n, picked);
  await showShareSheet(
    context,
    name: name,
    social: social,
    note: l10n.challengeRemindNote,
    send: (recipientIds, message) => repository.share(
      picked.key,
      recipientIds: recipientIds,
      title: name,
      message: message,
    ),
  );
}

class _SagaSheet extends StatefulWidget {
  const _SagaSheet({required this.repository});

  final ChallengeRepository repository;

  @override
  State<_SagaSheet> createState() => _SagaSheetState();
}

class _SagaSheetState extends State<_SagaSheet> {
  late Future<List<WatchChallenge>> _sagas = widget.repository.fetchAll();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: Semantics(
                header: true,
                child: Text(l10n.challengePickSaga,
                    style: HomeLook.text(20,
                        weight: FontWeight.w700, color: HomeLook.ink)),
              ),
            ),
            FutureBuilder(
              future: _sagas,
              builder: (context, answer) {
                if (answer.hasError) {
                  return CalmEmpty(
                    text: l10n.challengesLoadFailed,
                    action: l10n.homeSectionErrorRetry,
                    onAction: () =>
                        setState(() => _sagas = widget.repository.fetchAll()),
                  );
                }
                final sagas = answer.data;
                if (sagas == null) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: BeeLoader()),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final saga in sagas) _saga(context, saga)],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _saga(BuildContext context, WatchChallenge saga) => CalmTap(
        key: ValueKey('challenge-saga-${saga.key}'),
        onTap: () => Navigator.of(context).pop(saga),
        radius: 14,
        builder: (context, hovered) => Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: hovered ? HomeLook.soft : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              for (final (index, film) in saga.films.take(3).indexed)
                Padding(
                  padding:
                      EdgeInsetsDirectional.only(start: index == 0 ? 0 : 4),
                  child: SizedBox(
                    width: 40,
                    height: 60,
                    child: CalmPoster(
                        title: film.title, url: film.posterUrl, radius: 6),
                  ),
                ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(challengeName(context.l10n, saga),
                        style: HomeLook.text(16,
                            weight: FontWeight.w600, color: HomeLook.ink)),
                    const SizedBox(height: 2),
                    Text(context.l10n.listFilmCount(saga.total),
                        style: HomeLook.text(14, color: HomeLook.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
