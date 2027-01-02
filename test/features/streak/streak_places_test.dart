import 'dart:async';

import 'package:film_wise_mobile/core/auth/auth_cubit.dart';
import 'package:film_wise_mobile/core/auth/auth_token_store.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/phone_bars.dart';
import 'package:film_wise_mobile/features/home/views/widgets/desktop_side_nav.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_intro.dart';
import 'package:film_wise_mobile/features/streak/bloc/streak_cubit.dart';
import 'package:film_wise_mobile/features/streak/data/evening_reminder.dart';
import 'package:film_wise_mobile/features/streak/data/streak.dart';
import 'package:film_wise_mobile/features/streak/data/streak_repository.dart';
import 'package:film_wise_mobile/features/streak/views/streak_host.dart';
import 'package:film_wise_mobile/features/streak/views/streak_page.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'streak_cubit_test.dart' show MemoryOnly;

class _Tokens implements AuthTokenStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String token) async {}
  @override
  Future<void> clear() async {}
}

class _Notices extends NoReminder {
  final planned = <(DateTime, String)>[];
  int cancelled = 0;

  @override
  bool get available => true;
  @override
  Future<void> plan(DateTime at,
          {required String title, required String body}) async =>
      planned.add((at, body));
  @override
  Future<void> cancel() async => cancelled++;
}

/// The clock of the last streak, which would go on after its test.
StreakCubit? _running;

void show(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      _running?.stop();
    });

void main() {
  late FakeStreakRepository server;
  late StreamController<String> written;
  late AuthCubit auth;
  late StreakCubit cubit;
  final pages = GlobalKey<NavigatorState>();

  Streak streak(int days, {bool today = false}) =>
      Streak(date: DateTime(2027, 1, 5), days: days, today: today);

  /// A page under the host, as in the app.
  Future<void> pump(
    WidgetTester tester, {
    Widget home = const SizedBox(),
    Size size = const Size(390, 844),
    bool signedIn = true,
    int hour = 12,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    written = StreamController<String>.broadcast();
    auth = AuthCubit(store: _Tokens());
    signedIn ? await auth.signIn('token') : await auth.signOut();
    cubit = StreakCubit(
      repository: server,
      memory: MemoryOnly(),
      written: written.stream,
      now: () => DateTime(2027, 1, 5, hour),
    );
    _running?.stop();
    _running = cubit;
    addTearDown(() async {
      StreakPage.open = false;
      await cubit.close();
      await auth.close();
    });
    // A host keeps its streak for good.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(BlocProvider.value(
      value: auth,
      child: MaterialApp(
        navigatorKey: pages,
        theme: ThemeData(platform: TargetPlatform.iOS),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: StreakHost(navigatorKey: pages, cubit: cubit, child: child!),
        ),
        home: Scaffold(body: home),
      ),
    ));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  }

  Future<void> act(WidgetTester tester) async {
    written.add('/api/takes/takes/4/votes/up/');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  }

  final button = find.byKey(const ValueKey('streak-button'));
  final tile = find.byKey(const ValueKey('streak-tile'));
  final moment = find.byKey(const ValueKey('streak-moment'));

  setUp(() => server = FakeStreakRepository(streak(3)));

  Widget bar() => PhoneTopBar(
      onHome: () {}, onNotifications: () {}, onProfile: () {}, name: 'noor');

  Widget panel({required bool labels}) => DesktopSideNav(
        calm: true,
        showLabels: labels,
        items: const [],
        footer: const [],
        onPost: () {},
      );

  show('a phone has it in its bar, and it opens the page', (tester) async {
    await pump(tester, home: Column(children: [bar()]));
    expect(
        find.descendant(of: button, matching: find.text('3')), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('streak-page')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('streak-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('streak-page')), findsNothing);
    expect(StreakPage.open, isFalse);
  });

  show('guests and older servers have none', (tester) async {
    await pump(tester, home: Column(children: [bar()]), signedIn: false);
    expect(button, findsNothing);
    expect(server.asked, 0);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Column(children: [bar()])),
    ));
    expect(button, findsNothing);
    expect(tester.takeException(), isNull);
  });

  show('a wide window has it in its panel, large or small', (tester) async {
    for (final (labels, height) in [
      (true, 900.0),
      (true, 560.0),
      (false, 900.0)
    ]) {
      await pump(tester,
          size: Size(1300, height),
          home: Align(
              alignment: Alignment.centerLeft, child: panel(labels: labels)));
      expect(tile, findsOneWidget);
      expect(
          find.descendant(of: tile, matching: find.text('3')), findsOneWidget);
      expect(
          find.descendant(
              of: tile, matching: find.textContaining('one small thing')),
          labels && height > 700 ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  show('filling it is shown over the page, and goes by itself', (tester) async {
    await pump(tester, home: Column(children: [bar()]));
    expect(moment, findsNothing);
    server.streak = streak(4, today: true);
    await act(tester);
    expect(moment, findsOneWidget);
    expect(find.text('Day 4'), findsOneWidget);
    expect(find.text('3 more days to a full bucket'), findsOneWidget);
    expect(
        find.descendant(of: button, matching: find.text('4')), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pump();
    expect(moment, findsNothing);
  });

  show('the seventh day says that it is full', (tester) async {
    server.streak = streak(6);
    await pump(tester);
    server.streak = streak(7, today: true);
    await act(tester);
    expect(find.text('Your bucket is full!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  show('what it shows opens the page', (tester) async {
    await pump(tester);
    server.streak = streak(4, today: true);
    await act(tester);
    await tester.tap(moment);
    await tester.pumpAndSettle();
    expect(moment, findsNothing);
    expect(find.byKey(const ValueKey('streak-page')), findsOneWidget);
  });

  show('in the evening it warns', (tester) async {
    await pump(tester, hour: 20);
    expect(find.text('Your popcorn is about to spill.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
  });

  show('a notice is planned for the next evening that needs one',
      (tester) async {
    final notices = _Notices();
    EveningReminder.instance = notices;
    EveningReminder.wanted.value = true;
    addTearDown(() {
      EveningReminder.instance = const NoReminder();
      EveningReminder.wanted.value = false;
    });
    server.streak = streak(4, today: true);
    await pump(tester);
    final now = DateTime.now();
    final (at, body) = notices.planned.last;
    expect(at, DateTime(now.year, now.month, now.day + 1, 20));
    expect(body, contains('4 days'));

    final before = notices.cancelled;
    EveningReminder.wanted.value = false;
    await tester.pump();
    expect(notices.cancelled, before + 1);
  });

  show('it stands next to a name that has one', (tester) async {
    for (final width in [390.0, 1100.0]) {
      for (final days in [0, 12]) {
        await pump(tester,
            size: Size(width, 900),
            home: ProfileIntro(
              username: 'noor_films',
              avatarUrl: null,
              bio: '',
              followers: 4,
              following: 2,
              gutter: 16,
              streak: days,
              onStreak: () {},
            ));
        final badge = find.byKey(const ValueKey('profile-streak'));
        expect(badge, days == 0 ? findsNothing : findsOneWidget);
        if (days == 0) continue;
        final name = tester.getRect(find.text('noor_films'));
        expect(tester.getRect(badge).left, greaterThan(name.right - 1));
        expect(tester.getRect(badge).center.dy, closeTo(name.center.dy, 14));
      }
    }
  });
}
