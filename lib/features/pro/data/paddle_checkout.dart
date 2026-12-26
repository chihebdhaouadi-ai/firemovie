import 'paddle_checkout_stub.dart'
    if (dart.library.js_interop) 'paddle_checkout_web.dart' as platform;
import 'pro_repository.dart';

/// Paddle's payment overlay. It only exists on the web.
abstract interface class PaddleCheckout {
  factory PaddleCheckout() = platform.PlatformPaddleCheckout;

  bool get isSupported;

  /// Completes with true once paid, false when closed without paying.
  Future<bool> open(
    ProCheckout checkout, {
    required bool yearly,
    required String locale,
  });
}
