import 'api_client.dart';
import 'explore_choice.dart';
import 'movie.dart';
import 'movie_parser.dart';
import 'suggestion.dart';

/// Search + detail through the backend TMDB proxy.
class FindRepository {
  FindRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<MovieSearchPage> search(String query, {int page = 1}) async {
    final json = await _client.getJson(
      '/api/films/search',
      query: {'q': query, 'page': '$page'},
    );
    return MovieParser.searchPage(json);
  }

  /// Films and the people who make them, or only one [kind], for what was
  /// typed so far; the best match comes first.
  Future<List<Suggestion>> suggest(
    String query, {
    SuggestionKind? kind,
  }) async {
    final json = await _client.getJson(
      '/api/films/suggest',
      query: {'q': query, if (kind != null) 'type': kind.name},
    );
    return Suggestion.listFromJson(json);
  }

  /// The countries and production companies with posts, for Explore's filter;
  /// countries are named in [language].
  Future<ExploreChoices> fetchExploreChoices(String language) async =>
      ExploreChoices.fromJson(await _client.getJson(
        '/api/takes/explore/choices/',
        query: {'lang': language},
      ));

  Future<Movie> fetchDetail(String filmId) async {
    final json = await _client.getJson('/api/films/$filmId/');
    return MovieParser.detail(json);
  }

  Future<FilmsLike> fetchFilmsLike(String filmId) async {
    final json = await _client.getJson('/api/films/$filmId/more/');
    List<Movie> films(String key) => [
          if (json[key] case final List<dynamic> rows)
            for (final row in rows)
              if (row is Map<String, dynamic>) MovieParser.searchResult(row),
        ];
    return FilmsLike(
      ready: json['ready'] != false,
      similar: films('similar'),
      related: films('related'),
    );
  }

  Future<List<String>> fetchStills(String filmId) async {
    final json = await _client.getJson('/api/films/$filmId/stills/');
    return MovieParser.stills(json);
  }
}
