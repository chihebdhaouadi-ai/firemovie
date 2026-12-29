import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/random_pick_screen.dart';
import 'package:film_wise_mobile/features/home/views/widgets/film_wall.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    // The wall never settles: it keeps moving.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return finder;
  }

  String title(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('random-title'))).data!;

  /// Runs frames until the picked film has turned over.
  Future<void> reveal(WidgetTester tester) async {
    for (var i = 0;
        i < 600 && find.byKey(const Key('random-title')).evaluate().isEmpty;
        i++) {
      await tester.pump(const Duration(milliseconds: 33));
    }
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    if (key == 'random-pick') {
      // The ball, as the keyboard throws it.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    } else {
      await tester.tap(find.byKey(Key(key)));
    }
    await tester.pump(const Duration(milliseconds: 33));
  }

  testWidgets('the ball picks a film and says what it is', (tester) async {
    final finder = await pump(tester, 5);
    expect(find.byKey(const Key('random-title')), findsNothing);

    await tap(tester, 'random-pick');
    // Nothing gives it away while the ball travels.
    expect(find.byKey(const Key('random-title')), findsNothing);
    await reveal(tester);

    expect(title(tester), startsWith('Film '));
    expect(finder.asked, ['tt${title(tester).substring(5)}']);
    expect(find.text('1995, 170 min'), findsOneWidget);
    expect(find.byKey(const Key('random-picked')), findsOneWidget);
  });

  testWidgets('only the films and the way back; a click picks one',
      (tester) async {
    await pump(tester, 5);
    expect(find.byType(Text), findsNothing);
    expect(find.byKey(const Key('random-back')), findsOneWidget);
    await tester.tapAt(const Offset(500, 500));
    await reveal(tester);
    expect(title(tester), startsWith('Film '));
  });

  testWidgets('it covers the menu, and the film opens beside it',
      (tester) async {
    final bloc = HomeBloc(
      repository: FakeHomeRepository(seed: {
        HomeList.watchlist: [const Film(imdbId: 'tt1', title: 'Film 1')],
      }),
      gateway: FakePointsGateway(),
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: Row(children: [
          const SizedBox(width: 100, child: Text('menu')),
          Expanded(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) => TextButton(
                  onPressed: () =>
                      openRandomPick(context, list: HomeList.watchlist),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ]),
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(FilmWall), findsOneWidget);
    expect(find.text('menu'), findsNothing);
    await tester.tap(find.byKey(const Key('random-back')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(FilmWall), findsNothing);
    expect(find.text('menu'), findsOneWidget);
  });

  testWidgets('holding and letting go picks a film', (tester) async {
    await pump(tester, 5);
    final gesture = await tester.startGesture(const Offset(300, 400));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(200, 50));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('random-title')), findsNothing);
    await gesture.up();
    await reveal(tester);
    expect(title(tester), startsWith('Film '));
  });

  testWidgets('another one is never the same one', (tester) async {
    await pump(tester, 3);
    await tap(tester, 'random-pick');
    await reveal(tester);
    for (var i = 0; i < 3; i++) {
      final before = title(tester);
      await tap(tester, 'random-again');
      await reveal(tester);
      expect(title(tester), isNot(before));
    }
  });

  testWidgets('closing goes back to the wall', (tester) async {
    await pump(tester, 3);
    await tap(tester, 'random-pick');
    await reveal(tester);
    await tap(tester, 'random-close');
    expect(find.byKey(const Key('random-title')), findsNothing);
    expect(find.byKey(const Key('random-wall')), findsOneWidget);
  });

  testWidgets('with less motion the film is there at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester, 3);
    await tap(tester, 'random-pick');
    await tester.pump();
    expect(title(tester), startsWith('Film '));
  });

  testWidgets('an empty list says so', (tester) async {
    await pump(tester, 0);
    expect(find.byType(FilmWall), findsNothing);
    expect(
        find.text(lookupAppLocalizations(const Locale('en')).homeEditListEmpty),
        findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in const [Size(340, 600), Size(1400, 700)]) {
      testWidgets('fits $size in $locale', (tester) async {
        await pump(tester, 4, size: size, locale: locale);
        expect(tester.takeException(), isNull);
        await tap(tester, 'random-pick');
        await reveal(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
