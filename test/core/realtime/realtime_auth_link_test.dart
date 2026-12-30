import 'package:film_wise_mobile/core/auth/auth_cubit.dart';
import 'package:film_wise_mobile/core/auth/auth_token_store.dart';
import 'package:film_wise_mobile/core/realtime/realtime.dart';
import 'package:film_wise_mobile/core/session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_realtime.dart';

class _MemoryStore implements AuthTokenStore {
  String? value;

  @override
  Future<void> clear() async => value = null;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String token) async => value = token;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Session.clear);

  test('runs the socket while signed in, with the session token', () async {
    final connections = <FakeConnection>[];
    final service = RealtimeService(
      connector: (uri) => FakeConnection(uri).also(connections.add),
      ticket: () async =>
          RealtimeTicket(Uri.parse('wss://worker.example.com/ws/1'), 't1'),
    );
    final auth = AuthCubit(store: _MemoryStore());
    await auth.restore(); // guest
    final link = RealtimeAuthLink(auth, service);
    expect(service.isRunning, isFalse);

    await auth.signIn('abc');
    await Future<void>.delayed(Duration.zero);
    expect(service.isRunning, isTrue);
    expect(connections, hasLength(1));
    connections.single.open();
    await Future<void>.delayed(Duration.zero);
    expect(connections.single.sent.first, {'type': 'auth', 'token': 't1'});

    await auth.signOut();
    await Future<void>.delayed(Duration.zero);
    expect(service.isRunning, isFalse);
    expect(connections.single.closed, isTrue);

    await link.dispose();
    await auth.close();
  });
}

extension<T> on T {
  T also(void Function(T) action) {
    action(this);
    return this;
  }
}
