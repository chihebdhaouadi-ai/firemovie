import 'package:film_wise_mobile/core/theme/app_icons.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/phone_bars.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String>> pumpBar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tapped = <String>[];
    PhoneNavItem item(String id) => PhoneNavItem(
          id: id,
          icon: CupertinoIcons.compass,
          label: id,
          onTap: () => tapped.add(id),
        );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        bottomNavigationBar: PhoneNavBar(
          before: [item('explore'), item('search')],
          after: [item('collections'), item('inbox')],
          onPost: () => tapped.add('post'),
        ),
      ),
    ));
    return tapped;
  }

  testWidgets('iPhone: Search stands apart, to the right of the capsule', (
    tester,
  ) async {
    final tapped = await pumpBar(tester);
    double x(String id) =>
        tester.getCenter(find.byKey(ValueKey('phone-nav-$id'))).dx;

    expect(x('search'), greaterThan(x('inbox')));
    for (final id in ['explore', 'search', 'collections', 'inbox', 'post']) {
      await tester.tap(find.byKey(ValueKey('phone-nav-$id')));
    }
    expect(tapped, ['explore', 'search', 'collections', 'inbox', 'post']);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('elsewhere: Search keeps its place in the strip', (tester) async {
    await pumpBar(tester);
    expect(
      tester.getCenter(find.byKey(const ValueKey('phone-nav-search'))).dx,
      lessThan(
        tester.getCenter(find.byKey(const ValueKey('phone-nav-post'))).dx,
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('iPhone: one pill slides to the chosen place', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chosen = ValueNotifier('explore');
    final small = ValueNotifier(false);
    addTearDown(chosen.dispose);
    addTearDown(small.dispose);
    PhoneNavItem item(String id) => PhoneNavItem(
          id: id,
          icon: CupertinoIcons.compass,
          label: id,
          selected: chosen.value == id,
          onTap: () => chosen.value = id,
        );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ValueListenableBuilder(
        valueListenable: chosen,
        builder: (context, _, __) => Scaffold(
          bottomNavigationBar: PhoneNavBar(
            before: [item('explore'), item('search')],
            after: [item('collections'), item('inbox')],
            onPost: () {},
            small: small,
          ),
        ),
      ),
    ));
    final pill = find.byKey(const ValueKey('phone-nav-pill'));
    Offset middle(String id) =>
        tester.getCenter(find.byKey(ValueKey('phone-nav-$id')));
    for (final id in ['explore', 'collections', 'inbox']) {
      await tester.tap(find.byKey(ValueKey('phone-nav-$id')));
      await tester.pumpAndSettle();
      expect(tester.getCenter(pill).dx, closeTo(middle(id).dx, 1), reason: id);
    }

    // Lower while someone reads, in the same room, and still working.
    final bar = find.byKey(const ValueKey('phone-nav-bar'));
    final room = tester.getSize(bar);
    final tall = tester.getSize(pill).height;
    small.value = true;
    await tester.pumpAndSettle();
    expect(tester.getSize(bar), room);
    expect(tester.getSize(pill).height, lessThan(tall));
    expect(find.text('inbox'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('phone-nav-explore')));
    expect(chosen.value, 'explore');
    small.value = false;
    await tester.pumpAndSettle();
    expect(find.text('inbox'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final platform in const [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('back and forward point the way people read',
        variant: TargetPlatformVariant.only(platform), (tester) async {
      Future<(IconData, IconData)> icons(TextDirection direction) async {
        late (IconData, IconData) found;
        await tester.pumpWidget(MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Builder(builder: (context) {
              found = (AppIcons.backFor(context), AppIcons.forwardFor(context));
              return const SizedBox();
            }),
          ),
        ));
        return found;
      }

      final ltr = await icons(TextDirection.ltr);
      final rtl = await icons(TextDirection.rtl);
      // None of them turns by itself, so they have to be other icons.
      for (final icon in [ltr.$1, ltr.$2, rtl.$1, rtl.$2]) {
        expect(icon.matchTextDirection, isFalse);
      }
      expect(rtl.$1, isNot(ltr.$1));
      expect(rtl.$2, isNot(ltr.$2));
      if (platform == TargetPlatform.iOS) {
        expect(rtl, (ltr.$2, ltr.$1));
      }
    });
  }
}
