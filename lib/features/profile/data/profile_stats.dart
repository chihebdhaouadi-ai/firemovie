import '../../film_reviews/domain/take.dart';
import '../../home/data/home_models.dart';
import '../../movie_lists/data/movie_list.dart';
import '../../popular/data/popular_film.dart';
import 'film_history_repository.dart';

/// Your own profile's statistics, computed on the device from your takes,
/// your watched list and watchlist, your top 5, your collections and this
/// week's popular films. Pure: pass [now] in tests.
final class ProfileStats {
  const ProfileStats({
    required this.week,
    required this.watching,
    required this.takes,
    required this.collections,
    this.top5 = const [],
  });

  factory ProfileStats.compute({
    required List<FeedItem> myTakes,
    required List<MovieList> myCollections,
    required List<PopularFilm> popular,
    required DateTime now,
    FilmHistory history = const FilmHistory(),
  }) =>
      ProfileStats(
        week: WeekStats._compute(myTakes, now),
        watching: WatchingStats._compute(history, now),
        takes: TakeStats._compute(myTakes),
        collections: CollectionStats._compute(myCollections, popular),
        top5: history.top5,
      );

  final WeekStats week;
  final WatchingStats watching;
  final TakeStats takes;
  final CollectionStats collections;

  /// Your top 5, in order.
  final List<Film> top5;
}

/// What you watched and what is waiting on your watchlist.
///
/// Marking a film watched takes it off the watchlist on the server, which
/// keeps no record of where it came from; so "watched from your watchlist"
/// can't be counted yet.
final class WatchingStats {
  const WatchingStats({
    required this.watched,
    required this.watchedThisWeek,
    required this.watchedLast30Days,
    required this.waiting,
    required this.addedToWatchlistThisWeek,
    this.lastWatched,
    this.waitingLongest,
  });

  factory WatchingStats._compute(FilmHistory history, DateTime now) {
    bool within(DateTime? at, int days) =>
        at != null && now.difference(at.toLocal()).inDays < days;
    final waiting = history.watchlist.where((f) => f.addedAt != null).toList()
      ..sort((a, b) => a.addedAt!.compareTo(b.addedAt!));
    return WatchingStats(
      watched: history.watched.length,
      watchedThisWeek:
          history.watched.where((f) => within(f.addedAt, 7)).length,
      watchedLast30Days:
          history.watched.where((f) => within(f.addedAt, 30)).length,
      waiting: history.watchlist.length,
      addedToWatchlistThisWeek:
          history.watchlist.where((f) => within(f.addedAt, 7)).length,
      lastWatched: history.watched.isEmpty ? null : history.watched.first,
      waitingLongest: waiting.isEmpty ? null : waiting.first,
    );
  }

  final int watched;
  final int watchedThisWeek;
  final int watchedLast30Days;

  /// Films on your watchlist now.
  final int waiting;
  final int addedToWatchlistThisWeek;
  final DatedFilm? lastWatched;
  final DatedFilm? waitingLongest;
}

/// Every reaction a take drew: likes and dislikes on questions and
/// discussions (and any votes older reviews still carry). Comments are
/// counted apart.
int takeReactions(Take take) =>
    take.votes.values.fold(0, (a, b) => a + b) +
    take.topicVotes.values.fold(0, (a, b) => a + b);

/// The last seven days, today included.
final class WeekStats {
  const WeekStats({
    required this.days,
    required this.takesPerDay,
    required this.takes,
    required this.reactions,
    required this.lastWeekTakes,
  });

  factory WeekStats._compute(List<FeedItem> items, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final days = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final perDay = List<int>.filled(7, 0);
    var reactions = 0;
    var lastWeek = 0;
    for (final item in items) {
      final created = item.take.createdAt?.toLocal();
      if (created == null) continue;
      final day = DateTime(created.year, created.month, created.day);
      final index = days.indexOf(day);
      if (index >= 0) {
        perDay[index]++;
        reactions += takeReactions(item.take);
      } else {
        final ago = today.difference(day).inDays;
        if (ago >= 7 && ago < 14) lastWeek++;
      }
    }
    return WeekStats(
      days: days,
      takesPerDay: perDay,
      takes: perDay.fold(0, (a, b) => a + b),
      reactions: reactions,
      lastWeekTakes: lastWeek,
    );
  }

