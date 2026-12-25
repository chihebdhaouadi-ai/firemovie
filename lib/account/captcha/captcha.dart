import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'captcha_frame.dart';

/// What is being signed. The server refuses a token solved for the other one.
enum CaptchaAction { login, register }

/// The check could not be done: Cloudflare is blocked, unreachable or unsure.
class CaptchaException implements Exception {
  const CaptchaException(this.reason);

  final String reason;

  @override
  String toString() => 'CaptchaException: $reason';
}

typedef CaptchaFrameBuilder = Widget Function({
  required Key key,
  required Map<String, String> query,
  required ValueChanged<String> onMessage,
});

/// Cloudflare Turnstile, solved in the background while people fill in the
/// form. `CaptchaView` shows it, and only takes space when Cloudflare wants
/// the person to tick a box.
class Captcha extends ChangeNotifier {
  Captcha({required this.siteKey, this.frame = CaptchaFrame.new});

  /// BFilm's widget in the Cloudflare dashboard. It only runs on bfilm.app.
  static const _bfilmSiteKey = '0x4AAAAAAHBSAPbxhUa64RrW';

  /// Null in debug runs, where `--dart-define=TURNSTILE_SITE_KEY=...` turns it
  /// on, and on Windows and Linux, which have no web view: the forms then send
  /// no token.
  static Captcha? fromEnvironment() {
    const siteKey = String.fromEnvironment('TURNSTILE_SITE_KEY',
        defaultValue: kReleaseMode ? _bfilmSiteKey : '');
    if (siteKey.isEmpty || !captchaFrameSupported) return null;
    return Captcha(siteKey: siteKey);
  }

  /// Cloudflare's tokens last five minutes.
  static const _lifetime = Duration(minutes: 4, seconds: 30);

  /// How long someone waits for a check that asks nothing of them.
  static const _patience = Duration(seconds: 20);

  /// Public: it names the widget. The secret key is only on the server.
  final String siteKey;
  final CaptchaFrameBuilder frame;

  CaptchaAction _action = CaptchaAction.login;
  CaptchaAction get action => _action;

  /// Goes up with each new check, so that the page loads again.
  int _round = 0;
  int get round => _round;

  /// The room the box needs, or 0 while nothing is asked of the person.
  double _height = 0;
  double get height => _height;

  String? _token;
  final _age = Stopwatch();

  /// This round has nothing more to give: used up, too old or failed.
  bool _over = false;
  Completer<String>? _waiting;
  Timer? _deadline;

  /// Starts a check for [action]. For the view, which is about to draw it.
  void start(CaptchaAction action) {
    _action = action;
    _restart();
    _fail(const CaptchaException('changed'));
  }

  /// Starts over: every token works once.
  void renew() {
    _restart();
    notifyListeners();
  }

  void _restart() {
    _round++;
    _token = null;
    _height = 0;
    _over = false;
  }

  /// A fresh token, to be used once. Waits for the check when it is still
  /// going on; throws a [CaptchaException] when it cannot be done.
  Future<String> take() {
    final token = _token;
    _token = null;
    if (token != null) {
      _over = true;
      if (_age.elapsed < _lifetime) return Future.value(token);
    }
    if (_over) renew();
    final waiting = _waiting ??= Completer<String>();
    if (_height == 0) {
      _deadline ??= Timer(
          _patience, () => _fail(const CaptchaException('no answer in time')));
    }
    return waiting.future;
  }

  /// A message of `web/captcha.html`, loaded for [round].
  void hear(int round, String message) {
    if (round != _round) return;
    final Object? data;
    try {
      data = jsonDecode(message);
    } on FormatException {
      return;
    }
    if (data is! Map) return;
    switch (data['captcha']) {
      case 'token':
        final token = data['token'];
        if (token is! String || token.isEmpty) return;
        _height = 0;
        _over = false;
        final waiting = _waiting;
        if (waiting != null) {
          _over = true;
          _stopWaiting();
          waiting.complete(token);
        } else {
          _token = token;
          _age
            ..reset()
            ..start();
        }
      case 'expired':
        // Turnstile solves it again by itself.
        _token = null;
      case 'interactive':
        final height = data['height'];
        _height = height is num ? height.toDouble() : 65;
        // People may take their time; Turnstile has its own limit.
        _deadline?.cancel();
        _deadline = null;
      case 'error':
        debugPrint('Turnstile: ${data['code']}');
        _token = null;
        _over = true;
        _fail(CaptchaException('${data['code']}'));
      default:
        return;
    }
    notifyListeners();
  }

  void _fail(CaptchaException error) {
    final waiting = _waiting;
    _stopWaiting();
    if (waiting == null) return;
    _over = true;
    waiting.completeError(error);
  }

  void _stopWaiting() {
    _waiting = null;
    _deadline?.cancel();
    _deadline = null;
  }

  @override
  void dispose() {
    _fail(const CaptchaException('closed'));
    super.dispose();
  }
}
