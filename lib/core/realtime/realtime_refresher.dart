import 'dart:async';

import 'package:flutter/foundation.dart';

import 'realtime_event.dart';
import 'realtime_service.dart';

/// Keeps one screen's data fresh: re-fetch on matching realtime events, and
/// poll REST while the socket is down (and slowly while it is up).
///
/// - [matches] picks the events this screen cares about; they are debounced
///   into one [onRefresh] (a single write can send several events).
/// - While [RealtimeService.connected] is false, [onRefresh] runs every
///   [fallbackInterval] (the polling the screen did before sockets). Null
///   means no polling.
/// - While it is true, a screen that polls still does so every
///   [connectedInterval]: the server drops an event it cannot publish.
/// - When the socket comes back, [onRefresh] runs once to catch up on what
///   was missed.
class RealtimeRefresher {
  RealtimeRefresher({
    required this.onRefresh,
    required this.matches,
    this.fallbackInterval,
    this.connectedInterval = const Duration(minutes: 1),
    this.debounce = const Duration(milliseconds: 250),
    RealtimeService? service,
  }) : service = service ?? RealtimeService.instance;

  final VoidCallback onRefresh;
  final bool Function(RealtimeEvent event) matches;
  final Duration? fallbackInterval;
  final Duration connectedInterval;
  final Duration debounce;
  final RealtimeService service;

  StreamSubscription<RealtimeEvent>? _events;
  Timer? _poll;
  Duration? _interval;
  Timer? _debounce;
  bool _wasConnected = false;
  bool _running = false;

  /// How often it polls right now; null when it does not.
  Duration? get pollingEvery => _interval;

  void start() {
    if (_running) return;
    _running = true;
    _events = service.events.where(matches).listen((_) => _schedule());
    _wasConnected = service.connected.value;
    service.connected.addListener(_onConnection);
    _syncPolling();
  }

  void dispose() {
    if (!_running) return;
    _running = false;
    service.connected.removeListener(_onConnection);
    unawaited(_events?.cancel());
    _events = null;
    _poll?.cancel();
    _poll = null;
    _interval = null;
    _debounce?.cancel();
    _debounce = null;
  }

  void _onConnection() {
    final now = service.connected.value;
    if (now && !_wasConnected) _schedule();
    _wasConnected = now;
    _syncPolling();
  }

  void _syncPolling() {
    final fallback = fallbackInterval;
    final interval = fallback == null
        ? null
        : service.connected.value
            ? connectedInterval
            : fallback;
    if (interval == _interval) return;
    _poll?.cancel();
    _interval = interval;
    _poll =
        interval == null ? null : Timer.periodic(interval, (_) => onRefresh());
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(debounce, () {
      _debounce = null;
      if (_running) onRefresh();
    });
  }
}
