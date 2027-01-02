import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../streak/views/streak_button.dart';
import '../../../../core/widgets/bee_face.dart';
import '../../../../core/widgets/brand.dart';
import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../social/views/notices/notice_bell.dart';
import 'calm/calm_controls.dart';
import 'calm/compose_line.dart' show WriterFace;

/// One destination in [DesktopSideNav].
class DesktopNavItem {
  const DesktopNavItem({
    this.id,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selectedIcon,
    this.selected = false,
    this.badge = 0,
    this.dot = false,
    this.avatarUrl,
    this.name,
  });

  /// Names the row for the guided tour, which knows the ones that came from
  /// the top bar as `calm-…`.
  final String? id;

  /// Whose [avatarUrl] it is.
  final String? name;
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
    this.action,
    this.calm = false,
    this.onPost,
  });

  /// The look beside the calm top bar, which carries the wordmark and search:
  /// destinations, Post and at the bottom the person, on Home's colours.
  final bool calm;

  /// Post under the destinations of the [calm] look; none for guests.
  final VoidCallback? onPost;

  /// A call to action under the destinations (New take), when given.
  final DesktopNavAction? action;

  /// Main destinations, top to bottom.
  final List<DesktopNavItem> items;

  /// Pinned to the bottom (the profile).
  final List<DesktopNavItem> footer;
  final bool showLabels;
  final VoidCallback? onLogoTap;

  /// With the room round the panel, which floats beside the pages.
  static const labelledWidth = 296.0;
  static const railWidth = 108.0;
  static const _margin = 16.0;

  @override
  Widget build(BuildContext context) {
    if (calm) return _panel(context);
    final tokens = context.tokens;
    return Container(
      key: const ValueKey('desktop-side-nav'),
      width: showLabels ? labelledWidth : railWidth,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: BorderDirectional(end: BorderSide(color: LuxeColors.hair)),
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
              if (action case final action?) ...[
                SizedBox(height: tokens.spaceMd),
                _ActionButton(action: action, showLabel: showLabels),
              ],
              const Spacer(),
              for (final item in footer)
                _NavRow(item: item, showLabel: showLabels),
            ],
          ),
        ),
      ),
    );
  }

  /// The calm look: a panel of its own, rounded, a little in from the window's
  /// edges. Pictures of the pages run on behind it, so it is see-through.
  Widget _panel(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      key: const ValueKey('desktop-side-nav'),
      width: showLabels ? labelledWidth : railWidth,
      child: Padding(
        padding: const EdgeInsets.all(_margin),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? const Color(0xB81A1A19) : const Color(0xD9FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: HomeLook.line),
            boxShadow: [
              BoxShadow(
                color: Color(dark ? 0x40000000 : 0x12000000),
                blurRadius: 40,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(showLabels ? 14 : 10, 16,
                showLabels ? 14 : 10, showLabels ? 14 : 12),
            child: _calm(context),
          ),
        ),
      ),
    );
  }

  /// The wordmark, then destinations and Post, which scroll on very low
  /// windows, over the light and the person, who stay at the bottom.
  Widget _calm(BuildContext context) {
    final places = [
      for (final item in items)
        if (item.id != _themeId) item,
    ];
    return LayoutBuilder(
        builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Mark(compact: !showLabels, onTap: onLogoTap),
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Places(items: places, showLabels: showLabels),
                        if (onPost case final onPost?)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: _PostButton(
                                onTap: onPost, showLabel: showLabels),
                          ),
                      ],
                    ),
                  ),
                ),
                // Members only: a guest has no bucket.
                if (onPost != null)
                  StreakTile(
                      labels: showLabels,
                      roomy: constraints.maxHeight >= _roomy),
                for (final item in items)
                  if (item.id == _themeId)
                    KeyedSubtree(
                      key: ValueKey(item.id!),
                      child: _CalmNavRow(item: item, showLabel: showLabels),
                    ),
                for (final item in footer)
                  _Me(item: item, showLabel: showLabels),
              ],
            ));
  }

  /// A panel this high has room for the large bucket.
  static const _roomy = 600.0;

  static const _themeId = 'calm-theme';
}

/// The way home: the wordmark, or the bee where there is no room for it.
class _Mark extends StatelessWidget {
  const _Mark({required this.compact, required this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 16,
        label: context.l10n.navHome,
        builder: (context, _) => SizedBox(
          height: 48,
          child: Align(
            alignment:
                compact ? Alignment.center : AlignmentDirectional.centerStart,
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: compact ? 0 : 12),
              child: BrandLogo(nameless: compact, height: compact ? 34 : 32),
            ),
          ),
        ),
      );
}

