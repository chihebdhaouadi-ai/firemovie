import '../../find/data/api_client.dart';

/// Takes what someone said at the end of the tour to the server.
abstract interface class TourReviews {
  /// Throws when it did not arrive.
  Future<void> send({
    required int rating,
    required String improve,

    /// `yes`, `maybe` or `not_yet`.
    required String wouldInvite,
    required String language,
  });
}

class ApiTourReviews implements TourReviews {
  ApiTourReviews({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<void> send({
    required int rating,
    required String improve,
    required String wouldInvite,
    required String language,
  }) =>
      _client.postJsonNoContent('/api/feedback/tour-reviews', body: {
        'rating': rating,
        'improve': improve,
        'would_invite': wouldInvite,
        'language': language,
      });
}
