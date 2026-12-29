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

  Future<List<BrowseGenre>> genres() => _browse.fetchGenres();

  /// What the shelves are filled from: films of now, then years most people
  /// have a favourite from.
  static const _years = [null, 1999, 2014, 2008, 1994, 2019];

  /// Well-known films with a poster, taking turns between the [genres] and
  /// between now and earlier years. Without genres: films of any kind.
  ///
  /// The film source refuses a request now and then: those are asked once
  /// more, and the rest is shown anyway. Fails only when nothing came.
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
    for (final (index, films) in shelves.indexed) {
      if (films == null) shelves[index] = await shelf(wanted[index]);
    }
    final loaded = shelves.nonNulls.toList(growable: false);
    if (loaded.isEmpty) throw error!;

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
