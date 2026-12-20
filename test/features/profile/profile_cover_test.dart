import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_layout.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The profile header: a cover with the avatar over its wave edge, the name
/// and counts beside the avatar, the bio below, and no level or XP.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    String? coverUrl,
    VoidCallback? onEditCover,
    bool coverBusy = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ListView(children: [
          ProfileIdentityRow(
            username: 'cinephile',
            followers: 8,
            following: 3,
            bio: 'Films at midnight',
            topInset: 100,
            coverUrl: coverUrl,
            onEditCover: onEditCover,
            coverBusy: coverBusy,
          ),
        ]),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('cover spans the width above the name, counts and bio',
      (tester) async {
    await pump(tester);

    final cover = tester.getRect(find.byKey(const ValueKey('profile-cover')));
    expect(cover.width, 390);
    expect(cover.height, 100 + ProfileIdentityRow.coverHeight);

    final name = tester.getRect(find.text('cinephile'));
    final bio = tester.getRect(find.text('Films at midnight'));
    expect(name.top, greaterThanOrEqualTo(cover.bottom));
    expect(bio.top, greaterThan(name.bottom));
    expect(find.textContaining('followers'), findsOneWidget);
    expect(find.textContaining('following'), findsOneWidget);

    // Level and XP are gone from the profile.
    expect(find.textContaining('LEVEL'), findsNothing);
    expect(find.textContaining('XP'), findsNothing);
  });

  testWidgets('an uploaded cover is shown instead of the blurred avatar',
      (tester) async {
    await pump(tester, coverUrl: 'http://example.test/media/covers/c.png');
    expect(find.byKey(const ValueKey('profile-cover-image')), findsOneWidget);
  });

  testWidgets('without a cover the header still draws one', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('profile-cover-image')), findsNothing);
    expect(find.byKey(const ValueKey('profile-cover')), findsOneWidget);
  });

  testWidgets('Edit cover shows on your own profile and opens the picker',
      (tester) async {
    var taps = 0;
    await pump(tester, onEditCover: () => taps++);

    await tester.tap(find.text('Edit cover'));
    expect(taps, 1);
  });

  testWidgets('no Edit cover on someone else\'s profile', (tester) async {
    await pump(tester);
    expect(find.text('Edit cover'), findsNothing);
  });

  testWidgets('while a cover uploads, Edit cover waits', (tester) async {
    var taps = 0;
    await pump(tester, onEditCover: () => taps++, coverBusy: true);

    await tester.tap(find.text('Edit cover'), warnIfMissed: false);
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
