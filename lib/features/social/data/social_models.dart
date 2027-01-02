export 'notification_models.dart';

class SocialUser {
  const SocialUser({required this.id, required this.username, this.avatarUrl});

  factory SocialUser.fromJson(Map<String, dynamic> json) => SocialUser(
        id: json['id'] as int,
        username: json['username'] as String,
        avatarUrl: json['avatar'] as String?,
      );

  final int id;
  final String username;
  final String? avatarUrl;
}

class Connections {
  const Connections({
    required this.following,
    required this.followers,
    this.friends = const [],
  });

  factory Connections.fromJson(Map<String, dynamic> json) => Connections(
        following: _users(json['following']),
        followers: _users(json['followers']),
        friends: _users(json['friends']),
      );

  final List<SocialUser> following;
  final List<SocialUser> followers;
  final List<SocialUser> friends;
}

/// The take a share or mention leads to.
class TakeRef {
  const TakeRef({
    required this.id,
    required this.filmId,
    required this.tag,
    this.title = '',
    this.body = '',
    this.spoiler = false,
  });

  factory TakeRef.fromJson(Map<String, dynamic> json) => TakeRef(
        id: (json['id'] as num).toInt(),
        filmId: json['film_id'] as String? ?? '',
        tag: json['tag'] as String? ?? 'review',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        spoiler: json['spoiler'] as bool? ?? false,
      );

  final int id;
  final String filmId;

  /// The take's tag as the server sends it (`review`, `question`…).
  final String tag;

  /// Topics may have a headline over their words.
  final String title;

  /// The start of the take, for a preview.
  final String body;

  /// Whether the author marked the take as a spoiler; previews hide [body].
  final bool spoiler;

  bool get isReview => tag == 'review';
}

class MovieSuggestion {
  const MovieSuggestion({
    required this.filmId,
    required this.title,
    this.year,
    this.posterUrl,
    this.comment = '',
  });

  factory MovieSuggestion.fromJson(Map<String, dynamic> json) =>
      MovieSuggestion(
        filmId: '${json['film_id']}',
        title: json['film_title'] as String? ?? '',
        year: json['film_year'] as int?,
        posterUrl: _nonEmpty(json['film_poster_url'] as String?),
        comment: json['comment'] as String? ?? '',
      );

  final String filmId;
  final String title;
  final int? year;
  final String? posterUrl;
  final String comment;
}

/// The list a notification is about.
class ListRef {
  const ListRef({
    required this.id,
    required this.name,
    this.films = 0,
    this.seen = 0,
    this.posters = const [],
  });

  factory ListRef.fromJson(Map<String, dynamic> json) => ListRef(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        films: json['film_count'] as int? ?? 0,
        seen: json['seen'] as int? ?? 0,
        posters: [
          for (final poster in json['posters'] as List<dynamic>? ?? const [])
            if (poster is String && poster.isNotEmpty) poster,
        ],
      );

  final int id;
  final String name;

  /// How many films it holds, and how many of them the viewer has watched.
  final int films;
  final int seen;

  /// The first few, for its cover.
  final List<String> posters;
}

List<SocialUser> _users(Object? raw) => [
      for (final entry in (raw as List<dynamic>? ?? const []))
        SocialUser.fromJson(entry as Map<String, dynamic>),
    ];

String? _nonEmpty(String? value) =>
    (value == null || value.isEmpty) ? null : value;
