import 'package:flutter/material.dart';

import '../../../../../core/ios_motion.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/ios_icons.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/brand.dart';
import '../../../../../core/widgets/glass_lift.dart';
import '../../../../../core/widgets/ios_glass.dart';

/// The one tappable surface of the calm Home: hand cursor, hover state, a
/// clear focus ring for keyboard users, Enter / Space, and a button for
/// screen readers. [builder] draws it for its hover state.
class CalmTap extends StatefulWidget {
  const CalmTap({
    super.key,
    required this.onTap,
    required this.builder,
    this.radius = 12,
    this.label,
    this.tooltip,
    this.selected,
    this.sinks = true,
  });

  /// iPhone: gets a little smaller under the finger. Rows of a group light up
  /// instead, as they do not stand on their own.
  final bool sinks;

  /// Null disables the control.
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool hovered) builder;

  /// Corner radius of the focus ring.
  final double radius;

  /// Read instead of the content, for icon-only controls.
  final String? label;
  final String? tooltip;
  final bool? selected;

  @override
  State<CalmTap> createState() => _CalmTapState();
}

class _CalmTapState extends State<CalmTap> {
  bool _hovered = false;
  bool _focused = false;

  void _activate() => widget.onTap?.call();

  bool _pressed = false;
  double _width = 0;

  void _press(bool pressed) {
    if (!mounted || pressed == _pressed) return;
    setState(() {
      _pressed = pressed;
      if (pressed) _width = context.size?.width ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final ios = isGlassLook(context);
    final child = Semantics(
      button: true,
      enabled: onTap != null,
      selected: widget.selected,
      label: widget.label,
      onTap: onTap,
      excludeSemantics: widget.label != null,
      child: FocusableActionDetector(
        enabled: onTap != null,
        mouseCursor:
            onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onTapDown: ios && onTap != null ? (_) => _press(true) : null,
          onTapUp: ios && onTap != null ? (_) => _press(false) : null,
          onTapCancel: ios && onTap != null ? () => _press(false) : null,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              color: ios && !widget.sinks && _pressed
                  ? HomeLook.ink.withValues(alpha: .07)
                  : null,
              borderRadius: BorderRadius.circular(widget.radius),
              border: _focused
                  ? Border.all(
                      color: HomeLook.accent,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : null,
            ),
            child: ios && widget.sinks
                ? IosPress(
                    pressed: _pressed,
                    width: _width,
                    child: widget.builder(context, _hovered && onTap != null),
                  )
                : widget.builder(context, _hovered && onTap != null),
          ),
        ),
      ),
    );
    final tooltip = widget.tooltip;
    return tooltip == null
        ? child
        : Tooltip(message: tooltip, excludeFromSemantics: true, child: child);
  }
}

/// How loud a [CalmPill] is.
enum CalmPillTone { ink, accent, soft, outline, plain }

/// A rounded button with an icon, a label or both.
class CalmPill extends StatelessWidget {
  const CalmPill({
    super.key,
    required this.onTap,
    this.text,
    this.icon,
    this.tone = CalmPillTone.plain,
    double height = 44,
    this.small = false,
    this.label,
    this.tooltip,
    this.selected,
    this.expand = false,
    this.badge = 0,
    this.iconColor,
  }) : height = small ? 32 : height;

  final VoidCallback? onTap;
  final String? text;
  final IconData? icon;
  final CalmPillTone tone;
  final double height;

  /// Beside something that matters more, where a mouse points at it.
  final bool small;

  /// Name for screen readers when there is no [text].
  final String? label;
  final String? tooltip;
  final bool? selected;

  /// Fills the width it is given.
  final bool expand;

  /// A count beside the icon (unread notifications); hidden at 0.
  final int badge;

