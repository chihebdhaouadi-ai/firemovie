enum Friendship { self, none, outgoing, incoming, friends }

/// How much someone wrote and how often others reacted to it.
class ProfileProgress {
  const ProfileProgress({
    required this.reviews,
    required this.reactions,
    required this.comments,
  });

  factory ProfileProgress.fromJson(Map<String, dynamic> json) =>
      ProfileProgress(
        reviews: json['reviews'] as int? ?? 0,
        reactions: json['reactions'] as int? ?? 0,
        comments: json['comments'] as int? ?? 0,
      );

  static const empty = ProfileProgress(reviews: 0, reactions: 0, comments: 0);

  final int reviews;
  final int reactions;
  final int comments;
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.watched,
    required this.watchlist,
    required this.reviews,
    this.bio = '',
    this.avatarUrl,
    this.coverUrl,
    this.joinedAt,
    this.followers = 0,
    this.following = 0,
    this.friendship = Friendship.none,
    this.friendRequestId,
    this.progress = ProfileProgress.empty,
    this.streak = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>;
    final progress = json['progress'];
    return UserProfile(
      id: json['id'] as int,
      username: json['username'] as String,
      watched: stats['watched'] as int,
      watchlist: stats['watchlist'] as int,
      reviews: stats['reviews'] as int,
      bio: (json['bio'] as String?) ?? '',
      avatarUrl: json['avatar'] as String?,
      coverUrl: json['cover'] as String?,
      joinedAt: DateTime.tryParse(json['date_joined'] as String? ?? ''),
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      friendship: friendshipFrom(json['friendship'] as String?),
      friendRequestId: json['friend_request_id'] as int?,
      progress: progress is Map<String, dynamic>
          ? ProfileProgress.fromJson(progress)
          : ProfileProgress.empty,
      streak: json['streak'] as int? ?? 0,
    );
  }

  final int id;
  final String username;
  final int watched;
  final int watchlist;
  final int reviews;
  final String bio;
  final String? avatarUrl;

  /// The profile's cover picture; the header falls back to the blurred
  /// avatar when there is none.
  final String? coverUrl;
  final DateTime? joinedAt;
  final int followers;
  final int following;
  final Friendship friendship;
  final int? friendRequestId;
  final ProfileProgress progress;

  /// Days in a row in their popcorn bucket; 0 for none, or kept to themselves.
  final int streak;

  UserProfile withFriendship(Friendship state, {int? friendRequestId}) {
    return UserProfile(
      id: id,
      username: username,
      watched: watched,
      watchlist: watchlist,
      reviews: reviews,
      bio: bio,
      avatarUrl: avatarUrl,
      coverUrl: coverUrl,
      joinedAt: joinedAt,
      followers: followers,
      following: following,
      friendship: state,
      friendRequestId: friendRequestId,
      progress: progress,
      streak: streak,
    );
  }
}

/// How the server names it.
Friendship friendshipFrom(String? value) => switch (value) {
      'self' => Friendship.self,
      'outgoing' => Friendship.outgoing,
      'incoming' => Friendship.incoming,
      'friends' => Friendship.friends,
      _ => Friendship.none,
    };
