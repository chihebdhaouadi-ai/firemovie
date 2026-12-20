import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/game_button.dart';
import 'package:film_wise_mobile/features/create_topic/views/create_topic_screen.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/movie_review_summary.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_skin.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _pulp = Movie(id: 'tt0110912', title: 'Pulp Fiction', year: 1994);

class _Calls {
  final List<String> log = [];
  String? reactionFilm;
  FilmReaction? reaction;
  String? takeFilm;
  String? takeBody;
  String? takeTitle;
  TakeTag? takeTag;
  String? topicFilm;
  String? topicBody;
  TakeTag? topicTag;
  XFile? topicImage;
  List<String> topicOptions = const [];
  String? topicScene;
  String? topicTimecode;
  bool? topicSpoiler;
  bool? takeSpoiler;
}

class _FakeReviews implements ReviewRepository {
  _FakeReviews(this.calls);

  final _Calls calls;

  @override
  Future<MovieReviewSummary> setReaction(
    String filmId,
    FilmReaction? reaction,
  ) async {
    calls.log.add('reaction');
    calls.reactionFilm = filmId;
    calls.reaction = reaction;
    return MovieReviewSummary(
      myReaction: reaction,
      mostFelt: const [],
      everyonePercent: null,
      trustedPercent: null,
    );
  }

  @override
  Future<Take> postTake(
    String filmId, {
    required String body,
    TakeTag tag = TakeTag.review,
    TakeSkin skin = TakeSkin.normal,
    bool spoiler = false,
    String title = '',
  }) async {
    calls.log.add('take');
    calls.takeTitle = title;
    calls.takeSpoiler = spoiler;
    calls.takeFilm = filmId;
    calls.takeBody = body;
    calls.takeTag = tag;
    return _take(body, tag);
  }

