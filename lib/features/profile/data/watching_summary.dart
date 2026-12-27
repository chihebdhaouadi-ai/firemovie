import '../../find/data/api_client.dart';
import '../../home/data/home_models.dart';

/// A name and how many of your films go with it.
typedef FilmTally = ({String name, int films});

/// A film at one end of your watched list.
class EdgeFilm {
  const EdgeFilm({required this.film, this.year, this.runtime});

  static EdgeFilm? fromJson(Object? json) => switch (json) {
        {'film_id': final String id, 'title': final String title} => EdgeFilm(
            film: Film(
              imdbId: id,
              title: title,
              posterUrl: json['poster_url'] as String?,
            ),
            year: json['year'] as int?,
            runtime: json['runtime'] as int?,
          ),
        _ => null,
      };

  final Film film;
  final int? year;

  /// In minutes.
  final int? runtime;
}

/// What your watched list adds up to, from `GET /api/lists/stats/`.
class WatchingSummary {
  const WatchingSummary({
    this.watched = 0,
    this.known = 0,
    this.minutes = 0,
    this.waiting = 0,
    this.genres = const [],
    this.directors = const [],
    this.decades = const [],
    this.longest,
    this.shortest,
    this.oldest,
    this.newest,
  });

  factory WatchingSummary.fromJson(Map<String, dynamic> json) {
    List<FilmTally> tallies(String key) => [
          for (final row in json[key] as List? ?? const [])
            if (row case {'name': final String name, 'films': final int films})
              (name: name, films: films),
        ];
    return WatchingSummary(
      watched: json['watched'] as int? ?? 0,
      known: json['known'] as int? ?? 0,
      minutes: json['minutes'] as int? ?? 0,
      waiting: json['waiting'] as int? ?? 0,
      genres: tallies('genres'),
      directors: tallies('directors'),
      decades: [
        for (final row in json['decades'] as List? ?? const [])
          if (row case {'decade': final int decade, 'films': final int films})
            (decade: decade, films: films),
      ],
      longest: EdgeFilm.fromJson(json['longest']),
      shortest: EdgeFilm.fromJson(json['shortest']),
      oldest: EdgeFilm.fromJson(json['oldest']),
      newest: EdgeFilm.fromJson(json['newest']),
    );
  }

  final int watched;

  /// How many of them the server has details of; the rest is based on these.
  final int known;
  final int minutes;

  /// Films in To Watch.
  final int waiting;

  /// The most watched first.
  final List<FilmTally> genres;
  final List<FilmTally> directors;

  /// From the first decade to the last, also the empty ones between.
  final List<({int decade, int films})> decades;
  final EdgeFilm? longest;
  final EdgeFilm? shortest;
  final EdgeFilm? oldest;
  final EdgeFilm? newest;
}

abstract class WatchingSummaryRepository {
  Future<WatchingSummary> fetch();
}

class ApiWatchingSummaryRepository implements WatchingSummaryRepository {
  ApiWatchingSummaryRepository({ApiClient? client})
      : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<WatchingSummary> fetch() async =>
      WatchingSummary.fromJson(await _client.getJson('/api/lists/stats/'));
}

class FakeWatchingSummaryRepository implements WatchingSummaryRepository {
  FakeWatchingSummaryRepository([this.summary = const WatchingSummary()]);

  final WatchingSummary summary;

  @override
  Future<WatchingSummary> fetch() async => summary;
}
