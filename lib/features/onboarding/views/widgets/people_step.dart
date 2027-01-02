import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/ios_parts.dart';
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
            : isGlassLook(context)
                ? IosAppear(
                    child: IosGroup(
                      // Under the names, past the face.
                      indent: 78,
                      children: [
                        for (final person in people)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _row(person),
                          ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (final (index, person) in people.indexed) ...[
                        if (index > 0) Divider(height: 1, color: HomeLook.line),
                        _row(person),
                      ],
                    ],
                  ),
      );

  Widget _row(LeaderboardEntry person) => _PersonRow(
        person: person,
        followed: followed.contains(person.userId),
        onFollow: () => onFollow(person.userId),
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
    if (isGlassLook(context)) unawaited(HapticFeedback.selectionClick());
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.onboardingSaveFailed;
    final worked = await widget.onFollow();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!worked) {
      messenger.toastFailed(failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final person = widget.person;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isGlassLook(context) ? 11 : 14),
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
          _fitted(AnimatedSwitcher(
            duration: IosMotion.on(context) ? IosMotion.release : Duration.zero,
            switchInCurve: IosMotion.smooth,
            transitionBuilder: (child, shown) => FadeTransition(
              opacity: shown,
              child: ScaleTransition(
                scale: Tween<double>(begin: .8, end: 1).animate(shown),
                child: child,
              ),
            ),
            child: widget.followed
                ? Text(
                    l10n.onboardingRequested,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.muted),
                  )
                : CalmPill(
                    key: ValueKey('follow-${person.userId}'),
                    text: l10n.profileFollow,
                    // The group itself is soft.
                    tone: isGlassLook(context)
                        ? CalmPillTone.ink
                        : CalmPillTone.soft,
                    height: isGlassLook(context) ? 36 : 40,
                    onTap: _busy ? null : _follow,
                  ),
          )),
        ],
      ),
    );
  }

  /// iPhone: very large text leaves the name half of the row.
  Widget _fitted(Widget child) => isGlassLook(context)
      ? ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        )
      : child;

  Widget _avatar(LeaderboardEntry person) {
    final initial = Container(
      // The iPhone's group is as soft itself.
      color: isGlassLook(context)
          ? HomeLook.ink.withValues(alpha: .12)
          : HomeLook.soft,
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
