import '../../film_reviews/domain/film_reaction.dart';
import '../../find/data/api_client.dart';
import '../../home/data/home_models.dart';

/// A name and how many of your films go with it.
typedef FilmTally = ({String name, int films});

/// A film at one end of your watched list.
class EdgeFilm {
  const EdgeFilm({required this.film, this.year, this.runtime, this.times});

  /// How often it was seen, for the one seen most.
  final int? times;

  static EdgeFilm? fromJson(Object? json) => switch (json) {
        {'film_id': final String id, 'title': final String title} => EdgeFilm(
            film: Film(
              imdbId: id,
              title: title,
              posterUrl: json['poster_url'] as String?,
            ),
            year: json['year'] as int?,
            runtime: json['runtime'] as int?,
            times: json['times'] as int?,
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
    this.countries = const [],
    this.actors = const [],
    this.subgenres = const [],
    this.read = 0,
    this.feelings = const [],
    this.felt = 0,
    this.months = const [],
    this.years = const [],
    this.streak = 0,
    this.streakNow = 0,
    this.rewatched = 0,
    this.favourite,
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
      countries: tallies('countries'),
      actors: tallies('actors'),
      subgenres: tallies('subgenres'),
      // An older server says nothing of these.
      read: json['read'] as int? ?? json['watched'] as int? ?? 0,
      feelings: [
        for (final row in json['feelings'] as List? ?? const [])
          if (row
              case {'reaction': final String name, 'films': final int films})
            if (FilmReaction.fromApi(name) case final feeling?)
              (feeling: feeling, films: films),
      ],
      felt: json['felt'] as int? ?? 0,
      months: [
        for (final row in json['months'] as List? ?? const [])
          if (row
              case {
                'year': final int year,
                'month': final int month,
                'films': final int films
              })
            (month: DateTime(year, month), films: films),
      ],
      years: [
        for (final row in json['years'] as List? ?? const [])
          if (row case {'year': final int year, 'films': final int films})
            (year: year, films: films),
      ],
      streak: json['streak'] as int? ?? 0,
      streakNow: json['streak_now'] as int? ?? 0,
      rewatched: json['rewatched'] as int? ?? 0,
      favourite: EdgeFilm.fromJson(json['favourite']),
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

  /// The most watched first; countries and subgenres in the app's language.
  final List<FilmTally> countries;
  final List<FilmTally> actors;
  final List<FilmTally> subgenres;

  /// How many films those three were read for already.
  final int read;

  /// How films made the viewer feel, over [felt] films.
  final List<({FilmReaction feeling, int films})> feelings;
  final int felt;

  /// The last twelve, and every year since the first film.
  final List<({DateTime month, int films})> months;
  final List<({int year, int films})> years;

  /// Days in a row with a film: the most ever, and up to today.
  final int streak;
  final int streakNow;

  /// Films seen more than once, and the one seen most.
  final int rewatched;
  final EdgeFilm? favourite;
}

abstract class WatchingSummaryRepository {
  /// Names come in [language].
  Future<WatchingSummary> fetch([String language = 'en']);
}

class ApiWatchingSummaryRepository implements WatchingSummaryRepository {
  ApiWatchingSummaryRepository({ApiClient? client})
      : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<WatchingSummary> fetch([String language = 'en']) async =>
      WatchingSummary.fromJson(
          await _client.getJson('/api/lists/stats/', query: {
        'language': language,
        'offset': '${DateTime.now().timeZoneOffset.inMinutes}',
      }));
}

class FakeWatchingSummaryRepository implements WatchingSummaryRepository {
  FakeWatchingSummaryRepository([this.summary = const WatchingSummary()]);

  final WatchingSummary summary;

  @override
  Future<WatchingSummary> fetch([String language = 'en']) async => summary;
}
