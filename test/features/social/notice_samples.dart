import 'package:film_wise_mobile/features/social/data/social_models.dart';

const sara = SocialUser(id: 2, username: 'Sara');
const omar = SocialUser(id: 3, username: 'Omar');
const lina = SocialUser(id: 4, username: 'Lina');

Map<String, dynamic> person(SocialUser user) =>
    {'id': user.id, 'username': user.username, 'avatar': user.avatarUrl};

Map<String, dynamic> filmJson(String id, String title,
        {bool kept = false, bool watched = false}) =>
    {
      'film_id': id,
      'title': title,
      'year': 1995,
      'poster_url': null,
      'watched': watched,
      'in_watchlist': kept,
    };

Map<String, dynamic> takeJson({
  String tag = 'review',
  String title = '',
  String body = 'The sand is the main character.',
  bool spoiler = false,
}) =>
    {
      'id': 70,
      'film_id': 'tt1160419',
      'tag': tag,
      'title': title,
      'body': body,
      'spoiler': spoiler,
    };

/// A card as the server sends it: [kind] with what all of them have, and
/// [more] on top.
Map<String, dynamic> cardJson(
  int id,
  String kind, {
  SocialUser? by = omar,
  List<SocialUser>? people,
  bool read = false,
  Duration ago = const Duration(minutes: 5),
  Duration? left,
  Map<String, dynamic> more = const {},
}) {
  final shown = people ?? [if (by != null) by];
  return {
    'id': id,
    'kind': kind,
    'read': read,
    'created_at': DateTime.now().subtract(ago).toUtc().toIso8601String(),
    'expires_at': left == null
        ? null
        : DateTime.now().add(left).toUtc().toIso8601String(),
    'actor': by == null ? null : person(by),
    'people': shown.take(3).map(person).toList(),
    'people_count': shown.length,
    'is_friend': true,
    'friend_request_id': null,
    'message': '',
    'challenge_key': '',
    'facts': <String, dynamic>{},
    ...more,
  };
}

final _dune = {'film': filmJson('tt1160419', 'Dune')};
final _onDune = {..._dune, 'take': takeJson()};
final _list = {
  'list': {
    'id': 9,
    'name': 'Rainy Sundays',
    'film_count': 7,
    'seen': 3,
    'posters': <String>[],
  },
};

Map<String, dynamic> wordsJson(String body, {bool spoiler = false}) => {
      'comment_id': 5,
      'comment': {
        'id': 5,
        'body': body,
        'spoiler': spoiler,
        'photo': false,
      },
    };

Map<String, dynamic> raceJson({
  int mine = 1,
  int theirs = 2,
  int total = 3,
  bool joined = true,
}) =>
    {
      'challenge_key': 'godfather',
      'message': 'The Godfather',
      'challenge': {
        'key': 'godfather',
        'total': total,
        'mine': mine,
        'theirs': theirs,
        'joined': joined,
        'next': mine == total ? null : filmJson('tt0099674', 'Part III'),
        'posters': <String>[],
      },
    };

