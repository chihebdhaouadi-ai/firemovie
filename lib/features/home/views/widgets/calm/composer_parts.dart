import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import 'calm_controls.dart';

/// Ends a part of the form: close under what it belongs to, further from what
/// comes next. Parts with a touch area of their own bring some of the space.
class ComposerLine extends StatelessWidget {
  const ComposerLine({super.key, this.above = 8, this.below = 14});

  final double above;
  final double below;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: above, bottom: below),
        child: Divider(height: 1, thickness: 1, color: HomeLook.line),
      );
}

/// Whether the post gives something away.
class SpoilersSwitch extends StatelessWidget {
  const SpoilersSwitch({super.key, required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          toggled: on,
          child: CalmTap(
            onTap: onChanged == null ? null : () => onChanged!(!on),
            radius: 22,
            builder: (context, hovered) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      context.l10n.composerSpoilers,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15,
                          color: on || hovered ? HomeLook.ink : HomeLook.muted),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SwitchTrack(on: on),
                ],
              ),
            ),
          ),
        ),
      );
}

/// What slides in a switch. The words beside it and the tap are its row's.
class SwitchTrack extends StatelessWidget {
  const SwitchTrack({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        width: 46,
        height: 27,
        padding: const EdgeInsets.all(3),
        alignment: on
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: on ? HomeLook.accent : HomeLook.muted.withValues(alpha: .4),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Container(
          width: 21,
          height: 21,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
      );
}
