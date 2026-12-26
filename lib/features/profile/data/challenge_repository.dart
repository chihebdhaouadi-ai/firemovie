import '../../find/data/api_client.dart';
import '../../find/data/movie.dart' show Movie;
import '../../social/data/social_models.dart' show SocialUser;

/// One film in a watch challenge, with where it sits in your lists.
class ChallengeFilm {
  const ChallengeFilm({
    required this.filmId,
    required this.title,
    this.year,
    this.posterUrl,
    this.watched = false,
    this.inWatchlist = false,
  });

  factory ChallengeFilm.fromJson(Map<String, dynamic> json) => ChallengeFilm(
        filmId: json['film_id'] as String,
        title: json['title'] as String? ?? '',
        year: json['year'] as int?,
        posterUrl: json['poster_url'] as String?,
        watched: json['watched'] as bool? ?? false,
        inWatchlist: json['in_watchlist'] as bool? ?? false,
      );

  final String filmId;
  final String title;
  final int? year;
  final String? posterUrl;
  final bool watched;
  final bool inWatchlist;

  ChallengeFilm withWatched(bool value) => ChallengeFilm(
        filmId: filmId,
        title: title,
        year: year,
        posterUrl: posterUrl,
        watched: value,
        inWatchlist: inWatchlist,
      );
}

/// A watch challenge: watch every film in [films].
///
/// Curated ones are film sagas, by [group]; the first three unlock a profile
/// [frame] and are named by the app. People make the others, with an [owner].
class WatchChallenge {
  const WatchChallenge({
    required this.key,
    required this.total,
    required this.watched,
    required this.joined,
    required this.completed,
    this.frame = '',
    this.group = '',
    this.films = const [],
    this.participants = 0,
    this.recentJoins = 0,
    this.name,
    this.description = '',
    this.isPrivate = false,
    this.owner,
    this.isMine = false,
    this.invited = false,
    this.challengedBy,
    this.faces = const [],
    this.posters = const [],
    this.match,
  });

  factory WatchChallenge.fromJson(Map<String, dynamic> json) => WatchChallenge(
        key: json['key'] as String,
        frame: json['frame'] as String? ?? '',
        group: json['group'] as String? ?? '',
        total: json['total'] as int? ?? 0,
        watched: json['watched'] as int? ?? 0,
        joined: json['joined'] as bool? ?? false,
        completed: json['completed'] as bool? ?? false,
        participants: json['participants'] as int? ?? 0,
        recentJoins: json['recent_joins'] as int? ?? 0,
        name: json['name'] as String?,
        description: json['description'] as String? ?? '',
        isPrivate: json['visibility'] == 'private',
        owner: switch (json['owner']) {
          final Map<String, dynamic> owner => SocialUser.fromJson(owner),
          _ => null,
        },
        isMine: json['is_mine'] as bool? ?? false,
        invited: json['invited'] as bool? ?? false,
        challengedBy: switch (json['challenged_by']) {
          final Map<String, dynamic> friend => SocialUser.fromJson(friend),
          _ => null,
        },
        match: json['match'] as String?,
        faces: [
          for (final face in json['faces'] as List? ?? const [])
            if (face is Map<String, dynamic>) SocialUser.fromJson(face),
        ],
        posters: [
          for (final poster in json['posters'] as List? ?? const [])
            if (poster is String && poster.isNotEmpty) poster,
        ],
        films: [
          for (final row in json['films'] as List? ?? const [])
            if (row is Map) ChallengeFilm.fromJson(row.cast<String, dynamic>()),
        ],
      );

  final String key;

  /// The profile frame it unlocks; empty when it has none.
  final String frame;

  /// Which kind of films a saga is, such as 'horror'; empty for people's.
  final String group;
  final int total;
  final int watched;
  final bool joined;
  final bool completed;
  final List<ChallengeFilm> films;

  /// Everyone who joined it.
  final int participants;

