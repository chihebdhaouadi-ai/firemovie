import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:film_wise_mobile/core/show_spoilers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/feed_subject.dart';
import 'package:film_wise_mobile/core/api_config.dart';
import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_person.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/movie_review_summary.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/poll_option.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/reaction_labels.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/post_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/take_heart.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/topic_video.dart';
import 'package:film_wise_mobile/features/find/data/explore_choice.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/suggestion.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_posts.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/explore_side.dart';
import 'package:film_wise_mobile/features/home/views/widgets/pro_promo_card.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import '../../support/fake_videos.dart';

final _en = lookupAppLocalizations(const Locale('en'));

FeedItem _item(
  int id,
  String film,
  String body, {
  int author = 20,
  int comments = 0,
  TakeTag tag = TakeTag.discussion,
  bool spoiler = false,
  bool mine = false,
  List<PollOption> options = const [],
  FilmReaction? reaction,
  TopicPerson? person,
  String? video,
}) =>
    FeedItem(
      film: Film(imdbId: film.isEmpty ? '' : 'tt$film', title: film),
      take: Take(
        id: id,
        authorId: author,
        authorName: 'person$author',
        isMine: mine,
        reaction: reaction,
        person: person,
        videoUrl: video,
        body: body,
        votes: const {},
        myVotes: const {},
        commentCount: comments,
        isMostHelpful: false,
        tag: tag,
        spoiler: spoiler,
        pollOptions: options,
      ),
    );

class _Reviews implements ReviewRepository {
  _Reviews({
    this.explore = const [],
    this.failExplore = false,
  });

  List<FeedItem> explore;
  bool failExplore;
  Exception? postError;

  /// What each read was narrowed to.
  final subjects = <FeedSubject?>[];

  /// What was sent, in order.
  final sent = <String>[];

  @override
  Future<List<FeedItem>> fetchExploreFeed(
      {int? before, TakeTag? tag, FeedSubject? subject}) async {
    if (failExplore) throw Exception('offline');
    subjects.add(subject);
    return [
      for (final item in explore)
        if (before == null &&
            (tag == null || item.take.tag == tag) &&
            (subject?.filmId == null || item.film.imdbId == subject!.filmId) &&
            (subject?.personId == null ||
                item.take.person?.id == subject!.personId))
          item,
    ];
  }

  @override
  Future<Take> setTopicVote(int takeId, TopicVote vote,
          {required bool active}) async =>
      Take(
        id: takeId,
        authorId: 20,
        authorName: 'person20',
        isMine: false,
        reaction: null,
        commentCount: 0,
        isMostHelpful: false,
        votes: const {},
        myVotes: const {},
        body: explore.first.take.body,
        tag: TakeTag.discussion,
        topicVotes: {vote: 1},
        myTopicVotes: {if (active) vote},
      );

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async => const [];

  @override
  Future<List<Take>> fetchTakes(String filmId) async => const [];

  @override
  Future<MovieReviewSummary> setReaction(
      String filmId, FilmReaction? reaction) async {
    sent.add('reaction $filmId ${reaction?.apiValue}');
    return const MovieReviewSummary(
      myReaction: null,
      mostFelt: [],
      everyonePercent: null,
      trustedPercent: null,
    );
  }

  @override
  Future<Take> postTake(
    String filmId, {
    required String body,
    TakeTag tag = TakeTag.review,
    bool spoiler = false,
    String title = '',
  }) async {
    sent.add('take $filmId $body spoiler=$spoiler');
    if (postError case final error?) throw error;
    return _item(900, filmId, body, tag: tag, mine: true).take;
  }

  @override
  Future<Take> postTopic({
    String? filmId,
    String? personId,
    XFile? video,
    required String body,
    required TakeTag tag,
    XFile? image,
    List<String> options = const [],
    String? scene,
    String? timecode,
    bool spoiler = false,
    String title = '',
  }) async {
    final words = [
      title,
      body,
      scene ?? '',
      options.join('|'),
      if (video != null) 'video ${video.name}',
    ].where((part) => part.isNotEmpty).join(' ');
    sent.add('${tag.apiValue} '
        '${personId == null ? filmId : 'person $personId'} $words');
    if (postError case final error?) throw error;
    final item = _item(901, filmId ?? '', title, tag: tag, mine: true);
    explore = [item, ...explore];
    return item.take;
  }

  @override
  Future<Take> setPollVote(int takeId, int optionId) async {
    sent.add('vote $takeId $optionId');
    return explore
        .firstWhere((item) => item.take.id == takeId)
        .take
        .withPollVote(optionId);
  }

  bool failSave = false;

