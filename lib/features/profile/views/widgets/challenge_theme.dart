import 'package:flutter/widgets.dart';

/// The look of one watch challenge: palette, optional painted backdrop and
/// an ambient Lottie loop. Every challenge card and sheet reads its colours
/// from here, so a new challenge only needs a new entry in [challengeTheme].
///
/// The palette is always dark (it sits on art), so text uses [onSurface] /
/// [onSurfaceMuted] in both app themes.
@immutable
class ChallengeTheme {
  const ChallengeTheme({
    required this.base,
    required this.surface,
    required this.accent,
    required this.glow,
    required this.onSurface,
    required this.onSurfaceMuted,
    this.backgroundAsset,
    this.backgroundAlignment = AlignmentDirectional.centerEnd,
    this.ambientLottie,
    this.ambientOpacity = 1,
    this.scrim = 1,
    this.ringStart,
    this.ringEnd,
  });

  /// The progress ring's gradient, start to end; defaults to [accent] and
  /// [glow].
  final Color? ringStart;
  final Color? ringEnd;

  Color get ringFrom => ringStart ?? accent;
  Color get ringTo => ringEnd ?? glow;

  /// Deepest colour: card fill, scrims, poster borders.
  final Color base;

  /// Raised colour: avatar backing, placeholders.
  final Color surface;

  /// Signature colour: reward tag, progress bar, ticks.
  final Color accent;

  /// Secondary light (moonlight, magic) used for the drifting glow and border.
  final Color glow;

  final Color onSurface;
  final Color onSurfaceMuted;

  /// Painted scene behind the card, cropped with [backgroundAlignment].
  final String? backgroundAsset;
  final AlignmentGeometry backgroundAlignment;

  /// Looping particles drawn above the backdrop, under the content.
  final String? ambientLottie;
  final double ambientOpacity;

  /// Multiplier for the readability scrims; raise it for bright, busy art.
  final double scrim;
}

const _gotham = ChallengeTheme(
  base: Color(0xFF0D1426),
  surface: Color(0xFF1E2C55),
  accent: Color(0xFF9DB8FF),
  glow: Color(0xFF9DB8FF),
  onSurface: Color(0xFFF3EFE6),
  onSurfaceMuted: Color(0xFFB8C2DC),
  backgroundAsset: 'assets/challenges/gotham_bg.jpg',
  ambientLottie: 'assets/lottie/ambient_gotham.json',
  scrim: 0.9,
  ringStart: Color(0xFF5B8CFF),
  ringEnd: Color(0xFFA86BFF),
);

const _wizarding = ChallengeTheme(
  base: Color(0xFF060A1C),
  surface: Color(0xFF16214D),
  accent: Color(0xFFF2C66D),
  glow: Color(0xFF6F96FF),
  onSurface: Color(0xFFF7F2E4),
  onSurfaceMuted: Color(0xFFC3CCE6),
  backgroundAsset: 'assets/challenges/wizarding_bg.jpg',
  ambientLottie: 'assets/lottie/ambient_wizarding.json',
  ringStart: Color(0xFFE8B44A),
  ringEnd: Color(0xFF7B5CFF),
);

const _arena = ChallengeTheme(
  base: Color(0xFF120604),
  surface: Color(0xFF3A140A),
  accent: Color(0xFFFFB347),
  glow: Color(0xFFFF6A2B),
  onSurface: Color(0xFFFFF4E6),
  onSurfaceMuted: Color(0xFFE9CDB6),
  backgroundAsset: 'assets/challenges/hunger_games_bg.jpg',
  ambientLottie: 'assets/lottie/ambient_hunger_games.json',
  ringStart: Color(0xFFFF8A2A),
  ringEnd: Color(0xFFFF3D3D),
);

/// Theme for a challenge key from the server; unknown keys get Gotham's
/// night palette so they still look finished.
ChallengeTheme challengeTheme(String key) => switch (key) {
      'wizarding' => _wizarding,
      'hunger_games' => _arena,
      'batman' => _gotham,
      _ => _gotham,
    };

/// Hands the current [ChallengeTheme] down the card/sheet subtree.
class ChallengeThemeScope extends InheritedWidget {
  const ChallengeThemeScope({
    super.key,
    required this.theme,
    required super.child,
  });

  final ChallengeTheme theme;

  static ChallengeTheme of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ChallengeThemeScope>()
          ?.theme ??
      _gotham;

  @override
  bool updateShouldNotify(ChallengeThemeScope oldWidget) =>
      oldWidget.theme != theme;
}
