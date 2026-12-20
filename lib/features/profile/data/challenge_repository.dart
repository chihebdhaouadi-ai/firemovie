import '../../find/data/api_client.dart';

/// One film in a watch challenge, with where it sits in your lists.
class ChallengeFilm {
  const ChallengeFilm({
    required this.filmId,
    required this.title,
    this.year,
    this.posterUrl,
    this.watched = false,
    this.inWatchlist = false,
  });

  factory ChallengeFilm.fromJson(Map<String, dynamic> json) => ChallengeFilm(
        filmId: json['film_id'] as String,
        title: json['title'] as String? ?? '',
        year: json['year'] as int?,
        posterUrl: json['poster_url'] as String?,
        watched: json['watched'] as bool? ?? false,
        inWatchlist: json['in_watchlist'] as bool? ?? false,
      );

  final String filmId;
  final String title;
  final int? year;
  final String? posterUrl;
  final bool watched;
  final bool inWatchlist;

  ChallengeFilm withWatched(bool value) => ChallengeFilm(
        filmId: filmId,
        title: title,
        year: year,
        posterUrl: posterUrl,
        watched: value,
        inWatchlist: inWatchlist,
      );
}

/// A watch challenge: watch every film in [films] to unlock [frame].
class WatchChallenge {
  const WatchChallenge({
    required this.key,
    required this.frame,
    required this.total,
    required this.watched,
    required this.joined,
    required this.completed,
    this.films = const [],
    this.participants = 0,
    this.recentJoins = 0,
  });

  factory WatchChallenge.fromJson(Map<String, dynamic> json) => WatchChallenge(
        key: json['key'] as String,
        frame: json['frame'] as String,
        total: json['total'] as int? ?? 0,
        watched: json['watched'] as int? ?? 0,
        joined: json['joined'] as bool? ?? false,
        completed: json['completed'] as bool? ?? false,
        participants: json['participants'] as int? ?? 0,
        recentJoins: json['recent_joins'] as int? ?? 0,
        films: [
          for (final row in json['films'] as List? ?? const [])
            if (row is Map) ChallengeFilm.fromJson(row.cast<String, dynamic>()),
        ],
      );

  final String key;
  final String frame;
  final int total;
  final int watched;
  final bool joined;
  final bool completed;
  final List<ChallengeFilm> films;

  /// Everyone who joined it.
  final int participants;

  /// Joins in the last week; the Trending filter sorts by this.
  final int recentJoins;

  /// Started (joined or a film already watched) but not finished.
  bool get inProgress => !completed && (joined || watched > 0);

  /// Nothing done yet.
  bool get notStarted => !completed && !joined && watched == 0;

  /// 0..1 share of the films watched.
  double get fraction => total <= 0 ? 0 : (watched / total).clamp(0, 1);

  /// How many films joining would put on your watchlist.
  int get toQueue => films.where((f) => !f.watched).length;

  /// The first film not watched yet, in the challenge's order.
  ChallengeFilm? get nextFilm {
    for (final film in films) {
      if (!film.watched) return film;
    }
    return null;
  }

  /// This challenge with [filmId] marked watched or not, as the page shows
  /// it before the server answers. Completion follows the new count.
  WatchChallenge withFilmWatched(String filmId, bool value) {
    final next = [
      for (final f in films) f.filmId == filmId ? f.withWatched(value) : f,
    ];
    final count = next.where((f) => f.watched).length;
    final watchedNow = films.isEmpty ? watched : count;
    return WatchChallenge(
      key: key,
      frame: frame,
      total: total,
      watched: watchedNow,
      joined: joined,
      completed: total > 0 && watchedNow >= total,
      films: next,
      participants: participants,
      recentJoins: recentJoins,
    );
  }
}

/// Reads and starts watch challenges (`/api/challenges/`).
class ChallengeRepository {
  ChallengeRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<WatchChallenge>> fetchAll() async {
    final body = await _client.getJson('/api/challenges/');
    return [
      for (final row in body['data'] as List? ?? const [])
        if (row is Map) WatchChallenge.fromJson(row.cast<String, dynamic>()),
    ];
  }

  Future<WatchChallenge> fetch(String key) async =>
      WatchChallenge.fromJson(await _client.getJson('/api/challenges/$key/'));

  /// Joins the challenge, which queues every unwatched film on the server.
  Future<WatchChallenge> join(String key) async => WatchChallenge.fromJson(
        await _client.postJson('/api/challenges/$key/join/'),
      );
}
