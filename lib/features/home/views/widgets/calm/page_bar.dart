import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../../core/theme/ios_icons.dart';
import 'calm_controls.dart';

/// Side of a bar button's tap area, and of the icon in it.
const _tap = 44.0;
const _icon = 22.0;

/// A round button at an end of a page's bar. On Android its icon, not its tap
/// area, stands on the column's edge: what is under it starts, or ends, on the
/// same line. In the glass look the button has a ground, and that does.
class _EdgeButton extends StatelessWidget {
  const _EdgeButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.atStart,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool atStart;

  @override
  Widget build(BuildContext context) {
    final glass = isGlassLook(context);
    final button = CalmTap(
      onTap: onTap,
      radius: _tap / 2,
      label: label,
      tooltip: label,
      builder: (context, hovered) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        width: _tap,
        height: _tap,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hovered
              ? HomeLook.fillHover
              : glass
                  ? HomeLook.fill
                  : HomeLook.fill.withValues(alpha: 0),
        ),
        child: Icon(icon, size: glass ? 19 : _icon, color: HomeLook.ink),
      ),
    );
    return glass ? button : BarEdge(atStart: atStart, child: button);
  }
}

/// Puts the icon of a [_tap] wide bar button on the column's edge, for the
/// buttons that bring their own menu.
class BarEdge extends StatelessWidget {
  const BarEdge({super.key, this.atStart = false, required this.child});

  final bool atStart;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // There the buttons have a ground, which stands on the edge itself.
    if (isGlassLook(context)) return child;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const out = (_tap - _icon) / 2;
    return Transform.translate(
      offset: Offset(atStart == rtl ? out : -out, 0),
      child: child,
    );
  }
}

/// The one way back from a page: the same arrow, size and place on all of
/// them. Over a picture it stands in a circle instead (`CoverButton`).
class PageBack extends StatelessWidget {
  const PageBack({super.key, this.onTap});

  /// Leaves the page when left out.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _EdgeButton(
        icon: AppIcons.backFor(context),
        label: context.l10n.overviewBack,
        onTap: onTap ?? () => Navigator.maybePop(context),
        atStart: true,
      );
}

/// What else can be done with the page's subject, at the end of its bar.
class PageMenu extends StatelessWidget {
  const PageMenu({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _EdgeButton(
        icon: platformIcon(context, AppIcons.more),
        label: label,
        onTap: onTap,
        atStart: false,
      );
}

/// The first row of a page in a wide window: back, then what can be done.
class PageBar extends StatelessWidget {
  const PageBar({super.key, required this.back, this.actions = const []});

  final Widget back;
  final List<Widget> actions;

  /// Over the bar, and between it and the page.
  static const top = 16.0;
  static const gap = 18.0;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: _tap,
        child: Row(children: [back, const Spacer(), ...actions]),
      );
}

/// The bar of a page that is a title and what it lists. Phones get a usual
/// app bar. In a wide window it stands over the page's column, not at the
/// window's edges: the way back, then the title under it.
class SubpageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SubpageAppBar({
    super.key,
    this.title,
    this.actions = const [],
    this.maxWidth = PageWidth.column,
    this.gutter = 16,
    this.destination = false,
    this.backKey,
  });

  /// Of the way back.
  final Key? backKey;
  final String? title;
  final List<Widget> actions;

  /// The page's own column.
  final double maxWidth;
  final double gutter;

  /// In the side bar, so a wide window needs no way back from it.
  final bool destination;

  // The most it takes; it is as tall as what is in it.
  @override
  Size get preferredSize => const Size.fromHeight(180);

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    if (!WindowSizeClass.of(context).hasSideNav) {
      // An app bar fills the height it is offered, and the most a wide window
      // needs is more than a phone's.
      return SizedBox(
        height: kToolbarHeight + MediaQuery.paddingOf(context).top,
        child: AppBar(
          backgroundColor: HomeLook.background,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          toolbarHeight: kToolbarHeight,
          centerTitle: isGlassLook(context),
          leading: backKey == null ? null : BackButton(key: backKey),
          title: title == null
              ? null
              : Text(title,
                  style: HomeLook.text(isGlassLook(context) ? 17 : 20,
                      weight: FontWeight.w600,
                      color: HomeLook.ink,
                      tracking: -.02)),
          actions: [
            ...actions,
            if (actions.isNotEmpty) const SizedBox(width: 4)
          ],
        ),
      );
    }
    return ColoredBox(
      color: HomeLook.background,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  gutter, destination ? 24 : PageBar.top, gutter, 14),
              child: destination
                  ? Row(children: [
                      Expanded(child: CalmPageTitle(title ?? '')),
                      ...actions,
                    ])
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageBar(back: PageBack(key: backKey), actions: actions),
                        if (title != null) ...[
                          const SizedBox(height: PageBar.gap),
                          CalmPageTitle(title),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
