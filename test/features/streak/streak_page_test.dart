import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:film_wise_mobile/features/streak/bloc/streak_cubit.dart';
import 'package:film_wise_mobile/features/streak/data/evening_reminder.dart';
import 'package:film_wise_mobile/features/streak/data/streak.dart';
import 'package:film_wise_mobile/features/streak/data/streak_repository.dart';
import 'package:film_wise_mobile/features/streak/views/popcorn/popcorn_bucket.dart';
import 'package:film_wise_mobile/features/streak/views/share/share_picture.dart';
import 'package:film_wise_mobile/features/streak/views/streak_page.dart';
import 'package:film_wise_mobile/features/streak/views/streak_parts.dart';
import 'package:film_wise_mobile/features/streak/views/streak_ways.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'streak_cubit_test.dart' show MemoryOnly;

class _Sharer extends PictureSharer {
  final shared = <(Uint8List, String)>[];

  @override
  bool get canShare => true;
  @override
  bool get canSave => false;

  @override
  Future<void> share(Uint8List picture, String text, {Rect? from}) async =>
      shared.add((picture, text));
}

class _Reminder extends NoReminder {
  _Reminder({required this.allowed});

  final bool allowed;

  @override
  bool get available => true;
  @override
  Future<bool> allow() async => allowed;
}

final _today = DateTime(2027, 1, 5);

Streak _streak(int days, {bool today = false, Spill? spilled, int? best}) =>
    Streak(
      date: _today,
      days: days,
      today: today,
      best: best ?? days,
      spilled: spilled,
      recent: [
        for (var back = today ? 0 : 1;
            back < 7 && back < days + (today ? 0 : 1);
            back++)
          DateTime(2027, 1, 5 - back),
      ],
    );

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

  Future<StreakCubit> know(Streak streak, {int hour = 12}) async {
    server = FakeStreakRepository(streak);
    final cubit = StreakCubit(
      repository: server,
      memory: MemoryOnly(),
      written: const Stream.empty(),
      now: () => DateTime(2027, 1, 5, hour),
    )..start();
    _running?.stop();
    _running = cubit;
    await cubit.look();
    addTearDown(cubit.close);
    return cubit;
  }

  Future<void> pump(
    WidgetTester tester,
    Streak streak, {
    Size size = const Size(390, 1700),
    int hour = 12,
    PictureSharer? sharer,
    Locale locale = const Locale('en'),
    TextScaler scale = TextScaler.noScaling,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = await know(streak, hour: hour);
    await tester.pumpWidget(BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: true, textScaler: scale),
          child: child!,
        ),
        home: Scaffold(body: StreakPage(sharer: sharer ?? _Sharer())),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
  }

  PopcornBucket bucket(WidgetTester tester) =>
      tester.widget<PopcornBucket>(find.byKey(const ValueKey('streak-bucket')));

  show('a new bucket is empty and says what fills it', (tester) async {
    await pump(tester, _streak(0));
    expect(find.text('Your bucket is empty.'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.byType(WayCards), findsOneWidget);
    expect(find.byKey(const ValueKey('streak-share')), findsNothing);
    expect(bucket(tester).level, 0);
    expect(bucket(tester).waiting, isTrue);
  });

  show('a day that is still open asks for one thing', (tester) async {
    await pump(tester, _streak(4));
    expect(find.text('4'), findsWidgets);
    expect(find.text('Do one small thing today to keep it.'), findsOneWidget);
    for (final word in ['React', 'Comment', 'Log a film']) {
      expect(find.text(word), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('streak-share')), findsNothing);
  });

  show('once today is in there is nothing left to do', (tester) async {
    await pump(tester, _streak(4, today: true));
    expect(find.text('3 more days to a full bucket'), findsOneWidget);
    expect(find.byType(WayCards), findsNothing);
    expect(bucket(tester).waiting, isFalse);
  });

  show('after a week it is full while the number grows', (tester) async {
    await pump(tester, _streak(23, today: true));
    expect(find.text('23'), findsWidgets);
    expect(bucket(tester).level, 7);
    expect(find.text('Filled for today'), findsOneWidget);
  });

  show('in the evening it rocks', (tester) async {
    await pump(tester, _streak(12), hour: 21);
    expect(find.text('Your popcorn is about to spill.'), findsOneWidget);
    expect(bucket(tester).mood, BucketMood.shaky);
  });

  show('a missed day is back to 0, with what was lost', (tester) async {
    await pump(
        tester,
        _streak(0,
            best: 12, spilled: Spill(days: 5, date: DateTime(2027, 1, 4))));
    expect(find.text('Your popcorn spilled.'), findsOneWidget);
    expect(find.text('You kept it for 5 days. Start filling again today.'),
        findsOneWidget);
    expect(bucket(tester).mood, BucketMood.spilled);
    expect(find.byKey(const ValueKey('streak-share')), findsNothing);
  });

  show('it is shared as a picture with the number in words', (tester) async {
    final sharer = _Sharer();
    await pump(tester, _streak(12, today: true), sharer: sharer);
    await tester.ensureVisible(find.byKey(const ValueKey('streak-share')));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('streak-share')));
      for (var i = 0; i < 100 && sharer.shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    final (picture, text) = sharer.shared.single;
    // A PNG, 1080 by 1350.
    final header = ByteData.sublistView(picture);
    expect(picture.sublist(1, 4), 'PNG'.codeUnits);
    expect((header.getUint32(16), header.getUint32(20)), (1080, 1350));
    expect(text, startsWith('I’ve kept my popcorn bucket filled for 12 days'));
    expect(text, contains('http'));
  });

  show('the number can be taken off the profile', (tester) async {
    await pump(tester, _streak(3, today: true));
    final choice = find.byKey(const ValueKey('streak-on-profile'));
    expect(choice, findsNothing);
    await tester.tap(find.byKey(const ValueKey('streak-options')));
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pump();
    expect(server.streak!.onProfile, isFalse);
  });

  show('the reminder needs the phone to allow it', (tester) async {
    addTearDown(() {
      EveningReminder.instance = const NoReminder();
      EveningReminder.wanted.value = false;
    });
    EveningReminder.instance = _Reminder(allowed: false);
    await pump(tester, _streak(3));
    final choice = find.byKey(const ValueKey('streak-remind'));
    expect(choice, findsNothing);
    await tester.tap(find.byKey(const ValueKey('streak-options')));
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pump();
    expect(EveningReminder.wanted.value, isFalse);
    expect(find.textContaining('Notifications are off'), findsOneWidget);

    EveningReminder.instance = _Reminder(allowed: true);
    await tester.tap(choice);
    await tester.pump();
    await tester.pump();
    expect(EveningReminder.wanted.value, isTrue);
    await tester.pump(const Duration(seconds: 8));
  });

  show('it has room in every language, on small phones and wide windows',
      (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final (size, scale) in [
        (const Size(320, 700), 1.0),
        (const Size(390, 844), 1.35),
        (const Size(880, 640), 1.0),
      ]) {
        await pump(tester, _streak(12),
            size: size,
            hour: 21,
            locale: locale,
            scale: TextScaler.linear(scale));
        expect(tester.takeException(), isNull, reason: '$locale $size');
      }
    }
  });

  show('the week hangs together where days follow each other', (tester) async {
    await pump(tester, _streak(3, today: true));
    final week = find.byKey(const ValueKey('streak-week'));
    expect(week, findsOneWidget);
    expect(tester.widget<WeekStrip>(find.byType(WeekStrip)).streak.recent,
        hasLength(3));
  });
}
