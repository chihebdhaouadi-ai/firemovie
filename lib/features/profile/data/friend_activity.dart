import '../../film_reviews/domain/film_reaction.dart';
import '../../home/data/home_models.dart';

/// What someone did, as their friends see it on their profile.
enum ActivityKind {
  watched('watched'),
  watchlist('watchlist'),
  topFive('top_5'),
  take('take'),
  comment('comment'),
  like('like'),
  list('list'),
  listComment('list_comment'),
  listLike('list_like');

  const ActivityKind(this.apiValue);

  final String apiValue;

  /// A film put somewhere, rather than words or a heart.
  bool get isFilm => index <= topFive.index;
}

/// A post or a list an activity is about.
class ActivitySubject {
  const ActivitySubject({
    required this.id,
    required this.title,
    required this.owner,
    required this.ownerId,
    required this.isMine,
    this.body = '',
    this.about = '',
    this.spoiler = false,
    this.films = 0,
  });

  final int id;
  final String title;
  final String owner;
  final int ownerId;

  /// The reader's own.
  final bool isMine;
  final String body;

  /// The person a topic is about, if any.
  final String about;
  final bool spoiler;

  /// How many films a list has.
  final int films;
}

class ActivityItem {
  const ActivityItem({
    required this.kind,
    required this.id,
    required this.at,
    this.film,
    this.seen = false,
    this.feelings = const [],
    this.text = '',
    this.post,
    this.list,
  });

  /// Null for a kind this version does not know.
  static ActivityItem? fromJson(Map<String, dynamic> json) {
    final kind = ActivityKind.values
        .where((kind) => kind.apiValue == json['kind'])
        .firstOrNull;
    if (kind == null) return null;
    final take = json['take'] as Map<String, dynamic>?;
    final list = json['list'] as Map<String, dynamic>?;
    return ActivityItem(
      kind: kind,
      id: json['id'] as int,
      at: DateTime.parse(json['created_at'] as String).toLocal(),
      film: switch (json['film']) {
        final Map<String, dynamic> film => activityFilm(film),
        _ => null,
      },
      seen: json['seen'] as bool? ?? false,
      feelings: [
        for (final value in json['feelings'] as List? ?? const [])
          ...FilmReaction.values.where((r) => r.apiValue == value),
      ],
      text: json['text'] as String? ?? '',
      post: take == null
          ? null
          : ActivitySubject(
              id: take['id'] as int,
              title: take['title'] as String? ?? '',
              body: take['body'] as String? ?? '',
              about: take['person'] as String? ?? '',
              spoiler: take['spoiler'] as bool? ?? false,
              owner: take['author'] as String,
              ownerId: take['author_id'] as int,
              isMine: take['mine'] as bool? ?? false,
            ),
      list: list == null
          ? null
          : ActivitySubject(
              id: list['id'] as int,
              title: list['name'] as String,
              films: list['films'] as int? ?? 0,
              owner: list['owner'] as String,
              ownerId: list['owner_id'] as int,
              isMine: list['mine'] as bool? ?? false,
            ),
    );
  }

  final ActivityKind kind;
  final int id;

  /// Local time.
  final DateTime at;
  final Film? film;

  /// The reader has watched the film too.
  final bool seen;
  final List<FilmReaction> feelings;

  /// What they wrote, for comments.
  final String text;
  final ActivitySubject? post;
  final ActivitySubject? list;
}

Film activityFilm(Map<String, dynamic> json) => Film(
      imdbId: json['film_id'] as String,
      title: json['title'] as String?,
      posterUrl: json['poster_url'] as String?,
    );

class ActivityPage {
  const ActivityPage({
    required this.items,
    this.next,
    this.sharedCount = 0,
    this.sharedFilms = const [],
  });

  factory ActivityPage.fromJson(Map<String, dynamic> json) {
    final shared = json['shared'] as Map<String, dynamic>? ?? const {};
    return ActivityPage(
      items: [
        for (final row in json['items'] as List? ?? const [])
          if (ActivityItem.fromJson(row as Map<String, dynamic>)
              case final item?)
            item,
      ],
      next: json['next'] as String?,
      sharedCount: shared['count'] as int? ?? 0,
      sharedFilms: [
        for (final film in shared['films'] as List? ?? const [])
          activityFilm(film as Map<String, dynamic>),
      ],
    );
  }

  final List<ActivityItem> items;

  /// Asks for the page after this one; null on the last.
  final String? next;

  /// Films both have watched, only on the first page.
  final int sharedCount;
  final List<Film> sharedFilms;
}

/// One thing done in a month, in short: when, and the cover of its film.
typedef ActivityMark = ({DateTime at, String? posterUrl});

/// Everything done on one day. Films come together by what was done with them,
/// where the first of them stands.
class ActivityDay {
  ActivityDay(this.day);

  final DateTime day;
  final List<List<ActivityItem>> groups = [];
}

/// [items], newest first, by local day.
List<ActivityDay> activityDays(List<ActivityItem> items) {
  final days = <ActivityDay>[];
  for (final item in items) {
    final day = DateTime(item.at.year, item.at.month, item.at.day);
    if (days.isEmpty || days.last.day != day) days.add(ActivityDay(day));
    final groups = days.last.groups;
    final together = item.kind.isFilm
        ? groups.where((group) => group.first.kind == item.kind).firstOrNull
        : null;
    if (together == null) {
      groups.add([item]);
    } else {
      together.add(item);
    }
  }
  return days;
}
