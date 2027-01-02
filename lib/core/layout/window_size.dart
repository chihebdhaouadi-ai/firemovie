import 'package:flutter/widgets.dart';

/// How wide pages grow in a large window. They share these, so that their
/// edges stay in line when going from one to another.
abstract final class PageWidth {
  /// Collections, profiles, films and lists; Explore with its side column.
  static const page = 1328.0;

  /// The wider of the two columns most pages have, the one beside it and the
  /// room between them.
  static const main = 880.0;
  static const side = 400.0;
  static const gap = 48.0;

  /// Pages that are one list, such as Notifications and Search.
  static const column = 800.0;

  /// A post and its replies.
  static const post = 960.0;
}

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

  /// 1200–1600 pt: side navigation with labels, room for a second column.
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
}
