import 'package:flutter/widgets.dart';

/// Material 3 window size classes: the one breakpoint vocabulary for the app.
///
/// Layout decisions read the window's *width*, never the platform, so a
/// narrow browser window gets the phone layout and a wide one the desktop
/// layout, wherever the app runs.
enum WindowSizeClass {
  /// Under 600 pt: phones. Bottom navigation, one column.
  compact,

  /// 600–840 pt: small tablets and narrow windows. Still the phone shell.
  medium,

  /// 840–1200 pt: icon-only side navigation, one centred column.
  expanded,

  /// 1200–1600 pt: side navigation with labels, the feed and a right rail.
  large,

  /// 1600 pt and wider: as [large], with more room around the columns.
  extraLarge;

  /// The class for a window [width] in logical pixels.
  static WindowSizeClass forWidth(double width) => switch (width) {
        < 600 => WindowSizeClass.compact,
        < 840 => WindowSizeClass.medium,
        < 1200 => WindowSizeClass.expanded,
        < 1600 => WindowSizeClass.large,
        _ => WindowSizeClass.extraLarge,
      };

  /// The class for the current window. Rebuilds only on size changes.
  static WindowSizeClass of(BuildContext context) =>
      forWidth(MediaQuery.sizeOf(context).width);

  /// Desktop shell: side navigation instead of the bottom bar.
  bool get hasSideNav => index >= WindowSizeClass.expanded.index;

  /// Side navigation shows labels next to its icons.
  bool get hasNavLabels => index >= WindowSizeClass.large.index;

  /// A right rail (trending, upcoming) sits beside the feed.
  bool get hasRightRail => index >= WindowSizeClass.large.index;
}
