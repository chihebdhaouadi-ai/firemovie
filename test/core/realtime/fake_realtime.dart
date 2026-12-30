import 'dart:async';
import 'dart:convert';

import 'package:film_wise_mobile/core/realtime/realtime.dart';

/// An in-memory socket: the test plays the server.
class FakeConnection implements RealtimeConnection {
  FakeConnection(this.uri);

  final Uri uri;
  final StreamController<dynamic> _incoming = StreamController<dynamic>();
  final Completer<void> _ready = Completer<void>();

  /// Frames the app sent, decoded.
  final List<Map<String, dynamic>> sent = [];
  bool closed = false;

  @override
  Future<void> get ready => _ready.future;

  @override
  Stream<dynamic> get stream => _incoming.stream;

  @override
  void send(String text) => sent.add(jsonDecode(text) as Map<String, dynamic>);

  @override
  Future<void> close([int? code]) async {
    closed = true;
  }

  /// The socket opened.
  void open() {
    if (!_ready.isCompleted) _ready.complete();
  }

  /// The socket could not open.
  void fail() {
    if (!_ready.isCompleted) _ready.completeError(StateError('refused'));
    unawaited(_incoming.close());
  }

  void serverSend(Map<String, dynamic> frame) =>
      _incoming.add(jsonEncode(frame));

  void accept(int userId) => serverSend({'type': 'ready', 'user': userId});

  void event(String name, Map<String, dynamic> data, {String topic = 'user'}) =>
      serverSend(
          {'type': 'event', 'event': name, 'topic': topic, 'data': data});

  void serverClose() {
    unawaited(_incoming.close());
  }

  List<String> get sentTypes => [for (final f in sent) f['type'] as String];
}

/// A [RealtimeService] on [FakeConnection]s with a fixed token.
class FakeRealtime {
  FakeRealtime({String token = 'tok'}) : _token = token {
    service = RealtimeService(
      connector: (uri) {
        final connection = FakeConnection(uri);
        connections.add(connection);
        return connection;
      },
      token: () => _token,
      ticket: ticket,
      initialBackoff: const Duration(seconds: 1),
      maxBackoff: const Duration(seconds: 8),
    );
  }

  String _token;
  set token(String value) => _token = value;

  late final RealtimeService service;

  static final url = Uri.parse('wss://worker.example.com/ws/7');

  /// Tickets handed out so far; set [ticketFails] to refuse the next ones.
  int tickets = 0;
  bool ticketFails = false;

  Future<RealtimeTicket> ticket() async {
    if (ticketFails) throw StateError('no ticket');
    return RealtimeTicket(url, 'ticket-${++tickets}');
  }

  final List<FakeConnection> connections = [];

  FakeConnection get last => connections.last;
}
