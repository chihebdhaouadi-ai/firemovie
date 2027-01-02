import 'package:flutter/material.dart';

import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../ios_motion.dart';
import '../motion.dart';
import '../theme/home_look.dart';

/// A choice between a few, as one capsule: the thumb under the chosen one
/// slides to the next on a spring. For orders and views of the same things;
/// what narrows a list down is a row of `CalmTabs`.
class GlassSegments<T> extends StatelessWidget {
  const GlassSegments({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.keyOf,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;
  final String Function(T value)? keyOf;

  static const height = 40.0;
  static const _edge = 3.0;

  @override
  Widget build(BuildContext context) {
    final count = values.length;
    final at = values.indexOf(selected);
    return IntrinsicWidth(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: HomeLook.fill,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        padding: const EdgeInsets.all(_edge),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (at >= 0)
              AnimatedAlign(
                duration: motionDuration(context, IosMotion.move),
                curve: IosMotion.spring,
                alignment: AlignmentDirectional(
                    count < 2 ? 0 : -1 + 2 * at / (count - 1), 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: HomeLook.fillHover,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                for (final value in values)
                  Expanded(
                    child: CalmTap(
                      key: switch (keyOf) {
                        null => null,
                        final keyOf => ValueKey(keyOf(value)),
                      },
                      onTap: () => onSelected(value),
                      radius: height / 2,
                      selected: value == selected,
                      builder: (context, hovered) => Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Text(
                            label(value),
                            maxLines: 1,
                            style: HomeLook.text(15,
                                weight: FontWeight.w500,
                                color: value == selected || hovered
                                    ? HomeLook.ink
                                    : HomeLook.muted),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