/// The destinations, with one ground that slides to the open one.
class _Places extends StatelessWidget {
  const _Places({required this.items, required this.showLabels});

  final List<DesktopNavItem> items;
  final bool showLabels;

  static const _step = _CalmNavRow.height + _CalmNavRow.gap;

  @override
  Widget build(BuildContext context) {
    final at = items.indexWhere((item) => item.selected);
    return Stack(
      children: [
        // Kept where it was while a page of no destination is open.
        AnimatedPositioned(
          key: const ValueKey('side-nav-ground'),
          duration: motionDuration(context, IosMotion.move),
          curve: IosMotion.spring,
          top: (at < 0 ? 0 : at) * _step,
          left: 0,
          right: 0,
          height: _CalmNavRow.height,
          child: AnimatedOpacity(
            duration: calmMotion(HomeLook.hover),
            opacity: at < 0 ? 0 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: HomeLook.fill,
                borderRadius: BorderRadius.circular(_CalmNavRow.radius),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items)
              KeyedSubtree(
                key: switch (item.id) {
                  null => null,
                  final id when id.startsWith('calm-') => ValueKey(id),
                  final id => ValueKey('tour-nav-$id'),
                },
                child: _CalmNavRow(item: item, showLabel: showLabels),
              ),
          ],
        ),
      ],
    );
  }
}

/// Post, with the bee that stands for it on phones.
class _PostButton extends StatelessWidget {
  const _PostButton({required this.onTap, required this.showLabel});