  @override
  Future<Take> setSaved(int takeId, {required bool active}) async {
    if (failSave) throw Exception('offline');
    sent.add('${active ? 'save' : 'unsave'} $takeId');
    return explore
        .firstWhere((item) => item.take.id == takeId)
        .take
        .copyWith(isSaved: active);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Finder extends FindRepository {
  final asked = <String>[];
  bool fail = false;
  final choicesAsked = <String>[];

  @override
  Future<ExploreChoices> fetchExploreChoices(String language) async {
    choicesAsked.add(language);
    if (fail) throw Exception('offline');
    return ExploreChoices(
      services: const [
        ExploreChoice(id: '203', name: 'Netflix', posts: 12),
        ExploreChoice(id: '157', name: 'Hulu', posts: 1),
      ],
      companies: [
        const ExploreChoice(id: 'Q1', name: 'Barunson', posts: 4),
        const ExploreChoice(id: 'Q2', name: 'Toho', posts: 3),
        for (var i = 3; i < 12; i++)
          ExploreChoice(id: 'Q$i', name: 'Studio $i', posts: 1),
      ],
    );
  }

  static const _all = <Suggestion>[
    FilmSuggestion(Movie(id: 'ttParasite', title: 'Parasite', year: 2019)),
    FilmSuggestion(Movie(id: 'ttParadise', title: 'Paradise', year: 2023)),
    PersonSuggestion(
        TopicPerson(id: 'nm1', name: 'Bong Joon Ho', job: 'Director')),
  ];

  @override
  Future<List<Suggestion>> suggest(
    String query, {
    SuggestionKind? kind,
  }) async {
    asked.add('$query${kind == null ? '' : ' (${kind.name}s)'}');
    if (fail) throw Exception('offline');
    return [
      for (final row in _all)
        if (row.name.toLowerCase().contains(query) &&
            (kind == null || row is FilmSuggestion))
          row,
    ];
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Reviews reviews, {
  double width = 1240,
  List<MovieList> lists = const [],
  List<Film> watchlist = const [],
  List<Film> watched = const [],
  bool composing = false,
  bool guest = false,
  XFile? video,
  VoidCallback? onClose,
  _Finder? finder,
}) async {
  tester.view.physicalSize = Size(width, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = HomeBloc(
    repository: FakeHomeRepository(seed: {
      HomeList.watchlist: [...watchlist],
      HomeList.watched: [...watched],
    }),
    gateway: FakePointsGateway(),
  )..add(const HomeStarted());
  addTearDown(bloc.close);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: ExplorePage(
          reviews: reviews,
          finder: finder ?? _Finder(),
          movieLists: _Lists(lists),
          shell: ExploreShell(
            composing: composing,
            guest: guest,
            pickVideo: video == null ? null : () async => video,
            onCloseComposer: onClose ?? () {},
          ),
        ),
      ),
    ),
  ));
  await _settle(tester);
}

class _Lists extends FakeMovieListRepository {
  _Lists(this.lists);

  final List<MovieList> lists;

  @override
  Future<List<MovieList>> fetchExplore(
          {int? before, FeedSubject? subject}) async =>
      before == null ? lists : const [];
}

/// A few frames: long enough for fakes and short motion.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await _settle(tester);
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_key('subject-search'), text);
  await tester.pump(const Duration(milliseconds: 300));
  await _settle(tester);
}

Future<void> _pickParasite(WidgetTester tester) async {
  await _type(tester, 'para');
  await _tap(tester, 'subject-ttParasite');
}

/// A title, and the details every topic needs.
Future<void> _title(WidgetTester tester, String text,
    {String details = 'Why.'}) async {
  await tester.enterText(_key('calm-composer-title'), text);
  await tester.enterText(_key('calm-composer-body'), details);
  await tester.pump();
}

