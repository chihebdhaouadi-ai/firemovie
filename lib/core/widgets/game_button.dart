import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../motion.dart';
import '../theme/app_palette.dart';
import 'ios_glass.dart';
import 'luxe_palette.dart';

/// SAGE pill button, styled like the selected Home tab. Usage:
///   GameButton(label: 'Add film', icon: BootstrapIcons.plus_lg, style: GameButtonStyle.blue, onPressed: () {})
///   GameButton(label: 'Explore', style: GameButtonStyle.blue, pressed: true, onPressed: () {})
class GameButtonStyle {
  final Color top, bottom, edge;
  const GameButtonStyle(this.top, this.bottom, this.edge);
  static const dark =
      GameButtonStyle(Color(0xFF4C566B), Color(0xFF262D3D), Color(0xFF10141D));
  static const blue =
      GameButtonStyle(Color(0xFF4A8CF0), Color(0xFF2A57B8), Color(0xFF12306F));
}

class GameButton extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final Widget?
      child; // custom content (e.g. your own icon), overrides label/icon
  final GameButtonStyle style;
  final VoidCallback? onPressed;
  final bool pressed; // selected state (for tabs)
  final double radius;
  final EdgeInsets padding;

  /// As wide as it is given; the older look is that by itself.
  final bool expand;

  const GameButton({
    super.key,
    this.label,
    this.icon,
    this.child,
    this.style = GameButtonStyle.dark,
    this.onPressed,
    this.pressed = false,
    this.radius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
    this.expand = false,
  });

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    // The glass look has one kind of button. Its own content stays as it is.
    if (isGlassLook(context) && widget.child == null) {
      final strong =
          widget.pressed || !identical(widget.style, GameButtonStyle.dark);
      return CalmPill(
        text: widget.label,
        icon: widget.icon,
        tone: strong ? CalmPillTone.ink : CalmPillTone.soft,
        expand: widget.expand,
        onTap: widget.onPressed,
      );
    }
    final s = widget.pressed ? GameButtonStyle.blue : widget.style;
    // One button look for the whole app, matching the selected "You" tab:
    // a rounded pill with the blue accent gradient and a soft glow. The dark
    // style is the quiet version: matte surface with a hairline border.
    final quiet = identical(s, GameButtonStyle.dark);
    final gradient = identical(s, GameButtonStyle.blue)
        ? LuxeColors.accentGradient
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [s.top, s.bottom],
          );
    // Light mode: quiet buttons are paper with ink text; the primary (blue)
    // style becomes a black button with a white label.
    final lightMode = !AppPalette.current.isDark;
    final textColor = s.bottom.computeLuminance() > .5
        ? const Color(0xFF1A1300)
        : (lightMode && quiet ? LuxeColors.text : Colors.white);
    // The primary style sits on the luxe accent: white in dark mode.
    final labelColor = identical(s, GameButtonStyle.blue) && !lightMode
        ? LuxeColors.onAccent
        : textColor;

    final content = widget.child ??
        Row(mainAxisSize: MainAxisSize.min, children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 20, color: labelColor),
            const SizedBox(width: 8),
          ],
          if (widget.label != null)
            Flexible(
              child: Text(
                widget.label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: labelColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  letterSpacing: .2,
                ),
              ),
            ),
        ]);

    final radius =
        BorderRadius.circular(widget.radius.clamp(10, 14).toDouble());

    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : .45,
        child: GestureDetector(
          // Disabled: no press animation and no tap for screen readers.
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: enabled ? () => setState(() => _down = false) : null,
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _down ? .97 : 1,
            duration:
                motionDuration(context, const Duration(milliseconds: 110)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                color: quiet ? LuxeColors.surface2 : null,
                gradient: quiet ? null : gradient,
                border: quiet ? Border.all(color: LuxeColors.hair) : null,
                boxShadow: quiet
                    ? null
                    : [
                        BoxShadow(
                          color: identical(s, GameButtonStyle.blue)
                              ? (lightMode
                                  ? const Color(0x401A1814)
                                  : LuxeColors.accent.withValues(alpha: .18))
                              : s.top.withValues(alpha: .35),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              // 44 pt minimum touch target, whatever the padding.
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: widget.padding,
                  child:
                      Center(widthFactor: 1, heightFactor: 1, child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
