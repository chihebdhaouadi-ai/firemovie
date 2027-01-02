import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../../core/ios_motion.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/theme/ios_icons.dart';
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

// --- The glass look --------------------------------------------------------

/// A round button of a form: it closes it, adds something to it or sends it.
/// The circle is a little smaller than what answers to a finger.
class FormButton extends StatelessWidget {
  const FormButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
    this.busy = false,
    this.size = 38,
  });

  /// Closes what is being written.
  const FormButton.close({
    super.key,
    required this.label,
    required this.onTap,
  })  : icon = BootstrapIcons.x_lg,
        on = false,
        busy = false,
        size = 38;

  final IconData icon;

  /// For screen readers and as a tooltip.
  final String label;

  /// Null while it can do nothing.
  final VoidCallback? onTap;

  /// Filled with the accent: what sends or saves, or what is switched on.
  final bool on;

  /// Turns while something is on its way.
  final bool busy;
  final double size;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: busy ? null : onTap,
        radius: 22,
        label: label,
        tooltip: label,
        builder: (context, hovered) => SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedOpacity(
              duration: calmMotion(HomeLook.hover),
              opacity: onTap == null && !busy ? .4 : 1,
              child: AnimatedContainer(
                duration: calmMotion(HomeLook.hover),
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on
                      ? HomeLook.accent
                      : hovered
                          ? HomeLook.fillHover
                          : HomeLook.fill,
                ),
                child: busy
                    ? SizedBox.square(
                        dimension: size * .42,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: on ? HomeLook.onAccent : HomeLook.ink,
                        ),
                      )
                    : Icon(
                        platformIcon(context, icon),
                        size: size * .47,
                        color: on ? HomeLook.onAccent : HomeLook.ink,
                      ),
              ),
            ),
          ),
        ),
      );
}

/// Puts the circle of a [FormButton] on the edge of its form.
class FormEdge extends StatelessWidget {
  const FormEdge({super.key, this.atStart = true, required this.child});

  final bool atStart;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.translate(
      offset: Offset(atStart == rtl ? 3 : -3, 0),
      child: child,
    );
  }
}

/// The top of a form or of a sheet: the way out, and what this is.
class FormBar extends StatelessWidget {
  const FormBar({
    super.key,
    required this.title,
    required this.onClose,
    this.closeKey,
    this.end,
  });

  final String title;

  /// Null while it cannot be left.
  final VoidCallback? onClose;
  final Key? closeKey;
  final Widget? end;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: NavigationToolbar(
          // The circle, not its touch area, stands on the edge.
          leading: FormEdge(
            child: FormButton.close(
              key: closeKey,
              label: context.l10n.homeComposerCancel,
              onTap: onClose,
            ),
          ),
          middle: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(17,
                  weight: FontWeight.w600, color: HomeLook.ink),
            ),
          ),
          trailing: end,
        ),
      );
}

/// Whether the words give something away: sage while they do. Only its icon
/// where there is no room for the word.
class SpoilersChip extends StatelessWidget {
  const SpoilersChip({
    super.key,
    required this.on,
    required this.onChanged,
    this.named = true,
  });

  final bool on;
  final ValueChanged<bool>? onChanged;
  final bool named;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.composerSpoilers;
    final onChanged = this.onChanged;
    return Semantics(
      toggled: on,
      child: CalmTap(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged(!on);
              },
        radius: 22,
        label: text,
        tooltip: named ? null : text,
        builder: (context, hovered) {
          final color = on ? HomeLook.onAccent : HomeLook.ink;
          return SizedBox(
            height: 44,
            child: Center(
              widthFactor: 1,
              child: AnimatedContainer(
                duration: calmMotion(HomeLook.hover),
                height: 38,
                constraints: const BoxConstraints(minWidth: 38),
                padding: EdgeInsets.symmetric(horizontal: named ? 14 : 10),
                decoration: BoxDecoration(
                  color: on
                      ? HomeLook.accent
                      : hovered
                          ? HomeLook.fillHover
                          : HomeLook.fill,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      on
                          ? CupertinoIcons.eye_slash_fill
                          : CupertinoIcons.eye_slash,
                      size: 18,
                      color: color,
                    ),
                    if (named) ...[
                      const SizedBox(width: 7),
                      Text(text,
                          maxLines: 1,
                          style: HomeLook.text(15,
                              weight: FontWeight.w500, color: color)),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A part of a form on a ground of its own.
class FormGround extends StatelessWidget {
  const FormGround({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.radius = 16,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? HomeLook.fill,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      );
}

/// What went wrong, where it went wrong.
class FormProblem extends StatelessWidget {
  const FormProblem(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => IosAppear(
        rise: 6,
        child: Semantics(
          liveRegion: true,
          child: FormGround(
            color: HomeLook.danger.withValues(alpha: .13),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(CupertinoIcons.exclamationmark_circle,
                    size: 19, color: HomeLook.danger),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(text,
                      style:
                          HomeLook.text(15, color: HomeLook.ink, height: 1.35)),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The words of a form: nothing round them, the cursor in the accent.
InputDecoration bareField(String hint, TextStyle style, {int? hintLines}) =>
    InputDecoration(
      hintText: hint,
      hintMaxLines: hintLines,
      hintStyle: style.copyWith(color: HomeLook.muted),
      filled: false,
      isDense: true,
      // As high as the words on every system: with a mouse a field is less
      // high otherwise.
      visualDensity: VisualDensity.standard,
      counterText: '',
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
    );

/// From how many characters before the end a form counts them down.
const roomWarning = 300;

/// Lets what scrolls thin out under the bars over and under it.
class EdgeFade extends StatelessWidget {
  const EdgeFade(
      {super.key, this.top = 12, this.bottom = 20, required this.child});

  final double top;
  final double bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0x00FFFFFF),
            Color(0xFFFFFFFF),
            Color(0xFFFFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: [
            0,
            (top / rect.height).clamp(0.0, .5),
            1 - (bottom / rect.height).clamp(0.0, .5),
            1,
          ],
        ).createShader(rect),
        child: child,
      );
}
