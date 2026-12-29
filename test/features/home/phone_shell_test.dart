import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_composer.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/phone_bars.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _NoReviews implements ReviewRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('offline');
}

Future<void> _pump(
  WidgetTester tester, {
  bool signedIn = true,
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = HomeBloc(
    repository: FakeHomeRepository(),
    gateway: FakePointsGateway(),
  )..add(const HomeStarted());
  addTearDown(bloc.close);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: BlocProvider.value(
      value: bloc,
      child: HomeScreen(signedIn: signedIn, reviews: _NoReviews()),
    ),
  ));
  await _wait(tester);
}

/// Loaders never settle; give pages and sheets time to open instead.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Finder _nav(String id) => find.byKey(ValueKey('phone-nav-$id'));

void main() {
  setUp(() => Session.token = 'token');
  tearDown(() => Session.token = '');

  testWidgets('the bottom bar names every place and opens it', (tester) async {
    await _pump(tester);
    expect(find.byType(ExplorePage), findsOneWidget);
    for (final (id, label) in [
      ('explore', _en.homeTabExplore),
      ('search', _en.homeQuickActionSearch),
      ('collections', _en.homeCollectionsTitle),
      ('inbox', _en.homeInboxTitle),
    ]) {
      expect(find.descendant(of: _nav(id), matching: find.text(label)),
          findsOneWidget);
      // Room for a thumb.
      expect(tester.getSize(_nav(id)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(_nav(id)).width, greaterThanOrEqualTo(48));
    }
    await tester.tap(_nav('collections'));
    await _wait(tester);
    // Challenges have no place in the bar; Collections leads there.
    expect(find.byKey(const ValueKey('collections-challenges')).hitTestable(),
        findsOneWidget);
    await tester.tap(_nav('explore'));
    await _wait(tester);
    expect(find.byKey(const ValueKey('explore-feed')).hitTestable(),
        findsOneWidget);
  });

  testWidgets('the bee offers the four things to make', (tester) async {
    await _pump(tester);
    await tester.tap(_nav('post'));
    await _wait(tester);
    for (final choice in PostChoice.values) {
      expect(find.byKey(ValueKey('post-sheet-${choice.name}')).hitTestable(),
          findsOneWidget);
    }
  });

  testWidgets('a topic has its own page, and leaving asks about the draft',
      (tester) async {
    await _pump(tester);
    await tester.tap(_nav('post'));
    await _wait(tester);
    await tester.tap(find.byKey(const ValueKey('post-sheet-topic')));
    await _wait(tester);
    expect(find.text(_en.composerPageTitle), findsOneWidget);
    // Post stays above the keyboard.
    final post = find.byKey(const ValueKey('calm-composer-post'));
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    tester.view.viewInsets =
        FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await _wait(tester);
    expect(tester.getBottomLeft(post).dy, lessThanOrEqualTo(height - 300));
    tester.view.resetViewInsets();
    await _wait(tester);

    await tester.enterText(
        find.byKey(const ValueKey('calm-composer-title')), 'Best heist film?');
    await _wait(tester);
    await tester.binding.handlePopRoute();
    await _wait(tester);
    expect(find.text(_en.createDiscardTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('calm-composer-discard')));
    await _wait(tester);
    expect(find.byType(CalmComposer), findsNothing);
    expect(find.byType(ExplorePage), findsOneWidget);
  });

  testWidgets('guests read Explore and see one way to sign in', (tester) async {
    Session.token = '';
    await _pump(tester, signedIn: false);
    expect(find.byKey(const ValueKey('phone-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-sign-in')), findsNothing);
    expect(find.byKey(const ValueKey('phone-notifications')), findsNothing);
  });

  testWidgets('fits the smallest phones, large text and long words',
      (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await _pump(tester,
          size: const Size(320, 568), locale: locale, textScale: 2);
      await tester.tap(_nav('collections'));
      await _wait(tester);
      await tester.tap(_nav('post'));
      await _wait(tester);
      expect(tester.takeException(), isNull, reason: '$locale');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
