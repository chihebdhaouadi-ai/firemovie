import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../../social/data/social_repository.dart';
import '../../data/challenge_repository.dart';
import 'challenge_card.dart' show challengeName;
import 'challenge_search.dart' show searchChallenges;

/// Picks one saga or several, then the friends to challenge with them. They hear of it in
/// the chat and their notifications, and are reminded until they finish.
Future<void> challengeFriend(
  BuildContext context, {
  required ChallengeRepository repository,
  SocialRepository? social,
}) async {
  final l10n = context.l10n;
  final picked = await showAppSheet<List<WatchChallenge>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: HomeLook.card,
    builder: (_) => _SagaSheet(repository: repository),
  );
  if (picked == null || picked.isEmpty || !context.mounted) return;
  // What went out already is not sent twice when trying again.
  final sent = <String>{};
  await showShareSheet(
    context,
    name: [for (final saga in picked) challengeName(l10n, saga)].join(', '),
    social: social,
    note: l10n.challengeRemindNote,
    send: (recipientIds, message) async {
      var friends = recipientIds.length;
      for (final saga in picked) {
        if (sent.contains(saga.key)) continue;
        friends = await repository.share(
          saga.key,
          recipientIds: recipientIds,
          title: challengeName(l10n, saga),
          // Said once, with the first.
          message: sent.isEmpty ? message : '',
        );
        sent.add(saga.key);
      }
      return friends;
    },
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

  String _query = '';

  /// In the order they were picked, whatever the search shows.
  final List<WatchChallenge> _picked = [];

  bool _isPicked(WatchChallenge saga) =>
      _picked.any((other) => other.key == saga.key);

  void _toggle(WatchChallenge saga) => setState(() => _isPicked(saga)
      ? _picked.removeWhere((other) => other.key == saga.key)
      : _picked.add(saga));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The same height whatever is found, so the field stays where it is.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: (MediaQuery.sizeOf(context).height * .7).clamp(300, 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Semantics(
                  header: true,
                  child: Text(l10n.challengePickSagas,
                      style: HomeLook.text(20,
                          weight: FontWeight.w700, color: HomeLook.ink)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: TextField(
                  key: const ValueKey('saga-search'),
                  onChanged: (value) => setState(() => _query = value.trim()),
                  style: HomeLook.text(16, color: HomeLook.ink),
                  decoration: InputDecoration(
                    hintText: l10n.sagaSearch,
                    hintStyle: HomeLook.text(16, color: HomeLook.muted),
                    prefixIcon: Icon(BootstrapIcons.search,
                        size: 18, color: HomeLook.muted),
                    filled: true,
                    fillColor: HomeLook.soft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder(
                  future: _sagas,
                  builder: (context, answer) {
                    if (answer.hasError) {
                      return CalmEmpty(
                        text: l10n.challengesLoadFailed,
                        action: l10n.homeSectionErrorRetry,
                        onAction: () => setState(
                            () => _sagas = widget.repository.fetchAll()),
                      );
                    }
                    final all = answer.data;
                    if (all == null)
                      return const ShimmerLoading(LoadingShape.rows, count: 7);
                    final sagas = _query.isEmpty
                        ? all
                        : searchChallenges(all, l10n: l10n, query: _query);
                    if (sagas.isEmpty) {
                      return CalmEmpty(
                          text: l10n.challengesNothingFound(_query));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: sagas.length,
                      itemBuilder: (context, i) => _saga(context, sagas[i]),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: CalmPill(
                  key: const ValueKey('sagas-next'),
                  text: l10n.challengeSagasNext(_picked.length),
                  tone: CalmPillTone.accent,
                  expand: true,
                  height: 48,
                  onTap: _picked.isEmpty
                      ? null
                      : () => Navigator.of(context).pop([..._picked]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saga(BuildContext context, WatchChallenge saga) => CalmTap(
        key: ValueKey('challenge-saga-${saga.key}'),
        onTap: () => _toggle(saga),
        radius: 14,
        selected: _isPicked(saga),
        builder: (context, hovered) => Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isPicked(saga)
                ? HomeLook.accent.withValues(alpha: .16)
                : hovered
                    ? HomeLook.soft
                    : null,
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
              const SizedBox(width: 12),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _isPicked(saga) ? HomeLook.accent : null,
                  borderRadius: BorderRadius.circular(7),
                  border: _isPicked(saga)
                      ? null
                      : Border.all(color: HomeLook.muted, width: 1.5),
                ),
                child: _isPicked(saga)
                    ? Icon(BootstrapIcons.check_lg,
                        size: 14, color: HomeLook.onAccent)
                    : null,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      );
}
