import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../leaderboard/data/leaderboard_models.dart';
import 'step_loader.dart';

/// People whose takes are liked most, each with one button.
class PeopleStep extends StatelessWidget {
  const PeopleStep({
    super.key,
    required this.people,
    required this.followed,
    required this.onFollow,
    required this.onRetry,
  });

  final Future<List<LeaderboardEntry>> people;
  final Set<int> followed;

  /// Tells whether it worked.
  final Future<bool> Function(int userId) onFollow;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StepLoader(
        future: people,
        onRetry: onRetry,
        builder: (context, people) => people.isEmpty
            ? CalmEmpty(text: context.l10n.onboardingPeopleEmpty)
            : Column(
                children: [
                  for (final (index, person) in people.indexed) ...[
                    if (index > 0) Divider(height: 1, color: HomeLook.line),
                    _PersonRow(
                      person: person,
                      followed: followed.contains(person.userId),
                      onFollow: () => onFollow(person.userId),
                    ),
                  ],
                ],
              ),
      );
}

class _PersonRow extends StatefulWidget {
  const _PersonRow({
    required this.person,
    required this.followed,
    required this.onFollow,
  });

  final LeaderboardEntry person;
  final bool followed;
  final Future<bool> Function() onFollow;

  @override
  State<_PersonRow> createState() => _PersonRowState();
}

class _PersonRowState extends State<_PersonRow> {
  bool _busy = false;

  Future<void> _follow() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.onboardingSaveFailed;
    final worked = await widget.onFollow();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!worked) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final person = widget.person;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _avatar(person),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink),
                ),
                const SizedBox(height: 2),
                Text(l10n.onboardingTakes(person.reviews),
                    style: HomeLook.text(15, color: HomeLook.muted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (widget.followed)
            Text(
              l10n.onboardingRequested,
              style: HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.muted),
            )
          else
            CalmPill(
              key: ValueKey('follow-${person.userId}'),
              text: l10n.profileFollow,
              tone: CalmPillTone.soft,
              height: 40,
              onTap: _busy ? null : _follow,
            ),
        ],
      ),
    );
  }

  Widget _avatar(LeaderboardEntry person) {
    final initial = Container(
      color: HomeLook.soft,
      alignment: Alignment.center,
      child: Text(
        person.username.isEmpty
            ? ''
            : person.username.characters.first.toUpperCase(),
        style: HomeLook.text(17, weight: FontWeight.w600, color: HomeLook.ink),
      ),
    );
    final url = person.avatarUrl;
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: 48,
          child: url == null
              ? initial
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  memCacheWidth: 144,
                  placeholder: (_, __) => initial,
                  errorWidget: (_, __, ___) => initial,
                ),
        ),
      ),
    );
  }
}
