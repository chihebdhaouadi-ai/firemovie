import 'paddle_checkout.dart';
import 'pro_repository.dart';

/// The app stores want their own purchases, so there is none outside the web.
class PlatformPaddleCheckout implements PaddleCheckout {
  @override
  bool get isSupported => false;

  @override
  Future<bool> open(
    ProCheckout checkout, {
    required bool yearly,
    required String locale,
  }) =>
      throw UnsupportedError('Paddle checkout is web only.');
}
