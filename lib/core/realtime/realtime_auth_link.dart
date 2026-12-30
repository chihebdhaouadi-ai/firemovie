import 'dart:async';

import 'package:flutter/widgets.dart';

import '../auth/auth_cubit.dart';
import '../auth/auth_state.dart';
import 'realtime_service.dart';

/// Runs [service] while [auth] is signed in: starts it on sign-in (with the
/// token [AuthCubit] put on `Session`), stops it on sign-out, and reconnects
/// straight away when the app returns to the foreground.
class RealtimeAuthLink {
  RealtimeAuthLink(this.auth, this.service) {
    _apply(auth.state);
    _auth = auth.stream.listen(_apply);
    _lifecycle = AppLifecycleListener(onResume: service.reconnectNow);
  }

  final AuthCubit auth;
  final RealtimeService service;
  late final StreamSubscription<AuthState> _auth;
  late final AppLifecycleListener _lifecycle;

  void _apply(AuthState state) {
    if (state is AuthAuthenticated) {
      service.start();
    } else {
      service.stop();
    }
  }

  Future<void> dispose() async {
    _lifecycle.dispose();
    await _auth.cancel();
    service.stop();
  }
}
