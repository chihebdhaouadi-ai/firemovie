import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_sheet.dart' show OnSheet;
import '../../../../../core/widgets/ios_glass.dart';
import 'calm_controls.dart';

/// A page's name, large at the top of the iPhone's main pages.
class IosTitle extends StatelessWidget {
  const IosTitle(this.text, {super.key, this.centered = false});

  final String text;
  final bool centered;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          textAlign: centered ? TextAlign.center : null,
          style: HomeLook.text(isGlassPhone(context) ? 30 : 38,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.15,
              tracking: -.03),
        ),
      );
}

/// One view of several, as capsules in a row that slides under the finger;
/// the chosen one is filled with ink.
class IosChips<T> extends StatelessWidget {
  const IosChips({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.keyOf,
    required this.onSelected,
    this.count,
    this.semantics,
    this.quiet = false,
    this.bleed = true,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final String Function(T value) keyOf;
  final ValueChanged<T> onSelected;

  /// What is new there, beside the word; hidden at 0.
  final int Function(T value)? count;

  /// Read instead of the word.
  final String Function(T value)? semantics;

  /// For a part of a page whose own chips are above.
  final bool quiet;

  /// Runs on past its sides to the edges of the screen; not where something
  /// stands beside it.
  final bool bleed;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: bleed ? Clip.none : Clip.hardEdge,
        child: Row(
          children: [
            for (final (index, value) in values.indexed) ...[
              if (index > 0) SizedBox(width: quiet ? 2 : 8),
              _chip(value),
            ],
          ],
        ),
      );

  Widget _chip(T value) {
    final on = value == selected;
    final fill = quiet
        ? HomeLook.soft.withValues(alpha: on ? 1 : 0)
        : on
            ? HomeLook.ink
            : HomeLook.soft;
    final color = quiet
        ? (on ? HomeLook.ink : HomeLook.muted)
        : (on ? HomeLook.background : HomeLook.ink);
    final news = count?.call(value) ?? 0;
    return Builder(
      builder: (context) => CalmTap(
        key: ValueKey(keyOf(value)),
        onTap: () {
          HapticFeedback.selectionClick();
          _bringIn(context);
          onSelected(value);
        },
        radius: 18,
        selected: on,
        label: semantics?.call(value),
        // The capsule is lower than the finger needs.
        builder: (context, _) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: calmMotion(const Duration(milliseconds: 280)),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 34),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: calmMotion(const Duration(milliseconds: 280)),
                    curve: Curves.easeOutCubic,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: color),
                    child: Text(label(value)),
                  ),
                  if (news > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      news > 99 ? '99+' : '$news',
                      style: HomeLook.text(13,
                          weight: FontWeight.w600,
                          color: on ? HomeLook.background : HomeLook.accent),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Slides the row, and only the row, so the chosen capsule shows whole.
  static void _bringIn(BuildContext context) {
    final box = context.findRenderObject();
    final row = Scrollable.maybeOf(context, axis: Axis.horizontal);
    if (box == null || row == null) return;
    row.position.ensureVisible(
      box,
      alignment: .5,
      duration: calmMotion(HomeLook.open),
      curve: Curves.easeOutCubic,
    );
  }
}

/// One view of several, as each platform shows it: [IosChips] on iPhone,
/// [CalmTabs] everywhere else.
class PageTabs<T> extends StatelessWidget {
  const PageTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.keyOf,
    required this.onSelected,
    this.quiet = false,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final String Function(T value) keyOf;
  final ValueChanged<T> onSelected;

  /// The second row on a page; see [IosChips.quiet].
  final bool quiet;

  @override
  Widget build(BuildContext context) => isGlassPhone(context)
      ? IosChips<T>(
          values: values,
          selected: selected,
          label: label,
          keyOf: keyOf,
          onSelected: onSelected,
          quiet: quiet,
        )
      : CalmTabs<T>(
          // Under the tabs of the page.
          tone: quiet ? CalmTabsTone.quiet : CalmTabsTone.normal,
          values: values,
          selected: selected,
          label: label,
          keyOf: keyOf,
          onSelected: onSelected,
        );
}

/// Rows that belong together on one rounded ground, parted by hairlines.
class IosGroup extends StatelessWidget {
  const IosGroup({super.key, required this.children, this.indent = 16});

  final List<Widget> children;

  /// Where the hairlines start: under the words, not under an icon.
  final double indent;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        // Beside a side panel, the ground every other card has.
        decoration: BoxDecoration(
          color: isGlassPhone(context)
              ? HomeLook.soft
              : OnSheet.of(context)
                  ? HomeLook.fill
                  : HomeLook.card,
          borderRadius: BorderRadius.circular(24),
        ),
        foregroundDecoration: isGlassPhone(context) || OnSheet.of(context)
            ? null
            : BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: HomeLook.line),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0)
                Divider(
                    height: 1,
                    thickness: 1,
                    indent: indent,
                    endIndent: 16,
                    color: HomeLook.line),
              child,
            ],
          ],
        ),
      );
}

