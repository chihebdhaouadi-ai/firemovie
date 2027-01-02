import 'dart:ui' show PointerDeviceKind;

import 'package:film_wise_mobile/core/layout/window_size.dart';
import 'package:film_wise_mobile/core/theme/app_icons.dart';
import 'package:film_wise_mobile/core/theme/ios_icons.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_intro.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:film_wise_mobile/core/widgets/ios_glass.dart';
import 'package:film_wise_mobile/core/theme/home_look.dart';
import 'package:film_wise_mobile/core/widgets/app_sheet.dart';
import 'package:film_wise_mobile/core/widgets/glass_lift.dart';
import 'package:film_wise_mobile/core/widgets/glass_segments.dart';
import 'package:film_wise_mobile/core/widgets/page_art.dart';
import 'package:film_wise_mobile/core/widgets/row_ends.dart';
import 'package:film_wise_mobile/core/widgets/under_top_bar.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_controls.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_poster.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/page_bar.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/poster_fan.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/titled_page.dart';
import 'package:film_wise_mobile/features/home/views/widgets/desktop_side_nav.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The parts wide pages of the glass look are built from. The web draws the
/// same look; tests cannot be the web, so they ask for it as the iPhone app.
final _glass = TargetPlatformVariant.only(TargetPlatform.iOS);
final _android = TargetPlatformVariant.only(TargetPlatform.android);

