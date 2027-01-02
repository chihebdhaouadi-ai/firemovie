import 'package:image_picker/image_picker.dart';

import '../../browse/data/browse_repository.dart';
import '../../browse/domain/browse_option.dart';
import '../../find/data/api_client.dart';
import '../../find/data/api_lists_repository.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../find/data/suggestion.dart';
import '../../leaderboard/data/leaderboard_models.dart';
import '../../leaderboard/data/leaderboard_repository.dart';
import '../../profile/data/challenge_repository.dart';
import '../../social/data/social_repository.dart';

/// Everything the first steps after sign-up read and save.
class OnboardingRepository {
  OnboardingRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  late final _browse = ApiBrowseRepository(client: _client);
  late final _find = FindRepository(client: _client);
  late final _lists = ApiListsRepository(client: _client);
  late final _leaderboard = LeaderboardRepository(client: _client);
  late final _social = SocialRepository(client: _client);

  static const _maxFilms = 36;
  static const _maxPeople = 8;

  Future<void> uploadAvatar(XFile file) async {
    await _client.patchMultipart(
      '/api/account/profile',
      fileField: 'avatar',
      file: file,
    );
  }

  /// Those of the film source, or the ones known here while it does not
  /// answer: it has a monthly allowance, and nobody should get stuck on it.
  Future<List<BrowseGenre>> genres() async {
    try {
      final genres = await _browse.fetchGenres();
      if (genres.isNotEmpty) return genres;
    } on FindFailure {
      // The same names, in the app's language, are shown for these.
    }
    return knownGenres;
  }

  /// The film source's genres, with the kinds of collections closest to each.
  static final _kinds = {
    BrowseGenre(id: 1, name: 'Action'): ['action', 'heroes'],
    BrowseGenre(id: 2, name: 'Adventure'): ['action', 'heroes'],
    BrowseGenre(id: 3, name: 'Animation'): ['animation'],
    BrowseGenre(id: 4, name: 'Comedy'): ['comedy'],
    BrowseGenre(id: 5, name: 'Crime'): ['drama', 'directors'],
    BrowseGenre(id: 7, name: 'Drama'): ['drama'],
    BrowseGenre(id: 8, name: 'Family'): ['animation'],
    BrowseGenre(id: 9, name: 'Fantasy'): ['heroes', 'scifi'],
    BrowseGenre(id: 11, name: 'Horror'): ['horror'],
    BrowseGenre(id: 13, name: 'Mystery'): ['directors'],
    BrowseGenre(id: 14, name: 'Romance'): ['drama', 'comedy'],
    BrowseGenre(id: 15, name: 'Science Fiction'): ['scifi'],
    BrowseGenre(id: 17, name: 'Thriller'): ['action', 'horror'],
    BrowseGenre(id: 18, name: 'War'): ['drama', 'directors'],
    BrowseGenre(id: 19, name: 'Western'): ['directors'],
  };

  static final knownGenres = _kinds.keys.toList(growable: false);

  /// Films of the app's own collections, close to the [genres], a different
  /// collection each. Empty when these do not answer either.
  Future<List<Movie>> _wellKnown(Set<int> genres) async {
    final wanted = {
      for (final MapEntry(key: genre, value: kinds) in _kinds.entries)
        if (genres.contains(genre.id)) ...kinds,
    };
    try {
      final collections = await ChallengeRepository(client: _client).fetchAll();
      bool fits(WatchChallenge collection) => wanted.isEmpty
          ? collection.group != 'actors' && collection.group != 'studios'
          : wanted.contains(collection.group);
      return _inTurns([
        for (final collection in collections)
          if (fits(collection))
            [
              for (final film in collection.films)
                Movie(
                  id: film.filmId,
                  title: film.title,
                  year: film.year,
                  posterUrl: film.posterUrl,
                ),
            ],
      ]);
    } on FindFailure {
      return const [];
    }
  }

  /// What the shelves are filled from: films of now, then years most people
  /// have a favourite from.
  static const _years = [null, 1999, 2014, 2008, 1994, 2019];

  /// Well-known films with a poster, taking turns between the [genres] and
  /// between now and earlier years. Without genres: films of any kind.
  ///
  /// The film source refuses a request now and then: those are asked once
  /// more, and the rest is shown anyway. When it refuses all of them, the
  /// app's own collections stand in. Fails only when nothing came.
  Future<List<Movie>> films(Set<int> genres) async {
    final wanted = [
      for (final (index, year) in _years.indexed)
        (
          genre:
              genres.isEmpty ? null : genres.elementAt(index % genres.length),
          year: year,
        ),
    ];
    Object? error;
    Future<List<Movie>?> shelf(({int? genre, int? year}) want) async {
      try {
        final page =
            await _browse.fetchFilms(genreId: want.genre, year: want.year);
        return page.results;
      } catch (e) {
        error = e;
        return null;
      }
    }

    final shelves = await Future.wait(wanted.map(shelf));
    if (shelves.nonNulls.isEmpty) {
      final known = await _wellKnown(genres);
      if (known.isNotEmpty) return known;
    }
    for (final (index, films) in shelves.indexed) {
      if (films == null) shelves[index] = await shelf(wanted[index]);
    }
    final loaded = shelves.nonNulls.toList(growable: false);
    if (loaded.isEmpty) throw error!;
    return _inTurns(loaded);
  }

  /// The first of each shelf, then the second of each, and so on: every film
  /// once, and only with a poster.
  static List<Movie> _inTurns(List<List<Movie>> loaded) {
    final films = <String, Movie>{};
    for (var row = 0; films.length < _maxFilms; row++) {
      final left = loaded.where((shelf) => row < shelf.length);
      if (left.isEmpty) break;
      for (final shelf in left) {
        final film = shelf[row];
        if (film.posterUrl != null) films.putIfAbsent(film.id, () => film);
      }
    }
    return films.values.take(_maxFilms).toList(growable: false);
  }

  Future<List<Movie>> searchFilms(String query) async => [
        for (final found
            in await _find.suggest(query, kind: SuggestionKind.film))
          if (found case FilmSuggestion(:final film)) film,
      ];

  Future<void> addTop5(String filmId) => _lists.add(FilmListId.top5, filmId);

  Future<void> removeTop5(String filmId) =>
      _lists.remove(FilmListId.top5, filmId);

  /// The people whose takes are liked most, without the new member.
  Future<List<LeaderboardEntry>> people() async {
    final board = await _leaderboard.fetch(LeaderboardPeriod.all);
    return board.entries
        .where((entry) => entry.userId != board.me?.userId)
        .take(_maxPeople)
        .toList(growable: false);
  }

  /// Follows the person and asks to be friends.
  Future<void> follow(int userId) => _social.sendFriendRequest(userId);
}
