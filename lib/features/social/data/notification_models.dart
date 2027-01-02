import 'package:flutter/foundation.dart' show ValueNotifier;

import '../../film_reviews/domain/film_reaction.dart';
import 'social_models.dart';

/// The parts of the list under the bell. Each has a switch in the settings;
/// account safety belongs to none.
enum NotificationGroup { friends, answers, common, challenges, me }

/// What happened. The words for each are in `notice_copy.dart`, its picture in
/// `notice_picture.dart`.
enum NotificationKind {
  // What friends do for you.
  friendRequest('friend_request', NotificationGroup.friends),
  friendAccepted('friend_accepted', NotificationGroup.friends),
  movieSuggestion('movie_suggestion', NotificationGroup.friends),
  takeShared('take_shared', NotificationGroup.friends),
  suggestionWatched('suggestion_watched', NotificationGroup.friends),
  suggestionSaved('suggestion_saved', NotificationGroup.friends),
  friendTake('friend_take', NotificationGroup.friends),
  friendList('friend_list', NotificationGroup.friends),
  friendTopic('friend_topic', NotificationGroup.friends),

  // What people answer to what you made.
  takeMention('take_mention', NotificationGroup.answers),
  listMention('list_mention', NotificationGroup.answers),
  takeComment('take_comment', NotificationGroup.answers),
  changedMind('changed_mind', NotificationGroup.answers),
  fairPoint('fair_point', NotificationGroup.answers),
  commentReply('comment_reply', NotificationGroup.answers),
  takeLikes('take_likes', NotificationGroup.answers),
  commentLikes('comment_likes', NotificationGroup.answers),
  firstAnswer('first_answer', NotificationGroup.answers),
  topicBusy('topic_busy', NotificationGroup.answers),
  pollVotes('poll_votes', NotificationGroup.answers),
  takeSaves('take_saves', NotificationGroup.answers),
  takeTop('take_top', NotificationGroup.answers),
  listLikes('list_likes', NotificationGroup.answers),
  listComment('list_comment', NotificationGroup.answers),
  listSaves('list_saves', NotificationGroup.answers),

  // Films you and your friends have in common.
  sameFeeling('same_feeling', NotificationGroup.common),
  oppositeFeeling('opposite_feeling', NotificationGroup.common),
  friendWatched('friend_watched', NotificationGroup.common),
  friendsWatched('friends_watched', NotificationGroup.common),
  friendWatchedYours('friend_watched_yours', NotificationGroup.common),
  filmMatch('film_match', NotificationGroup.common),
  filmBusy('film_busy', NotificationGroup.common),

  // Challenges.
  challenge('challenge', NotificationGroup.challenges),
  challengeReminder('challenge_reminder', NotificationGroup.challenges),
  challengeJoined('challenge_joined', NotificationGroup.challenges),
  challengePassed('challenge_passed', NotificationGroup.challenges),
  challengeOneLeft('challenge_one_left', NotificationGroup.challenges),
  challengeFriendDone('challenge_friend_done', NotificationGroup.challenges),
  challengeLastOne('challenge_last_one', NotificationGroup.challenges),
  challengeDone('challenge_done', NotificationGroup.challenges),

  // About you alone.
  /// Made by the app itself, in the evening of a day without popcorn.
  bucketShaky('bucket_shaky', NotificationGroup.me),
  bucketFull('bucket_full', NotificationGroup.me),
  bucketSpilled('bucket_spilled', NotificationGroup.me),
  feelingWhy('feeling_why', NotificationGroup.me),
  watchlistWaiting('watchlist_waiting', NotificationGroup.me),
  onService('on_service', NotificationGroup.me),
  released('released', NotificationGroup.me),
  yearAgo('year_ago', NotificationGroup.me),
  filmCount('film_count', NotificationGroup.me),
  topThree('top_three', NotificationGroup.me),
  week('week', NotificationGroup.me),
  friendsAway('friends_away', NotificationGroup.me),
  findPeople('find_people', NotificationGroup.me),
  editClosing('edit_closing', NotificationGroup.me),

  // Your account.
  passwordChanged('password_changed', null),
  emailChanged('email_changed', null);

  const NotificationKind(this.apiValue, this.group);

  final String apiValue;
  final NotificationGroup? group;

  static final _byApi = {for (final kind in values) kind.apiValue: kind};

  /// Null for a kind this app does not know.
  static NotificationKind? fromApi(Object? value) => _byApi[value];
}

/// A film on a card, and what the viewer did with it.
class NoticeFilm {
  const NoticeFilm({
    required this.id,
    this.title = '',
    this.year,
    this.posterUrl,
    this.watched = false,
    this.inWatchlist = false,
  });

