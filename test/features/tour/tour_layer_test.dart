import 'package:film_wise_mobile/features/tour/data/tour_checks.dart';
import 'package:film_wise_mobile/features/tour/data/tour_reviews.dart';
import 'package:film_wise_mobile/features/tour/views/tour_layer.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => TourLayer.arrivedByInvite = true);

  /// Where the app has each thing the bee points at, on a wide window.
  const targets = {
    'tour-nav-explore': Rect.fromLTWH(12, 90, 220, 48),
    'tour-compose': Rect.fromLTWH(270, 140, 680, 80),
    'tour-search': Rect.fromLTWH(340, 10, 480, 44),
    'tour-nav-inbox': Rect.fromLTWH(12, 140, 220, 48),
    'tour-nav-collections': Rect.fromLTWH(12, 192, 220, 48),
    'tour-nav-challenges': Rect.fromLTWH(12, 244, 220, 48),
    'calm-notifications': Rect.fromLTWH(1080, 10, 44, 44),
    'calm-post': Rect.fromLTWH(1130, 10, 80, 44),
    'calm-theme': Rect.fromLTWH(1030, 10, 44, 44),
    'calm-profile': Rect.fromLTWH(1220, 10, 40, 40),
  };
  const window = Rect.fromLTWH(0, 0, 1280, 800);

  Future<List<TourPlace>> open(
    WidgetTester tester, {
    _Checks? checks,
    _Reviews? reviews,
    bool signedIn = true,
    bool tucked = false,
    VoidCallback? onPage,
  }) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final opened = <TourPlace>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TourLayer(
        onOpen: opened.add,
        checks: checks ?? _Checks(),
        reviews: reviews ?? _Reviews(),
        signedIn: signedIn,
        tucked: tucked,
        address: () => '/collections',
        child: Stack(children: [
          for (final MapEntry(:key, :value) in targets.entries)
            Positioned.fromRect(
                rect: value,
                child: GestureDetector(
                    key: ValueKey(key),
                    behavior: HitTestBehavior.opaque,
                    onTap: onPage)),
        ]),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    return opened;
  }

  Future<void> tap(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey(id)));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
  }

  Rect bubbleRect(WidgetTester tester) =>
      tester.getRect(find.byKey(const ValueKey('tour-bubble')));

  testWidgets('walks every stop, tasks and all, then asks', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final checks = _Checks();
    final reviews = _Reviews()..down = true;
    final opened = await open(tester, checks: checks, reviews: reviews);

    await tap(tester, 'tour-lang-en');
    await tap(tester, 'tour-start');
    var tasks = 0;
    while (find.byKey(const ValueKey('tour-face-🤩')).evaluate().isEmpty) {
      final bubble = bubbleRect(tester);
      expect(window.expandToInclude(bubble), window,
          reason: 'the bubble leaves the window');
      final next = find.byKey(const ValueKey('tour-next'));
      if (next.evaluate().isEmpty) {
        // A task: no Next until it is done.
        tasks++;
        checks.doEverything();
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
        if (next.evaluate().isEmpty) await tap(tester, 'tour-skip-task');
      }
      if (next.evaluate().isNotEmpty) await tap(tester, 'tour-next');
    }
    // Challenges were open and the friend asked before the bee got there.
    expect(tasks, 3);
    expect(opened, contains(TourPlace.collections));
    expect(opened.last, TourPlace.explore);

    await tap(tester, 'tour-face-🤩');
    await tester.enterText(find.byType(TextField), 'More jokes');
    await tap(tester, 'tour-send');
    await tester.tap(find.text('Yes'));
    await tester.pump(const Duration(milliseconds: 100));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(TourLayer.answersKey), contains('More jokes'));

    // The server was away: the bee offers to try again.
    expect(reviews.received, isEmpty);
    reviews.down = false;
    await tap(tester, 'tour-retry');
    expect(reviews.received.single, (4, 'More jokes', 'yes', 'en'));
    expect(find.byKey(const ValueKey('tour-retry')), findsNothing);

    await tap(tester, 'tour-stay');
    expect(find.byKey(const ValueKey('tour-bubble')), findsNothing);
    expect(find.byKey(const ValueKey('tour-replay')), findsOneWidget);
    expect(prefs.getBool(TourLayer.seenKey), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a task leaves the page usable and waits for it to be done',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final checks = _Checks();
    var taps = 0;
    await open(tester, checks: checks, onPage: () => taps++);

    await tap(tester, 'tour-lang-en');
    await tap(tester, 'tour-start');
    // Explaining: the page takes no taps.
    await tester.tapAt(targets['tour-nav-explore']!.center);
    expect(taps, 0);

    for (var i = 0; i < 3; i++) {
      await tap(tester, 'tour-next');
    }
    // The watchlist task.
    expect(find.byKey(const ValueKey('tour-next')), findsNothing);
    expect(bubbleRect(tester).overlaps(targets['tour-search']!), isFalse);
    await tester.tapAt(targets['tour-search']!.center);
    expect(taps, 1);

    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('tour-next')), findsNothing);
    checks.films.add('tt0133093');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.byKey(const ValueKey('tour-next')), findsOneWidget);
  });

  testWidgets('guests get the explanations only', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, signedIn: false);

    await tap(tester, 'tour-lang-en');
    await tap(tester, 'tour-start');
    var stops = 0;
    while (find.byKey(const ValueKey('tour-next')).evaluate().isNotEmpty) {
      stops++;
      await tap(tester, 'tour-next');
    }
    expect(stops, 3);
    expect(find.byKey(const ValueKey('tour-face-🤩')), findsOneWidget);
  });

  test('only the invite link is an invitation', () {
    bool invite(String link) => TourLayer.isInvite(Uri.parse(link));
    expect(invite('https://bfilm.app/?tour=invite'), isTrue);
    expect(invite('https://bfilm.app/'), isFalse);
    expect(invite('https://bfilm.app/?tour=no'), isFalse);
  });

  testWidgets('people without an invitation never see the bee', (tester) async {
    TourLayer.arrivedByInvite = false;
    SharedPreferences.setMockInitialValues({});
    await open(tester);

    expect(find.byKey(const ValueKey('tour-bubble')), findsNothing);
    expect(find.byKey(const ValueKey('tour-replay')), findsNothing);
  });

  testWidgets('an invitation is remembered without the link', (tester) async {
    TourLayer.arrivedByInvite = false;
    SharedPreferences.setMockInitialValues({TourLayer.invitedKey: true});
    await open(tester);

    expect(find.byKey(const ValueKey('tour-lang-en')), findsOneWidget);
  });

  testWidgets('does not come back by itself once seen', (tester) async {
    SharedPreferences.setMockInitialValues({TourLayer.seenKey: true});
    await open(tester);

    expect(find.byKey(const ValueKey('tour-bubble')), findsNothing);
    await tap(tester, 'tour-replay');
    expect(find.byKey(const ValueKey('tour-bubble')), findsOneWidget);
  });

  testWidgets('stays away where its corner is taken', (tester) async {
    SharedPreferences.setMockInitialValues({TourLayer.seenKey: true});
    await open(tester, tucked: true);

    expect(find.byKey(const ValueKey('tour-replay')), findsNothing);
  });
}

class _Checks implements TourChecks {
  final films = <String>{};
  SagaProgress progress = (joined: 0, watched: 0);
  bool asked = false;

  void doEverything() {
    films.add('film-${films.length}');
    progress = (joined: progress.joined + 1, watched: progress.watched + 1);
    asked = true;
  }

  @override
  Future<Set<String>> watchlist() async => {...films};

  @override
  Future<SagaProgress> sagas() async => progress;

  @override
  Future<bool> askedToBeFriends(String username) async => asked;
}

class _Reviews implements TourReviews {
  bool down = false;
  final received = <(int, String, String, String)>[];

  @override
  Future<void> send({
    required int rating,
    required String improve,
    required String wouldInvite,
    required String language,
  }) async {
    if (down) throw Exception('offline');
    received.add((rating, improve, wouldInvite, language));
  }
}
