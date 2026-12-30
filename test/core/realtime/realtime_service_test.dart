import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:film_wise_mobile/core/realtime/realtime.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_realtime.dart';

void main() {
  test('does not connect without a token', () {
    final fake = FakeRealtime(token: '');
    fake.service.start();
    expect(fake.connections, isEmpty);
    expect(fake.service.isRunning, isFalse);
  });

  test('sends the ticket in the first frame, then reports connected', () {
    fakeAsync((async) {
      final fake = FakeRealtime(token: 'secret');
      fake.service.start();
      async.flushMicrotasks();
      async.flushMicrotasks();
      expect(fake.last.uri, FakeRealtime.url);
      expect(fake.last.uri.query, isEmpty, reason: 'no token in the URL');
      fake.last.open();
      async.flushMicrotasks();
      expect(fake.last.sent.first, {'type': 'auth', 'token': 'ticket-1'});
      expect(fake.service.connected.value, isFalse);
      fake.last.accept(7);
      async.flushMicrotasks();
      expect(fake.service.connected.value, isTrue);
    });
  });

  test('emits parsed events', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      final events = <RealtimeEvent>[];
      fake.service.events.listen(events.add);
      fake.service.start();
      async.flushMicrotasks();
      fake.last
        ..open()
        ..accept(1);
      async.flushMicrotasks();
      fake.last.event(
          'message.created', {'conversation': 5, 'message': 9, 'sender': 2});
      fake.last.serverSend({'type': 'pong'});
      fake.last.serverSend({'type': 'event'}); // no name: ignored
      async.flushMicrotasks();
      expect(events, hasLength(1));
      expect(events.single.name, 'message.created');
      expect(events.single.topic, 'user');
      expect(events.single.isAboutConversation(5), isTrue);
      expect(events.single.id('message'), 9);
    });
  });

  test('reconnects with growing backoff until the server answers', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      async.flushMicrotasks();
      fake.last.fail();
      async.flushMicrotasks();
      // ~1 s (±20%), then ~2 s, then ~4 s.
      async.elapse(const Duration(milliseconds: 1250));
      expect(fake.connections, hasLength(2));
      fake.last.fail();
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 1500));
      expect(fake.connections, hasLength(2), reason: 'second wait is longer');
      async.elapse(const Duration(seconds: 1));
      expect(fake.connections, hasLength(3));
      // A good connection resets the backoff.
      fake.last
        ..open()
        ..accept(1);
      async.flushMicrotasks();
      fake.last.serverClose();
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 1250));
      expect(fake.connections, hasLength(4));
    });
  });

  test('every reconnect asks for a new ticket', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      async.flushMicrotasks();
      async.flushMicrotasks();
      fake.last.open();
      async.flushMicrotasks();
      fake.last.serverClose();
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 1250));
      fake.last.open();
      async.flushMicrotasks();
      expect(fake.last.sent.first, {'type': 'auth', 'token': 'ticket-2'});
    });
  });

  test('a failed ticket request is tried again', () {
    fakeAsync((async) {
      final fake = FakeRealtime()..ticketFails = true;
      fake.service.start();
      async.flushMicrotasks();
      async.flushMicrotasks();
      expect(fake.connections, isEmpty);
      fake.ticketFails = false;
      async.elapse(const Duration(milliseconds: 1250));
      expect(fake.connections, hasLength(1));
    });
  });

  test('stopping while the ticket is on its way opens nothing', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      fake.service.stop();
      async.elapse(const Duration(minutes: 1));
      expect(fake.connections, isEmpty);
    });
  });

  test('an unanswered ping drops the dead connection', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      async.flushMicrotasks();
      async.flushMicrotasks();
      fake.last
        ..open()
        ..accept(1);
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 26));
      fake.last.serverSend({'type': 'pong'});
      async.elapse(const Duration(seconds: 25));
      expect(fake.connections, hasLength(1),
          reason: 'the first ping was answered');
      async.elapse(const Duration(seconds: 27));
      expect(fake.connections.first.closed, isTrue);
      expect(fake.connections, hasLength(2));
    });
  });

  test('stop closes the socket and never reconnects', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      async.flushMicrotasks();
      fake.last
        ..open()
        ..accept(1);
      async.flushMicrotasks();
      fake.service.stop();
      expect(fake.connections.single.closed, isTrue);
      expect(fake.service.connected.value, isFalse);
      async.elapse(const Duration(minutes: 1));
      expect(fake.connections, hasLength(1));
    });
  });

  test('a new token reconnects; the same token does nothing', () {
    fakeAsync((async) {
      final fake = FakeRealtime(token: 'a');
      fake.service.start();
      async.flushMicrotasks();
      fake.service.start();
      async.flushMicrotasks();
      expect(fake.connections, hasLength(1));
      fake.token = 'b';
      fake.service.start();
      async.flushMicrotasks();
      expect(fake.connections, hasLength(2));
      expect(fake.connections.first.closed, isTrue);
      fake.last.open();
      async.flushMicrotasks();
      expect(fake.last.sent.first, {'type': 'auth', 'token': 'ticket-2'});
    });
  });

  test('pings to keep the socket alive', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      async.flushMicrotasks();
      fake.last
        ..open()
        ..accept(1);
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 26));
      expect(fake.last.sent.last, {'type': 'ping'});
    });
  });

  test('backoff doubles, caps and jitters within ±20%', () {
    final service = RealtimeService(
      connector: FakeConnection.new,
      initialBackoff: const Duration(seconds: 1),
      maxBackoff: const Duration(seconds: 30),
      random: Random(1),
    );
    for (final (attempt, base) in [
      (0, 1000),
      (1, 2000),
      (3, 8000),
      (10, 30000)
    ]) {
      final ms = service.backoffFor(attempt).inMilliseconds;
      expect(ms, inInclusiveRange(base * 0.8, base * 1.2),
          reason: 'attempt $attempt');
    }
  });

  test('reconnectNow skips the wait', () {
    fakeAsync((async) {
      final fake = FakeRealtime();
      fake.service.start();
      async.flushMicrotasks();
      fake.last.fail();
      async.flushMicrotasks();
      expect(fake.connections, hasLength(1));
      fake.service.reconnectNow();
      async.flushMicrotasks();
      expect(fake.connections, hasLength(2));
    });
  });
}