  static NoticeFilm? fromJson(Object? json) => json is Map<String, dynamic>
      ? NoticeFilm(
          id: '${json['film_id']}',
          title: json['title'] as String? ?? '',
          year: json['year'] as int?,
          posterUrl: _nonEmpty(json['poster_url']),
          watched: json['watched'] as bool? ?? false,
          inWatchlist: json['in_watchlist'] as bool? ?? false,
        )
      : null;

  final String id;
  final String title;
  final int? year;
  final String? posterUrl;
  final bool watched;
  final bool inWatchlist;

  NoticeFilm kept() => NoticeFilm(
        id: id,
        title: title,
        year: year,
        posterUrl: posterUrl,
        watched: watched,
        inWatchlist: true,
      );
}

/// What someone wrote, for a preview. Empty for a photo alone.
class NoticeWords {
  const NoticeWords({
    required this.id,
    this.body = '',
    this.spoiler = false,
    this.photo = false,
  });

  static NoticeWords? fromJson(Object? json) => json is Map<String, dynamic>
      ? NoticeWords(
          id: json['id'] as int,
          body: json['body'] as String? ?? '',
          spoiler: json['spoiler'] as bool? ?? false,
          photo: json['photo'] as bool? ?? false,
        )
      : null;

  final int id;
  final String body;
  final bool spoiler;
  final bool photo;
}

/// Where the viewer and a friend stand in a challenge.
class NoticeRace {
  const NoticeRace({
    required this.total,
    this.mine = 0,
    this.theirs = 0,
    this.joined = false,
    this.next,
    this.posters = const [],
  });

  static NoticeRace? fromJson(Object? json) => json is Map<String, dynamic>
      ? NoticeRace(
          total: json['total'] as int? ?? 0,
          mine: json['mine'] as int? ?? 0,
          theirs: json['theirs'] as int? ?? 0,
          joined: json['joined'] as bool? ?? false,
          next: NoticeFilm.fromJson(json['next']),
          posters: [
            for (final poster in json['posters'] as List<dynamic>? ?? const [])
              if (poster is String && poster.isNotEmpty) poster,
          ],
        )
      : null;

  final int total;
  final int mine;
  final int theirs;
  final bool joined;

  /// The first film the viewer has not watched.
  final NoticeFilm? next;
  final List<String> posters;

  int get left => total - mine;

  NoticeRace copyWith({required bool joined}) => NoticeRace(
        total: total,
        mine: mine,
        theirs: theirs,
        joined: joined,
        next: next,
        posters: posters,
      );
}

typedef NoticeOption = ({int id, String label, int votes});

/// A friend's poll, to be answered on the card.
class NoticePoll {
  const NoticePoll({required this.options, this.mine});

  static NoticePoll? fromJson(Object? json) => json is Map<String, dynamic>
      ? NoticePoll(
          options: [
            for (final option in json['options'] as List<dynamic>? ?? const [])
              if (option is Map<String, dynamic>)
                (
                  id: option['id'] as int,
                  label: option['label'] as String? ?? '',
                  votes: option['votes'] as int? ?? 0,
                ),
          ],
          mine: json['mine'] as int?,
        )
      : null;

  final List<NoticeOption> options;

  /// The option the viewer chose.
  final int? mine;

  int get votes => options.fold(0, (sum, option) => sum + option.votes);

  /// As it is once the viewer chooses [id], or null to take it back.
  NoticePoll choose(int? id) => NoticePoll(
        mine: id,
        options: [
          for (final option in options)
            (
              id: option.id,
              label: option.label,
              votes: option.votes +
                  (option.id == id ? 1 : 0) -
                  (option.id == mine ? 1 : 0),
            ),
        ],
      );
}

