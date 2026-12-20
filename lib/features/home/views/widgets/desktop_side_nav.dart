import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';

/// One destination in [DesktopSideNav].
class DesktopNavItem {
  const DesktopNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selectedIcon,
    this.selected = false,
    this.badge = 0,
    this.dot = false,
    this.avatarUrl,
  });

  final IconData icon;

  /// Filled variant shown while [selected].
  final IconData? selectedIcon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  /// Count in a red bubble (notifications); hidden at 0.
  final int badge;

  /// A small unread dot without a count (inbox).
  final bool dot;

  /// Draws this person's avatar instead of [icon] (profile).
  final String? avatarUrl;
}

/// Wide-window navigation down the start side, in the spirit of Instagram on
/// desktop: the wordmark, then one row per destination, the profile last.
///
/// With [showLabels] it is a 244 pt column with names; without, a 76 pt rail
/// of icons whose names are tooltips. The shell picks one from the window
/// size class (see `WindowSizeClass`).
class DesktopSideNav extends StatelessWidget {
  const DesktopSideNav({
    super.key,
    required this.items,
    required this.footer,
    required this.showLabels,
    this.onLogoTap,
  });

  /// Main destinations, top to bottom.
  final List<DesktopNavItem> items;

  /// Pinned to the bottom (the profile).
  final List<DesktopNavItem> footer;
  final bool showLabels;
  final VoidCallback? onLogoTap;

  static const labelledWidth = 244.0;
  static const railWidth = 76.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      key: const ValueKey('desktop-side-nav'),
      width: showLabels ? labelledWidth : railWidth,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: BorderDirectional(
          end: BorderSide(color: LuxeColors.hair),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: showLabels ? tokens.spaceMd : tokens.spaceSm,
            vertical: tokens.spaceLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Wordmark(compact: !showLabels, onTap: onLogoTap),
              SizedBox(height: tokens.spaceLg + tokens.spaceSm),
              for (final item in items)
                _NavRow(item: item, showLabel: showLabels),
              const Spacer(),
              for (final item in footer)
                _NavRow(item: item, showLabel: showLabels),
            ],
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.compact, this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppFonts.brand,
      fontWeight: FontWeight.w900,
      letterSpacing: compact ? 0 : 2,
      fontSize: compact ? 24 : 22,
      color: AppColors.textPrimary,
    );
    return Semantics(
      header: true,
      button: onTap != null,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment:
                compact ? Alignment.center : AlignmentDirectional.centerStart,
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: compact ? 0 : 12),
              child: Text(compact ? 'F' : 'FILMSAGE', style: style),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatefulWidget {
  const _NavRow({required this.item, required this.showLabel});

  final DesktopNavItem item;
  final bool showLabel;

  @override
  State<_NavRow> createState() => _NavRowState();
}

class _NavRowState extends State<_NavRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final selected = item.selected;
    final ink = selected ? AppColors.textPrimary : AppColors.textSecondary;
    final icon = _NavIcon(item: item, color: ink);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          onHover: (hovering) => setState(() => _hover = hovering),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration:
                motionDuration(context, const Duration(milliseconds: 120)),
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.symmetric(
              horizontal: widget.showLabel ? 12 : 0,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _hover ? AppColors.surface : Colors.transparent,
            ),
            child: widget.showLabel
                ? Row(
                    children: [
                      icon,
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ink,
                            fontSize: 16,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  )
                : Center(child: icon),
          ),
        ),
      ),
    );
    final labelled = Semantics(
      button: true,
      selected: selected,
      label: item.badge > 0 ? '${item.label}, ${item.badge}' : item.label,
      onTap: item.onTap,
      excludeSemantics: true,
      child: row,
    );
    // Icon-only rail: the name appears on hover.
    return widget.showLabel
        ? labelled
        : Tooltip(
            message: item.label,
            preferBelow: false,
            child: labelled,
          );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.item, required this.color});

  final DesktopNavItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const size = 24.0;
    final url = item.avatarUrl;
    final Widget glyph = url != null && url.startsWith('http')
        ? Container(
            width: size + 4,
            height: size + 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: item.selected
                  ? Border.all(color: AppColors.textPrimary, width: 2)
                  : null,
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: 96,
                errorWidget: (_, __, ___) =>
                    Icon(BootstrapIcons.person, size: size, color: color),
              ),
            ),
          )
        : Icon(
            item.selected ? (item.selectedIcon ?? item.icon) : item.icon,
            size: size,
            color: color,
          );
    if (item.badge <= 0 && !item.dot) return glyph;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        glyph,
        PositionedDirectional(
          top: -4,
          end: item.badge > 0 ? -8 : -2,
          child: item.badge > 0
              ? Container(
                  constraints:
                      const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0245E),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: Text(
                    item.badge > 99 ? '99+' : '${item.badge}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0245E),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                ),
        ),
      ],
    );
  }
}
