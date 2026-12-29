import 'dart:typed_data';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/profile/data/profile_models.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/cover_ground.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/cover_sheet.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Saves {
  final covers = <XFile>[];
  int removed = 0;
  bool fail = false;
}

Future<void> _pump(
  WidgetTester tester,
  _Saves saves, {
  String? cover,
  Size size = const Size(560, 860),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: CoverSheet(
        profile: UserProfile(
          id: 7,
          username: 'cinephile',
          watched: 0,
          watchlist: 0,
          reviews: 0,
          coverUrl: cover,
        ),
        pickImage: () async => XFile.fromData(Uint8List.fromList([1, 2]),
            name: 'mine.jpg', path: 'mine.jpg', mimeType: 'image/jpeg'),
        onSave: (file) async {
          if (saves.fail) throw Exception('offline');
          saves.covers.add(file);
        },
        onRemove: () async => saves.removed++,
      ),
    ),
  ));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump(const Duration(milliseconds: 50));
}

/// Drawing the picture needs real time.
Future<void> _save(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.byKey(const Key('cover-save')));
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
}

void main() {
  testWidgets('every cover of the app becomes a PNG the server takes',
      (tester) async {
    await tester.runAsync(() async {
      for (final ground in [...CoverGround.gradients, ...CoverGround.colors]) {
        final png = await ground.png();
        expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47],
            reason: ground.name);
        expect(png.length, lessThan(5 * 1024 * 1024), reason: ground.name);
      }
    });
  });

  testWidgets('a gradient is saved only with Save', (tester) async {
    final saves = _Saves();
    await _pump(tester, saves);
    // Nothing chosen yet: Save does nothing.
    await _tap(tester, 'cover-save');
    expect(saves.covers, isEmpty);

    await _tap(tester, 'cover-sunset');
    expect(saves.covers, isEmpty);
    await _save(tester);
    expect(saves.covers.single.name, 'cover-sunset.png');
  });

  testWidgets('the last choice wins, colour or photo', (tester) async {
    final saves = _Saves();
    await _pump(tester, saves);
    await _tap(tester, 'cover-plain-navy');
    await _tap(tester, 'cover-photo');
    await _save(tester);
    expect(saves.covers.single.name, 'mine.jpg');
  });

  testWidgets('a cover can be removed when there is one', (tester) async {
    final saves = _Saves();
    await _pump(tester, saves);
    expect(find.text(_en.coverRemove), findsNothing);
    await _pump(tester, saves, cover: 'http://example.test/c.png');
    await _tap(tester, 'cover-remove');
    await tester.pump();
    expect(saves.removed, 1);
  });

  testWidgets('a cover that could not be saved says so and stays open',
      (tester) async {
    final saves = _Saves()..fail = true;
    await _pump(tester, saves);
    await _tap(tester, 'cover-photo');
    await _save(tester);
    expect(find.byKey(const Key('cover-failed')), findsOneWidget);
    expect(find.byKey(const Key('cover-sheet')), findsOneWidget);
  });

  for (final (size, language) in [
    (const Size(320, 560), 'ru'),
    (const Size(390, 760), 'ar'),
    (const Size(560, 860), 'fr'),
  ]) {
    testWidgets('fits $size in $language', (tester) async {
      await _pump(tester, _Saves(),
          size: size,
          locale: Locale(language),
          cover: 'http://example.test/c.png');
      await _tap(tester, 'cover-ink');
      expect(tester.takeException(), isNull);
    });
  }
}
