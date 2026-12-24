import 'package:flutter/foundation.dart';

import 'session.dart';

/// Central place for API configuration.
///
/// Debug runs default to the local Django backend at 127.0.0.1:8000.
/// Release builds default to the Cloudflare Worker in front of the Render backend.
/// `--dart-define=API_BASE_URL=...` overrides both.
/// Never put secrets, API keys, or credentials here.
abstract final class ApiConfig {
  static const String _defaultBaseUrl =
      'https://bfilm-api.chiheb-dhaouadi.workers.dev';
  static const String _localBaseUrl = 'http://127.0.0.1:8000';

  /// The base URL of the Django backend, without a trailing slash.
  /// Debug runs use the local Django server; release builds use the Worker.
  static String get baseUrl {
    final fromEnv = const String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    // Allow override at runtime (tests / preview).
    if (kDebugMode && override != null) return override!;
    if (kDebugMode) return _localBaseUrl;
    return _defaultBaseUrl;
  }

  static const String _defaultWebUrl = 'https://firemovies-d3c6b.web.app';

  /// Where the web app is served, without a trailing slash: shared links
  /// point here. In the browser that is the site being used; elsewhere
  /// `--dart-define=WEB_BASE_URL=...` overrides the hosted app.
  static String get webUrl {
    const fromEnv = String.fromEnvironment('WEB_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    return kIsWeb ? Uri.base.origin : _defaultWebUrl;
  }

  /// Test-only override. Not used in production.
  @visibleForTesting
  static String? override;

  /// Authorization header value for the current session, if any.
  static String? get authorization =>
      Session.token.isEmpty ? null : 'Token ${Session.token}';
}