  /// Joins in the last week.
  final int recentJoins;

  /// Null for the few the app names itself, in every language.
  final String? name;
  final String description;

  /// Only its maker, members and invited people can see it.
  final bool isPrivate;
  final SocialUser? owner;
  final bool isMine;

  /// Asked to join, not answered yet.
  final bool invited;

  /// The friend who sent it to you; reminders go on while it is there.
  final SocialUser? challengedBy;

  /// A few others who take part, friends first.
  final List<SocialUser> faces;
  final List<String> posters;

  /// The film a search found it by, when nothing else on the card shows why.
  final String? match;

  /// A saga of the app's own, not one somebody made ('c12').
  bool get isCurated => !_madeByPeople.hasMatch(key);

  static final _madeByPeople = RegExp(r'^c\d+$');

  /// Started (joined or a film already watched) but not finished.
  bool get inProgress => !completed && (joined || watched > 0);

  /// Nothing done yet.
  bool get notStarted => !completed && !joined && watched == 0;

  /// 0..1 share of the films watched.
  double get fraction => total <= 0 ? 0 : (watched / total).clamp(0, 1);

  /// How many films joining would put on your watchlist.
  int get toQueue => films.where((f) => !f.watched).length;

  /// The first film not watched yet, in the challenge's order.
  ChallengeFilm? get nextFilm {
    for (final film in films) {
      if (!film.watched) return film;
    }
    return null;
  }

  /// This challenge with [filmId] marked watched or not, as the page shows
  /// it before the server answers. Completion follows the new count.
  WatchChallenge withFilmWatched(String filmId, bool value) {
    final next = [
      for (final f in films) f.filmId == filmId ? f.withWatched(value) : f,
    ];
    final count = next.where((f) => f.watched).length;
    final watchedNow = films.isEmpty ? watched : count;
    return _copy(
      films: next,
      watched: watchedNow,
      completed: total > 0 && watchedNow >= total,
    );
  }

  WatchChallenge withMatch(String? match) => _copy(match: match);

  WatchChallenge _copy({
    List<ChallengeFilm>? films,
    int? watched,
    bool? completed,
    String? match,
  }) =>
      WatchChallenge(
        key: key,
        frame: frame,
        group: group,
        total: total,
        watched: watched ?? this.watched,
        joined: joined,
        completed: completed ?? this.completed,
        films: films ?? this.films,
        participants: participants,
        recentJoins: recentJoins,
        name: name,
        description: description,
        isPrivate: isPrivate,
        owner: owner,
        isMine: isMine,
        invited: invited,
        challengedBy: challengedBy,
        faces: faces,
        posters: posters,
        match: match ?? this.match,
      );
}

/// Someone in a challenge and how many of its films they have watched.
class ChallengeMember {
  const ChallengeMember({
    required this.user,
    required this.watched,
    this.isMe = false,
    this.isFriend = false,
  });

  factory ChallengeMember.fromJson(Map<String, dynamic> json) =>
      ChallengeMember(
        user: SocialUser.fromJson(json['user'] as Map<String, dynamic>),
        watched: json['watched'] as int? ?? 0,
        isMe: json['is_me'] as bool? ?? false,
        isFriend: json['is_friend'] as bool? ?? false,
      );

  final SocialUser user;
  final int watched;
  final bool isMe;
  final bool isFriend;
}

enum ChallengeEventKind { joined, watched, finished }

/// Something a member did.
class ChallengeEvent {
  const ChallengeEvent({
    required this.kind,
    required this.user,
    required this.challenge,
    this.challengeName,
    this.film,
    this.at,
    this.isMe = false,
  });

  /// Null for kinds this version does not know.
  static ChallengeEvent? tryParse(Map<String, dynamic> json) {
    final kind = ChallengeEventKind.values.asNameMap()[json['kind']];
    final user = json['user'];
    if (kind == null || user is! Map<String, dynamic>) return null;
    return ChallengeEvent(
      kind: kind,
      user: SocialUser.fromJson(user),
      challenge: json['challenge'] as String? ?? '',
      challengeName: json['challenge_name'] as String?,
      film: json['film'] as String?,
      at: DateTime.tryParse(json['at'] as String? ?? ''),
      isMe: json['is_me'] as bool? ?? false,
    );
  }

