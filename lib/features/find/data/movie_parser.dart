import 'movie.dart';
import '../../../core/service_logo.dart';

/// Parses movie payloads returned by the backend search/detail proxy.
abstract final class MovieParser {
  static const _genresKey = 'genres';
  static const _watchProvidersKey = 'watch_providers';

  static Movie searchResult(Map<String, dynamic> json) {
    return _base(json);
  }

  static Movie detail(Map<String, dynamic> json) {
    final movie = _base(json);
    if (json[_watchProvidersKey] case final Map<String, dynamic> wp) {
      return movie.withWatchProviders(_parseWatchProviders(wp));
    }
    return movie;
  }

  static List<String> stills(Map<String, dynamic> json) {
    final out = <String>[];
    if (json['stills'] case final List urls) {
      for (final url in urls) {
        if (url is String && url.isNotEmpty) out.add(url);
      }
    }
    return out;
  }

  static Movie _base(Map<String, dynamic> json) {
    final id = json['film_id'] is String
        ? json['film_id'] as String
        : '${json['film_id'] ?? json['tmdb_id'] ?? ''}';
    final rawYear = json['year'];
    final year = rawYear is int
        ? rawYear
        : rawYear is num
            ? rawYear.toInt()
            : rawYear is String && rawYear.isNotEmpty
                ? int.tryParse(rawYear)
                : null;
    final rawVote = json['vote_average'];
    final vote = rawVote is num ? rawVote.toDouble() : null;

    final genres = <String>[];
    if (json[_genresKey] case final List genreList) {
      for (final genre in genreList) {
        if (genre is String && genre.isNotEmpty) genres.add(genre);
      }
    }

    final inLists = <String>[];
    if (json['in_lists'] case final List listList) {
      for (final list in listList) {
        if (list is String && list.isNotEmpty) inLists.add(list);
      }
    }

    return Movie(
      id: id,
      title: _string(json['title']) ?? '',
      year: year,
      posterUrl: _string(json['poster_url']),
      backdropUrl: _string(json['backdrop_url']),
      director: _string(json['director']),
      genres: genres,
      overview: _string(json['overview']),
      runtime: json['runtime'] is int ? (json['runtime'] as int) : null,
      rated: _string(json['rated']),
      voteAverage: vote,
      inLists: inLists,
      timesWatched: json['times_watched'] as int? ?? 0,
      lastWatched:
          DateTime.tryParse(_string(json['last_watched']) ?? '')?.toLocal(),
      trailerUrl: _httpsUrl(json['trailer_url']),
      trailerYoutubeId: _youtubeId(json['trailer_youtube_id']),
      cast: [
        if (json['cast'] case final List rows)
          for (final row in rows)
            if (row is Map<String, dynamic> &&
                (_string(row['name']) ?? '').isNotEmpty)
              CastMember(
                name: _string(row['name'])!,
                role: _string(row['role']) ?? '',
                personId: _personId(row['person_id']),
              ),
      ],
      crew: [
        if (json['crew'] case final List rows)
          for (final row in rows)
            if (row is Map<String, dynamic> &&
                (_string(row['name']) ?? '').isNotEmpty)
              CrewMember(
                name: _string(row['name'])!,
                job: _string(row['job']) ?? '',
                personId: _personId(row['person_id']),
              ),
      ],
    );
  }

  static MovieSearchPage searchPage(Map<String, dynamic> json) {
    final results = <Movie>[];
    if (json['results'] case final List resultList) {
      for (final row in resultList) {
        if (row is Map<String, dynamic>) {
          final movie = searchResult(row);
          if (movie.id.isNotEmpty) results.add(movie);
        }
      }
    }
    return MovieSearchPage(
      page: _int(json['page']) ?? 1,
      totalPages: _int(json['total_pages']) ?? 1,
      totalResults: _int(json['total_results']) ?? 0,
      results: results,
    );
  }

  static WatchProviders _parseWatchProviders(Map<String, dynamic> json) {
    return WatchProviders(
      link: _string(json['link']),
      available: _parseProviders(json['available']),
    );
  }

  static List<StreamingProvider> _parseProviders(Object? json) {
    final out = <StreamingProvider>[];
    if (json is List) {
      for (final row in json) {
        if (row is Map<String, dynamic>) {
          final name = _string(row['name']) ?? '';
          if (name.isNotEmpty) {
            out.add(StreamingProvider(
              name: name,
              logoUrl: switch (_httpsUrl(row['logo_url'])) {
                final logo? => serviceLogoUrl(logo),
                null => null,
              },
              url: _httpsUrl(row['url']),
              offer: ProviderOffer.fromApi(row['type']),
              price:
                  row['price'] is num ? (row['price'] as num).toDouble() : null,
            ));
          }
        }
      }
    }
    return out;
  }

  static final _youtubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static String? _youtubeId(Object? value) =>
      value is String && _youtubeIdPattern.hasMatch(value) ? value : null;

  static String? _httpsUrl(Object? value) {
    final url = _string(value);
    return url != null && url.startsWith('https://') ? url : null;
  }

  static String? _string(Object? value) => value is String
      ? value
      : value == null
          ? null
          : '$value';

  static int? _int(Object? value) => value is num ? value.toInt() : null;
}

/// A copy-with helper for movies that is not part of the immutable model
/// (kept here, separate from the data class).
extension MovieCopy on Movie {
  Movie withWatchProviders(WatchProviders providers) {
    return Movie(
      id: id,
      title: title,
      year: year,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      director: director,
      genres: genres,
      overview: overview,
      runtime: runtime,
      voteAverage: voteAverage,
      rated: rated,
      watchProviders: providers,
      inLists: inLists,
      timesWatched: timesWatched,
      lastWatched: lastWatched,
      trailerUrl: trailerUrl,
      trailerYoutubeId: trailerYoutubeId,
      cast: cast,
      crew: crew,
    );
  }

  Movie withInLists(List<String> value) {
    return Movie(
      id: id,
      title: title,
      year: year,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      director: director,
      genres: genres,
      overview: overview,
      runtime: runtime,
      voteAverage: voteAverage,
      rated: rated,
      watchProviders: watchProviders,
      inLists: value,
      timesWatched: timesWatched,
      lastWatched: lastWatched,
      trailerUrl: trailerUrl,
      trailerYoutubeId: trailerYoutubeId,
      cast: cast,
      crew: crew,
    );
  }
}

String? _personId(Object? value) => switch (value) {
      final int id when id > 0 => '$id',
      final String id when id.trim().isNotEmpty => id.trim(),
      _ => null,
    };