const _wide = Size(1800, 1000);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = _wide,
    Locale locale = const Locale('en'),
    bool still = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: child,
    ));
    await tester.pump();
  }

  Future<TestGesture> mouse(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    return mouse;
  }

  testWidgets('sharing is a paper plane, as in the chat it goes to',
      variant: _glass, (tester) async {
    late IconData icon;
    await pump(tester, Builder(builder: (context) {
      icon = platformIcon(context, AppIcons.share);
      return const SizedBox();
    }));
    expect(icon, CupertinoIcons.paperplane);
  });

  testWidgets('a cover is clear down to the photo and gone at its foot',
      variant: _glass, (tester) async {
    await pump(
        tester,
        const Center(
          child: SizedBox(
            height: 400,
            child: ProfileBackdrop(
                url: 'https://example.test/cover.png', fadeFrom: 200),
          ),
        ));
    final veil = tester
        .widgetList<DecoratedBox>(find.descendant(
            of: find.byType(ProfileBackdrop),
            matching: find.byType(DecoratedBox)))
        .last
        .decoration as BoxDecoration;
    final gradient = veil.gradient! as LinearGradient;
    double over(double down) {
      final at = down / 400;
      final next = gradient.stops!.indexWhere((stop) => stop >= at);
      if (next <= 0) return gradient.colors.first.a;
      final (from, to) = (gradient.stops![next - 1], gradient.stops![next]);
      final part = (at - from) / (to - from);
      return gradient.colors[next - 1].a * (1 - part) +
          gradient.colors[next].a * part;
    }

    expect(over(200), lessThan(.1));
    // The name is readable, and the cover still there behind it.
    expect(over(250), inInclusiveRange(.15, .4));
    expect(over(340), greaterThan(.8));
    expect(over(400), 1);
    expect(gradient.stops, [...gradient.stops!]..sort());
  });

  group('the side panel', () {
    Widget panel(int open, {bool labels = true}) => Scaffold(
          body: Row(children: [
            DesktopSideNav(
              calm: true,
              showLabels: labels,
              onLogoTap: () {},
              items: [
                for (final (index, name)
                    in const ['Explore', 'Inbox', 'Collections'].indexed)
                  DesktopNavItem(
                    id: name.toLowerCase(),
                    icon: Icons.star,
                    label: name,
                    selected: index == open,
                    onTap: () {},
                  ),
              ],
              footer: const [],
            ),
          ]),
        );

    testWidgets('one ground slides under the open place', variant: _glass,
        (tester) async {
      final ground = find.byKey(const ValueKey('side-nav-ground'));
      Finder row(String id) => find.byKey(ValueKey('tour-nav-$id'));
      await pump(tester, panel(0));
      expect(tester.getTopLeft(ground), tester.getTopLeft(row('explore')));

      await pump(tester, panel(2));
      await tester.pump(const Duration(milliseconds: 60));
      final under = tester.getTopLeft(ground).dy;
      expect(under, greaterThan(tester.getTopLeft(row('explore')).dy));
      expect(under, lessThan(tester.getTopLeft(row('collections')).dy));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(ground), tester.getTopLeft(row('collections')));

      // A page of no destination: it fades where it was.
      await pump(tester, panel(-1));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<AnimatedOpacity>(find.descendant(
                  of: ground, matching: find.byType(AnimatedOpacity)))
              .opacity,
          0);
    });

    testWidgets('without labels it is a rail that names its places',
        variant: _glass, (tester) async {
      await pump(tester, panel(1, labels: false));
      expect(
          tester.getSize(find.byKey(const ValueKey('desktop-side-nav'))).width,
          DesktopSideNav.railWidth);
      expect(find.text('Inbox'), findsNothing);
      expect(find.byTooltip('Inbox'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('a page under the bar', () {
    Widget page({String? art}) => TopBarScope(
          height: 80,
          side: 200,
          child: Padding(
            padding: const EdgeInsets.only(top: 80, left: 200),
            child: UnderTopBar(
              art: art,
              backdrop:
                  art == null ? null : const ColoredBox(color: Colors.red),
              artHeight: 400,
              builder: (context, inset) => ListView(
                padding: EdgeInsets.only(top: inset),
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 60, child: Text('row $i')),
                ],
              ),
            ),
          ),
        );
    double veil(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(find.ancestor(
            of: find.byType(TopVeil), matching: find.byType(AnimatedOpacity)))
        .opacity;

    testWidgets('fades behind the bar only once it has moved', variant: _glass,
        (tester) async {
      await pump(tester, page());
      expect(tester.getTopLeft(find.text('row 0')).dy, 80);
      expect(veil(tester), 0);
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(veil(tester), 1);
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(veil(tester), 0);
    });

    testWidgets('its picture lies under the bar and the panel, and leaves',
        variant: _glass, (tester) async {
      final picture = find.byWidgetPredicate(
          (it) => it is ColoredBox && it.color == Colors.red);
      await pump(tester, page(art: 'https://example.test/a.jpg'));
      expect(tester.getTopLeft(picture), Offset.zero);
      expect(tester.getSize(picture), const Size(1800, 400));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(picture, findsNothing);
    });
  });

  testWidgets('without a picture there is nothing behind a page',
      variant: _glass, (tester) async {
    await pump(tester, const Scaffold(body: PageArt(url: null)));
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('a sideways row', () {
    Widget row(ScrollController scroll) => Scaffold(
          body: Center(
            child: SizedBox(
              width: 600,
              child: RowEnds(
                name: 'row',
                controller: scroll,
                child: SingleChildScrollView(
                  controller: scroll,
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (var i = 0; i < 12; i++)
                      SizedBox(width: 150, height: 200, child: Text('$i')),
                  ]),
                ),
              ),
            ),
          ),
        );
    final next = find.byKey(const ValueKey('row-next'));
    final back = find.byKey(const ValueKey('row-back'));
    double shown(WidgetTester tester, Finder button) => tester
        .widget<AnimatedOpacity>(find
            .ancestor(of: button, matching: find.byType(AnimatedOpacity))
            .first)
        .opacity;

    testWidgets('a mouse brings up its buttons, which move it', variant: _glass,
        (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pump(tester, row(scroll));
      await tester.pump();
      expect(back, findsNothing, reason: 'it starts at its start');
      expect(shown(tester, next), 0);

      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(find.byType(RowEnds)));
      await tester.pumpAndSettle();
      expect(shown(tester, next), 1);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(scroll.offset, moreOrLessEquals(480, epsilon: 1));
      expect(back, findsOneWidget);
      // To its end, where there is nothing more.
      while (next.evaluate().isNotEmpty) {
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(scroll.offset, lessThan(scroll.position.maxScrollExtent));
    });

    testWidgets('phones have only the row', variant: _glass, (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pump(tester, row(scroll), size: const Size(390, 844));
      await tester.pump();
      expect(next, findsNothing);
    });
  });

  testWidgets(
      'segments: the thumb slides to the chosen one, in either '
      'direction of writing',
      variant: _glass, (tester) async {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      var chosen = 'Top';
      await pump(
        tester,
        Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) => GlassSegments<String>(
                key: ValueKey(locale),
                values: const ['Top', 'Newest'],
                selected: chosen,
                label: (it) => it,
                keyOf: (it) => 'sort-$it',
                onSelected: (it) => setState(() => chosen = it),
              ),
            ),
          ),
        ),
        locale: locale,
      );
      final thumb = find.descendant(
          of: find.byType(AnimatedAlign), matching: find.byType(DecoratedBox));
      Rect under(String name) =>
          tester.getRect(find.byKey(ValueKey('sort-$name')));
      expect(under('Top').contains(tester.getCenter(thumb)), isTrue);
      await tester.tap(find.text('Newest'));
      await tester.pumpAndSettle();
      expect(chosen, 'Newest');
      expect(under('Newest').contains(tester.getCenter(thumb)), isTrue);
      // Both are as wide as the longer word.
      expect(under('Top').width, moreOrLessEquals(under('Newest').width));
    }
  });

  testWidgets('a name under the mouse: the accent, or underlined on Android',
      variant: const TargetPlatformVariant(
          {TargetPlatform.iOS, TargetPlatform.android}), (tester) async {
    late TextStyle off, on, link;
    await pump(
      tester,
      Builder(builder: (context) {
        final name = HomeLook.text(15, color: HomeLook.ink);
        off = hoverStyle(context, name, hovered: false);
        on = hoverStyle(context, name, hovered: true);
        link = hoverStyle(context, HomeLook.text(15, color: HomeLook.accent),
            hovered: true);
        return const SizedBox();
      }),
    );
    expect(off.color, HomeLook.ink);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      expect((on.color, on.decoration), (HomeLook.accent, off.decoration));
      expect(link.color, HomeLook.ink);
    } else {
      expect(
          (on.color, on.decoration), (HomeLook.ink, TextDecoration.underline));
    }
  });

  testWidgets('a lifted poster keeps its picture: nothing in it starts again',
      variant: _glass, (tester) async {
    var built = 0;
    final poster = _Counts(onStart: () => built++);
    Widget lift({required bool up}) => Center(
          child: SizedBox(
            width: 100,
            height: 150,
            child: GlassLift(lifted: up, child: poster),
          ),
        );
    await pump(tester, lift(up: false));
    await pump(tester, lift(up: true));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(_Counts)).width, greaterThan(100));
    await pump(tester, lift(up: false));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(_Counts)).width, 100);
    expect(built, 1);
  });

  testWidgets('it stays where it is for those who asked for less motion',
      variant: _glass, (tester) async {
    await pump(
      tester,
      const Center(
          child:
              GlassLift(lifted: true, child: SizedBox.square(dimension: 100))),
      still: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('a titled page', () {
    Widget page() => const TitledPage(
          title: 'Horror',
          subtitle: 'Films of a kind',
          backKey: ValueKey('back'),
          slivers: [SliverToBoxAdapter(child: Text('what it lists'))],
        );

    testWidgets('wide: a large title over its column, with the way back',
        variant: _glass, (tester) async {
      await pump(tester, page());
      expect(find.byType(PageBack), findsOneWidget);
      expect(find.byType(CalmPageTitle), findsOneWidget);
      final edge = (_wide.width - PageWidth.page) / 2;
      expect(tester.getTopLeft(find.text('what it lists')).dx, edge);
      expect(tester.getTopLeft(find.text('Horror')).dx, edge);
      expect(tester.getTopLeft(find.byType(PageBack)).dx, edge);
    });

    testWidgets('phones: a bar that stays, on both platforms',
        variant: const TargetPlatformVariant(
            {TargetPlatform.iOS, TargetPlatform.android}), (tester) async {
      await pump(tester, page(), size: const Size(390, 844));
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Horror'), findsOneWidget);
      expect(find.byKey(const ValueKey('back')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a fan holds the first three and opens under the mouse',
      variant: _glass, (tester) async {
    await pump(
      tester,
      Scaffold(
        body: Center(
          child: PosterFan(films: [
            for (var i = 0; i < 5; i++)
              WallFilm(id: 'tt$i', title: 'Film $i', posterUrl: null),
          ]),
        ),
      ),
    );
    expect(find.byType(CalmPoster), findsNWidgets(3));
    double gap() =>
        tester.getCenter(find.text('Film 1')).dx -
        tester.getCenter(find.text('Film 0')).dx;
    final closed = gap();
    final pointer = await mouse(tester);
    await pointer.moveTo(tester.getCenter(find.byType(PosterFan)));
    await tester.pumpAndSettle();
    expect(gap(), greaterThan(closed));
  });

  for (final (name, look) in [('glass', _glass), ('Android', _android)]) {
    testWidgets(
        '$name: a sheet on a wide window is a panel in the middle that '
        'closes',
        variant: look, (tester) async {
      await pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showAppSheet<void>(
                  context: context,
                  builder: (context) => Text(
                      OnSheet.of(context) ? 'on a sheet' : 'lost its place'),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('on a sheet'), findsOneWidget);
      expect(tester.getCenter(find.byKey(const ValueKey('app-panel'))).dx,
          moreOrLessEquals(_wide.width / 2, epsilon: 1));
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('on a sheet'), findsNothing);
    });
  }
}

/// Says when its state is made.
class _Counts extends StatefulWidget {
  const _Counts({required this.onStart});

  final VoidCallback onStart;

  @override
  State<_Counts> createState() => _CountsState();
}

class _CountsState extends State<_Counts> {
  @override
  void initState() {
    super.initState();
    widget.onStart();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
