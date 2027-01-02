import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../ios_motion.dart';
import '../motion.dart';
import '../theme/home_look.dart';
import '../theme/ios_icons.dart';
import '../theme/text_size.dart';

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
    this.iconOf,
    this.fitted = false,
    this.fill = false,
    this.onArt = false,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;
  final String Function(T value)? keyOf;
  final IconData Function(T value)? iconOf;

  /// Each choice as wide as its word needs, for words of different lengths;
  /// what does not fit slides under the finger. Otherwise all are alike.
  final bool fitted;

  /// With [fitted]: takes the whole width, and the choices share what is left.
  final bool fill;

  /// Lies on the colours of a picture, where small grey words would be lost.
  final bool onArt;

  static const height = 40.0;
  static const _edge = 3.0;
  static const _icon = 16.0;
  static const _beside = 7.0;

  TextStyle _style(Color color) =>
      HomeLook.text(15, weight: FontWeight.w500, color: color);

  @override
  Widget build(BuildContext context) =>
      fitted ? LayoutBuilder(builder: _fitted) : _even(context);

  BoxDecoration _round(Color color) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      );

  Widget _even(BuildContext context) {
    final count = values.length;
    final at = values.indexOf(selected);
    return IntrinsicWidth(
      child: Container(
        height: height,
        decoration: _round(HomeLook.fill),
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
                  child: DecoratedBox(decoration: _round(HomeLook.fillHover)),
                ),
              ),
            Row(
              children: [
                for (final value in values)
                  Expanded(child: _choice(value, side: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fitted(BuildContext context, BoxConstraints constraints) {
    final side = constraints.maxWidth < 420 ? 12.0 : 15.0;
    final needs = [
      for (final value in values)
        widthOf(context, label(value), _style(HomeLook.ink)).ceilToDouble() +
            2 * side +
            (iconOf == null ? 0 : _icon + _beside),
    ];
    final all = needs.fold(0.0, (sum, width) => sum + width);
    final room = constraints.maxWidth - 2 * _edge;
    final spare = fill ? math.max(0.0, room - all) / values.length : 0.0;
    final at = values.indexOf(selected);
    final capsule = Container(
      height: height,
      decoration: _round(HomeLook.fill),
      padding: const EdgeInsets.all(_edge),
      child: SizedBox(
        width: all + spare * values.length,
        child: Stack(
          children: [
            if (at >= 0)
              AnimatedPositionedDirectional(
                duration: motionDuration(context, IosMotion.move),
                curve: IosMotion.spring,
                start: needs.take(at).fold(0.0, (sum, w) => sum! + w + spare),
                width: needs[at] + spare,
                top: 0,
                bottom: 0,
                child: DecoratedBox(decoration: _round(HomeLook.fillHover)),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, value) in values.indexed)
                  SizedBox(
                    width: needs[index] + spare,
                    child: _choice(value, side: 0),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (all <= room) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: capsule,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: capsule,
    );
  }

  Widget _choice(T value, {required double side}) => CalmTap(
        key: switch (keyOf) {
          null => null,
          final keyOf => ValueKey(keyOf(value)),
        },
        onTap: () => onSelected(value),
        radius: height / 2,
        selected: value == selected,
        builder: (context, hovered) {
          final color = value == selected || hovered
              ? HomeLook.ink
              : onArt
                  ? HomeLook.body
                  : HomeLook.muted;
          final icon = iconOf?.call(value);
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              // Large letters on a narrow phone: smaller rather than cut off.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(platformIcon(context, icon),
                          size: _icon,
                          color: value == selected ? HomeLook.accent : color),
                      const SizedBox(width: _beside),
                    ],
                    Text(label(value), maxLines: 1, style: _style(color)),
                  ],
                ),
              ),
            ),
          );
        },
      );
}
