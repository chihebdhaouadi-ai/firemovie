import 'package:flutter/material.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// One thing to do with a post, under it: a heart, a reply, sending it on.
/// They share a quiet ground so the row reads as buttons, and each takes its
/// own colour once it is on. A count of nothing is left out.
class PostAction extends StatelessWidget {
  const PostAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.text,
    this.selected = false,
    this.color,
  });

  /// [count] as the text beside an icon; nothing for none.
  static String? count(int count) => count > 0 ? '$count' : null;

  final IconData icon;

  /// What it does, for screen readers and as a tooltip.
  final String label;

  /// Null when it only shows a count.
  final VoidCallback? onTap;
  final String? text;
  final bool selected;

  /// Its colour while [selected]; the app's accent when left out.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final on = color ?? HomeLook.accent;
    final text = this.text;
    return CalmTap(
      onTap: onTap,
      radius: 22,
      label: label,
      tooltip: label,
      selected: selected,
      builder: (context, hovered) => SizedBox(
        height: 44,
        child: Center(
          widthFactor: 1,
          child: AnimatedContainer(
            duration: calmMotion(HomeLook.hover),
            height: 44,
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: selected
                  ? on.withValues(alpha: hovered ? .24 : .16)
                  : hovered
                      ? Color.alphaBlend(HomeLook.line, HomeLook.soft)
                      : HomeLook.soft,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: calmMotion(const Duration(milliseconds: 220)),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    icon,
                    key: ValueKey(icon),
                    size: 17,
                    color: selected ? on : HomeLook.body,
                  ),
                ),
                if (text != null) ...[
                  const SizedBox(width: 7),
                  Text(
                    text,
                    maxLines: 1,
                    style: HomeLook.text(15,
                            weight: FontWeight.w500,
                            color: selected ? on : HomeLook.ink)
                        .copyWith(fontFeatures: const [
                      FontFeature.tabularFigures(),
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
