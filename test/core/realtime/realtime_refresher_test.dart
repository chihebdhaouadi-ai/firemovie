import 'package:fake_async/fake_async.dart';
import 'package:film_wise_mobile/core/realtime/realtime.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_realtime.dart';

void main() {
  late FakeRealtime fake;
  late int refreshes;

  RealtimeRefresher refresher({Duration? fallback}) => RealtimeRefresher(
        service: fake.service,
        fallbackInterval: fallback,
        matches: (event) => event.name.startsWith('message.'),
        onRefresh: () => refreshes++,
      );

  void connect(FakeAsync async) {
    fake.service.start();
    async.flushMicrotasks();
    fake.last
      ..open()
      ..accept(1);
    async.flushMicrotasks();
  }

  setUp(() {
    fake = FakeRealtime();
    refreshes = 0;
  });

  test('polls REST while the socket is down', () {
    fakeAsync((async) {
      final live = refresher(fallback: const Duration(seconds: 4))..start();
      expect(live.pollingEvery, const Duration(seconds: 4));
      async.elapse(const Duration(seconds: 12));
      expect(refreshes, 3);
      live.dispose();
    });
  });

  test('polls slowly once connected, after catching up once', () {
    fakeAsync((async) {
      final live = refresher(fallback: const Duration(seconds: 4))..start();
      connect(async);
      expect(live.pollingEvery, const Duration(minutes: 1));
      async.elapse(const Duration(seconds: 1));
      expect(refreshes, 1, reason: 'one catch-up refresh after connecting');
      async.elapse(const Duration(seconds: 20));
      expect(refreshes, 1);
      // Keep the connection answering, then one slow poll.
      async.elapse(const Duration(seconds: 6));
      fake.last.serverSend({'type': 'pong'});
      async.elapse(const Duration(seconds: 25));
      fake.last.serverSend({'type': 'pong'});
      async.elapse(const Duration(seconds: 10));
      expect(refreshes, 2);
      live.dispose();
    });
  });

  test('falls back to polling when the socket drops', () {
    fakeAsync((async) {
      connect(async);
      final live = refresher(fallback: const Duration(seconds: 4))..start();
      expect(live.pollingEvery, const Duration(minutes: 1));
      fake.last.serverClose();
      async.flushMicrotasks();
      expect(live.pollingEvery, const Duration(seconds: 4));
      async.elapse(const Duration(milliseconds: 900));
      async.elapse(const Duration(seconds: 4));
      expect(refreshes, greaterThanOrEqualTo(1));
      live.dispose();
    });
  });

  test('matching events are debounced into one refresh', () {
    fakeAsync((async) {
      connect(async);
      final live = refresher()..start();
      fake.last
        ..event('message.created', {'conversation': 3, 'message': 1})
        ..event('message.updated', {'conversation': 3, 'message': 1})
        ..event('notification.created', {'id': 1, 'unread_count': 1});
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 300));
      expect(refreshes, 1);
      live.dispose();
    });
  });

  test('no refresh after dispose', () {
    fakeAsync((async) {
      connect(async);
      final live = refresher()..start();
      fake.last.event('message.created', {'conversation': 3, 'message': 1});
      async.flushMicrotasks();
      live.dispose();
      async.elapse(const Duration(seconds: 1));
      expect(refreshes, 0);
    });
  });
}
