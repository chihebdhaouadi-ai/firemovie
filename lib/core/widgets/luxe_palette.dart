import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// Calm, premium surfaces for SAGE navigation: matte fills, hairline borders
/// and one accent with a soft glow. Reads the current light or dark palette.
abstract final class LuxeColors {
  static AppPalette get _p => AppPalette.current;

  static Color get bg => _p.luxeBg;
  static Color get surface => _p.luxeSurface;
  static Color get surface2 => _p.luxeSurface2;
  static Color get hair => _p.luxeHair;
  static Color get text => _p.luxeText;
  static Color get muted => _p.luxeMuted;
  static Color get accent => _p.luxeAccent;
  static Color get accentHi => _p.luxeAccentHi;
  static Color get accentLo => _p.luxeAccentLo;

  /// Label and icon colour on an [accent] fill: black on the dark theme's
  /// white buttons, white on the light theme's black ones.
  static Color get onAccent =>
      accent.computeLuminance() > .5 ? const Color(0xFF0E0F12) : Colors.white;

  static LinearGradient get accentGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [accentHi, accentLo],
      );
}
