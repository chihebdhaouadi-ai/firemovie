import '../../find/data/api_client.dart';

/// What Paddle.js needs to sell Pro to the signed-in person.
class ProCheckout {
  const ProCheckout({
    required this.environment,
    required this.clientToken,
    required this.monthlyPriceId,
    required this.yearlyPriceId,
    required this.customData,
    required this.email,
  });

  factory ProCheckout.fromJson(Map<String, dynamic> json) {
    final prices = json['prices'] as Map<String, dynamic>;
    return ProCheckout(
      environment: json['environment'] as String,
      clientToken: json['client_token'] as String,
      monthlyPriceId: prices['monthly'] as String,
      yearlyPriceId: prices['yearly'] as String,
      customData: Map<String, String>.from(json['custom_data'] as Map),
      email: json['email'] as String? ?? '',
    );
  }

  /// `sandbox` or `production`.
  final String environment;
  final String clientToken;
  final String monthlyPriceId;
  final String yearlyPriceId;

  /// Signed by the server: says whose subscription this becomes.
  final Map<String, String> customData;
  final String email;
}

class ProStatus {
  const ProStatus({required this.isPro, this.checkout});

  final bool isPro;

  /// Null for Pro people, and while the server has no checkout set up.
  final ProCheckout? checkout;
}

abstract interface class ProRepository {
  /// Needs a signed-in person.
  Future<ProStatus> status();
}

class ApiProRepository implements ProRepository {
  ApiProRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<ProStatus> status() async {
    final json = await _client.getJson('/api/billing/me');
    final checkout = json['checkout'] as Map<String, dynamic>?;
    return ProStatus(
      isPro: json['is_pro'] as bool,
      checkout: checkout == null ? null : ProCheckout.fromJson(checkout),
    );
  }
}

class FakeProRepository implements ProRepository {
  FakeProRepository(this.current);

  ProStatus current;

  @override
  Future<ProStatus> status() async => current;
}