  /// Seven calendar days, oldest first; the last one is today.
  final List<DateTime> days;
  final List<int> takesPerDay;

  /// Takes posted in these seven days.
  final int takes;

  /// Reactions on the takes posted in these seven days.
  final int reactions;

  /// Takes posted in the seven days before.
  final int lastWeekTakes;
}

/// All your takes.
final class TakeStats {
  const TakeStats({
    required this.count,
    required this.reactions,
    required this.comments,
    this.mostReacted,
  });

  factory TakeStats._compute(List<FeedItem> items) {
    var comments = 0, reactions = 0;
    FeedItem? best;
    var bestCount = 0;
    for (final item in items) {
      final take = item.take;
      comments += take.commentCount;
      final count = takeReactions(take);
      reactions += count;
      if (count > bestCount) {
        best = item;
        bestCount = count;
      }
    }
    return TakeStats(
      count: items.length,
      reactions: reactions,
      comments: comments,
      mostReacted: best,
    );
  }

  final int count;
  final int reactions;
  final int comments;

  /// The take with the most reactions; null when none has any.
  final FeedItem? mostReacted;
}

/// A film from your collections that is popular this week.
final class TrendingInCollection {
  const TrendingInCollection({
    required this.film,
    required this.adds,
    required this.collection,
  });

  final ListFilm film;

  /// Times it was added to watched or watchlist lists this week.
  final int adds;

  /// The first of your collections it is in.
  final String collection;
}

/// Your collections, and which of their films are popular right now.
final class CollectionStats {
  const CollectionStats({
    required this.count,
    required this.films,
    required this.likes,
    required this.saves,
    required this.trending,
    this.mostCollected,
    this.mostCollectedIn = 0,
    this.topCollection,
    this.biggestCollection,
  });

  factory CollectionStats._compute(
    List<MovieList> lists,
    List<PopularFilm> popular,
  ) {
    final adds = {for (final film in popular) film.filmId: film.adds};
    final trending = <String, TrendingInCollection>{};
    final inLists = <String, int>{};
    final films = <String, ListFilm>{};
    var likes = 0, saves = 0;
    MovieList? top;
    MovieList? biggest;
    for (final list in lists) {
      if (biggest == null || list.filmCount > biggest.filmCount) {
        biggest = list;
      }
      likes += list.likes;
      saves += list.saves;
      if (top == null || list.likes + list.saves > top.likes + top.saves) {
        top = list;
      }
      for (final film in {for (final f in list.films) f.filmId: f}.values) {
        films[film.filmId] = film;
        inLists[film.filmId] = (inLists[film.filmId] ?? 0) + 1;
        final count = adds[film.filmId];
        if (count != null && count > 0) {
          trending.putIfAbsent(
            film.filmId,
            () => TrendingInCollection(
                film: film, adds: count, collection: list.name),
          );
        }
      }
    }
    final ranked = trending.values.toList()
      ..sort((a, b) => b.adds.compareTo(a.adds));
    String? mostId;
    var most = 0;
    inLists.forEach((id, n) {
      if (n > most) {
        mostId = id;
        most = n;
      }
    });
    return CollectionStats(
      count: lists.length,
      films: films.length,
      likes: likes,
      saves: saves,
      trending: ranked,
      // Only worth showing when a film is in more than one collection.
      mostCollected: most > 1 ? films[mostId] : null,
      mostCollectedIn: most > 1 ? most : 0,
      topCollection: top != null && top.likes + top.saves > 0 ? top : null,
      // Only worth a row when there is more than one collection to compare.
      biggestCollection: lists.length > 1 ? biggest : null,
    );
  }

  final int count;

  /// Different films across all your collections.
  final int films;
  final int likes;
  final int saves;

  /// Your films that are popular this week, most added first.
  final List<TrendingInCollection> trending;

  /// The film in the most of your collections, and how many.
  final ListFilm? mostCollected;
  final int mostCollectedIn;

  /// The collection with the most likes and saves; null when none has any.
  final MovieList? topCollection;

  /// The collection with the most films, when you have more than one.
  final MovieList? biggestCollection;
}
