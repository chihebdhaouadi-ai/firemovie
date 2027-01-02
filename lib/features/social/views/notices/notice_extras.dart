import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/viewer.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../data/social_models.dart';
import 'notice_face.dart';

/// Where the two stand in a challenge: a lane each, the face at its head. The
/// one in front runs in the accent.
class NoticeLanes extends StatelessWidget {
  const NoticeLanes({super.key, required this.race, required this.rival});

  final NoticeRace race;

  /// Null where only the viewer runs.
  final SocialUser? rival;

  @override
  Widget build(BuildContext context) {
    final rival = this.rival;
    final ahead = race.mine >= race.theirs;
    return Semantics(
      label: [
        context.l10n.challengeProgress(race.mine, race.total),
        if (rival != null)
          '${rival.username}: '
              '${context.l10n.challengeProgress(race.theirs, race.total)}',
      ].join('. '),
      child: ExcludeSemantics(
        child: Column(
          spacing: 6,
          children: [
            ValueListenableBuilder(
              valueListenable: Viewer.current,
              builder: (context, viewer, _) => _Lane(
                name: viewer?.name ?? '',
                url: viewer?.avatarUrl,
                seen: race.mine,
                total: race.total,
                leads: ahead,
              ),
            ),
            if (rival != null)
              _Lane(
                name: rival.username,
                url: rival.avatarUrl,
                seen: race.theirs,
                total: race.total,
                leads: !ahead,
              ),
          ],
        ),
      ),
    );
  }
}

class _Lane extends StatelessWidget {
  const _Lane({
    required this.name,
    required this.url,
    required this.seen,
    required this.total,
    required this.leads,
  });

  final String name;
  final String? url;
  final int seen;
  final int total;
  final bool leads;

  static const _face = 24.0;
  static const _line = 8.0;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, room) => TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: total == 0 ? 0 : seen / total),
                duration:
                    motionDuration(context, const Duration(milliseconds: 1000)),
                curve: const Interval(.15, 1, curve: SpringCurve(bounce: .12)),
                builder: (context, share, face) {
                  final run = (room.maxWidth - _face) * share.clamp(0, 1);
                  return SizedBox(
                    height: _face,
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        Container(
                          height: _line,
                          decoration: BoxDecoration(
                            color: HomeLook.fillHover,
                            borderRadius: BorderRadius.circular(_line / 2),
                          ),
                        ),
                        Container(
                          height: _line,
                          width: run + _face / 2,
                          decoration: BoxDecoration(
                            color: leads
                                ? HomeLook.accent
                                : HomeLook.muted.withValues(alpha: .7),
                            borderRadius: BorderRadius.circular(_line / 2),
                          ),
                        ),
                        PositionedDirectional(start: run, child: face!),
                      ],
                    ),
                  );
                },
                child: NoticeFace(name: name, url: url, size: _face),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(34),
            child: Text(
              '$seen/$total',
              textAlign: TextAlign.end,
              maxLines: 1,
              style: HomeLook.text(13,
                  weight: FontWeight.w500,
                  color: leads ? HomeLook.ink : HomeLook.muted),
            ),
          ),
        ],
      );
}

/// What went wrong, on the sheet where it did: the small messages of the page
/// lie under it.
class NoticeProblem extends StatelessWidget {
  const NoticeProblem(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Text(text,
            style: HomeLook.text(14, color: AppColors.error, height: 1.4)),
      );
}

/// A friend's poll: choose, and the options turn into the result.
class NoticePollChoices extends StatelessWidget {
  const NoticePollChoices({
    super.key,
    required this.poll,
    required this.onChoose,
  });

  final NoticePoll poll;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final votes = math.max(1, poll.votes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        for (final option in poll.options)
          _Option(
            key: ValueKey('notice-option-${option.id}'),
            label: option.label,
            mine: option.id == poll.mine,
            share: poll.mine == null ? null : option.votes / votes,
            onTap: () {
              HapticFeedback.selectionClick();
              onChoose(option.id);
            },
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.mine,
    required this.share,
    required this.onTap,
  });

  final String label;
  final bool mine;

  /// Of the votes; null until the viewer voted.
  final double? share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final share = this.share;
    final ink = HomeLook.text(15,
        weight: mine ? FontWeight.w600 : FontWeight.w500, color: HomeLook.ink);
    return CalmTap(
      onTap: onTap,
      radius: 14,
      selected: mine,
      builder: (context, hovered) => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ColoredBox(
          color: hovered ? HomeLook.fillHover : HomeLook.fill,
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: share ?? 0),
                    duration: motionDuration(
                        context, const Duration(milliseconds: 760)),
                    curve: IosMotion.smooth,
                    builder: (context, width, _) => FractionallySizedBox(
                      widthFactor: width.clamp(0, 1),
                      heightFactor: 1,
                      child: ColoredBox(
                        color:
                            HomeLook.accent.withValues(alpha: mine ? .42 : .18),
                      ),
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: ink),
                      ),
                      if (mine) ...[
                        const SizedBox(width: 8),
                        Icon(CupertinoIcons.checkmark_alt,
                            size: 16, color: HomeLook.accent),
                      ],
                      if (share != null) ...[
                        const SizedBox(width: 8),
                        Text('${(share * 100).round()}%', style: ink),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
