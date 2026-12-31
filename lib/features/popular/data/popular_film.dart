/// A film added to watched or watchlist often this week, from
/// `GET /api/films/popular/`, or often by your friends, from
/// `GET /api/films/popular/friends/`.
final class PopularFilm {
  const PopularFilm({
    required this.filmId,
    required this.title,
    this.adds = 0,
    this.friends = 0,
    this.thisWeek = true,
    this.year,
    this.posterUrl,
  });

  factory PopularFilm.fromJson(Map<String, dynamic> json) {
    return PopularFilm(
      filmId: json['film_id'] as String,
      title: (json['title'] as String?) ?? '',
      year: json['year'] as int?,
      posterUrl: json['poster_url'] as String?,
      adds: json['adds'] as int? ?? 0,
      friends: json['friends'] as int? ?? 0,
      // An older server counts your friends' films of all time.
      thisWeek: json['this_week'] as bool? ?? !json.containsKey('friends'),
    );
  }

  final String filmId;
  final String title;
  final int? year;
  final String? posterUrl;

  /// How many watched or watchlist adds this film got in the last week.
  final int adds;

  /// How many of your friends watched or saved it; only in their list.
  final int friends;

  /// Counted over the last week, not over all time.
  final bool thisWeek;
}
