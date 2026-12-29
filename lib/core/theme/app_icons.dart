import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

/// The app's shared icons. Everything is drawn from Bootstrap Icons, so
/// arrows, close marks and menus share one stroke weight and shape.
///
/// Use these for navigation and common actions instead of picking a
/// Bootstrap variant by hand, so the same action always looks the same.
abstract final class AppIcons {
  /// Back. Use [backFor] where the layout can be right-to-left.
  ///
  /// An arrow, so it is never taken for the chevrons that move a row of
  /// films or open a page.
  static const back = BootstrapIcons.arrow_left;

  /// Forward, or "opens a page". Use [forwardFor] where the layout can be
  /// right-to-left.
  static const forward = BootstrapIcons.chevron_right;

  static const expand = BootstrapIcons.chevron_down;
  static const collapse = BootstrapIcons.chevron_up;
  static const close = BootstrapIcons.x_lg;
  static const more = BootstrapIcons.three_dots_vertical;
  static const menu = BootstrapIcons.list;
  static const search = BootstrapIcons.search;
  static const add = BootstrapIcons.plus_lg;
  static const check = BootstrapIcons.check_lg;
  static const share = BootstrapIcons.send;
  static const external = BootstrapIcons.box_arrow_up_right;

  static bool _rtl(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  /// Back arrow that points the right way for the reading direction.
  static IconData backFor(BuildContext context) =>
      _rtl(context) ? BootstrapIcons.arrow_right : back;

  /// Forward arrow that points the right way for the reading direction.
  static IconData forwardFor(BuildContext context) =>
      _rtl(context) ? BootstrapIcons.chevron_left : forward;
}

/// Theme hook so the back, close and drawer buttons Flutter adds on its own
/// (AppBar leading, BackButton, CloseButton) use the app icons too.
final appActionIconTheme = ActionIconThemeData(
  backButtonIconBuilder: (context) => Icon(AppIcons.backFor(context), size: 22),
  closeButtonIconBuilder: (context) => const Icon(AppIcons.close, size: 20),
  drawerButtonIconBuilder: (context) => const Icon(AppIcons.menu),
  endDrawerButtonIconBuilder: (context) => const Icon(AppIcons.menu),
);
