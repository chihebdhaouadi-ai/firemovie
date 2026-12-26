import 'package:film_wise_mobile/core/show_spoilers.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/find/views/film_detail_screen.dart';
import 'package:film_wise_mobile/features/profile/data/friend_activity.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/friend_activity.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _now = DateTime.now();
// Midday, so an hour earlier is still the same day.
final _today = DateTime(_now.year, _now.month, _now.day, 12);

class _Profiles extends ProfileRepository {
  _Profiles(this.answers);

  /// A page, or an error to throw, for each request in turn.
  final List<Object> answers;
  final asked = <String?>[];

  @override
  Future<ActivityPage> fetchActivity(int userId, {String? before}) async {
    asked.add(before);
    final answer = answers.removeAt(0);
    if (answer is ActivityPage) {
      _items = answer.items;
      return answer;
    }
    throw answer;
  }

  /// What the last page held, for the calendar to tell day by day.
  List<ActivityItem> _items = const [];

  @override
  Future<List<ActivityMark>> fetchActivityMonth(
          int userId, DateTime month) async =>
      [
        for (final item in _items)
          if (item.at.year == month.year && item.at.month == month.month)
            (at: item.at, posterUrl: null),
      ];

  @override
  Future<List<ActivityItem>> fetchActivityDay(int userId, DateTime day) async =>
      [
        for (final item in _items)
          if (DateUtils.isSameDay(item.at, day)) item,
      ];
}

Map<String, dynamic> _film(String title) =>
    {'film_id': 'tt${title.length}', 'title': title, 'poster_url': null};

ActivityItem _item(
  String kind,
  int id, {
  DateTime? at,
  String? film,
  bool seen = false,
  List<String> feelings = const [],
  String text = '',
  Map<String, dynamic>? take,
  Map<String, dynamic>? list,
}) =>
    ActivityItem.fromJson({
      'kind': kind,
      'id': id,
      'created_at': (at ?? _today).toUtc().toIso8601String(),
      'film': film == null ? null : _film(film),
      'seen': seen,
      'feelings': feelings,
      'text': text,
      'take': take,
      'list': list,
    })!;

Map<String, dynamic> _post(String title,
        {bool mine = false, bool spoiler = false, int author = 3}) =>
    {
      'id': 5,
      'tag': 'question',
      'title': title,
      'body': 'Body',
      'spoiler': spoiler,
      'person': null,
      'author': 'leo',
      'author_id': author,
      'mine': mine,
    };