/// A card under the bell.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.kind,
    required this.read,
    this.actor,
    this.people = const [],
    this.peopleCount = 0,
    this.isFriend = false,
    this.friendRequestId,
    this.sharedFilms = 0,
    this.sharedFilm,
    this.suggestion,
    this.film,
    this.films = const [],
    this.feelings = const [],
    this.take,
    this.commentId,
    this.words,
    this.poll,
    this.list,
    this.challengeKey = '',
    this.race,
    this.message = '',
    this.closest,
    this.facts = const {},
    this.createdAt,
    this.expiresAt,
  });

  final int id;
  final NotificationKind kind;
  final bool read;

  /// Who did it, the last of them when there are several. Null for cards about
  /// the viewer alone.
  final SocialUser? actor;

  /// The ones shown by name, friends first, and how many there are in all.
  final List<SocialUser> people;
  final int peopleCount;

  /// Whether [actor] and the viewer follow each other.
  final bool isFriend;

  /// A follower who waits to be followed back.
  final int? friendRequestId;

  /// New followers: how many films both watched, and the last of them.
  final int sharedFilms;
  final NoticeFilm? sharedFilm;
  final MovieSuggestion? suggestion;
  final NoticeFilm? film;

  /// More than one: those of a week, those friends watched.
  final List<NoticeFilm> films;

  /// What [actor] felt about [film].
  final List<FilmReaction> feelings;

  /// The post to open.
  final TakeRef? take;

  /// Mentions and answers: the comment to go to.
  final int? commentId;

  /// That comment, or the one on a list.
  final NoticeWords? words;
  final NoticePoll? poll;

  /// The list to open.
  final ListRef? list;

  /// Challenges: which one; [message] is what it is called.
  final String challengeKey;
  final NoticeRace? race;

  /// Shares: the sender's note.
  final String message;

  /// The weekly recap: the friend who watched the most of the same films.
  final SocialUser? closest;

  /// Numbers and names only some kinds have.
  final Map<String, dynamic> facts;

  /// When it last happened, for the time shown on the card.
  final DateTime? createdAt;

  /// After that it is of no use.
  final DateTime? expiresAt;

  int fact(String name) => facts[name] as int? ?? 0;
  String? text(String name) => facts[name] as String?;
  FilmReaction? feeling(String name) => FilmReaction.fromApi(text(name));
  List<int> numbers(String name) =>
      [for (final n in facts[name] as List<dynamic>? ?? const []) n as int];

  /// The film to put on To Watch from this card.
  String get filmId => film?.id ?? suggestion?.filmId ?? '';

  bool isOver(DateTime now) => expiresAt != null && !now.isBefore(expiresAt!);

  NotificationItem copyWith({
    bool? read,
    bool? isFriend,
    NoticeFilm? film,
    NoticePoll? poll,
    NoticeRace? race,
  }) =>
      NotificationItem(
        id: id,
        kind: kind,
        read: read ?? this.read,
        actor: actor,
        people: people,
        peopleCount: peopleCount,
        isFriend: isFriend ?? this.isFriend,
        friendRequestId: friendRequestId,
        sharedFilms: sharedFilms,
        sharedFilm: sharedFilm,
        suggestion: suggestion,
        film: film ?? this.film,
        films: films,
        feelings: feelings,
        take: take,
        commentId: commentId,
        words: words,
        poll: poll ?? this.poll,
        list: list,
        challengeKey: challengeKey,
        race: race ?? this.race,
        message: message,
        closest: closest,
        facts: facts,
        createdAt: createdAt,
        expiresAt: expiresAt,
      );

  /// Null for a kind this app does not know, and for a card whose subject is
  /// gone: there is nothing to say or to open.
  static NotificationItem? fromJson(Map<String, dynamic> json) {
    final kind = NotificationKind.fromApi(json['kind']);
    if (kind == null) return null;
    final suggestion = json['suggestion'];
    final take = json['take'];
    final list = json['list'];
    final shared = json['shared'];
    final actor = _user(json['actor']);
    final item = NotificationItem(
      id: json['id'] as int,
      kind: kind,
      read: json['read'] as bool? ?? false,
      actor: actor,
      people: [
        for (final person in json['people'] as List<dynamic>? ?? const [])
          if (_user(person) case final person?) person,
      ],
      peopleCount: json['people_count'] as int? ?? (actor == null ? 0 : 1),
      // Servers from before the cards only left the request out.
      isFriend: json['is_friend'] as bool? ??
          (kind == NotificationKind.friendRequest &&
              json['friend_request_id'] == null),
      friendRequestId: json['friend_request_id'] as int?,
      sharedFilms:
          shared is Map<String, dynamic> ? shared['count'] as int? ?? 0 : 0,
      sharedFilm: shared is Map<String, dynamic>
          ? NoticeFilm.fromJson(shared['film'])
          : null,
      suggestion: suggestion is Map<String, dynamic>
          ? MovieSuggestion.fromJson(suggestion)
          : null,
      film: NoticeFilm.fromJson(json['film']),
      films: [
        for (final film in json['films'] as List<dynamic>? ?? const [])
          if (NoticeFilm.fromJson(film) case final film?) film,
      ],
      feelings: FilmReaction.listFromApi(
          json['feelings'] as List<dynamic>? ?? const []),
      take: take is Map<String, dynamic> ? TakeRef.fromJson(take) : null,
      commentId: json['comment_id'] as int?,
      words: NoticeWords.fromJson(json['comment']),
      poll: NoticePoll.fromJson(json['poll']),
      list: list is Map<String, dynamic> ? ListRef.fromJson(list) : null,
      challengeKey: json['challenge_key'] as String? ?? '',
      race: NoticeRace.fromJson(json['challenge']),
      message: json['message'] as String? ?? '',
      closest: _user(json['closest']),
      facts: json['facts'] as Map<String, dynamic>? ?? const {},
      createdAt: _time(json['created_at']),
      expiresAt: _time(json['expires_at']),
    );
    return item._whole ? item : null;
  }

  /// Whether what the card is about came with it.
  bool get _whole => switch (kind) {
        NotificationKind.movieSuggestion => suggestion != null,
        NotificationKind.takeShared ||
        NotificationKind.takeMention ||
        NotificationKind.friendTake ||
        NotificationKind.friendTopic ||
        NotificationKind.takeComment ||
        NotificationKind.changedMind ||
        NotificationKind.fairPoint ||
        NotificationKind.takeLikes ||
        NotificationKind.commentLikes ||
        NotificationKind.firstAnswer ||
        NotificationKind.topicBusy ||
        NotificationKind.pollVotes ||
        NotificationKind.takeSaves ||
        NotificationKind.takeTop ||
        NotificationKind.editClosing =>
          take != null,
        NotificationKind.listMention ||
        NotificationKind.friendList ||
        NotificationKind.listLikes ||
        NotificationKind.listComment ||
        NotificationKind.listSaves =>
          list != null,
        NotificationKind.commentReply => take != null || list != null,
        NotificationKind.suggestionWatched ||
        NotificationKind.suggestionSaved ||
        NotificationKind.sameFeeling ||
        NotificationKind.oppositeFeeling ||
        NotificationKind.friendWatched ||
        NotificationKind.friendsWatched ||
        NotificationKind.friendWatchedYours ||
        NotificationKind.filmMatch ||
        NotificationKind.filmBusy ||
        NotificationKind.feelingWhy ||
        NotificationKind.watchlistWaiting ||
        NotificationKind.onService ||
        NotificationKind.released ||
        NotificationKind.yearAgo =>
          film != null,
        _ => true,
      };
}