  @override
  Future<Take> postTopic({
    String? filmId,
    required String body,
    required TakeTag tag,
    XFile? image,
    List<String> options = const [],
    String? scene,
    String? timecode,
    bool spoiler = false,
    TakeSkin skin = TakeSkin.normal,
    String title = '',
  }) async {
    calls.log.add('topic');
    calls.topicFilm = filmId;
    calls.topicBody = body;
    calls.topicTag = tag;
    calls.topicImage = image;
    calls.topicOptions = options;
    calls.topicScene = scene;
    calls.topicTimecode = timecode;
    calls.topicSpoiler = spoiler;
    return _take(body, tag);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Take _take(String body, TakeTag tag) => Take(
      id: 1,
      authorId: 1,
      authorName: 'me',
      isMine: true,
      reaction: null,
      body: body,
      votes: const {},
      myVotes: const {},
      commentCount: 0,
      isMostHelpful: false,
      tag: tag,
    );

class _StubFind extends FindRepository {
  @override
  Future<MovieSearchPage> search(String query, {int page = 1}) async =>
      const MovieSearchPage(
        page: 1,
        totalPages: 1,
        totalResults: 1,
        results: [_pulp],
      );
}

Future<void> _pump(
  WidgetTester tester,
  _Calls calls, {
  Future<XFile?> Function()? pickPhoto,
  TakeTag initialTag = TakeTag.review,
  Size size = const Size(800, 1400),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CreateTopicScreen(
        reviews: _FakeReviews(calls),
        finder: _StubFind(),
        pickPhoto: pickPhoto,
        initialTag: initialTag,
        authorName: 'cinephile',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _post() => find.byKey(const ValueKey('create-post-button'));

bool _postEnabled(WidgetTester tester) =>
    tester.widget<GameButton>(_post()).onPressed != null;

Future<void> _tapPost(WidgetTester tester) async {
  await tester.ensureVisible(_post());
  await tester.tap(_post());
  await tester.pumpAndSettle();
}

Future<void> _chooseType(WidgetTester tester, TakeTag tag) async {
  await tester.tap(find.byKey(ValueKey('create-type-${tag.name}')));
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _searchAndPickPulp(WidgetTester tester) async {
  await _enter(tester, 'film-search-field', 'pulp');
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
  final result = find.text('Pulp Fiction');
  await tester.ensureVisible(result.last);
  await tester.tap(result.last);
  await tester.pumpAndSettle();
}

Future<void> _answerSpoiler(WidgetTester tester,
    {required bool spoiler}) async {
  final choice = find.byKey(Key(spoiler ? 'spoiler-yes' : 'spoiler-no'));
  await tester.ensureVisible(choice);
  await tester.tap(choice);
  await tester.pumpAndSettle();
}

/// Types the body and answers the required spoiler question.
Future<void> _writeBody(
  WidgetTester tester,
  String text, {
  bool? spoiler = false,
}) async {
  await _enter(tester, 'topic-body-field', text);
  if (spoiler != null) await _answerSpoiler(tester, spoiler: spoiler);
}

Future<void> _react(WidgetTester tester) async {
  final open = find.widgetWithText(GameButton, _en.reviewReactionTapToReact);
  await tester.ensureVisible(open);
  await tester.tap(open);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('reaction-option-loved')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on Take with every section on one page', (tester) async {
    await _pump(tester, _Calls());

    expect(find.text(_en.createPostTitle), findsOneWidget);
    expect(find.text('cinephile'), findsOneWidget);
    for (final tag in TakeTag.values) {
      expect(find.byKey(ValueKey('create-type-${tag.name}')), findsOneWidget);
    }
    // Take: text, film and feeling together, Post disabled until filled.
    expect(find.byKey(const ValueKey('create-section-write')), findsOneWidget);
    expect(find.byKey(const ValueKey('create-section-movie')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('create-section-feeling')), findsOneWidget);
    expect(_postEnabled(tester), isFalse);
    // Narrow window: no side preview.
    expect(find.byKey(const ValueKey('create-preview')), findsNothing);
  });

  testWidgets('wide windows show a live preview of the Explore card',
      (tester) async {
    await _pump(tester, _Calls(), size: const Size(1300, 1000));

    expect(find.byKey(const ValueKey('create-preview')), findsOneWidget);
    await _writeBody(tester, 'Still gripping', spoiler: null);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('create-preview')),
        matching: find.textContaining('Still gripping', findRichText: true),
      ),
      findsOneWidget,
    );
  });

  testWidgets('review: text, movie and feeling, then posts reaction and take',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _enter(tester, 'topic-title-field', 'A classic');
    await _writeBody(tester, 'Still gripping');
    expect(_postEnabled(tester), isFalse);
    await _searchAndPickPulp(tester);
    expect(_postEnabled(tester), isFalse);
    await _react(tester);
    expect(_postEnabled(tester), isTrue);

    await _tapPost(tester);

    expect(calls.log, ['reaction', 'take']);
    expect(calls.reactionFilm, 'tt0110912');
    expect(calls.reaction, FilmReaction.loved);
    expect(calls.takeFilm, 'tt0110912');
    expect(calls.takeBody, 'Still gripping');
    expect(calls.takeTitle, 'A classic');
    expect(calls.takeTag, TakeTag.review);
    expect(calls.takeSpoiler, isFalse);
  });