/// A row of an [IosGroup]: an icon, what it is, and a chevron or a tick.
class IosRow extends StatelessWidget {
  const IosRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.value,
    this.color,
    this.end,
    this.selected,
  });

  /// Where the words start behind an icon; the group's `indent`.
  static const afterIcon = 50.0;

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  /// What it is set to, before the chevron.
  final String? value;

  /// For something that cannot be taken back.
  final Color? color;

  /// In place of the chevron.
  final Widget? end;
  final bool? selected;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 0,
        sinks: false,
        selected: selected,
        builder: (context, _) => Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            children: [
              if (icon != null) ...[
                SizedBox(
                  width: afterIcon - 16 - 12,
                  child: Icon(icon, size: 20, color: color ?? HomeLook.accent),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(label,
                    style: HomeLook.text(16, color: color ?? HomeLook.ink)),
              ),
              if (value case final value?) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15, color: HomeLook.muted)),
                ),
              ],
              const SizedBox(width: 8),
              end ??
                  Icon(AppIcons.forwardFor(context),
                      size: 14, color: HomeLook.muted),
            ],
          ),
        ),
      );
}

/// The tick of the chosen row, or its empty place.
class IosTick extends StatelessWidget {
  const IosTick({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 20,
        child: on
            ? Icon(CupertinoIcons.checkmark_alt,
                size: 20, color: HomeLook.accent)
            : null,
      );
}

/// A round glass button for controls over a picture.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GlassSurface(
        radius: 22,
        child: CalmTap(
          onTap: onTap,
          radius: 22,
          label: label,
          tooltip: label,
          builder: (context, _) => SizedBox.square(
            dimension: 44,
            child: Icon(icon, color: HomeLook.ink, size: 19),
          ),
        ),
      );
}

/// What narrows a list down, at the end of its chips: as low as they are,
/// with room round it for the finger.
class IosRoundButton extends StatelessWidget {
  const IosRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool on;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 22,
        label: label,
        tooltip: label,
        selected: on,
        builder: (context, _) => SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedContainer(
              duration: calmMotion(const Duration(milliseconds: 280)),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? HomeLook.accent : HomeLook.soft,
              ),
              child: Icon(icon,
                  size: 18, color: on ? HomeLook.onAccent : HomeLook.ink),
            ),
          ),
        ),
      );
}

/// Over a page that starts with a picture: glass buttons, and a bar with the
/// page's name once its own has scrolled away. Goes on top of a [Stack].
class IosPageBar extends StatelessWidget {
  const IosPageBar({
    super.key,
    required this.title,
    required this.shown,
    this.leading,
    this.trailing = const [],
  });

  final String title;
  final ValueListenable<bool> shown;
  final Widget? leading;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        // The bar may lie over the page's Scaffold, outside its Material.
        child: Material(
          type: MaterialType.transparency,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (context, shown, _) => Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    // Solid, it keeps taps from what is behind it.
                    ignoring: !shown,
                    child: AnimatedOpacity(
                      duration: calmMotion(HomeLook.open),
                      opacity: shown ? 1 : 0,
                      child: ColoredBox(color: HomeLook.background),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                    child: SizedBox(
                      height: 44,
                      child: NavigationToolbar(
                        leading: leading,
                        middle: ExcludeSemantics(
                          child: AnimatedOpacity(
                            duration: calmMotion(HomeLook.hover),
                            opacity: shown ? 1 : 0,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeLook.heading,
                            ),
                          ),
                        ),
                        trailing: trailing.isEmpty
                            ? null
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final (index, button)
                                      in trailing.indexed) ...[
                                    if (index > 0) const SizedBox(width: 8),
                                    button,
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// [field] as the iPhone's search capsule: round, and without a ring while
/// typing, since the cursor and the keyboard already say so.
InputDecoration iosSearchShape(InputDecoration field) {
  final edge = OutlineInputBorder(
    borderRadius: BorderRadius.circular(28),
    borderSide: BorderSide(color: HomeLook.line),
  );
  return field.copyWith(
    filled: true,
    fillColor: HomeLook.fill,
    border: edge,
    enabledBorder: edge,
    focusedBorder: edge,
  );
}
