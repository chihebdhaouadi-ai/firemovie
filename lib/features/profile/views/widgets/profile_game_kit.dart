import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/game_button.dart';

/// Game-style building blocks for the SAGE profile.
/// Three looks: RAISED (tappable), SUNK-IN + blue (selected), RECESSED (progress track).
///
/// Example:
///   Row(children: [
///     Expanded(child: GameStatCard(label: 'Reviews', value: '13', color: Color(0xFF6AA8FF))),
///     ...
///   ])
///   GameProgressBar(value: 11 / 250),
///   GameChip(label: 'helmi90', avatar: NetworkImage(url), onTap: () {}),

Color get _edge => AppPalette.current.calm
    ? AppPalette.current.panelBorder
    : themed(const Color(0xFF10141D), const Color(0xFFD6CFC2));
Color get _deep => AppPalette.current.calm
    ? AppPalette.current.surfaceRaised
    : themed(const Color(0xFF0B0E14), const Color(0xFFCFC8BA));

/// Raised dark panel.
class GameCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const GameCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _edge, width: 2),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              themed(const Color(0xFF2A3142), const Color(0xFFEEEAE1)),
              themed(const Color(0xFF1B2030), const Color(0xFFE6E0D5)),
            ],
          ),
          boxShadow: [
            BoxShadow(color: _deep, offset: Offset(0, 5)),
            BoxShadow(
                color: themed(Colors.black.withValues(alpha: .4),
                    const Color(0x221A1814)),
                offset: const Offset(0, 9),
                blurRadius: 12),
          ],
        ),
        child: child,
      );
}

/// Reviews / Reactions / Comments.
class GameStatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const GameStatCard(
      {super.key,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) => GameCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: themed(
                      const Color(0xFFAAB2C5), const Color(0xFF615B50)))),
          Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w600, color: color)),
        ]),
      );
}

/// Recessed track + glossy blue fill. Animates from 0 when it first appears.
class GameProgressBar extends StatelessWidget {
  final double value; // 0..1
  final double height;
  const GameProgressBar({super.key, required this.value, this.height = 14});

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: v),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height),
          border: Border.all(color: _edge, width: 2),
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                themed(const Color(0xFF05070B), const Color(0xFFCFC8BA)),
                _deep
              ]), // darker at the top = sunk in
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: t == 0 ? 0 : t.clamp(0.04, 1.0),
              heightFactor: 1,
              child: Stack(fit: StackFit.expand, children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF5B9BFF), Color(0xFF2B5FD0)]),
                  ),
                ),
                Positioned(
                  left: 4,
                  right: 4,
                  top: 2,
                  height: height * .3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Following / Followers chip = a small raised GameButton.
class GameChip extends StatelessWidget {
  final String label;
  final ImageProvider? avatar;
  final VoidCallback? onTap;
  const GameChip({super.key, required this.label, this.avatar, this.onTap});

  @override
  Widget build(BuildContext context) => GameButton(
        onPressed: onTap,
        radius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: const Color(0xFF2D4D78),
            backgroundImage: avatar,
            child: avatar == null
                ? Text(label.isEmpty ? '?' : label[0].toUpperCase(),
                    style: const TextStyle(fontSize: 12, color: Colors.white))
                : null,
          ),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                  color: themed(Colors.white, const Color(0xFF1A1814)),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  shadows: AppPalette.current.isDark
                      ? const [
                          Shadow(
                              color: Color(0x73000000), offset: Offset(0, 1.5))
                        ]
                      : null)),
        ]),
      );
}

/// Round icon button for back / search / bell / edit / camera.
/// Pass [icon] or [child] (for custom content such as an SVG). [tooltip] keeps it accessible.
class GameIconButton extends StatelessWidget {
  final IconData? icon;
  final Widget? child;
  final GameButtonStyle style;
  final double size;
  final String? tooltip;
  final VoidCallback? onPressed;
  const GameIconButton({
    super.key,
    this.icon,
    this.child,
    this.style = GameButtonStyle.dark,
    this.size = 22,
    this.tooltip,
    this.onPressed,
  }) : assert(icon != null || child != null);

  @override
  Widget build(BuildContext context) {
    final button = GameButton(
      style: style,
      radius: 30,
      padding: const EdgeInsets.all(9),
      onPressed: onPressed,
      child: child ??
          Icon(
            icon,
            size: size,
            // Quiet buttons are paper in light mode, so the icon is ink;
            // the blue (black in light mode) style keeps a white icon.
            color: identical(style, GameButtonStyle.dark)
                ? themed(Colors.white, const Color(0xFF1A1814))
                : Colors.white,
          ),
    );
    final message = tooltip;
    return message == null ? button : Tooltip(message: message, child: button);
  }
}
