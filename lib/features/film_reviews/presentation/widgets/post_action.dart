import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/ios_glass.dart';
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
    final icon = platformIcon(context, this.icon);
    final ios = isGlassPhone(context);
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
            // Lower than the finger's room around it on iPhone.
            height: ios ? 36 : 44,
            constraints: BoxConstraints(minWidth: ios ? 42 : 48),
            padding: EdgeInsets.symmetric(horizontal: ios ? 12 : 15),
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
                IosBurst(
                  on: selected,
                  color: on,
                  size: 66,
                  child: AnimatedSwitcher(
                    duration: calmMotion(const Duration(milliseconds: 220)),
                    switchInCurve: Curves.easeOutBack,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      icon,
                      key: ValueKey(icon),
                      size: isGlassLook(context) ? 18 : 17,
                      color: selected ? on : HomeLook.body,
                    ),
                  ),
                ),
                if (text != null) ...[
                  const SizedBox(width: 7),
                  _Rolling(
                    text: text,
                    child: Text(
                      text,
                      maxLines: 1,
                      style: HomeLook.text(15,
                              weight: FontWeight.w500,
                              color: selected ? on : HomeLook.ink)
                          .copyWith(fontFeatures: const [
                        FontFeature.tabularFigures(),
                      ]),
                    ),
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

/// A number that rolls to its next one on iPhone.
class _Rolling extends StatelessWidget {
  const _Rolling({required this.text, required this.child});

  final String text;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!IosMotion.on(context)) return child;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: IosMotion.smooth,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, shown) => SlideTransition(
          position: Tween(
            // The new one comes from below, the old one leaves over the top.
            begin: Offset(0, child.key == ValueKey(text) ? .8 : -.8),
            end: Offset.zero,
          ).animate(shown),
          child: FadeTransition(opacity: shown, child: child),
        ),
        child: KeyedSubtree(key: ValueKey(text), child: child),
      ),
    );
  }
}
