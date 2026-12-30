import 'package:film_wise_mobile/core/layout/window_size.dart';
import 'package:film_wise_mobile/core/theme/app_icons.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/page_bar.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The icon stands in the middle of its tap area.
  const half = 11;

  Future<void> open(WidgetTester tester, Size size,
      {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: SubpageAppBar(
                  title: 'Genres',
                  actions: [PageMenu(label: 'More', onTap: () {})],
                ),
                body: const Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                      key: Key('body'),
                      width: PageWidth.column - 2 * 16,
                      height: 40),
                ),
              ),
            ),
          ),
          child: const Text('go'),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('wide: arrow, title and page start on one line', (tester) async {
    await open(tester, const Size(1440, 900));
    final body = tester.getRect(find.byKey(const Key('body')));
    expect(tester.getCenter(find.byIcon(AppIcons.back)).dx - half, body.left);
    expect(tester.getRect(find.text('Genres')).left, body.left);
    expect(tester.getCenter(find.byIcon(AppIcons.more)).dx + half, body.right);
    await tester.tap(find.byType(PageBack));
    await tester.pumpAndSettle();
    expect(find.text('go'), findsOneWidget);
  });

  testWidgets('right to left it is turned round', (tester) async {
    await open(tester, const Size(1440, 900), locale: const Locale('ar'));
    final body = tester.getRect(find.byKey(const Key('body')));
    final back =
        find.descendant(of: find.byType(PageBack), matching: find.byType(Icon));
    expect(tester.getCenter(back).dx + half, body.right);
    expect(tester.getCenter(find.byIcon(AppIcons.more)).dx - half, body.left);
  });

  testWidgets('phones: a usual bar, no taller', (tester) async {
    await open(tester, const Size(390, 844));
    expect(find.byIcon(AppIcons.back), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('body'))).top, kToolbarHeight);
  });
}
