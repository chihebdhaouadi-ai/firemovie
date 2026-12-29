import '../../find/data/api_client.dart';
import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';

/// A film in your watched list or watchlist, with when it was put there.
final class DatedFilm {
  const DatedFilm({required this.film, this.addedAt});

  final Film film;
  final DateTime? addedAt;
}

/// Everything you watched, everything waiting on your watchlist, and your
/// top 5, for the profile's Stats tab.
final class FilmHistory {
  const FilmHistory({
    this.watched = const [],
    this.watchlist = const [],
    this.top5 = const [],
  });

  /// Most recently added first.
  final List<DatedFilm> watched;
  final List<DatedFilm> watchlist;
  final List<Film> top5;
}

abstract class FilmHistoryRepository {
  Future<FilmHistory> fetch();
}

/// Reads `/api/lists/watched/` and `/api/lists/watchlist/` (paged, with the
/// date each film was added) and takes titles and posters from the home
/// lists, which carry film details.
class ApiFilmHistoryRepository implements FilmHistoryRepository {
  ApiFilmHistoryRepository({ApiClient? client, HomeRepository? home})
      : _client = client ?? ApiClient(),
        _home = home ?? ApiHomeRepository();

  final ApiClient _client;
  final HomeRepository _home;

  /// Pages read per list at most (100 films each).
  static const _maxPages = 20;

  @override
  Future<FilmHistory> fetch() async {
    final watchedEntries = _entries('/api/lists/watched/');
    final watchlistEntries = _entries('/api/lists/watchlist/');
    final watchedFilms = _home.fetch(HomeList.watched);
    final watchlistFilms = _home.fetch(HomeList.watchlist);
    final top5 = _home.fetch(HomeList.top5);
    return FilmHistory(
      watched: _dated(await watchedEntries, await watchedFilms),
      watchlist: _dated(await watchlistEntries, await watchlistFilms),
      top5: await top5,
    );
  }

  Future<List<(String, DateTime?)>> _entries(String path) async {
    final entries = <(String, DateTime?)>[];
    for (var page = 1; page <= _maxPages; page++) {
      final json = await _client
          .getJson(path, query: {'page': '$page', 'page_size': '100'});
      for (final row in json['results'] as List? ?? const []) {
        if (row case {'film_id': final String id}) {
          entries
              .add((id, DateTime.tryParse(row['created_at'] as String? ?? '')));
        }
      }
      if (json['next'] == null) break;
    }
    return entries;
  }

  static List<DatedFilm> _dated(
    List<(String, DateTime?)> entries,
    List<Film> films,
  ) {
    final byId = {for (final film in films) film.imdbId: film};
    final dated = [
      for (final (id, at) in entries)
        DatedFilm(film: byId[id] ?? Film(imdbId: id), addedAt: at),
    ];
    dated.sort((a, b) =>
        (b.addedAt ?? DateTime(0)).compareTo(a.addedAt ?? DateTime(0)));
    return dated;
  }
}

class FakeFilmHistoryRepository implements FilmHistoryRepository {
  FakeFilmHistoryRepository([this.history = const FilmHistory()]);

  final FilmHistory history;

  @override
  Future<FilmHistory> fetch() async => history;
}
