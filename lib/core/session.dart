import 'package:flutter/foundation.dart' show ValueNotifier;

/// Synchronous view of the signed-in token, read by [ApiConfig] and the
/// login gate.
///
/// [AuthCubit] is the only writer in the running app: it mirrors every state
/// change here. Do not set [token] from feature code.
class Session {
  static String token = '';

  static bool get isLoggedIn => token.isNotEmpty;

  /// Someone is looking around without an account. Set by [AuthCubit] with
  /// the token; false until it knows, and in tests of single screens.
  static bool isGuest = false;

  /// Changes when a guest signs in. Pages they were reading load again then,
  /// so their own hearts, votes and posts show as theirs.
  static final ValueNotifier<int> signIns = ValueNotifier(0);

  /// Called when the server rejects the token (HTTP 401). [AuthCubit] registers
  /// itself here so an expired session drops back to guest.
  static void Function()? onUnauthorized;

  static void reportUnauthorized() => onUnauthorized?.call();

  static void clear() {
    token = '';
  }
}