/// One card of every kind the server sends.
final List<Map<String, dynamic>> everyCard = [
  cardJson(1, 'friend_request', by: sara, more: {
    'is_friend': false,
    'friend_request_id': 5,
    'shared': {'count': 1, 'film': filmJson('tt0113277', 'Heat')},
  }),
  cardJson(2, 'friend_accepted', by: sara),
  cardJson(3, 'movie_suggestion', by: sara, more: {
    'film': filmJson('tt0113277', 'Heat'),
    'suggestion': {
      'film_id': 'tt0113277',
      'film_title': 'Heat',
      'film_year': 1995,
      'film_poster_url': '',
      'comment': 'The café scene. Trust me.',
    },
  }),
  cardJson(4, 'take_shared', more: _onDune),
  cardJson(5, 'suggestion_watched', by: sara, more: {
    'film': filmJson('tt0113277', 'Heat', watched: true),
    'feelings': ['thrilling'],
  }),
  cardJson(6, 'suggestion_saved', by: sara, more: _dune),
  cardJson(7, 'friend_take', by: lina, more: _onDune),
  cardJson(8, 'friend_list', more: _list),
  cardJson(9, 'friend_topic', by: lina, more: {
    'take': takeJson(tag: 'question', body: "What's the best ending ever?"),
  }),
  cardJson(10, 'take_comment',
      people: [omar, lina],
      more: {..._onDune, ...wordsJson('I thought so too, until the ending.')}),
  cardJson(11, 'changed_mind', more: {..._onDune, ...wordsJson('You got me.')}),
  cardJson(12, 'fair_point',
      by: lina, more: {..._onDune, ...wordsJson('No, but fair.')}),
  cardJson(13, 'comment_reply',
      by: lina, more: {..._onDune, ...wordsJson("That scene I'll give you.")}),
  cardJson(14, 'take_mention',
      more: {..._onDune, ...wordsJson('@you has to see this one.')}),
  cardJson(15, 'list_mention',
      more: {..._list, ...wordsJson('@you, what is missing here?')}),
  cardJson(16, 'take_likes',
      by: lina,
      people: [lina, omar, sara],
      more: {..._onDune, 'people_count': 5}),
  cardJson(17, 'comment_likes',
      more: {..._onDune, ...wordsJson('The score does half the work.')}),
  cardJson(18, 'first_answer', more: {
    'take': takeJson(tag: 'question', body: 'Where to start?'),
    ...wordsJson('Start with Alien, then go back.'),
  }),
  cardJson(19, 'topic_busy', by: null, more: {
    'take': takeJson(tag: 'discussion'),
    'facts': {'count': 12},
  }),
  cardJson(20, 'poll_votes', by: null, more: {
    'take': takeJson(tag: 'poll'),
    'facts': {'count': 25, 'leader': 'Heat', 'percent': 54},
  }),
  cardJson(21, 'take_saves', by: null, more: {
    ..._onDune,
    'facts': {'count': 3},
  }),
  cardJson(22, 'take_top', by: null, more: _onDune),
  cardJson(23, 'list_likes',
      by: sara,
      people: [sara, lina, omar],
      more: {..._list, 'people_count': 7}),
  cardJson(24, 'list_comment',
      more: {..._list, ...wordsJson('No Amélie? Really?')}),
  cardJson(25, 'list_saves', by: null, more: {
    ..._list,
    'facts': {'count': 5},
  }),
  cardJson(26, 'same_feeling', by: lina, more: {
    ..._dune,
    'facts': {'feeling': 'blew_mind'},
  }),
  cardJson(27, 'opposite_feeling', more: {
    ..._dune,
    'facts': {'theirs': 'bored', 'mine': 'loved'},
  }),
  cardJson(28, 'friend_watched',
      by: sara, left: const Duration(hours: 20), more: _dune),
  cardJson(29, 'friends_watched',
      by: null,
      people: [sara, omar, lina],
      more: {..._dune, 'people_count': 4}),
  cardJson(30, 'friend_watched_yours', more: {
    ..._dune,
    'feelings': ['scary'],
  }),
  cardJson(31, 'film_match', by: sara, more: _dune),
  cardJson(32, 'film_busy', by: null, left: const Duration(minutes: 90), more: {
    ..._onDune,
    'facts': {'count': 8},
  }),
  cardJson(33, 'challenge', more: raceJson(mine: 0, theirs: 1, joined: false)),
  cardJson(34, 'challenge_reminder', more: raceJson()),
  cardJson(35, 'challenge_joined',
      by: sara, more: raceJson(mine: 2, theirs: 1)),
  cardJson(36, 'challenge_passed', more: raceJson()),
  cardJson(37, 'challenge_one_left',
      by: null, more: raceJson(mine: 2, theirs: 0)),
  cardJson(38, 'challenge_friend_done', by: sara, more: raceJson(theirs: 3)),
  cardJson(39, 'challenge_last_one', by: sara, more: raceJson(theirs: 3)),
  cardJson(40, 'challenge_done', by: null, more: raceJson(mine: 3, theirs: 0)),
  cardJson(41, 'bucket_full', by: null, more: {
    'facts': {'count': 7},
  }),
  cardJson(42, 'bucket_spilled', by: null, more: {
    'facts': {'count': 6},
  }),
  cardJson(43, 'feeling_why', by: null, more: {
    ..._dune,
    'facts': {'feeling': 'blew_mind'},
  }),
  cardJson(44, 'watchlist_waiting', by: null, more: {
    ..._dune,
    'facts': {'weeks': 3},
  }),
  cardJson(45, 'on_service', by: null, more: {
    ..._dune,
    'facts': {'service': 'Netflix'},
  }),
  cardJson(46, 'released', by: null, more: _dune),
  cardJson(47, 'year_ago', by: null, more: {
    ..._dune,
    'facts': {'feeling': 'scary'},
  }),
  cardJson(48, 'film_count', by: null, more: {
    ..._dune,
    'facts': {'count': 50},
  }),
  cardJson(50, 'top_three', by: null, people: [
    lina,
    omar,
    sara
  ], more: {
    'facts': {
      'rank': 3,
      'likes': [9, 7, 4],
    },
  }),
  cardJson(52, 'week', by: null, more: {
    'closest': person(lina),
    'films': [filmJson('tt1', 'Alien'), filmJson('tt2', 'Heat')],
    'facts': {'count': 4, 'feeling': 'thrilling'},
  }),
  cardJson(53, 'friends_away', by: null, more: {
    'films': [filmJson('tt1160419', 'Dune')],
    'facts': {'count': 9, 'most': 3},
  }),
  cardJson(54, 'find_people', by: null),
  cardJson(55, 'edit_closing',
      by: null, left: const Duration(minutes: 42), more: _onDune),
  cardJson(56, 'password_changed', by: null),
  cardJson(57, 'email_changed', by: null, more: {
    'facts': {'email': 's•••@mail.com'},
  }),
];

/// A friend's poll, to be answered on its card.
final pollCard = cardJson(60, 'friend_topic', by: lina, more: {
  'take': takeJson(tag: 'poll', body: 'Which one on Friday?'),
  'poll': {
    'mine': null,
    'options': [
      {'id': 1, 'label': 'Heat', 'votes': 2},
      {'id': 2, 'label': 'Alien', 'votes': 1},
    ],
  },
});