Future<void> _pump(
  WidgetTester tester,
  _Profiles profiles, {
  bool isOwn = false,
  Size size = const Size(390, 1400),
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: FriendActivity(
          userId: 1,
          username: 'maya',
          repository: profiles,
          isOwn: isOwn,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the calendar opens on the last busy day and tells any other',
      (tester) async {
    final first = DateTime(_today.year, _today.month, 1, 12);
    await _pump(
      tester,
      _Profiles([
        ActivityPage(items: [
          _item('watched', 1, film: 'Heat'),
          _item('watchlist', 2, film: 'Tenet'),
          if (_today.day > 1) _item('watched', 3, film: 'Alien', at: first),
        ]),
      ]),
    );
    expect(find.text('Heat'), findsWidgets);
    // What they plan to watch is not something they did.
    expect(find.text('Tenet'), findsNothing);
    if (_today.day > 1) {
      await tester.tap(find.byKey(const ValueKey('calendar-day-1')));
      await tester.pumpAndSettle();
      expect(find.text('Alien'), findsWidgets);
      expect(find.text('Heat'), findsNothing);
    }
    // No list to switch to.
    expect(find.byKey(const ValueKey('view-list')), findsNothing);
  });

  test('films of one day come together, words stay apart', () {
    final yesterday = _today.subtract(const Duration(days: 1));
    final days = activityDays([
      _item('watched', 1, film: 'Heat'),
      _item('like', 2, take: _post('Why?')),
      _item('watched', 3, film: 'Alien'),
      _item('like', 4, take: _post('How?')),
      _item('watched', 5, film: 'Tenet', at: yesterday),
    ]);
    expect(
      [
        for (final day in days)
          [
            for (final group in day.groups) [for (final item in group) item.id]
          ],
      ],
      [
        [
          [1, 3],
          [2],
          [4],
        ],
        [
          [5],
        ],
      ],
    );
  });

  test('reads feelings, and passes over kinds it does not know', () {
    final page = ActivityPage.fromJson({
      'items': [
        {'kind': 'telepathy', 'id': 1},
        {
          'kind': 'watched',
          'id': 2,
          'created_at': '2026-12-24T10:00:00Z',
          'film': _film('Heat'),
          'feelings': ['loved', 'puzzled'],
        },
      ],
      'next': null,
      'shared': null,
    });
    expect(page.items.single.feelings, [FilmReaction.loved]);
    expect(page.sharedCount, 0);
  });

  testWidgets('tells what was done on a day', (tester) async {
    await _pump(
      tester,
      _Profiles([
        ActivityPage(
          items: [
            _item('watched', 1,
                film: 'Heat', seen: true, feelings: ['made_cry']),
            _item('comment', 2, text: 'Because', take: _post('Why?')),
            _item('like', 3, take: _post('Mine', mine: true)),
            _item('comment', 4, text: 'Again', take: _post('Own', author: 1)),
          ],
        ),
      ]),
    );
    expect(find.text(_en.activityToday), findsOneWidget);
    expect(find.text(_en.activitySeenToo), findsOneWidget);
    expect(find.text(_en.reviewReactionMadeCry), findsOneWidget);
    expect(find.text(_en.activityReplied('leo')), findsOneWidget);
    expect(find.text('Because'), findsOneWidget);
    expect(find.text(_en.activityLikedYours), findsOneWidget);
    expect(find.text(_en.activityRepliedOwn), findsOneWidget);
    expect(find.text(_en.activityOwnNote), findsNothing);

    await tester.tap(find.byKey(const ValueKey('activity-watched-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FilmDetailScreen), findsOneWidget);
  });

  testWidgets('covers words about a spoiler post unless spoilers are on',
      (tester) async {
    addTearDown(() => ShowSpoilers.current.value = false);
    await _pump(
      tester,
      _Profiles([
        ActivityPage(items: [
          _item('comment', 1,
              text: 'He dies', take: _post('The end', spoiler: true)),
        ]),
      ]),
    );
    expect(find.text('He dies'), findsNothing);
    expect(find.text('The end'), findsNothing);
    expect(find.text(_en.spoilerAlert), findsOneWidget);
    ShowSpoilers.current.value = true;
    await tester.pump();
    expect(find.text('He dies'), findsOneWidget);
  });

  testWidgets('your own says who sees it, empty or not', (tester) async {
    await _pump(
      tester,
      _Profiles([
        ActivityPage(items: [
          _item('watched', 1, film: 'Heat'),
          _item('comment', 2,
              text: 'Still', take: _post('Own', mine: true, author: 1)),
        ]),
      ]),
      isOwn: true,
    );
    expect(find.text(_en.activityOwnNote), findsOneWidget);
    expect(find.text(_en.activityRepliedOwn), findsOneWidget);
    expect(find.text(_en.activityRepliedYours), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _Profiles([const ActivityPage(items: [])]),
        isOwn: true);
    expect(find.text(_en.activityEmptyOwn), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _Profiles([const ActivityPage(items: [])]));
    expect(find.text(_en.activityEmpty('maya')), findsOneWidget);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    await _pump(
      tester,
      _Profiles([
        Exception('offline'),
        ActivityPage(items: [_item('watched', 1, film: 'Heat')]),
      ]),
    );
    await tester.tap(find.text(_en.profileRetry));
    await tester.pumpAndSettle();
    expect(find.text('Heat'), findsWidgets);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in const [Size(320, 900), Size(1280, 900)]) {
      testWidgets('fits ${size.width.round()} wide in $locale', (tester) async {
        await _pump(
          tester,
          _Profiles([
            ActivityPage(
              items: [
                for (final kind in ['watched', 'watchlist', 'top_5'])
                  _item(kind, 1, film: 'A rather long film title', seen: true),
                _item('take', 2, take: _post('Long words ' * 12, author: 1)),
                for (final kind in ['list', 'list_like', 'list_comment'])
                  _item(kind, 3, text: 'Yes ' * 30, list: {
                    'id': 1,
                    'name': 'A list with quite a long name to it',
                    'films': 3,
                    'owner': 'someone_with_a_long_name',
                    'owner_id': 9,
                    'mine': false,
                  }),
              ],
              next: 'x',
              sharedCount: 12,
              sharedFilms: [
                for (var i = 1; i <= 12; i++) activityFilm(_film('x' * i)),
              ],
            ),
          ]),
          size: size,
          locale: locale,
          textScale: size.width < 400 ? 2 : 1,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
