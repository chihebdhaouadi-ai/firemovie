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
Finder _nextButton() => find.byKey(const ValueKey('create-next-button'));

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<GameButton>(button).onPressed != null;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) => _tap(tester, _nextButton());

Future<void> _tapPost(WidgetTester tester) => _tap(tester, _post());

Future<void> _chooseType(WidgetTester tester, TakeTag tag) =>
    _tap(tester, find.byKey(ValueKey('create-type-${tag.name}')));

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

Future<void> _spoilerOn(WidgetTester tester) =>
    _tap(tester, find.byKey(const ValueKey('create-spoiler-switch')));

Future<void> _react(WidgetTester tester) async {
  final open = find.widgetWithText(GameButton, _en.reviewReactionTapToReact);
  await tester.ensureVisible(open);
  await tester.tap(open);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('reaction-option-loved')));
  await tester.pumpAndSettle();
}

/// Film step: picks Pulp Fiction and goes on to Write.
Future<void> _pickFilmAndContinue(WidgetTester tester) async {
  await _searchAndPickPulp(tester);
  await _next(tester);
}

void main() {
  testWidgets('opens on the film step with Next waiting for a film',
      (tester) async {
    await _pump(tester, _Calls());

    expect(find.text(_en.createPostTitle), findsOneWidget);
    expect(find.text(_en.createFilmLead), findsOneWidget);
    for (var step = 0; step < 3; step++) {
      expect(find.byKey(ValueKey('create-stepbar-$step')), findsOneWidget);
    }
    expect(_enabled(tester, _nextButton()), isFalse);
    expect(find.text(_en.createMissingFilm), findsOneWidget);
    // Narrow window: no side preview on the first step.
    expect(find.byKey(const ValueKey('create-preview')), findsNothing);

    await _searchAndPickPulp(tester);
    expect(_enabled(tester, _nextButton()), isTrue);
    await _next(tester);
    expect(find.byKey(const Key('topic-body-field')), findsOneWidget);
    // A film allows every type but a poll.
    for (final tag in TakeTag.values) {
      expect(find.byKey(ValueKey('create-type-${tag.name}')),
          tag == TakeTag.poll ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('wide windows show the live card beside the sheet',
      (tester) async {
    await _pump(tester, _Calls(), size: const Size(1300, 1000));

    expect(find.byKey(const ValueKey('create-preview')), findsOneWidget);
    await _pickFilmAndContinue(tester);
    await _enter(tester, 'topic-body-field', 'Still gripping');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('create-preview')),
        matching: find.textContaining('Still gripping', findRichText: true),
      ),
      findsOneWidget,
    );
    // The sheet sits to the right of the card.
    expect(
      tester.getCenter(find.byKey(const ValueKey('create-sheet'))).dx,
      greaterThan(
          tester.getCenter(find.byKey(const ValueKey('create-preview'))).dx),
    );
  });

  testWidgets('review: film, words and feeling, then posts reaction and take',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _pickFilmAndContinue(tester);
    await _enter(tester, 'topic-title-field', 'A classic');
    await _enter(tester, 'topic-body-field', 'Still gripping');
    expect(_enabled(tester, _nextButton()), isFalse);
    expect(find.text(_en.createMissingFeeling), findsOneWidget);
    await _react(tester);
    await _next(tester);

    // Style: spoilers are off by default; the card shows on phones.
    expect(find.text(_en.createStyleLead), findsOneWidget);
    expect(find.byKey(const ValueKey('create-preview')), findsOneWidget);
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

  testWidgets('the spoiler switch is sent with the post', (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _pickFilmAndContinue(tester);
    await _enter(tester, 'topic-body-field', 'Bruce Willis was dead.');
    await _react(tester);
    await _next(tester);
    expect(find.text(_en.createSpoilerOffHint), findsOneWidget);
    await _spoilerOn(tester);
    expect(find.text(_en.createSpoilerOnHint), findsOneWidget);
    expect(find.text(_en.createSummarySpoiler), findsOneWidget);
    await _tapPost(tester);

    expect(calls.takeSpoiler, isTrue);
  });

  testWidgets('question about a movie posts a topic with the film and no photo',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _pickFilmAndContinue(tester);
    await _chooseType(tester, TakeTag.question);
    await _enter(tester, 'topic-body-field', 'Who shot the cafe scene?');
    await _next(tester);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicFilm, 'tt0110912');
    expect(calls.topicTag, TakeTag.question);
    expect(calls.topicImage, isNull);
  });

  testWidgets('hot take can be created as a hot_take topic', (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _pickFilmAndContinue(tester);
    await _chooseType(tester, TakeTag.hotTake);
    await _enter(tester, 'topic-body-field', 'The sequel is better.');
    await _next(tester);
    await _spoilerOn(tester);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicFilm, 'tt0110912');
    expect(calls.topicBody, 'The sequel is better.');
    expect(calls.topicTag, TakeTag.hotTake);
    expect(calls.topicTag!.apiValue, 'hot_take');
    expect(calls.topicImage, isNull);
    expect(calls.topicSpoiler, isTrue);
  });

  testWidgets('a photo offers question, discussion and hot take only',
      (tester) async {
    final calls = _Calls();
    final photo = XFile('/tmp/does-not-exist-photo.png');
    await _pump(tester, calls, pickPhoto: () async => photo);

    await _tap(tester, find.text(_en.createSubjectPhoto));
    expect(find.text(_en.createMissingPhoto), findsOneWidget);
    await _tap(tester, find.text(_en.createAddPhoto));
    await _next(tester);

    // A take needs a film: the photo starts as a question.
    expect(find.byKey(const ValueKey('create-type-review')), findsNothing);
    expect(find.byKey(const ValueKey('create-type-scene')), findsNothing);
    await _chooseType(tester, TakeTag.discussion);
    await _enter(tester, 'topic-body-field', 'Where was this shot?');
    await _next(tester);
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
    await _tap(tester, find.text(_en.createAddPhoto));
    await _next(tester);
    await _enter(tester, 'topic-body-field', 'Which film is this?');
    await _next(tester);
    await _tapPost(tester);

    expect(calls.topicTag, TakeTag.question);
    expect(calls.topicImage?.path, photo.path);
  });

  testWidgets('poll: no film, a question and two choices', (tester) async {
    final calls = _Calls();
    await _pump(tester, calls, initialTag: TakeTag.poll);

    // The poll shortcut skips the film step.
    expect(find.byKey(const Key('topic-body-field')), findsOneWidget);
    await _enter(tester, 'topic-body-field', 'Best Nolan film?');
    expect(find.text(_en.createPollOptionsTitle), findsOneWidget);
    expect(_enabled(tester, _nextButton()), isFalse);
    expect(find.text(_en.createMissingOptions), findsOneWidget);
    await _enter(tester, 'poll-option-0', 'Memento');
    await _enter(tester, 'poll-option-1', '  Inception ');
    await _next(tester);
    expect(find.text(_en.createSummaryNoFilm), findsOneWidget);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicTag, TakeTag.poll);
    expect(calls.topicBody, 'Best Nolan film?');
    expect(calls.topicOptions, ['Memento', 'Inception']);
    expect(calls.topicFilm, isNull);
    expect(calls.topicSpoiler, isFalse);
  });

  testWidgets('Start a poll instead goes to Write; Back offers a film again',
      (tester) async {
    await _pump(tester, _Calls());

    await _tap(tester, find.byKey(const ValueKey('create-start-poll')));
    expect(find.text(_en.createWritePollTitle), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('create-back')));
    expect(find.text(_en.createFilmLead), findsOneWidget);
  });

  testWidgets('scene: film, then scene details, posts scene fields',
      (tester) async {
    final calls = _Calls();
    await _pump(tester, calls);

    await _pickFilmAndContinue(tester);
    await _chooseType(tester, TakeTag.scene);
    expect(find.text(_en.createMissingScene), findsOneWidget);
    await _enter(tester, 'scene-name-field', 'The diner');
    await _enter(tester, 'scene-timecode-field', '1h 12m');
    await _enter(tester, 'scene-body-field', 'Nothing moves but the talk.');
    await _next(tester);
    await _spoilerOn(tester);
    await _tapPost(tester);

    expect(calls.log, ['topic']);
    expect(calls.topicTag, TakeTag.scene);
    expect(calls.topicFilm, 'tt0110912');
    expect(calls.topicScene, 'The diner');
    expect(calls.topicTimecode, '1h 12m');
    expect(calls.topicBody, 'Nothing moves but the talk.');
    expect(calls.topicSpoiler, isTrue);
  });

  testWidgets('closing a started draft asks first', (tester) async {
    await _pump(tester, _Calls());

    await _searchAndPickPulp(tester);
    await _tap(tester, find.byKey(const ValueKey('create-close')));
    expect(find.text(_en.createDiscardTitle), findsOneWidget);
    await _tap(tester, find.text(_en.createKeepEditing));
    expect(find.text(_en.createFilmLead), findsOneWidget);
  });
}
