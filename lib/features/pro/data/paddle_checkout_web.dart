import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'paddle_checkout.dart';
import 'pro_repository.dart';

@JS('Paddle.Environment.set')
external void _setEnvironment(String environment);

@JS('Paddle.Initialize')
external void _initialize(JSObject options);

@JS('Paddle.Checkout.open')
external void _openCheckout(JSAny? options);

class PlatformPaddleCheckout implements PaddleCheckout {
  static const _script = 'https://cdn.paddle.com/paddle/v2/paddle.js';

  // Paddle.js is loaded and initialized once for the whole app.
  static Future<void>? _ready;
  static Completer<bool>? _open;
  static bool _paid = false;

  @override
  bool get isSupported => true;

  @override
  Future<bool> open(
    ProCheckout checkout, {
    required bool yearly,
    required String locale,
  }) async {
    await (_ready ??= _load(checkout).onError<Object>((error, stack) {
      _ready = null; // Try again next time.
      Error.throwWithStackTrace(error, stack);
    }));
    _finish(false);
    final result = _open = Completer<bool>();
    _paid = false;
    _openCheckout({
      'items': [
        {
          'priceId': yearly ? checkout.yearlyPriceId : checkout.monthlyPriceId,
          'quantity': 1,
        },
      ],
      'customData': checkout.customData,
      if (checkout.email.isNotEmpty) 'customer': {'email': checkout.email},
      'settings': {'displayMode': 'overlay', 'locale': locale},
    }.jsify());
    return result.future;
  }

  static Future<void> _load(ProCheckout checkout) async {
    final loaded = Completer<void>();
    final script = web.HTMLScriptElement()..src = _script;
    script.onload = ((web.Event _) => loaded.complete()).toJS;
    script.onerror = ((web.Event _) {
      script.remove();
      loaded.completeError(StateError('Paddle.js did not load.'));
    }).toJS;
    web.document.head!.append(script);
    await loaded.future;

    if (checkout.environment == 'sandbox') _setEnvironment('sandbox');
    final options = JSObject()
      ..['token'] = checkout.clientToken.toJS
      ..['eventCallback'] = _onEvent.toJS;
    _initialize(options);
  }

  static void _onEvent(JSObject event) {
    switch ((event['name'] as JSString?)?.toDart) {
      case 'checkout.completed':
        // The overlay stays open on its thank-you page until closed.
        _paid = true;
      case 'checkout.closed':
        _finish(_paid);
    }
  }

  static void _finish(bool paid) {
    final open = _open;
    _open = null;
    if (open != null && !open.isCompleted) open.complete(paid);
  }
}
