import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/random_pick_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Finder extends FindRepository {
  final asked = <String>[];

  @override
  Future<Movie> fetchDetail(String filmId) async {
    asked.add(filmId);
    return Movie(
        id: filmId, title: filmId, year: 1995, runtime: 170, overview: 'Story');
  }
}

void main() {
  Future<_Finder> pump(WidgetTester tester, int count,
      {Size size = const Size(1100, 900),
      Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = HomeBloc(
      repository: FakeHomeRepository(seed: {
        HomeList.watchlist: [
          for (var i = 1; i <= count; i++)
            Film(imdbId: 'tt$i', title: 'Film $i')
        ],
      }),
      gateway: FakePointsGateway(),
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    final finder = _Finder();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: RandomPickScreen(list: HomeList.watchlist, finder: finder),
      ),
    ));
    await tester.pumpAndSettle();
    return finder;
  }

  String title(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('random-title'))).data!;

  testWidgets('stops at a film and says what it is', (tester) async {
    final finder = await pump(tester, 5);
    expect(title(tester), startsWith('Film '));
    expect(finder.asked, ['tt${title(tester).substring(5)}']);
    expect(find.text('1995, 170 min'), findsOneWidget);
    // It stands in the middle.
    expect(tester.getCenter(find.byKey(const Key('random-picked'))).dx,
        closeTo(550, 1));
  });

  testWidgets('another one is never the same one', (tester) async {
    await pump(tester, 3);
    for (var i = 0; i < 12; i++) {
      final before = title(tester);
      await tester.tap(find.byKey(const Key('random-again')));
      await tester.pumpAndSettle();
      expect(title(tester), isNot(before));
    }
  });

  testWidgets('can be pulled by hand', (tester) async {
    await pump(tester, 6);
    final before = title(tester);
    final reel = tester.getSize(find.byKey(const Key('random-picked'))).width;
    await tester.drag(
        find.byKey(const Key('random-reel')), Offset(-(reel + 40), 0));
    await tester.pumpAndSettle();
    expect(title(tester), isNot(before));
  });

  testWidgets('an empty list says so', (tester) async {
    await pump(tester, 0);
    expect(find.byKey(const Key('random-reel')), findsNothing);
    expect(
        find.text(lookupAppLocalizations(const Locale('en')).homeEditListEmpty),
        findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in const [Size(340, 600), Size(1400, 700)]) {
      testWidgets('fits $size in $locale', (tester) async {
        await pump(tester, 4, size: size, locale: locale);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