  final ChallengeEventKind kind;
  final SocialUser user;
  final String challenge;
  final String? challengeName;
  final String? film;
  final DateTime? at;
  final bool isMe;
}

/// What the challenge editor sends.
class ChallengeDraft {
  const ChallengeDraft({
    required this.name,
    required this.films,
    this.description = '',
    this.isPrivate = false,
  });

  final String name;
  final String description;
  final bool isPrivate;
  final List<Movie> films;

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'visibility': isPrivate ? 'private' : 'public',
        'films': [
          for (final film in films)
            {
              'film_id': film.id,
              'title': film.title,
              if (film.posterUrl case final poster?) 'poster_url': poster,
            },
        ],
      };
}

/// Watch challenges (`/api/challenges/`): the curated ones and people's own.
class ChallengeRepository {
  ChallengeRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  static const _base = '/api/challenges/';

  Future<List<Map<String, dynamic>>> _rows(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    final body = await _client.getJson('$_base$path', query: query);
    return [
      for (final row in body['data'] as List? ?? const [])
        if (row is Map) row.cast<String, dynamic>(),
    ];
  }

  /// The curated challenges.
  Future<List<WatchChallenge>> fetchAll() async =>
      (await _rows('')).map(WatchChallenge.fromJson).toList();

  /// People's challenges you made, joined or were invited to.
  Future<List<WatchChallenge>> fetchMine() async =>
      (await _rows('mine/')).map(WatchChallenge.fromJson).toList();

  /// Public ones by others; with a [query], every public one that matches.
  Future<List<WatchChallenge>> browse([String query = '']) async =>
      (await _rows('browse/', {if (query.isNotEmpty) 'q': query}))
          .map(WatchChallenge.fromJson)
          .toList();

  Future<WatchChallenge> fetch(String key) async =>
      WatchChallenge.fromJson(await _client.getJson('$_base$key/'));

  Future<WatchChallenge> create(ChallengeDraft draft) async =>
      WatchChallenge.fromJson(
          await _client.postJson(_base, body: draft.toJson()));

  Future<WatchChallenge> update(String key, ChallengeDraft draft) async =>
      WatchChallenge.fromJson(
          await _client.patchJson('$_base$key/', body: draft.toJson()));

  Future<void> delete(String key) => _client.delete('$_base$key/');

  /// Joins the challenge, which queues every unwatched film on the server.
  Future<WatchChallenge> join(String key) async =>
      WatchChallenge.fromJson(await _client.postJson('$_base$key/join/'));

  Future<void> leave(String key) => _client.delete('$_base$key/join/');

  /// Turns an invitation, or a friend's challenge and its reminders, down.
  Future<void> decline(String key) => _client.delete('$_base$key/invite/');

  /// Sends it into the chat with each friend; returns how many. [title] is
  /// what you see a curated one called.
  Future<int> share(
    String key, {
    required List<int> recipientIds,
    required String title,
    String message = '',
  }) async {
    final body = await _client.postJson('$_base$key/share/', body: {
      'recipient_ids': recipientIds,
      'message': message,
      'title': title,
    });
    return body['sent'] as int? ?? recipientIds.length;
  }

  Future<List<ChallengeMember>> members(String key) async =>
      (await _rows('$key/members/')).map(ChallengeMember.fromJson).toList();

  /// What people did in one challenge, or the others in all of yours.
  Future<List<ChallengeEvent>> activity([String? key]) async => [
        for (final row
            in await _rows(key == null ? 'activity/' : '$key/activity/'))
          if (ChallengeEvent.tryParse(row) case final event?) event,
      ];
}
