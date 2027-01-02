import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/home_look.dart';

/// Whether to draw BFilm's own look: glass surfaces, capsules and SF-style
/// icons. It began in the iPhone app and is the web's and the Mac app's too;
/// the Android app keeps Material's ways.
bool isGlassLook(BuildContext context) =>
    kIsWeb ||
    switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

/// A blurred, translucent surface with a hairline edge, for controls that
/// float over posters and scrolling pages.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 32,
    this.dense = false,
  });

  final Widget child;
  final double radius;

  /// For panels full of words, which need more of a ground to be read on.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: Color(dark ? 0x33000000 : 0x14000000),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: dark
                  ? Color(dense ? 0xE61E1E1D : 0xB3232322)
                  : Color(dense ? 0xF0FFFFFF : 0xC7FFFFFF),
              borderRadius: shape,
              border: Border.all(color: HomeLook.line),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The one-column pages of a phone, in the app or in a browser. Wide windows
/// have a side bar and pages of their own.
bool isGlassPhone(BuildContext context) =>
    isGlassLook(context) && MediaQuery.sizeOf(context).width < 640;

/// [ios] where the glass look is drawn, [other] everywhere else.
IconData iosIcon(BuildContext context, IconData ios, IconData other) =>
    isGlassLook(context) ? ios : other;

/// The large pages of the glass look: anything wider than a phone, with or
/// without a side panel beside it.
bool isGlassRoomy(BuildContext context) =>
    isGlassLook(context) && !isGlassPhone(context);

/// [style] of a name that opens something, while the mouse is on it: in the
/// accent where the glass look is drawn, underlined elsewhere. What is in the
/// accent already turns to the ink.
TextStyle hoverStyle(BuildContext context, TextStyle style,
    {required bool hovered}) {
  if (!hovered) return style;
  if (!isGlassLook(context)) {
    return style.copyWith(decoration: TextDecoration.underline);
  }
  return style.copyWith(
      color: style.color == HomeLook.accent ? HomeLook.ink : HomeLook.accent);
}