void main() {
  group('the two cards', () {
    testWidgets('a take says who, then the film and how it felt',
        (tester) async {
      await _pump(
        tester,
        _Reviews(explore: [
          _item(1, 'Heat', 'Mann shoots LA like nobody.',
              tag: TakeTag.review, reaction: FilmReaction.loved),
        ]),
      );
      final card = _key('calm-take-1');
      expect(card, findsOneWidget);
      expect(find.byType(CalmTopicCard), findsNothing);
      final film = tester.getRect(_key('calm-take-film-1'));
      final feeling =
          tester.getRect(find.text(reactionLabel(_en, FilmReaction.loved)));
      final words = tester.getRect(find.text('Mann shoots LA like nobody.'));
      final author = tester.getRect(find.text('person20'));
      expect(film.top, lessThan(feeling.top));
      expect(feeling.top, lessThan(words.top));
      expect(author.top, lessThan(film.top));
    });

    testWidgets('a topic leads with the person, its kind and the words',
        (tester) async {
      await _pump(
        tester,
        _Reviews(explore: [
          _item(1, 'Heat', 'Best heist?', tag: TakeTag.question, comments: 4),
        ]),
      );
      expect(_key('calm-topic-1'), findsOneWidget);
      expect(find.byType(CalmTakeCard), findsNothing);
      expect(tester.widget<PostTag>(_key('calm-kind-1')).text,
          topicTagLabel(_en, TakeTag.question));
      final author = tester.getRect(find.descendant(
          of: _key('calm-topic-1'), matching: find.text('person20')));
      // Beside the feed too, with how many answered.
      final side = _key('explore-side');
      expect(find.descendant(of: side, matching: find.text('person20')),
          findsOneWidget);
      expect(find.descendant(of: side, matching: find.text(_en.homeReplies(4))),
          findsOneWidget);
      // Nobody liked it yet: nothing to say.
      expect(
          find.descendant(of: side, matching: find.text(_en.takeHeartCount(0))),
          findsNothing);
      final kind = tester.getRect(_key('calm-kind-1'));
      final words = tester.getRect(find.text('Best heist?').first);
      // The kind is a tag beside the name.
      expect(kind.left, greaterThan(author.right));
      expect(kind.center.dy, closeTo(author.center.dy, 2));
      expect(kind.bottom, lessThan(words.top));
      expect(
          find.descendant(
              of: _key('calm-topic-1'),
              matching: find.text(_en.homeReplies(4))),
          findsOneWidget);
    });

    testWidgets('a take has its poster on the left, a topic on the right',
        (tester) async {
      await _pump(
        tester,
        _Reviews(explore: [
          _item(1, 'Heat', 'A verdict', tag: TakeTag.review),
          _item(2, 'Heat', 'Best heist?', tag: TakeTag.question),
        ]),
      );
      for (final (card, words) in [
        ('calm-take-1', 'A verdict'),
        ('calm-topic-2', 'Best heist?'),
      ]) {
        final poster = tester.getRect(
            find.descendant(of: _key(card), matching: find.byType(CalmPoster)));
        final text = tester.getRect(
            find.descendant(of: _key(card), matching: find.text(words)));
        expect(poster.size, const Size(120, 180));
        final whole = tester.getRect(_key(card));
        if (card == 'calm-take-1') {
          expect(poster.left, whole.left);
          expect(text.left, poster.right + 20);
        } else {
          expect(poster.right, whole.right);
          expect(text.left, whole.left);
        }
      }
    });

    testWidgets('their text is drawn at the sizes written', (tester) async {
      await _pump(
        tester,
        _Reviews(explore: [_item(1, 'Heat', 'A verdict', tag: TakeTag.review)]),
      );
      final review = find.text('A verdict');
      expect(tester.widget<Text>(review).style?.fontSize, 16);
      expect(MediaQuery.textScalerOf(tester.element(review)).scale(16), 16);
    });

    testWidgets('a heart given on the card is on its page too', (tester) async {
      Session.token = 'token';
      addTearDown(() => Session.token = '');
      await _pump(
        tester,
        _Reviews(explore: [_item(1, 'Heat', 'Best heist?')]),
      );
      await _tap(tester, 'take-heart-1');
      await _tap(tester, 'calm-replies-1');
      final page = tester.widget<TopicDetailScreen>(
          find.byType(TopicDetailScreen, skipOffstage: false));
      expect(hasHeart(page.item.take), isTrue);
    });

    testWidgets('both fit the narrowest wide window', (tester) async {
      await _pump(
        tester,
        _Reviews(explore: [
          _item(1, 'A film with quite a long name indeed', 'Hi',
              tag: TakeTag.review, reaction: FilmReaction.loved),
          _item(2, 'Heat', 'Best heist?', tag: TakeTag.question),
        ]),
        width: 840,
      );
      expect(_key('calm-take-1'), findsOneWidget);
      expect(_key('calm-topic-2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('filters', () {
    testWidgets('takes, topics, then the kinds of topic', (tester) async {
      await _pump(
        tester,
        _Reviews(explore: [
          _item(1, 'Heat', 'A verdict', tag: TakeTag.review),
          _item(2, 'Heat', 'A question', tag: TakeTag.question),
          _item(3, 'Heat', 'A chat'),
        ]),
      );
      expect(_key('explore-topic-kinds'), findsNothing);
      await _tap(tester, 'explore-filter-takes');
      expect(_key('calm-take-1'), findsOneWidget);
      expect(find.byType(CalmTopicCard), findsNothing);

      await _tap(tester, 'explore-filter-topics');
      expect(find.byType(CalmTakeCard), findsNothing);
      expect(find.byType(CalmTopicCard), findsNWidgets(2));
      await _tap(tester, 'explore-topic-questions');
      expect(_key('calm-topic-2'), findsOneWidget);
      expect(_key('calm-topic-3'), findsNothing);
      // Back to every topic.
      await _tap(tester, 'explore-topic-topics');
      expect(find.byType(CalmTopicCard), findsNWidgets(2));
    });
  });

  testWidgets('offers a retry when nothing could load', (tester) async {
    final reviews =
        _Reviews(explore: [_item(1, 'Heat', 'Hi')], failExplore: true);
    await _pump(tester, reviews);
    reviews.failExplore = false;
    await tester.tap(find.text(_en.homeSectionErrorRetry));
    await _settle(tester);
    expect(_key('calm-topic-1'), findsOneWidget);
  });

  testWidgets('a spoiler stays covered until asked for', (tester) async {
    await _pump(
      tester,
      _Reviews(explore: [_item(1, 'Se7en', 'It is in the box', spoiler: true)]),
    );
    expect(find.text('It is in the box').hitTestable(), findsNothing);
    expect(find.text(_en.spoilerAlert), findsOneWidget);
    await _tap(tester, 'calm-spoiler');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('It is in the box').hitTestable(), findsOneWidget);
    expect(find.text(_en.spoilerAlert), findsNothing);
  });

  testWidgets('a poll shows results only after voting', (tester) async {
    final reviews = _Reviews(explore: [
      _item(1, '', 'Cinema or streaming?', tag: TakeTag.poll, options: const [
        PollOption(id: 11, label: 'Cinema', votes: 2),
        PollOption(id: 12, label: 'Streaming', votes: 1),
      ]),
    ]);
    await _pump(tester, reviews);
    expect(find.text('75%'), findsNothing);
    await _tap(tester, 'calm-poll-11');
    expect(reviews.sent, ['vote 1 11']);
    expect(find.text('75%'), findsOneWidget);
  });

  testWidgets('the bookmark keeps the post itself, and lets go of it',
      (tester) async {
    final reviews = _Reviews(explore: [
      _item(1, 'Heat', 'A topic'),
      _item(2, 'Ronin', 'A take', tag: TakeTag.review),
      _item(3, '', 'About no film'),
    ]);
    // Seen already or not, a post can be kept.
    await _pump(tester, reviews,
        watched: const [Film(imdbId: 'ttHeat', title: 'Heat')]);
    for (final id in [1, 2, 3]) {
      await tester.ensureVisible(_key('take-save-$id'));
      await _tap(tester, 'take-save-$id');
      expect(
          find.descendant(
              of: _key('take-save-$id'),
              matching: find.byIcon(BootstrapIcons.bookmark_fill)),
          findsOneWidget);
    }
    expect(reviews.sent, ['save 1', 'save 2', 'save 3']);
    expect(find.text(_en.takeSavedToast), findsOneWidget);
    await _tap(tester, 'take-save-3');
    expect(reviews.sent.last, 'unsave 3');
    expect(
        find.descendant(
            of: _key('take-save-3'),
            matching: find.byIcon(BootstrapIcons.bookmark)),
        findsOneWidget);

    // It turns back when the server refuses, and says so.
    reviews.failSave = true;
    await _tap(tester, 'take-save-3');
    expect(
        find.descendant(
            of: _key('take-save-3'),
            matching: find.byIcon(BootstrapIcons.bookmark)),
        findsOneWidget);
    expect(find.text(_en.takeSaveFailed), findsOneWidget);
  });

  testWidgets('your own post has no save icon', (tester) async {
    await _pump(
      tester,
      _Reviews(explore: [
        _item(1, 'Heat', 'My topic', mine: true),
        _item(2, 'Ronin', 'My take', tag: TakeTag.review, mine: true),
        _item(3, 'Thief', 'Theirs'),
      ]),
    );
    expect(find.byIcon(BootstrapIcons.bookmark), findsOneWidget);
    expect(
        find.descendant(
            of: _key('take-save-3'),
            matching: find.byIcon(BootstrapIcons.bookmark)),
        findsOneWidget);
  });

  testWidgets('a post lights up under the mouse and opens from anywhere on it',
      (tester) async {
    await _pump(tester, _Reviews(explore: [_item(1, 'Heat', 'Hi')]));
    final ground = _key('explore-ground-take-1');
    Color color() => (tester
            .widget<AnimatedContainer>(find
                .descendant(
                    of: ground, matching: find.byType(AnimatedContainer))
                .first)
            .decoration! as BoxDecoration)
        .color!;
    expect(color().a, 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(ground));
    await tester.pump();
    expect(color().a, 1);
    // Its words stay in line with the kinds above it.
    expect(tester.getRect(_key('calm-topic-1')).left,
        tester.getRect(_key('explore-feed-column')).left);
    await tester.tapAt(tester.getTopLeft(ground) + const Offset(6, 60));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TopicDetailScreen), findsOneWidget);
  });

  testWidgets(
      'the side column starts under the line of the kinds, and follows it',
      (tester) async {
    await _pump(
      tester,
      _Reviews(explore: [
        for (var i = 1; i < 12; i++) _item(i, 'Heat', 'Topic $i', comments: i),
      ]),
    );
    double title() => tester.getTopLeft(find.text(_en.homePeopleTalking)).dy;
    double line() => tester.getRect(_key('explore-kinds')).bottom;
    final gap = title() - line();
    expect(gap, greaterThan(0));
    final before = title();
    for (final drag in [-60.0, -900.0]) {
      await tester.drag(_key('explore-feed'), Offset(0, drag));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(title() - line(), closeTo(gap, .5), reason: '$drag');
    }
    expect(title(), lessThan(before));
    // The row of topic kinds moves the line down.
    final closed = line();
    await _tap(tester, 'explore-filter-topics');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(line(), greaterThan(closed));
    expect(title() - line(), closeTo(gap, .5));
  });

  testWidgets('the ? tells what each kind of topic is for', (tester) async {
    await _pump(tester, _Reviews(explore: []), composing: true);
    expect(_key('calm-composer-help-text'), findsNothing);
    await _tap(tester, 'calm-composer-help');
    expect(_key('calm-composer-help-text'), findsOneWidget);
    await _tap(tester, 'calm-composer-help');
    expect(_key('calm-composer-help-text'), findsNothing);
  });

  testWidgets('the side column: people are talking, then links on one line',
      (tester) async {
    final reviews = _Reviews(explore: [
      _item(1, 'Pulp', 'Few answers', comments: 1),
      _item(2, 'Heat', 'Lively', comments: 9),
      _item(3, 'Se7en', 'The ending', comments: 20, spoiler: true),
      _item(4, 'Heat', 'A verdict', comments: 30, tag: TakeTag.review),
      _item(5, 'Heat', 'Silent'),
    ]);
    await _pump(tester, reviews,
        watchlist: const [Film(imdbId: 'ttNo', title: 'No Country')]);
    final side = _key('explore-side');
    Finder inSide(String text) =>
        find.descendant(of: side, matching: find.text(text));
    expect(inSide(_en.homePeopleTalking), findsOneWidget);
    expect(
        [for (final item in ExploreSide.talking(reviews.explore)) item.take.id],
        [2, 1]);
    expect(inSide('Lively'), findsOneWidget);
    expect(inSide('The ending'), findsNothing);
    // The watchlist has its own place, in Collections.
    expect(inSide('No Country'), findsNothing);
    expect({
      for (final text in [_en.proLabel, _en.aboutNewHere, _en.aboutPrivacy])
        tester.getCenter(inSide(text)).dy,
    }, hasLength(1));
    expect(inSide(_en.proLabel), findsOneWidget);
    expect(find.byType(ProPromoCard), findsNothing);
    // Beside the posts, not over them.
    expect(tester.getRect(_key('calm-topic-1')).right,
        lessThan(tester.getRect(side).left));

    await _pump(tester, reviews, width: 850);
    expect(side, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guests get a welcome above the posts', (tester) async {
    await _pump(tester, _Reviews(explore: [_item(1, 'Heat', 'Hi')]),
        guest: true);
    expect(tester.getRect(_key('guest-welcome')).bottom,
        lessThan(tester.getRect(_key('calm-topic-1')).top));
  });

  group('posting', () {
    testWidgets('a topic needs a title, details and a subject', (tester) async {
      final reviews = _Reviews(explore: [_item(1, 'Heat', 'Hi')]);
      var closed = 0;
      await _pump(tester, reviews, composing: true, onClose: () => closed++);
      // Takes are not written here, and hot takes are gone.
      expect(_key('calm-composer-kind-review'), findsNothing);
      expect(_key('calm-composer-kind-hot_take'), findsNothing);
      expect(_key('calm-composer-skin'), findsNothing);
      await tester.enterText(_key('calm-composer-body'), 'Say why');
      await tester.pump();
      expect(find.text(_en.composerMissingTitle), findsOneWidget);
      await _title(tester, 'Best final shot?', details: '');
      expect(find.text(_en.composerMissingDetails), findsOneWidget);
      await _title(tester, 'Best final shot?', details: 'Mine is this.');
      expect(find.text(_en.composerMissingSubject), findsOneWidget);
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, isEmpty);
      await _pickParasite(tester);
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent,
          ['discussion ttParasite Best final shot? Mine is this.']);
      expect(closed, 1);
      expect(_key('calm-topic-901'), findsOneWidget);
    });

    group('with a video', () {
      late FakeVideos videos;
      setUp(() => videos = FakeVideos.install());

      XFile file(String name, [int size = 10]) =>
          XFile.fromData(Uint8List(size), name: name, path: name, length: size);

      testWidgets('the video can be the topic', (tester) async {
        final reviews = _Reviews();
        await _pump(tester, reviews, composing: true, video: file('clip.mp4'));
        await _title(tester, 'Watch the light');
        await _tap(tester, 'calm-composer-video');
        await _settle(tester);
        expect(_key('topic-video-play'), findsOneWidget);
        // It replaces the need for a film or person.
        expect(find.text(_en.composerSubjectOptional), findsOneWidget);
        await _tap(tester, 'calm-composer-post');
        expect(reviews.sent,
            ['discussion null Watch the light Why. video clip.mp4']);
      });

      testWidgets('other files and large videos are refused at once',
          (tester) async {
        await _pump(tester, _Reviews(), composing: true, video: file('a.avi'));
        await _tap(tester, 'calm-composer-video');
        expect(find.text(_en.composerVideoKind), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, _Reviews(),
            composing: true, video: file('a.mp4', 50 * 1000 * 1000 + 1));
        await _tap(tester, 'calm-composer-video');
        expect(find.text(_en.composerVideoTooLarge), findsOneWidget);
      });

      testWidgets('a video that cannot play here is not kept', (tester) async {
        videos.broken = true;
        await _pump(tester, _Reviews(), composing: true, video: file('a.mov'));
        await _tap(tester, 'calm-composer-video');
        await _settle(tester);
        expect(find.text(_en.composerVideoUnplayable), findsOneWidget);
        expect(_key('calm-composer-remove-video'), findsNothing);
      });

      testWidgets('taking it out asks for a subject again', (tester) async {
        await _pump(tester, _Reviews(), composing: true, video: file('a.mp4'));
        await _title(tester, 'Watch the light');
        await _tap(tester, 'calm-composer-video');
        await _settle(tester);
        await _tap(tester, 'calm-composer-remove-video');
        expect(find.text(_en.composerMissingSubject), findsOneWidget);
      });
    });

    testWidgets('a topic can be about a person', (tester) async {
      final reviews = _Reviews();
      await _pump(tester, reviews, composing: true);
      await _title(tester, 'His best film?');
      await _type(tester, 'bong');
      expect(find.text(_en.jobDirector), findsOneWidget);
      await _tap(tester, 'subject-nm1');
      expect(_key('calm-composer-subject'), findsOneWidget);
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, ['discussion person nm1 His best film? Why.']);
    });

    testWidgets('a scene takes a film only, and its name', (tester) async {
      final reviews = _Reviews();
      final finder = _Finder();
      await _pump(tester, reviews, composing: true, finder: finder);
      await _title(tester, 'That stairwell');
      await _type(tester, 'bong');
      await _tap(tester, 'subject-nm1');
      await _tap(tester, 'calm-composer-kind-scene');
      expect(_key('calm-composer-subject'), findsNothing);
      expect(find.text(_en.createMissingFilm), findsOneWidget);
      await _type(tester, 'para');
      expect(finder.asked.last, 'para (films)');
      await _tap(tester, 'subject-ttParasite');
      expect(find.text(_en.createMissingScene), findsOneWidget);
      await tester.enterText(_key('calm-composer-scene'), 'The stairs');
      await tester.pump();
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, ['scene ttParasite That stairwell Why. The stairs']);
    });

    testWidgets('a poll needs two choices and no subject', (tester) async {
      final reviews = _Reviews();
      await _pump(tester, reviews, composing: true);
      await _tap(tester, 'calm-composer-kind-poll');
      await _title(tester, 'Which?');
      await tester.enterText(_key('calm-composer-option-0'), 'A');
      await tester.pump();
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, isEmpty);
      await tester.enterText(_key('calm-composer-option-1'), 'B');
      await tester.pump();
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, ['poll null Which? Why. A|B']);
    });

    testWidgets('icons add a photo or a video, nothing else', (tester) async {
      await _pump(tester, _Reviews(), composing: true);
      expect(find.text(_en.composerPageTitle), findsOneWidget);
      expect(_key('calm-composer-photo'), findsOneWidget);
      expect(_key('calm-composer-video'), findsOneWidget);
      for (final gone in ['scene-icon', 'poll-icon', 'list']) {
        expect(_key('calm-composer-$gone'), findsNothing);
      }
    });

    testWidgets('a failure shows beside Post and keeps the words',
        (tester) async {
      final reviews = _Reviews()..postError = Exception('offline');
      await _pump(tester, reviews, composing: true);
      await _title(tester, 'Do not lose me');
      await _pickParasite(tester);
      await _tap(tester, 'calm-composer-post');
      expect(_key('calm-composer-error'), findsOneWidget);
      expect(find.text(_en.topicPostFailed), findsOneWidget);
      expect(find.text('Do not lose me'), findsOneWidget);
    });

    testWidgets('Ctrl or Cmd with Enter posts from the text field',
        (tester) async {
      for (final modifier in [
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.metaLeft,
      ]) {
        final reviews = _Reviews();
        await _pump(tester, reviews, composing: true);
        await _pickParasite(tester);
        await _title(tester, 'Quick');
        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(modifier);
        await _settle(tester);
        expect(reviews.sent, ['discussion ttParasite Quick Why.']);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a narrower window keeps the draft', (tester) async {
      await _pump(tester, _Reviews(), composing: true);
      await _title(tester, 'Still here');
      tester.view.physicalSize = const Size(850, 3200);
      await _settle(tester);
      expect(_key('explore-side'), findsNothing);
      expect(find.text('Still here'), findsOneWidget);
    });

    testWidgets('Escape closes, asking first once something is written',
        (tester) async {
      var closed = 0;
      await _pump(tester, _Reviews(), composing: true, onClose: () => closed++);
      await _title(tester, 'Draft');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
      expect(closed, 0);
      await _tap(tester, 'calm-composer-discard');
      expect(closed, 1);
    });
  });

  group('suggestions', () {
    testWidgets('arrows move, Enter picks', (tester) async {
      await _pump(tester, _Reviews(), composing: true);
      await _type(tester, 'par');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      expect(
        find.descendant(
            of: _key('calm-composer-subject'), matching: find.text('Paradise')),
        findsOneWidget,
      );
    });

    testWidgets('one question per pause, and none for words asked before',
        (tester) async {
      final finder = _Finder();
      await _pump(tester, _Reviews(), composing: true, finder: finder);
      await tester.enterText(_key('subject-search'), 'p');
      await tester.enterText(_key('subject-search'), 'pa');
      await tester.pump(const Duration(milliseconds: 100));
      await _type(tester, 'para');
      expect(finder.asked, ['para']);
      // What still matches stays on screen while the answer is on its way.
      await tester.enterText(_key('subject-search'), 'paras');
      await tester.pump();
      expect(_key('subject-ttParasite'), findsOneWidget);
      expect(_key('subject-ttParadise'), findsNothing);
      await _type(tester, 'para');
      expect(finder.asked, ['para']);
    });

    testWidgets('says when nothing matches or the search fails',
        (tester) async {
      final finder = _Finder();
      await _pump(tester, _Reviews(), composing: true, finder: finder);
      await _type(tester, 'zzz');
      expect(find.text(_en.composerNothingFound('zzz')), findsOneWidget);
      finder.fail = true;
      await _type(tester, 'yyy');
      expect(find.text(_en.topicSearchFailed), findsOneWidget);
      // Escape empties the field first; the composer stays.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
      expect(_key('subject-none'), findsNothing);
      expect(_key('calm-composer'), findsOneWidget);
    });
  });

  testWidgets('a covered spoiler keeps its video back too', (tester) async {
    FakeVideos.install();
    await _pump(
      tester,
      _Reviews(explore: [
        _item(1, 'Se7en', 'The box',
            spoiler: true, video: 'https://x.test/a.mp4'),
      ]),
    );
    expect(find.byType(TopicVideo), findsNothing);
    await _tap(tester, 'calm-spoiler');
    expect(find.byType(TopicVideo), findsOneWidget);
  });

  testWidgets('a photo kept on our own server gets its address',
      (tester) async {
    await _pump(
      tester,
      _Reviews(explore: [
        _item(1, '', 'Who?',
            person: const TopicPerson(
                id: 'nm1',
                name: 'Bong',
                photoUrl: '/api/films/people/photo/a')),
      ]),
    );
    final image = tester.widget<Image>(find.descendant(
        of: _key('calm-person-nm1'), matching: find.byType(Image)));
    expect((image.image as NetworkImage).url,
        '${ApiConfig.baseUrl}/api/films/people/photo/a');
  });

  testWidgets('a topic about a person shows who, instead of a poster',
      (tester) async {
    await _pump(
      tester,
      _Reviews(explore: [
        _item(1, '', 'His best decade?',
            person: const TopicPerson(id: 'nm1', name: 'Bong Joon Ho')),
      ]),
    );
    expect(_key('calm-person-nm1'), findsOneWidget);
    expect(find.textContaining('Bong Joon Ho'), findsOneWidget);
    expect(find.byTooltip(_en.homeAddWatchlist), findsNothing);
  });

  group('the filter', () {
    final posts = [
      _item(1, 'Parasite', 'About that house'),
      _item(2, 'Heat', 'The diner scene'),
      _item(3, '', 'His best film?',
          tag: TakeTag.question,
          person: const TopicPerson(id: 'nm1', name: 'Bong Joon Ho')),
    ];

    testWidgets('keeps one film, and everything comes back', (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews);
      expect(_key('explore-filter-panel'), findsNothing);
      await _tap(tester, 'explore-filter-button');
      await _type(tester, 'paras');
      await _tap(tester, 'subject-ttParasite');
      expect(reviews.subjects.last, const FeedSubject.film('ttParasite'));
      expect(find.text('About that house'), findsOneWidget);
      expect(find.text('The diner scene'), findsNothing);
      // The choice stands above the posts; the search has closed.
      expect(_key('explore-filter-panel'), findsNothing);
      await _tap(tester, 'explore-subject');
      expect(reviews.subjects.last, isNull);
      expect(find.text('The diner scene'), findsOneWidget);
    });

    testWidgets('keeps one person, together with the kind', (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews);
      await _tap(tester, 'explore-filter-button');
      await _type(tester, 'bong');
      await _tap(tester, 'subject-nm1');
      expect(reviews.subjects.last, const FeedSubject.person('nm1'));
      expect(find.text('His best film?'), findsOneWidget);
      expect(find.text('The diner scene'), findsNothing);
      await tester.tap(find.text(_en.exploreFilterReviews));
      await _settle(tester);
      expect(reviews.subjects.last, const FeedSubject.person('nm1'));
      expect(
          find.text(_en.exploreFilterNothing('Bong Joon Ho')), findsOneWidget);
      await tester.tap(find.text(_en.exploreFilterShowAll));
      await _settle(tester);
      expect(reviews.subjects.last, isNull);
    });

    testWidgets('a service, a company and a person go together',
        (tester) async {
      final reviews = _Reviews(explore: posts);
      final finder = _Finder();
      await _pump(tester, reviews, finder: finder);
      expect(finder.choicesAsked, isEmpty);
      await _tap(tester, 'explore-filter-button');
      expect(finder.choicesAsked, ['en']);

      // Tapped ones leave the panel open for more.
      await _tap(tester, 'explore-services-open');
      await _tap(tester, 'explore-choice-203');
      expect(reviews.subjects.last, const FeedSubject(serviceId: '203'));
      // The list has closed, and the chooser says what it is.
      expect(_key('explore-choices'), findsNothing);
      expect(find.text('Netflix'), findsOneWidget);
      await _tap(tester, 'explore-companies-open');
      await _tap(tester, 'explore-choice-Q1');
      expect(reviews.subjects.last,
          const FeedSubject(serviceId: '203', companyId: 'Q1'));
      await _type(tester, 'bong');
      await _tap(tester, 'subject-nm1');
      expect(
          reviews.subjects.last,
          const FeedSubject(
              personId: 'nm1', serviceId: '203', companyId: 'Q1'));
      expect(_key('explore-filter-panel'), findsNothing);

      // Each goes on its own.
      await _tap(tester, 'explore-service');
      expect(reviews.subjects.last,
          const FeedSubject(personId: 'nm1', companyId: 'Q1'));
      await _tap(tester, 'explore-subject');
      await _tap(tester, 'explore-company');
      expect(reviews.subjects.last, isNull);
    });

    testWidgets('typing finds services and companies', (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews);
      await _tap(tester, 'explore-filter-button');
      await _type(tester, 'net');
      expect(_key('subject-203'), findsOneWidget);
      expect(find.text('Streaming, 12 posts'), findsOneWidget);
      await _type(tester, 'toh');
      await _tap(tester, 'subject-Q2');
      expect(reviews.subjects.last, const FeedSubject(companyId: 'Q2'));
      expect(_key('explore-filter-panel'), findsNothing);
    });

    testWidgets('a film stands alone', (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews);
      await _tap(tester, 'explore-filter-button');
      await _tap(tester, 'explore-services-open');
      await _tap(tester, 'explore-choice-203');
      await _type(tester, 'paras');
      await _tap(tester, 'subject-ttParasite');
      expect(reviews.subjects.last, const FeedSubject.film('ttParasite'));
      expect(_key('explore-service'), findsNothing);
      await _tap(tester, 'explore-filter-button');
      await _tap(tester, 'explore-services-open');
      await _tap(tester, 'explore-choice-157');
      expect(reviews.subjects.last, const FeedSubject(serviceId: '157'));
      expect(_key('explore-subject'), findsNothing);
    });

    testWidgets('a long list narrows while typing; one list at a time',
        (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews);
      await _tap(tester, 'explore-filter-button');
      await _tap(tester, 'explore-services-open');
      expect(_key('explore-choice-203'), findsOneWidget);
      await _tap(tester, 'explore-companies-open');
      expect(_key('explore-choice-203'), findsNothing);
      expect(_key('explore-choice-Q1'), findsOneWidget);

      final field = _key('explore-choices-find');
      await tester.enterText(field, 'zzz');
      await _settle(tester);
      expect(find.text(_en.exploreFilterNothing('zzz')), findsOneWidget);
      await tester.enterText(field, '11');
      await _settle(tester);
      expect(_key('explore-choice-Q1'), findsNothing);
      // Enter takes the first.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      expect(reviews.subjects.last, const FeedSubject(companyId: 'Q11'));

      // Tapping the chosen one again lets it go.
      await _tap(tester, 'explore-companies-open');
      await tester.enterText(field, '11');
      await _settle(tester);
      await _tap(tester, 'explore-choice-Q11');
      expect(reviews.subjects.last, isNull);
    });

    testWidgets('the button counts; clear all and done', (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews);
      await _tap(tester, 'explore-filter-button');
      expect(_key('explore-filter-clear'), findsNothing);
      await _tap(tester, 'explore-services-open');
      await _tap(tester, 'explore-choice-203');
      await _tap(tester, 'explore-companies-open');
      await _tap(tester, 'explore-choice-Q1');
      expect(
          find.descendant(
              of: _key('explore-filter-button'), matching: find.text('2')),
          findsOneWidget);
      // One goes by its own cross.
      await _tap(tester, 'explore-services-clear');
      expect(reviews.subjects.last, const FeedSubject(companyId: 'Q1'));
      await _tap(tester, 'explore-filter-clear');
      expect(reviews.subjects.last, isNull);
      expect(_key('explore-filter-panel'), findsOneWidget);
      await _tap(tester, 'explore-services-open');
      await _tap(tester, 'explore-choice-157');
      await _tap(tester, 'explore-filter-done');
      expect(_key('explore-filter-panel'), findsNothing);
      expect(_key('explore-service'), findsOneWidget);
    });

    testWidgets('without the choices the search still works', (tester) async {
      final reviews = _Reviews(explore: posts);
      final finder = _Finder()..fail = true;
      await _pump(tester, reviews, finder: finder);
      await _tap(tester, 'explore-filter-button');
      // The choosers wait.
      await _tap(tester, 'explore-services-open');
      expect(_key('explore-choices'), findsNothing);
      finder.fail = false;
      await _type(tester, 'paras');
      expect(_key('subject-ttParasite'), findsOneWidget);
      // Opening it again asks again.
      await _tap(tester, 'explore-filter-button');
      await _tap(tester, 'explore-filter-button');
      await _tap(tester, 'explore-services-open');
      expect(_key('explore-choices'), findsOneWidget);
    });

    testWidgets('phones have it too', (tester) async {
      final reviews = _Reviews(explore: posts);
      await _pump(tester, reviews, width: 390);
      await _tap(tester, 'explore-filter-button');
      await _type(tester, 'paras');
      await _tap(tester, 'subject-ttParasite');
      expect(reviews.subjects.last, const FeedSubject.film('ttParasite'));
      expect(_key('explore-subject'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('spoilers can show without the alert, and it is remembered',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      addTearDown(() => ShowSpoilers.current.value = false);
      await _pump(
        tester,
        _Reviews(explore: [
          _item(1, 'Se7en', 'It is in the box', spoiler: true),
        ]),
      );
      expect(find.text('It is in the box').hitTestable(), findsNothing);
      await _tap(tester, 'explore-filter-button');
      await _tap(tester, 'show-spoilers');
      expect(find.text('It is in the box'), findsOneWidget);
      expect(find.text(_en.spoilerAlert), findsNothing);
      ShowSpoilers.current.value = false;
      await ShowSpoilers.load();
      expect(ShowSpoilers.current.value, isTrue);
      await tester.pump();
      await _tap(tester, 'show-spoilers');
      expect(find.text(_en.spoilerAlert), findsOneWidget);
    });
  });
}
