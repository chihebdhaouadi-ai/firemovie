import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../../social/data/social_repository.dart';
import '../../data/challenge_repository.dart';
import 'challenge_card.dart' show challengeName;
import 'challenge_search.dart' show searchChallenges;
import 'saga_groups.dart';

/// Picks one collection or several (films, actors, directors or studios), then
/// the friends to challenge with them. They hear of it in the chat and their notifications, and are reminded until they finish.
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
  late Future<List<WatchChallenge>> _sagas = _load();

  /// A server with a single kind leaves nothing to choose.
  bool _oneKind = false;

  Future<List<WatchChallenge>> _load() async {
    final sagas = await widget.repository.fetchAll();
    if (mounted) setState(() => _oneKind = _byKind(sagas).length < 2);
    return sagas;
  }

  final _search = TextEditingController();
  String get _query => _search.text.trim();

  /// The kind that is open: 'films' or one of [makerGroups]. Null while there
  /// is still one to choose; the search then covers them all.
  String? _kind;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _choosing => _kind == null && _query.isEmpty && !_oneKind;

  void _open(String? kind) => setState(() {
        _kind = kind;
        _search.clear();
      });

  /// By kind, in the order of the tabs of Collections; none that is empty.
  static Map<String, List<WatchChallenge>> _byKind(List<WatchChallenge> all) {
    final groups = sagaGroups(all);
    return {
      if ([
        for (final saga in all)
          if (!makerGroups.contains(saga.group)) saga,
      ]
          case final films when films.isNotEmpty)
        'films': films,
      for (final maker in makerGroups)
        if (groups[maker] case final sagas?) maker: sagas,
    };
  }

  static String _kindName(AppLocalizations l10n, String kind) =>
      kind == 'films' ? l10n.challengeFilms : sagaGroupName(l10n, kind);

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
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
                child: SizedBox(height: 48, child: _title(l10n)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: TextField(
                  key: const ValueKey('saga-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: HomeLook.text(17, color: HomeLook.ink),
                  decoration: InputDecoration(
                    hintText: l10n.challengesFind,
                    hintStyle: HomeLook.text(17, color: HomeLook.muted),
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
                        onAction: () => setState(() {
                          _sagas = _load();
                        }),
                      );
                    }
                    final all = answer.data;
                    if (all == null) {
                      return const ShimmerLoading(LoadingShape.rows, count: 4);
                    }
                    final kinds = _byKind(all);
                    if (_choosing) {
                      return ListView(
                        key: const ValueKey('saga-kinds'),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          for (final MapEntry(:key, :value) in kinds.entries)
                            _kindRow(l10n, key, value),
                        ],
                      );
                    }
                    final open = kinds[_kind] ?? all;
                    final sagas = _query.isEmpty
                        ? open
                        : searchChallenges(open, l10n: l10n, query: _query);
                    if (sagas.isEmpty) {
                      return CalmEmpty(
                          text: l10n.challengesNothingFound(_query));
                    }
                    return ListView.builder(
                      key: ValueKey('sagas-${_kind ?? 'all'}'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: sagas.length,
                      itemBuilder: (context, i) => _saga(context, sagas[i]),
                    );
                  },
                ),
              ),
              // Among the kinds there is nothing to pick yet.
              if (!_choosing || _picked.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: CalmPill(
                    key: const ValueKey('sagas-next'),
                    text: l10n.challengePickNext(_picked.length),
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

  /// What this is for, or the open kind with the way back to the others.
  Widget _title(AppLocalizations l10n) {
    final kind = _kind;
    final name = Semantics(
      header: true,
      child: Text(
        kind == null ? l10n.challengePickTitle : _kindName(l10n, kind),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: HomeLook.heading,
      ),
    );
    if (kind == null) {
      return Align(alignment: AlignmentDirectional.centerStart, child: name);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      children: [
        Transform.translate(
          // The arrow, not its touch area, stands over the field.
          offset: Offset(rtl ? 12 : -12, 0),
          child: CalmPill(
            key: const ValueKey('saga-kinds-back'),
            icon: rtl
                ? BootstrapIcons.chevron_right
                : BootstrapIcons.chevron_left,
            iconColor: HomeLook.ink,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onTap: () => _open(null),
          ),
        ),
        Expanded(child: name),
      ],
    );
  }

  /// A kind with a poster and the names of its first three.
  Widget _kindRow(
    AppLocalizations l10n,
    String kind,
    List<WatchChallenge> sagas,
  ) {
    final first = sagas.take(3).toList();
    return CalmTap(
      key: ValueKey('saga-kind-$kind'),
      onTap: () => _open(kind),
      radius: 14,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: hovered ? HomeLook.soft : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ..._posters([
              for (final saga in first) saga.films.firstOrNull,
            ], width: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_kindName(l10n, kind),
                      style: HomeLook.text(17,
                          weight: FontWeight.w500, color: HomeLook.ink)),
                  const SizedBox(height: 2),
                  Text(
                    [for (final saga in first) challengeName(l10n, saga)]
                        .join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(13, color: HomeLook.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? BootstrapIcons.chevron_left
                  : BootstrapIcons.chevron_right,
              size: 16,
              color: HomeLook.muted,
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  static List<Widget> _posters(Iterable<ChallengeFilm?> films,
          {double width = 40}) =>
      [
        for (final (index, film) in films.indexed)
          Padding(
            padding: EdgeInsetsDirectional.only(start: index == 0 ? 0 : 4),
            child: SizedBox(
              width: width,
              height: width * 1.5,
              child: CalmPoster(
                  title: film?.title ?? '', url: film?.posterUrl, radius: 6),
            ),
          ),
      ];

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
              ..._posters(saga.films.take(3)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(challengeName(context.l10n, saga),
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.ink)),
                    const SizedBox(height: 2),
                    Text(context.l10n.listFilmCount(saga.total),
                        style: HomeLook.text(15, color: HomeLook.muted)),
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
