import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_theme.dart' show AppFonts;

/// The calm, premium look of the wide Home feed and its shell: warm white or
/// true black, soft greys and one sage accent, so posters bring the colour.
///
/// Kept apart from [AppPalette] while the look is only approved for Home;
/// other screens keep their palette. Text colours reach at least 4.5:1 on
/// [background], [card] and [soft] in both modes.
abstract final class HomeLook {
  static Color get background =>
      themed(const Color(0xFF000000), const Color(0xFFFBFAF7));
  static Color get card =>
      themed(const Color(0xFF121211), const Color(0xFFFFFFFF));

  /// Quiet fills: the search field, the selected nav row, hovered controls.
  /// A shade deeper on the phones' paper, where it would not show.
  static Color get soft => themed(
        const Color(0xFF1C1C1A),
        AppPalette.current.calm
            ? const Color(0xFFF1EFEA)
            : const Color(0xFFE6E1D6),
      );

  /// Under the mouse: a whole post or a person in a list. Quieter than
  /// [soft], which the buttons on it are filled with.
  static Color get hovered =>
      themed(const Color(0xFF111110), const Color(0xFFF7F4EE));
  static Color get line =>
      themed(const Color(0x1CFFFFFF), const Color(0x1A0A0A09));
  static Color get ink =>
      themed(const Color(0xFFE8E6E1), const Color(0xFF1F1E1B));
  static Color get body =>
      themed(const Color(0xFFC9C6BF), const Color(0xFF3D3B37));
  static Color get muted =>
      themed(const Color(0xFFA09D96), const Color(0xFF6A675F));

  /// Sage, the one accent.
  static Color get accent =>
      themed(const Color(0xFFA9C6B1), const Color(0xFF41604B));
  static Color get onAccent =>
      themed(const Color(0xFF0A0A09), const Color(0xFFFFFFFF));

  /// The top bar over scrolling content, with a blur behind it.
  static Color get glass =>
      themed(const Color(0x94000000), const Color(0xB3FBFAF7));

  static const hover = Duration(milliseconds: 180);
  static const open = Duration(milliseconds: 240);

  /// Height of the top bar.
  static const barHeight = 68.0;

  static const font = AppFonts.body;

  /// Sizes come from one scale: 12, 13, 15, 17, 20, 24 and 32. Weights are
  /// three: w400 to read, w500 for names, tabs and buttons, w600 for the
  /// names of pages and sections. What people write has [title].
  /// See docs/brand.md.
  ///
  /// [tracking] was chosen for a wider face; Plex is drawn snug, so half of a
  /// tightening is enough.
  static TextStyle text(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double tracking = 0,
  }) =>
      TextStyle(
        fontFamily: font,
        fontFamilyFallback: AppFonts.fallback,
        fontSize: size,
        fontWeight: weight,
        color: color ?? body,
        height: height,
        letterSpacing: size * (tracking < 0 ? tracking / 2 : tracking),
      );

  static TextStyle get heading =>
      text(17, weight: FontWeight.w600, color: ink, tracking: -.01);

  /// Over a section of the column beside the feed; nothing in it is louder.
  static TextStyle get sideTitle =>
      text(17, weight: FontWeight.w600, color: ink, tracking: -.01);

  /// What a post, a topic or a list is called: not bold, but larger and
  /// brighter than the words under it.
  static TextStyle title(double size, {double height = 1.25}) =>
      text(size, color: ink, height: height, tracking: -.015);

  /// The lead discussion's headline: smaller as the words get longer, so it
  /// stays a few lines tall.
  static TextStyle headline(int length, {bool narrow = false}) {
    final size = switch (length) {
      <= 90 => 24.0,
      <= 160 => 20.0,
      _ => 17.0,
    };
    return title(narrow && size > 20 ? 20 : size);
  }
}