  final VoidCallback onTap;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final post = context.l10n.homePost;
    return CalmTap(
      key: const ValueKey('calm-post'),
      onTap: onTap,
      radius: 24,
      label: post,
      tooltip: showLabel ? null : post,
      builder: (context, hovered) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: HomeLook.ink.withValues(alpha: hovered ? .88 : 1),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BeeFace(
              size: 25,
              color: HomeLook.background,
              eyeColor: HomeLook.ink,
            ),
            if (showLabel) ...[
              const SizedBox(width: 9),
              Text(
                post,
                style: HomeLook.text(15,
                    weight: FontWeight.w600, color: HomeLook.background),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CalmNavRow extends StatelessWidget {
  const _CalmNavRow({required this.item, required this.showLabel});

  final DesktopNavItem item;
  final bool showLabel;

  static const height = 46.0;
  static const gap = 4.0;
  static const radius = 16.0;

  @override
  Widget build(BuildContext context) {
    final selected = item.selected;
    final badge = item.badge;
    return Padding(
      padding: const EdgeInsets.only(bottom: gap),
      child: CalmTap(
        onTap: item.onTap,
        radius: radius,
        selected: selected,
        label: badge > 0 ? '${item.label}, $badge' : item.label,
        tooltip: showLabel ? null : item.label,
        builder: (context, hovered) {
          final ink = selected || hovered ? HomeLook.ink : HomeLook.body;
          final icon = AnimatedSwitcher(
            duration: motionDuration(context, IosMotion.release),
            switchInCurve: IosMotion.spring,
            // The old one is gone before the new one is seen twice.
            switchOutCurve: const Interval(.7, 1),
            transitionBuilder: (child, shown) => ScaleTransition(
              scale: Tween<double>(begin: .7, end: 1).animate(shown),
              child: child,
            ),
            child: Icon(
              platformIcon(context,
                  selected ? (item.selectedIcon ?? item.icon) : item.icon),
              key: ValueKey(selected),
              size: 21,
              color: selected ? HomeLook.accent : ink,
            ),
          );
          return AnimatedContainer(
            duration: calmMotion(HomeLook.hover),
            height: height,
            padding: EdgeInsets.symmetric(horizontal: showLabel ? 13 : 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              // The chosen one lies on the ground that slides under it.
              color: hovered && !selected
                  ? HomeLook.fill
                  : HomeLook.fill.withValues(alpha: 0),
            ),
            child: showLabel
                ? Row(
                    children: [
                      SizedBox(
                          width: 24,
                          child: BellSwing(count: badge, child: icon)),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(16,
                              weight: FontWeight.w500, color: ink),
                        ),
                      ),
                      if (badge > 0)
                        _Unread(count: badge)
                      else if (item.dot)
                        const _Unread(),
                    ],
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      BellSwing(count: badge, child: icon),
                      if (badge > 0 || item.dot)
                        const Align(
                          alignment: AlignmentDirectional(.38, -.5),
                          child: _Unread(),
                        ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

/// Something new: how many, or a dot where a number has no room or no
/// meaning.
class _Unread extends StatelessWidget {
  const _Unread({this.count});

  final int? count;

  @override
  Widget build(BuildContext context) => count == null
      ? Container(
          width: 9,
          height: 9,
          decoration:
              BoxDecoration(color: HomeLook.accent, shape: BoxShape.circle),
        )
      : Container(
          height: 22,
          constraints: const BoxConstraints(minWidth: 22),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: HomeLook.accent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            count! > 99 ? '99+' : '$count',
            style: HomeLook.text(12,
                weight: FontWeight.w500, color: HomeLook.onAccent, height: 1),
          ),
        );
}

/// The person at the bottom of the side bar: photo, name, and a way to their
/// profile.
class _Me extends StatelessWidget {
  const _Me({required this.item, required this.showLabel});

  final DesktopNavItem item;
  final bool showLabel;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: item.id == null ? null : ValueKey(item.id!),
        onTap: item.onTap,
        radius: 20,
        selected: item.selected,
        label: item.name == null ? item.label : '${item.label}, ${item.name}',
        tooltip: showLabel ? null : item.label,
        builder: (context, hovered) => AnimatedContainer(
          duration: calmMotion(HomeLook.hover),
          height: 56,
          padding: EdgeInsets.symmetric(horizontal: showLabel ? 8 : 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: item.selected || hovered
                ? HomeLook.fill
                : HomeLook.fill.withValues(alpha: 0),
          ),
          child: Row(
            mainAxisAlignment:
                showLabel ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              // A plain figure until the name is here.
              WriterFace(name: item.name, url: item.avatarUrl, size: 38),
              if (showLabel) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.name case final name?)
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.ink),
                        ),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(13, color: HomeLook.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.compact, this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
              child: BrandLogo(nameless: compact),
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
                            fontSize: 15,
                            fontWeight:
                                selected ? FontWeight.w500 : FontWeight.w500,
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
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

/// The side nav's one call to action, under the destinations. With
/// [choices] a tap opens a menu of them beside the button; otherwise it
/// calls [onTap].
class DesktopNavAction {
  const DesktopNavAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.choices = const [],
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final List<DesktopNavChoice> choices;
}

/// One thing the call to action can make: an icon, a name and one line on
/// what it is.
class DesktopNavChoice {
  const DesktopNavChoice({
    required this.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Key key;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

/// A filled pill with icon and label; a round icon button on the icon-only
/// rail, its label as the tooltip. In dark mode it is near-pure white with a
/// soft white glow, like the film page's Share your take button.
class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action, required this.showLabel});

  final DesktopNavAction action;
  final bool showLabel;

  static const _white = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFF3F4F7)],
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFF14110D) : AppColors.background;
    // 48 pt tall either way: a pill with a label, a circle without.
    final shape = BorderRadius.circular(24);
    Widget buildButton(VoidCallback? onTap) => Semantics(
          button: true,
          label: action.label,
          excludeSemantics: true,
          child: DecoratedBox(
            key: const ValueKey('desktop-nav-new-take'),
            decoration: BoxDecoration(
              gradient: dark ? _white : null,
              color: dark ? null : AppColors.accentGlow,
              borderRadius: shape,
              boxShadow: dark
                  ? [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: .22),
                        blurRadius: 22,
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: .10),
                        blurRadius: 48,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: shape,
                onTap: onTap,
                child: SizedBox(
                  height: 48,
                  width: showLabel ? double.infinity : 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(action.icon, size: showLabel ? 18 : 20, color: ink),
                      if (showLabel) ...[
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            action.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    final anchored = action.choices.isEmpty
        ? buildButton(action.onTap)
        : _ChoiceMenu(choices: action.choices, builder: buildButton);
    if (showLabel) return anchored;
    return Center(child: Tooltip(message: action.label, child: anchored));
  }
}

/// The Create menu: opens under the button (beside it on the icon rail),
/// one row per choice.
class _ChoiceMenu extends StatefulWidget {
  const _ChoiceMenu({required this.choices, required this.builder});

  final List<DesktopNavChoice> choices;

  /// Draws the button; it gets what opens and closes the menu.
  final Widget Function(VoidCallback toggle) builder;

  @override
  State<_ChoiceMenu> createState() => _ChoiceMenuState();
}

class _ChoiceMenuState extends State<_ChoiceMenu> {
  final _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, 8),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surfaceRaised),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.outline),
          ),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      ),
      menuChildren: [
        for (final choice in widget.choices)
          MenuItemButton(
            key: choice.key,
            onPressed: choice.onTap,
            style: ButtonStyle(
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            leadingIcon: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentGlow.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(choice.icon, size: 18, color: AppColors.accentGlow),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    choice.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    choice.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      builder: (context, controller, _) => widget.builder(
        () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
