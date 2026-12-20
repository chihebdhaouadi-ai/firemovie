import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/popular/data/popular_film.dart';
import 'package:film_wise_mobile/features/profile/data/film_history_repository.dart';
import 'package:film_wise_mobile/features/profile/data/profile_stats.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 20, 18);

FeedItem takeOn(
  int id,
  DateTime createdAt, {
  Map<TopicVote, int> topicVotes = const {},
  int comments = 0,
  String film = 'tt1',
}) =>
    FeedItem(
      film: Film(imdbId: film, title: 'Film $film'),
      take: Take(
        id: id,
        authorId: 1,
        authorName: 'me',
        isMine: true,
        reaction: null,
        body: 'Take $id',
        votes: const {},
        myVotes: const {},
        commentCount: comments,
        isMostHelpful: false,
        createdAt: createdAt,
        tag: topicVotes.isEmpty ? TakeTag.review : TakeTag.question,
        topicVotes: topicVotes,
      ),
    );

MovieList listOf(int id, String name, List<String> films,
        {int likes = 0, int saves = 0}) =>
    MovieList(
      id: id,
      name: name,
      owner: const ListPerson(id: 1, username: 'me'),
      isMine: true,
      filmCount: films.length,
      likes: likes,
      saves: saves,
      films: [for (final f in films) ListFilm(filmId: f, title: 'Film $f')],
    );

ProfileStats compute({
  List<FeedItem> takes = const [],
  List<MovieList> lists = const [],
  List<PopularFilm> popular = const [],
  FilmHistory history = const FilmHistory(),
}) =>
    ProfileStats.compute(
      myTakes: takes,
      myCollections: lists,
      popular: popular,
      history: history,
      now: _now,
    );

DatedFilm datedFilm(String id, DateTime at) =>
    DatedFilm(film: Film(imdbId: id, title: 'Film $id'), addedAt: at);

void main() {
  group('week', () {
    test('counts takes per day over the last seven days, today last', () {
      final stats = compute(takes: [
        takeOn(1, _now.subtract(const Duration(hours: 2))),
        takeOn(2, _now.subtract(const Duration(hours: 3))),
        takeOn(3, _now.subtract(const Duration(days: 6))),
        // Seven days ago: last week, not this one.
        takeOn(4, _now.subtract(const Duration(days: 7))),
        takeOn(5, _now.subtract(const Duration(days: 30))),
      ]).week;

      expect(stats.days.last, DateTime(2026, 12, 20));
      expect(stats.days.first, DateTime(2026, 12, 14));
      expect(stats.takesPerDay, [1, 0, 0, 0, 0, 0, 2]);
      expect(stats.takes, 3);
      expect(stats.lastWeekTakes, 1);
    });

    test('reactions count likes and dislikes on this week\'s takes', () {
      final stats = compute(takes: [
        takeOn(1, _now,
            topicVotes: {TopicVote.like: 3, TopicVote.dislike: 1}, comments: 9),
        takeOn(2, _now, topicVotes: {TopicVote.like: 2}),
        takeOn(3, _now.subtract(const Duration(days: 20)),
            topicVotes: {TopicVote.like: 50}),
      ]).week;

      expect(stats.reactions, 6);
    });
  });

  group('takes', () {
    test('totals and the most reacted take', () {
      final stats = compute(takes: [
        takeOn(1, _now, topicVotes: {TopicVote.like: 2}),
        takeOn(2, _now,
            topicVotes: {TopicVote.like: 4, TopicVote.dislike: 1}, comments: 3),
        takeOn(3, _now, comments: 1),
      ]).takes;

      expect(stats.count, 3);
      expect(stats.reactions, 7);
      expect(stats.comments, 4);
      expect(stats.mostReacted?.take.id, 2);
    });

    test('no most reacted take when nothing has reactions', () {
      expect(compute(takes: [takeOn(1, _now)]).takes.mostReacted, isNull);
    });
  });

  group('collections', () {
    test('finds your films that are popular this week, most added first', () {
      final stats = compute(
        lists: [
          listOf(1, 'Sci-fi night', ['tt1', 'tt2', 'tt3']),
          listOf(2, 'Comfort', ['tt2', 'tt4'], likes: 4, saves: 1),
        ],
        popular: const [
          PopularFilm(filmId: 'tt2', title: 'Film tt2', adds: 3),
          PopularFilm(filmId: 'tt4', title: 'Film tt4', adds: 9),
          PopularFilm(filmId: 'tt9', title: 'Not mine', adds: 40),
        ],
      ).collections;

      expect(stats.count, 2);
      expect(stats.films, 4);
      expect(stats.likes, 4);
      expect(stats.saves, 1);
      expect([for (final t in stats.trending) t.film.filmId], ['tt4', 'tt2']);
      expect(stats.trending.first.adds, 9);
      expect(stats.trending.first.collection, 'Comfort');
      expect(stats.trending.last.collection, 'Sci-fi night');
      expect(stats.mostCollected?.filmId, 'tt2');
      expect(stats.mostCollectedIn, 2);
      expect(stats.topCollection?.name, 'Comfort');
      expect(stats.biggestCollection?.name, 'Sci-fi night');
    });

    test('no most collected film or top collection without a reason', () {
      final stats = compute(lists: [
        listOf(1, 'A', ['tt1']),
        listOf(2, 'B', ['tt2']),
      ]).collections;

      expect(stats.trending, isEmpty);
      expect(stats.mostCollected, isNull);
      expect(stats.topCollection, isNull);
    });

    test('no biggest collection with only one', () {
      expect(
        compute(lists: [
          listOf(1, 'A', ['tt1', 'tt2'])
        ]).collections.biggestCollection,
        isNull,
      );
    });

    test('a film listed twice in one collection counts once', () {
      final stats = compute(lists: [
        listOf(1, 'A', ['tt1', 'tt1']),
      ]).collections;

      expect(stats.films, 1);
      expect(stats.mostCollected, isNull);
    });
  });

  group('watching', () {
    test('counts watched by period and what waits on the watchlist', () {
      final stats = compute(
        history: FilmHistory(
          watched: [
            datedFilm('tt1', _now.subtract(const Duration(days: 1))),
            datedFilm('tt2', _now.subtract(const Duration(days: 10))),
            datedFilm('tt3', _now.subtract(const Duration(days: 40))),
          ],
          watchlist: [
            datedFilm('tt4', _now.subtract(const Duration(days: 2))),
            datedFilm('tt5', _now.subtract(const Duration(days: 90))),
            datedFilm('tt6', _now.subtract(const Duration(days: 20))),
          ],
          top5: const [Film(imdbId: 'tt9')],
        ),
      );
      final w = stats.watching;

      expect(w.watched, 3);
      expect(w.watchedThisWeek, 1);
      expect(w.watchedLast30Days, 2);
      expect(w.waiting, 3);
      expect(w.addedToWatchlistThisWeek, 1);
      // The history arrives newest first.
      expect(w.lastWatched?.film.imdbId, 'tt1');
      expect(w.waitingLongest?.film.imdbId, 'tt5');
      expect(stats.top5.single.imdbId, 'tt9');
    });

    test('nothing watched or waiting', () {
      final w = compute().watching;
      expect(w.watched, 0);
      expect(w.waiting, 0);
      expect(w.lastWatched, isNull);
      expect(w.waitingLongest, isNull);
    });
  });
}
