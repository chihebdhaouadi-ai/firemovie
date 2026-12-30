import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../session.dart';
import 'realtime_event.dart';
import 'realtime_ticket.dart';

/// One open socket, as the service sees it. The app uses
/// [WebSocketRealtimeConnection]; tests pass a fake.
abstract class RealtimeConnection {
  /// Completes once the socket is open, or fails if it could not open.
  Future<void> get ready;

  /// Incoming text frames. Ends (or errors) when the socket closes.
  Stream<dynamic> get stream;

  void send(String text);

  Future<void> close([int? code]);
}

typedef RealtimeConnector = RealtimeConnection Function(Uri uri);

/// [RealtimeConnection] over `package:web_socket_channel` (works on mobile,
/// desktop and web).
class WebSocketRealtimeConnection implements RealtimeConnection {
  WebSocketRealtimeConnection(Uri uri)
      : _channel = WebSocketChannel.connect(uri);

  final WebSocketChannel _channel;

  @override
  Future<void> get ready => _channel.ready;

  @override
  Stream<dynamic> get stream => _channel.stream;

  @override
  void send(String text) => _channel.sink.add(text);

  @override
  Future<void> close([int? code]) async => _channel.sink.close(code);
}

/// The app's single realtime socket, held by the Cloudflare Worker.
///
/// - [start] connects while signed in. Each connection asks the backend for a
///   short-lived ticket and sends it in the first frame (never in the URL).
///   [stop] closes it.
/// - Drops, refused tickets and unanswered pings reconnect with exponential
///   backoff and jitter, up to [maxBackoff].
/// - It only listens: notifications and the inbox. Comments, hearts and
///   typing are REST only (backend #31).
/// - [connected] is true only after the server accepted the ticket. Screens
///   poll REST while it is false (see `RealtimeRefresher`).
class RealtimeService {
  RealtimeService({
    RealtimeConnector? connector,
    String Function()? token,
    RealtimeTicketSource? ticket,
    this.initialBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
    this.pingInterval = const Duration(seconds: 25),
    Random? random,
  })  : _connector = connector ?? WebSocketRealtimeConnection.new,
        _token = token ?? (() => Session.token),
        _ticket = ticket ?? fetchRealtimeTicket,
        _random = random ?? Random();

  /// The app-wide instance. Tests may replace it with one built on a fake
  /// connector.
  static RealtimeService instance = RealtimeService();

  /// Off unless the build passes `--dart-define=REALTIME_ENABLED=true`.
  /// While off the socket never connects and every screen keeps polling
  /// REST, as before realtime existed.
  static const bool enabled = bool.fromEnvironment('REALTIME_ENABLED');

  final RealtimeConnector _connector;
  final String Function() _token;
  final RealtimeTicketSource _ticket;
  final Random _random;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final Duration pingInterval;

  final StreamController<RealtimeEvent> _events =
      StreamController<RealtimeEvent>.broadcast();
  final ValueNotifier<bool> _connected = ValueNotifier<bool>(false);

  RealtimeConnection? _connection;
  StreamSubscription<dynamic>? _frames;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  bool _running = false;
  String _activeToken = '';
  int _attempt = 0;
  bool _awaitingPong = false;

  /// Bumped for every socket, so callbacks of an old socket are ignored.
  int _generation = 0;

  /// Events from the server, for every listener.
  Stream<RealtimeEvent> get events => _events.stream;

  /// True while the socket is open and authenticated.
  ValueListenable<bool> get connected => _connected;

  bool get isRunning => _running;

  /// Connects with the current token, or stops when signed out. Calling it
  /// again with the same token does nothing; a new token reconnects.
  void start() {
    final token = _token();
    if (token.isEmpty) {
      stop();
      return;
    }
    if (_running && token == _activeToken) return;
    _closeSocket();
    _running = true;
    _activeToken = token;
    _attempt = 0;
    _open();
  }

  /// Closes the socket and stops reconnecting. Subscriptions are kept for
  /// the next [start].
  void stop() {
    _running = false;
    _activeToken = '';
    _closeSocket();
  }

  /// Skips the backoff wait (the app came back to the foreground).
  void reconnectNow() {
    if (!_running || _connection != null) return;
    _reconnectTimer?.cancel();
    _attempt = 0;
    _open();
  }

  /// Delay before reconnect attempt [attempt] (0-based): doubles from
  /// [initialBackoff] up to [maxBackoff], with ±20% jitter.
  @visibleForTesting
  Duration backoffFor(int attempt) {
    final base = initialBackoff.inMilliseconds * pow(2, min(attempt, 16));
    final capped = min(base.toDouble(), maxBackoff.inMilliseconds.toDouble());
    final jitter = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (capped * jitter).round());
  }

  Future<void> _open() async {
    final generation = ++_generation;
    final RealtimeTicket ticket;
    final RealtimeConnection connection;
    try {
      ticket = await _ticket();
      // Stopped, or another attempt began, while the ticket was on its way.
      if (generation != _generation) return;
      connection = _connector(ticket.url);
    } on Object {
      if (generation == _generation && _running) _scheduleReconnect();
      return;
    }
    _connection = connection;
    _frames = connection.stream.listen(
      (raw) => _onFrame(generation, raw),
      onError: (Object _) => _onClosed(generation),
      onDone: () => _onClosed(generation),
      cancelOnError: true,
    );
    connection.ready.then(
      (_) {
        if (generation == _generation) {
          _send({'type': 'auth', 'token': ticket.token});
        }
      },
      onError: (Object _) => _onClosed(generation),
    );
  }

  void _onFrame(int generation, dynamic raw) {
    if (generation != _generation || raw is! String) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, dynamic>) return;
    _awaitingPong = false;
    switch (decoded['type']) {
      case 'ready':
        _attempt = 0;
        _pingTimer?.cancel();
        _pingTimer = Timer.periodic(pingInterval, (_) => _ping(generation));
        _connected.value = true;
      case 'event':
        final event = RealtimeEvent.tryParse(decoded);
        if (event != null) _events.add(event);
    }
  }

  /// A connection can die without closing (a phone changing networks): if
  /// nothing came back since the last ping, start over.
  void _ping(int generation) {
    if (_awaitingPong) {
      _onClosed(generation);
      return;
    }
    _awaitingPong = true;
    // The Worker answers this exact text without waking up.
    _send({'type': 'ping'});
  }

  void _onClosed(int generation) {
    if (generation != _generation) return;
    _closeSocket();
    if (_running) _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    final delay = backoffFor(_attempt);
    _attempt++;
    _reconnectTimer = Timer(delay, () {
      if (_running && _connection == null) _open();
    });
  }

  void _send(Map<String, Object?> frame) {
    final connection = _connection;
    if (connection == null) return;
    try {
      connection.send(jsonEncode(frame));
    } on Object {
      // The close callback reconnects.
    }
  }

  /// Drops the current socket (if any) without scheduling a reconnect.
  void _closeSocket() {
    _generation++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _pingTimer?.cancel();
    _pingTimer = null;
    _awaitingPong = false;
    unawaited(_frames?.cancel());
    _frames = null;
    final connection = _connection;
    _connection = null;
    if (connection != null) {
      unawaited(connection.close().catchError((Object _) {}));
    }
    _connected.value = false;
  }

  /// Closes everything for good (tests).
  @visibleForTesting
  Future<void> dispose() async {
    stop();
    await _events.close();
    _connected.dispose();
  }
}