  testWidgets('review: Post waits for the spoiler answer, then sends it',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _writeBody(tester, 'Bruce Willis was dead.', spoiler: null);
    await _searchAndPickPulp(tester);
    await _react(tester);
    expect(_postEnabled(tester), isFalse);

    await _answerSpoiler(tester, spoiler: true);
    expect(find.text(_en.takeSpoilerBlurNote), findsOneWidget);
    await _tapPost(tester);

    expect(calls.takeSpoiler, isTrue);
  });

  testWidgets('question about a movie posts a topic with the film and no photo',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _chooseType(tester, TakeTag.question);
    await _writeBody(tester, 'Who shot the cafe scene?');
    expect(find.text(_en.createSubjectTitle), findsOneWidget);
    await _searchAndPickPulp(tester);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicFilm, 'tt0110912');
    expect(calls.topicTag, TakeTag.question);
    expect(calls.topicImage, isNull);
  });

  testWidgets('hot take can be created as a hot_take topic', (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _chooseType(tester, TakeTag.hotTake);
    await _writeBody(tester, 'The sequel is better.');
    await _searchAndPickPulp(tester);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicFilm, 'tt0110912');
    expect(calls.topicBody, 'The sequel is better.');
    expect(calls.topicTag, TakeTag.hotTake);
    expect(calls.topicTag!.apiValue, 'hot_take');
    expect(calls.topicImage, isNull);
  });

  testWidgets('discussion with a photo posts without a movie', (tester) async {
    final calls = _Calls();
    final photo = XFile('/tmp/does-not-exist-photo.png');
    await _pump(tester, calls, pickPhoto: () async => photo);

    await _chooseType(tester, TakeTag.discussion);
    await _writeBody(tester, 'Where was this shot?');

    final photoChoice = find.text(_en.createSubjectPhoto);
    await tester.ensureVisible(photoChoice);
    await tester.tap(photoChoice);
    await tester.pumpAndSettle();
    expect(_postEnabled(tester), isFalse);

    final add = find.text(_en.createAddPhoto);
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicFilm, isNull);
    expect(calls.topicTag, TakeTag.discussion);
    expect(calls.topicImage?.path, photo.path);
  });

  testWidgets('the photo shortcut opens on a photo question', (tester) async {
    final calls = _Calls();
    final photo = XFile('/tmp/does-not-exist-photo.png');
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CreateTopicScreen(
        reviews: _FakeReviews(calls),
        finder: _StubFind(),
        pickPhoto: () async => photo,
        initialTag: TakeTag.question,
        startWithPhoto: true,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text(_en.createAddPhoto), findsOneWidget);
    await _writeBody(tester, 'Which film is this?');
    final add = find.text(_en.createAddPhoto);
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await _tapPost(tester);

    expect(calls.topicTag, TakeTag.question);
    expect(calls.topicImage?.path, photo.path);
  });

  testWidgets('poll: question and two options, posts the options',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls, initialTag: TakeTag.poll);

    await _writeBody(tester, 'Best Nolan film?');
    // Two blank option rows, so Post stays disabled.
    expect(find.text(_en.createPollOptionsTitle), findsOneWidget);
    expect(_postEnabled(tester), isFalse);
    await _enter(tester, 'poll-option-0', 'Memento');
    await _enter(tester, 'poll-option-1', '  Inception ');
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicTag, TakeTag.poll);
    expect(calls.topicBody, 'Best Nolan film?');
    expect(calls.topicOptions, ['Memento', 'Inception']);
    expect(calls.topicFilm, isNull);
    expect(calls.topicSpoiler, isFalse);
  });

  testWidgets('scene: movie and scene details, posts scene fields and spoiler',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _chooseType(tester, TakeTag.scene);
    await _searchAndPickPulp(tester);
    expect(_postEnabled(tester), isFalse);
    await _enter(tester, 'scene-name-field', 'The diner');
    await _enter(tester, 'scene-timecode-field', '1h 12m');
    await _enter(tester, 'scene-body-field', 'Nothing moves but the talk.');
    await _answerSpoiler(tester, spoiler: true);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicTag, TakeTag.scene);
    expect(calls.topicFilm, 'tt0110912');
    expect(calls.topicScene, 'The diner');
    expect(calls.topicTimecode, '1h 12m');
    expect(calls.topicBody, 'Nothing moves but the talk.');
    expect(calls.topicSpoiler, isTrue);
  });

  testWidgets('hot take spoiler answer is sent with the topic', (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _chooseType(tester, TakeTag.hotTake);
    await _writeBody(tester, 'The twist was obvious.', spoiler: true);
    await _searchAndPickPulp(tester);
    await _tapPost(tester);

    expect(calls.topicSpoiler, isTrue);
    expect(calls.topicTag, TakeTag.hotTake);
  });
}
