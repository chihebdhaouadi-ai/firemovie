import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Public identifiers from the Firebase project, not secrets. The backend's
// GOOGLE_CLIENT_IDS must list both. The iOS one is also in ios/Runner/Info.plist.
const _webClientId =
    '226149164109-cdm0kagv9u1bu1oiv2scji0142kotfmo.apps.googleusercontent.com';
const _iosClientId =
    '226149164109-e4r533d9o5cjnhadamnaliofh4deo29h.apps.googleusercontent.com';

/// Asks Google who the person is. The ID token goes to our server, which
/// checks it and answers with the app's own session token.
abstract interface class GoogleAuth {
  /// Whether this platform is set up for Google sign-in.
  bool get isAvailable;

  /// On the web only Google's own button may start the sign-in: its tokens
  /// arrive on [webTokens], and [signIn] is not used.
  bool get usesGoogleButton;

  /// Must finish before Google's own button is shown.
  Future<void> prepare();

  /// Opens Google's account chooser. Null when the person closes it.
  Future<String?> signIn();

  Stream<String> get webTokens;
}

class GoogleSignInAuth implements GoogleAuth {
  const GoogleSignInAuth();

  // Google allows one initialisation per run, and login can open many times.
  static Future<void>? _ready;

  @override
  bool get isAvailable =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  @override
  bool get usesGoogleButton => kIsWeb;

  @override
  Future<void> prepare() => _ready ??= _initialize();

  static Future<void> _initialize() async {
    try {
      await GoogleSignIn.instance.initialize(
        clientId: kIsWeb
            ? _webClientId
            : defaultTargetPlatform == TargetPlatform.iOS
                ? _iosClientId
                : null,
        serverClientId: kIsWeb ? null : _webClientId,
      );
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  @override
  Future<String?> signIn() async {
    await prepare();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw StateError('Google returned no ID token');
      return token;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        // Android also reports a missing signing fingerprint this way.
        debugPrint('Google sign-in closed: ${error.description}');
        return null;
      }
      rethrow;
    }
  }

  @override
  Stream<String> get webTokens => GoogleSignIn.instance.authenticationEvents
      .where((event) => event is GoogleSignInAuthenticationEventSignIn)
      .map((event) => (event as GoogleSignInAuthenticationEventSignIn)
          .user
          .authentication
          .idToken)
      .where((token) => token != null)
      .cast<String>();
}