class NotificationsPage {
  const NotificationsPage({required this.unreadCount, required this.items});

  factory NotificationsPage.fromJson(Map<String, dynamic> json) =>
      NotificationsPage(
        unreadCount: json['unread_count'] as int? ?? 0,
        items: [
          for (final entry in json['results'] as List<dynamic>? ?? const [])
            if (entry is Map<String, dynamic>)
              if (NotificationItem.fromJson(entry) case final item?) item,
        ],
      );

  final int unreadCount;
  final List<NotificationItem> items;
}

/// What may interrupt the viewer. What is off still fills the list.
class NotificationSwitches {
  const NotificationSwitches({
    this.groups = const {
      NotificationGroup.friends,
      NotificationGroup.answers,
      NotificationGroup.common,
      NotificationGroup.challenges,
      NotificationGroup.me,
    },
    this.chats = true,
    this.filmMatch = false,
  });

  factory NotificationSwitches.fromJson(Map<String, dynamic> json) =>
      NotificationSwitches(
        groups: {
          for (final group in NotificationGroup.values)
            if (json[group.name] as bool? ?? true) group,
        },
        chats: json['chats'] as bool? ?? true,
        filmMatch: json['film_match'] as bool? ?? false,
      );

  /// As last read or changed on this device; null until then.
  static final ValueNotifier<NotificationSwitches?> current =
      ValueNotifier(null);

  /// The parts that are on.
  final Set<NotificationGroup> groups;
  final bool chats;

  /// Hears of films a friend wants to see too; off until both say yes.
  final bool filmMatch;

  NotificationSwitches withGroup(NotificationGroup group, {required bool on}) =>
      NotificationSwitches(
        groups: on ? {...groups, group} : ({...groups}..remove(group)),
        chats: chats,
        filmMatch: filmMatch,
      );

  NotificationSwitches copyWith({bool? chats, bool? filmMatch}) =>
      NotificationSwitches(
        groups: groups,
        chats: chats ?? this.chats,
        filmMatch: filmMatch ?? this.filmMatch,
      );
}

SocialUser? _user(Object? json) =>
    json is Map<String, dynamic> ? SocialUser.fromJson(json) : null;

DateTime? _time(Object? value) =>
    DateTime.tryParse(value as String? ?? '')?.toLocal();

String? _nonEmpty(Object? value) =>
    value is String && value.isNotEmpty ? value : null;
