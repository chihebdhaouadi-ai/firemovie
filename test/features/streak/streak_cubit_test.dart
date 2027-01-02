import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/streak/bloc/streak_cubit.dart';
import 'package:film_wise_mobile/features/streak/data/streak.dart';
import 'package:film_wise_mobile/features/streak/data/streak_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryOnly implements StreakMemory {
  final kept = <String, String>{};

  @override
  Future<String?> read(String key) async => kept[key];

  @override
  Future<void> write(String key, String value) async => kept[key] = value;
}

const _like = '/api/takes/takes/4/votes/up/';

void main() {
  late FakeStreakRepository server;
  late StreamController<String> written;
  late MemoryOnly memory;

  /// Runs [body] with a clock that starts at [start].
  void at(
      DateTime start, void Function(FakeAsync time, StreakCubit cubit) body) {
    fakeAsync((time) {
      written = StreamController<String>.broadcast(sync: true);
      final cubit = StreakCubit(
        repository: server,
        memory: memory,
        written: written.stream,
        now: () => start.add(time.elapsed),
      );
      body(time, cubit);
      unawaited(cubit.close());
      time.flushMicrotasks();
    });
  }

  Streak on(int day, int days, {bool today = false, Spill? spilled}) => Streak(
      date: DateTime(2027, 1, day), days: days, today: today, spilled: spilled);

  setUp(() {
    memory = MemoryOnly();
    server = FakeStreakRepository(on(5, 3));
  });

  test('guests are not asked about', () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      written.add(_like);
      time.elapse(const Duration(hours: 30));
      expect(server.asked, 0);
      expect(cubit.state.streak, isNull);
    });
  });

  test(
      'the first action of a day fills the bucket, the next ones are not asked',
      () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      expect(cubit.state.streak!.days, 3);
      expect(cubit.state.moments, 0, reason: 'opening the app is no event');

      server.streak = on(5, 4, today: true);
      written.add(_like);
      time.elapse(const Duration(seconds: 1));
      expect(cubit.state.moment, const BucketFilled(4));
      expect(cubit.state.moments, 1);
      expect(server.asked, 2);

      written
        ..add(_like)
        ..add('/api/takes/takes/4/comments/');
      time.elapse(const Duration(seconds: 5));
      expect(server.asked, 2);
    });
  });

  test('messages and settings do not count', () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      written
        ..add('/api/messaging/conversations/3/messages/')
        ..add('/api/social/notifications/read')
        ..add('/api/movie-lists/3/save/');
      time.elapse(const Duration(seconds: 5));
      expect(server.asked, 1);
    });
  });

  test('each way to fill it is heard', () {
    for (final path in [
      '/api/takes/films/tt1/reaction/',
      '/api/takes/films/tt1/takes/',
      '/api/takes/topics/',
      '/api/takes/takes/1/poll/',
      '/api/takes/comments/1/votes/like/',
      '/api/lists/watched/',
      '/api/lists/watched/tt1/again/',
      '/api/movie-lists/1/like/',
      '/api/movie-lists/1/comments/',
      '/add_watched_movies',
    ]) {
      server = FakeStreakRepository(on(5, 3));
      at(DateTime(2027, 1, 5, 12), (time, cubit) {
        cubit.start();
        time.elapse(const Duration(seconds: 2));
        written.add(path);
        time.elapse(const Duration(seconds: 1));
        expect(server.asked, 2, reason: path);
      });
    }
  });

  test('at eight it warns once, if nothing was done', () {
    at(DateTime(2027, 1, 5, 19, 30), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(minutes: 29));
      expect(cubit.state.shaky, isFalse);
      time.elapse(const Duration(minutes: 2));
      expect(cubit.state.shaky, isTrue);
      expect(cubit.state.moment, const BucketAtRisk(3));
      time.elapse(const Duration(hours: 1));
      expect(cubit.state.moments, 1);
    });
    // The app is opened again later that evening.
    at(DateTime(2027, 1, 5, 22), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      expect(cubit.state.shaky, isTrue);
      expect(cubit.state.moments, 0);
    });
  });

  test('at eight nothing happens when today is in, or nothing can be lost', () {
    for (final streak in [on(5, 3, today: true), on(5, 0)]) {
      server = FakeStreakRepository(streak);
      at(DateTime(2027, 1, 5, 19, 59), (time, cubit) {
        cubit.start();
        time.elapse(const Duration(minutes: 5));
        expect(cubit.state.shaky, isFalse);
        expect(cubit.state.moments, 0);
      });
    }
  });

  test('after midnight the missed day spills it, once', () {
    final spilled =
        on(6, 0, spilled: Spill(days: 3, date: DateTime(2027, 1, 5)));
    at(DateTime(2027, 1, 5, 23, 50), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(minutes: 5));
      server.streak = spilled;
      time.elapse(const Duration(minutes: 6));
      expect(cubit.state.moment, const BucketSpilled(3));
      expect(cubit.state.streak!.days, 0);
    });
    server.streak = spilled;
    at(DateTime(2027, 1, 6, 9), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      expect(cubit.state.streak!.spilled!.days, 3);
      expect(cubit.state.moments, 0);
    });
  });

  test('coming back to the app on a new day looks again', () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      cubit.resume();
      time.elapse(const Duration(seconds: 1));
      expect(server.asked, 1, reason: 'the same day, nothing to ask');
    });
  });

  test('a server without buckets is asked once', () {
    server.error = const ServerFailure('http_404', 'Not found');
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      written.add(_like);
      time.elapse(const Duration(hours: 40));
      expect(server.asked, 1);
      expect(cubit.state.streak, isNull);
    });
  });

  test('offline it keeps what it knows and asks again later', () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      server.error = const OfflineFailure();
      written.add(_like);
      time.elapse(const Duration(seconds: 1));
      expect(cubit.state.streak!.days, 3);
      server
        ..error = null
        ..streak = on(5, 4, today: true);
      written.add(_like);
      time.elapse(const Duration(seconds: 1));
      expect(cubit.state.moment, const BucketFilled(4));
    });
  });

  test('the evening comes offline too', () {
    at(DateTime(2027, 1, 5, 19, 50), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      server.error = const OfflineFailure();
      time.elapse(const Duration(minutes: 11));
      expect(cubit.state.shaky, isTrue);
      // And midnight is still looked at.
      server
        ..error = null
        ..streak =
            on(6, 0, spilled: Spill(days: 3, date: DateTime(2027, 1, 5)));
      time.elapse(const Duration(hours: 4));
      expect(cubit.state.moment, const BucketSpilled(3));
    });
  });

  test('signing out forgets it', () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      cubit.stop();
      expect(cubit.state, const StreakState());
      time.elapse(const Duration(hours: 40));
      expect(server.asked, 1);
    });
  });

  test('hiding the number is taken back when it cannot be saved', () {
    at(DateTime(2027, 1, 5, 12), (time, cubit) {
      cubit.start();
      time.elapse(const Duration(seconds: 2));
      bool? saved;
      unawaited(cubit.showOnProfile(false).then((done) => saved = done));
      expect(cubit.state.streak!.onProfile, isFalse);
      time.flushMicrotasks();
      expect(saved, isTrue);

      server.error = const OfflineFailure();
      unawaited(cubit.showOnProfile(true).then((done) => saved = done));
      time.flushMicrotasks();
      expect(saved, isFalse);
      expect(cubit.state.streak!.onProfile, isFalse);
    });
  });
}
