import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/theme/home_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  tearDown(() => AppPalette.current = AppPalette.dark);

  test('dark palette is black and white: pearl accent and buttons', () {
    expect(AppPalette.dark.background, const Color(0xFF151515));
    expect(AppPalette.dark.accent, const Color(0xFFF2F3F5));
    expect(AppPalette.dark.primaryButton, const Color(0xFFFFFFFF));
    expect(AppPalette.dark.onPrimaryButton, const Color(0xFF0E0F12));
    expect(AppPalette.dark.luxeBg, const Color(0xFF0E0F12));
  });

  test('button labels contrast with the dark buttons', () {
    expect(
        _contrast(
            AppPalette.dark.primaryButton, AppPalette.dark.onPrimaryButton),
        greaterThan(7));
  });

  test('AppColors follow the current palette', () {
    AppPalette.current = AppPalette.light;
    expect(AppColors.background, AppPalette.light.background);
    expect(AppColors.primaryButton, AppPalette.light.primaryButton);
    AppPalette.current = AppPalette.dark;
    expect(AppColors.background, const Color(0xFF151515));
  });

  test('light text colours reach 4.5:1 on page and card surfaces', () {
    const p = AppPalette.light;
    for (final text in [p.textPrimary, p.textSecondary, p.textMuted]) {
      expect(_contrast(text, p.background), greaterThanOrEqualTo(4.5));
      expect(_contrast(text, p.surface), greaterThanOrEqualTo(4.5));
    }
    expect(_contrast(p.onPrimaryButton, p.primaryButton),
        greaterThanOrEqualTo(4.5));
  });

  test('paletteFor resolves system mode from the device brightness', () {
    expect(AppThemeMode.paletteFor(ThemeMode.light, Brightness.dark),
        AppPalette.light);
    expect(AppThemeMode.paletteFor(ThemeMode.dark, Brightness.light),
        AppPalette.dark);
    expect(AppThemeMode.paletteFor(ThemeMode.system, Brightness.light),
        AppPalette.light);
    expect(AppThemeMode.paletteFor(ThemeMode.system, Brightness.dark),
        AppPalette.dark);
  });

  test('the chosen mode is saved and restored, dark by default', () async {
    SharedPreferences.setMockInitialValues({});
    await AppThemeMode.load();
    expect(AppThemeMode.current.value, ThemeMode.dark);

    await AppThemeMode.select(ThemeMode.light);
    AppThemeMode.current.value = ThemeMode.dark;
    await AppThemeMode.load();
    expect(AppThemeMode.current.value, ThemeMode.light);
  });

  group('wide windows', () {
    tearDown(() => AppPalette.current = AppPalette.dark);

    test('have their own palette in each mode', () {
      AppPalette pick(ThemeMode mode, {bool wide = true}) =>
          AppThemeMode.paletteFor(mode, Brightness.light, wide: wide);
      expect(pick(ThemeMode.light), same(AppPalette.calmLight));
      expect(pick(ThemeMode.dark), same(AppPalette.calmDark));
      expect(pick(ThemeMode.system), same(AppPalette.calmLight));
      expect(pick(ThemeMode.dark, wide: false), same(AppPalette.dark));
    });

    for (final palette in [AppPalette.calmLight, AppPalette.calmDark]) {
      test('${palette.brightness.name} matches HomeLook and stays readable',
          () {
        AppPalette.current = palette;
        expect(palette.background, HomeLook.background);
        expect(palette.surface, HomeLook.card);
        expect(palette.surfaceRaised, HomeLook.soft);
        expect(palette.luxeHair, HomeLook.line);
        expect(palette.textPrimary, HomeLook.ink);
        expect(palette.textSecondary, HomeLook.body);
        expect(palette.textMuted, HomeLook.muted);
        expect(palette.accent, HomeLook.accent);
        double contrast(Color a, Color b) {
          final (x, y) = (a.computeLuminance(), b.computeLuminance());
          return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
        }

        for (final text in [
          palette.textPrimary,
          palette.textSecondary,
          palette.textMuted,
          palette.accent,
          palette.error,
        ]) {
          for (final behind in [
            palette.background,
            palette.surface,
            palette.surfaceRaised,
          ]) {
            expect(contrast(text, behind), greaterThanOrEqualTo(4.5),
                reason: '$text on $behind');
          }
        }
        expect(contrast(palette.outline, palette.surface),
            greaterThanOrEqualTo(3));
      });
    }
  });
}
