import '../../find/data/api_client.dart';
import '../../find/data/movie.dart';
import '../../profile/data/profile_models.dart' show Friendship, friendshipFrom;
import 'social_models.dart';

class SocialRepository {
  SocialRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SocialUser>> searchUsers(String query) async {
    final rows = await _client.getList(
      '/api/social/users/search',
      query: {'q': query},
    );
    return [for (final row in rows) SocialUser.fromJson(row)];
  }

  Future<Connections> connections() async {
    final json = await _client.getJson('/api/social/me/connections');
    return Connections.fromJson(json);
  }

  /// Follows someone, at once. Following each other makes friends; the answer
  /// says where the two of you stand.
  Future<Friendship> follow(int userId) async => friendshipFrom(
        (await _client.putJson('/api/social/users/$userId/follow',
            body: const {}))['friendship'] as String?,
      );

  /// Stops following them, which ends a friendship.
  Future<Friendship> unfollow(int userId) async => friendshipFrom(
        (await _client.deleteJson(
            '/api/social/users/$userId/follow'))['friendship'] as String?,
      );

  Future<int> sendFriendRequest(int userId) async {
    final json = await _client.postJson(
      '/api/social/friend-requests',
      body: {'user_id': userId},
    );
    return json['id'] as int;
  }

  Future<void> acceptFriendRequest(int requestId) {
    return _client
        .postNoContent('/api/social/friend-requests/$requestId/accept');
  }

  Future<void> declineFriendRequest(int requestId) {
    return _client
        .postNoContent('/api/social/friend-requests/$requestId/decline');
  }

  Future<void> cancelFriendRequest(int requestId) {
    return _client
        .postNoContent('/api/social/friend-requests/$requestId/cancel');
  }

  Future<NotificationsPage> notifications() async {
    final json = await _client.getJson('/api/social/notifications');
    return NotificationsPage.fromJson(json);
  }

  Future<void> markNotificationsRead() {
    return _client.postNoContent('/api/social/notifications/read');
  }

  /// Marks one notification read, when it is opened from the list.
  Future<void> markNotificationRead(int id) {
    return _client.postNoContent('/api/social/notifications/$id/read');
  }

  Future<int> sendMovieSuggestion({
    required Movie movie,
    required String comment,
    required List<int> recipientIds,
  }) async {
    final json = await _client.postJson(
      '/api/social/movie-suggestions',
      body: {
        'film_id': movie.id,
        'film_title': movie.title,
        'film_year': movie.year,
        'film_poster_url': movie.posterUrl ?? '',
        'comment': comment,
        'recipient_ids': recipientIds,
      },
    );
    return json['sent'] as int;
  }
}
