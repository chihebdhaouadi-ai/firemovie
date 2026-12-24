import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/domain/feed_subject.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../movie_lists/data/movie_list.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import 'home_models.dart';

/// What Explore can be narrowed to.
enum ExploreKind {
  all,
  takes(TakeTag.review),

  /// Every kind of topic; the ones below are its subtypes.
  topics,
  questions(TakeTag.question),
  discussions(TakeTag.discussion),
  polls(TakeTag.poll),
  scenes(TakeTag.scene),
  lists;

  const ExploreKind([this.tag]);

  /// The one kind of post shown; null for [all], [topics] and [lists].
  final TakeTag? tag;

  /// Topics as a whole, or one subtype. A take has none.
  bool get isTopic => this == topics || (tag != null && tag != TakeTag.review);

  /// Topics and its subtypes, in order.
  static final List<ExploreKind> topicKinds = [
    for (final kind in values)
      if (kind.isTopic) kind,
  ];
}

/// One thing in the Explore feed: a take or a community list.
sealed class ExploreEntry {
  const ExploreEntry();

  DateTime? get createdAt;

  /// Tells entries apart: takes and lists number themselves separately.
  String get key;
}

final class TakeEntry extends ExploreEntry {
  const TakeEntry(this.item);

  final FeedItem item;

  @override
  DateTime? get createdAt => item.take.createdAt;

  @override
  String get key => 'take-${item.take.id}';
}

final class ListEntry extends ExploreEntry {
  const ListEntry(this.list);

  final MovieList list;

  @override
  DateTime? get createdAt => list.createdAt;

  @override
  String get key => 'list-${list.id}';
}

/// Newest first; things without a date go last.
int _newestFirst(ExploreEntry a, ExploreEntry b) {
  final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  return (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch);
}

/// Reads takes and community lists as one feed, newest first, a page at a
/// time. The two come from separate endpoints, so an entry is only handed out
/// once nothing newer can still arrive from the other one.
class ExploreFeed {
  ExploreFeed({
    required ReviewRepository reviews,
    MovieListRepository? lists,
    this.kind = ExploreKind.all,
    this.subject,
  })  : _takes = _Source(
          kind != ExploreKind.lists,
          (before) async => [
            for (final item in await reviews.fetchExploreFeed(
                before: before, tag: kind.tag, subject: subject))
              (item.take.id, TakeEntry(item)),
          ],
        ),
        _lists = _Source(
          lists != null &&
              (kind == ExploreKind.all || kind == ExploreKind.lists),
          (before) async => [
            for (final list in await lists!
                .fetchExplore(before: before, subject: subject))
              (list.id, ListEntry(list)),
          ],
        );

  /// How many the server sends at once; fewer means those were the last.
  static const pageSize = 30;

  /// The least worth adding to the page in one go.
  static const _batch = 10;

  final ExploreKind kind;

  /// Only what is about this film or person.
  final FeedSubject? subject;
  final _Source _takes;
  final _Source _lists;
  bool _started = false;

  /// Everything has been handed out.
  bool get done => _takes.done && _lists.done;

  /// The lists could not be loaded, so the feed is takes only.
  bool get listsFailed => _listsFailed;
  bool _listsFailed = false;

  /// The next entries. Throws when loading fails; asking again carries on
  /// from the same place.
  Future<List<ExploreEntry>> next() async {
    final batch = <ExploreEntry>[];
    while (batch.length < _batch && !done) {
      // Both are asked at once; whatever arrives is kept even if the other
      // one fails.
      try {
        await Future.wait([_takes.fill(), _fillLists()]);
      } catch (_) {
        // Hand out what is ready; the next call runs into the error again.
        if (batch.isNotEmpty) return batch;
        rethrow;
      }
      _started = true;
      while (_takes.ready && _lists.ready && !done) {
        final take = _takes.waiting.firstOrNull;
        final list = _lists.waiting.firstOrNull;
        final fromTakes =
            list == null || (take != null && _newestFirst(take, list) <= 0);
        final entry = (fromTakes ? _takes : _lists).waiting.removeAt(0);
        if (_fits(entry)) batch.add(entry);
      }
    }
    return batch;
  }

  /// The server filters by one kind only, so topics are picked out here; and
  /// one that does not filter yet sends every kind.
  bool _fits(ExploreEntry entry) => switch (entry) {
        ListEntry() => true,
        TakeEntry(:final item) => kind == ExploreKind.topics
            ? item.take.tag != TakeTag.review
            : kind.tag == null || item.take.tag == kind.tag,
      };

  /// Lists missing from the first page don't hold back the takes.
  Future<void> _fillLists() async {
    try {
      await _lists.fill();
    } catch (_) {
      if (_started || kind == ExploreKind.lists) rethrow;
      _listsFailed = true;
      _lists.more = false;
    }
  }
}

/// One endpoint's part of the feed.
class _Source {
  _Source(this.more, this._fetch);

  final Future<List<(int, ExploreEntry)>> Function(int? before) _fetch;

  /// Loaded and not handed out yet, newest first.
  final List<ExploreEntry> waiting = [];

  /// The server may have older ones.
  bool more;
  int? _last;
  final Set<int> _seen = {};

  bool get done => waiting.isEmpty && !more;

  /// Whether the newest of what is left is known.
  bool get ready => waiting.isNotEmpty || !more;

  Future<void> fill() async {
    if (ready) return;
    final page = await _fetch(_last);
    final fresh = [
      for (final (id, entry) in page)
        if (_seen.add(id)) entry,
    ];
    // Nothing new: the end, or a server that always sends the first page.
    more = page.length >= ExploreFeed.pageSize && fresh.isNotEmpty;
    if (page.isNotEmpty) _last = page.last.$1;
    waiting.addAll(fresh..sort(_newestFirst));
  }
}