  /// The icon's own colour, such as a heart that is on.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    final icon = this.icon;
    return CalmTap(
      onTap: onTap,
      radius: height / 2,
      label: label,
      tooltip: tooltip,
      selected: selected,
      builder: (context, hovered) {
        final strong = tone == CalmPillTone.ink || tone == CalmPillTone.accent;
        final fill = switch (tone) {
          CalmPillTone.ink => HomeLook.ink,
          CalmPillTone.accent => HomeLook.accent,
          CalmPillTone.soft => hovered ? HomeLook.fillHover : HomeLook.fill,
          _ => hovered ? HomeLook.fill : HomeLook.fill.withValues(alpha: 0),
        };
        final color = switch (tone) {
          CalmPillTone.ink => HomeLook.background,
          CalmPillTone.accent => HomeLook.onAccent,
          CalmPillTone.soft => HomeLook.ink,
          _ => selected ?? false ? HomeLook.accent : HomeLook.muted,
        };
        return AnimatedOpacity(
          duration: calmMotion(HomeLook.hover),
          opacity: onTap == null
              ? .4
              : hovered && strong
                  ? .88
                  : 1,
          child: AnimatedContainer(
            duration: calmMotion(HomeLook.hover),
            constraints: BoxConstraints(minHeight: height, minWidth: height),
            padding: EdgeInsets.symmetric(
              horizontal: small
                  ? (strong ? 14 : 12)
                  : text == null
                      ? 10
                      : (strong ? 22 : 14),
            ),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(height / 2),
              border: tone == CalmPillTone.outline
                  ? Border.all(
                      color:
                          selected ?? false ? HomeLook.accent : HomeLook.line)
                  : null,
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Icon(platformIcon(context, icon),
                      size: small ? 14 : 19, color: iconColor ?? color),
                if (icon != null && (text != null || badge > 0))
                  const SizedBox(width: 7),
                if (text != null)
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(
                        small ? 13 : 15,
                        weight: FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                if (badge > 0 && text != null) const SizedBox(width: 7),
                if (badge > 0)
                  Text(
                    badge > 99 ? '99+' : '$badge',
                    style: HomeLook.text(13,
                        weight: FontWeight.w500, color: HomeLook.accent),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Lifts a poster a little under the mouse and brings it closer.
class CalmLift extends StatelessWidget {
  const CalmLift({
    super.key,
    required this.lifted,
    this.radius = 12,
    this.by = 1.05,
    required this.child,
  });

  final bool lifted;

  /// Of the poster's corners.
  final double radius;
  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      GlassLift(lifted: lifted, radius: radius, by: by, child: child);
}

/// Fades and slides [child] in once, when something opens.
class CalmReveal extends StatelessWidget {
  const CalmReveal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: calmMotion(HomeLook.open),
        curve: Curves.easeOut,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -8 * (1 - t)),
            child: child,
          ),
        ),
        child: child,
      );
}

/// How much a row of [CalmTabs] stands out, where a page has more than one.
enum CalmTabsTone {
  /// The page's own, underlined.
  normal,

  /// Those of a part of the page: small, the chosen one on a quiet ground.
  quiet,
}

/// A row of words to choose one view from: capsules, the chosen one filled.
/// Android keeps words with a line under the open one.
class CalmTabs<T> extends StatelessWidget {
  const CalmTabs({
    super.key,
    this.tone = CalmTabsTone.normal,
    required this.values,
    required this.selected,
    required this.label,
    required this.keyOf,
    required this.onSelected,
    this.iconOf,
  });

  final CalmTabsTone tone;
  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final String Function(T value) keyOf;
  final ValueChanged<T> onSelected;

  /// A mark before those that are of another sort than the rest; a short line
  /// stands before the first of them.
  final IconData? Function(T value)? iconOf;

  @override
  Widget build(BuildContext context) {
    final apart =
        values.where((value) => iconOf?.call(value) != null).firstOrNull;
    if (isGlassLook(context)) return _capsules(context, apart);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Wrap(
      // A little closer on phones, where four have to share the row.
      spacing: switch (tone) {
        CalmTabsTone.normal => narrow ? 16 : 20,
        // Their grounds keep them apart.
        CalmTabsTone.quiet => 0,
      },
      children: [
        for (final value in values) ...[
          if (value == apart)
            SizedBox(
              height: 44,
              child: Center(
                widthFactor: 1,
                child: Container(width: 1, height: 18, color: HomeLook.line),
              ),
            ),
          CalmTap(
            key: ValueKey(keyOf(value)),
            onTap: () => onSelected(value),
            radius: tone == CalmTabsTone.quiet ? 16 : 8,
            selected: value == selected,
            builder: (context, hovered) => ConstrainedBox(
              // Taller when the text is set very large.
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                // The line is the text's own border: measured apart, it kept
                // the old width when Japanese or Korean letters came in late.
                child: AnimatedContainer(
                  duration: calmMotion(HomeLook.hover),
                  padding: tone == CalmTabsTone.quiet
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                      : const EdgeInsets.only(bottom: 4),
                  decoration: _ground(value == selected),
                  child: _word(value, value == selected || hovered),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// The iPhone's chips ([IosChips]), wrapping where they do not fit.
  Widget _capsules(BuildContext context, T? apart) {
    final quiet = tone == CalmTabsTone.quiet;
    return Wrap(
      spacing: quiet ? 2 : 8,
      children: [
        for (final value in values) ...[
          if (value == apart)
            SizedBox(
              height: 44,
              child: Center(
                widthFactor: 1,
                child: Container(
                  width: 1,
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: HomeLook.line,
                ),
              ),
            ),
          CalmTap(
            key: ValueKey(keyOf(value)),
            onTap: () => onSelected(value),
            radius: 22,
            selected: value == selected,
            builder: (context, hovered) =>
                _capsule(context, value, hovered: hovered, quiet: quiet),
          ),
        ],
      ],
    );
  }

  Widget _capsule(
    BuildContext context,
    T value, {
    required bool hovered,
    required bool quiet,
  }) {
    final on = value == selected;
    final fill = on
        ? (quiet ? HomeLook.fill : HomeLook.ink)
        : hovered
            ? (quiet ? HomeLook.fill : HomeLook.fillHover)
            : (quiet ? HomeLook.fill.withValues(alpha: 0) : HomeLook.fill);
    final color = on
        ? (quiet ? HomeLook.ink : HomeLook.background)
        : (quiet && !hovered ? HomeLook.muted : HomeLook.ink);
    const change = Duration(milliseconds: 260);
    final icon = iconOf?.call(value);
    return ConstrainedBox(
      // The capsule is lower than what answers to a click or a finger.
      constraints: const BoxConstraints(minHeight: 44),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: AnimatedContainer(
          duration: calmMotion(change),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(platformIcon(context, icon), size: 16, color: color),
                const SizedBox(width: 7),
              ],
              AnimatedDefaultTextStyle(
                duration: calmMotion(change),
                style: HomeLook.text(15, weight: FontWeight.w500, color: color),
                child: Text(label(value)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _word(T value, bool on) {
    final style = HomeLook.text(
      tone == CalmTabsTone.quiet ? 13 : 15,
      weight: FontWeight.w500,
      color: on ? HomeLook.ink : HomeLook.muted,
    );
    final text = Text(label(value), style: style);
    final icon = iconOf?.call(value);
    if (icon == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: on ? HomeLook.accent : HomeLook.muted),
        const SizedBox(width: 7),
        text,
      ],
    );
  }

  BoxDecoration _ground(bool on) => tone == CalmTabsTone.quiet
      ? BoxDecoration(
          color: on ? HomeLook.soft : HomeLook.soft.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(16),
        )
      : BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color:
                  on ? HomeLook.accent : HomeLook.accent.withValues(alpha: 0),
            ),
          ),
        );
}

/// The large heading every page of the wide shell starts with.
class CalmPageTitle extends StatelessWidget {
  const CalmPageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          // Smaller on phones, where it shares the row with a button.
          style: HomeLook.text(MediaQuery.sizeOf(context).width < 600 ? 24 : 36,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.1,
              tracking: -.03),
        ),
      );
}

/// Nothing here yet: what would be, and the way to get it.
class CalmEmpty extends StatelessWidget {
  const CalmEmpty({
    super.key,
    required this.text,
    this.action,
    this.onAction,
  });

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isGlassLook(context)) ...[
                const IosAppear(
                  child: ExcludeSemantics(
                    child: BrandLogo(nameless: true, height: 52),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              Text(
                text,
                textAlign: TextAlign.center,
                style: HomeLook.text(17, color: HomeLook.muted, height: 1.45),
              ),
              if (action != null) ...[
                const SizedBox(height: 18),
                CalmPill(
                  key: const ValueKey('calm-empty-action'),
                  text: action,
                  tone: CalmPillTone.accent,
                  onTap: onAction,
                ),
              ],
            ],
          ),
        ),
      );
}

/// A part of a page that could not be read, with a way to try again beside
/// it. A whole page says so with [CalmEmpty].
class RetryNote extends StatelessWidget {
  const RetryNote({
    super.key,
    required this.text,
    required this.action,
    required this.onRetry,
  });

  final String text;
  final String action;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final glass = isGlassLook(context);
    return Row(
      children: [
        Expanded(
          child: Text(text,
              style: HomeLook.text(glass ? 15 : 13,
                  color: HomeLook.muted, height: 1.4)),
        ),
        const SizedBox(width: 12),
        if (glass)
          CalmPill(text: action, tone: CalmPillTone.soft, onTap: onRetry)
        else
          TextButton(onPressed: onRetry, child: Text(action)),
      ],
    );
  }
}
