import 'dart:async';

import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/data/translation_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/poll_option.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/page_translation.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// Translates by putting "EN " in front.
class _Translations implements TranslationRepository {
  final asked = <List<String>>[];

  /// Keys that stay untranslated.
  final broken = <String>{};

  /// Keys written in the reader's language already.
  final english = <String>{};
  bool offline = false;

  /// Holds answers back until completed.
  Completer<void>? gate;

  @override
  Future<Map<String, TranslatedText>> translatePage(
    int takeId,
    List<String> keys, {
    required String targetLanguage,
  }) async {
    asked.add(keys);
    await gate?.future;
    if (offline) throw Exception('offline');
    return {
      for (final key in keys)
        if (!broken.contains(key))
          key: TranslatedText(
            text: 'EN $key',
            sourceLanguage: english.contains(key) ? targetLanguage : 'fr',
          ),
    };
  }

  @override
  Future<TranslatedText> translate(String text,
          {required String targetLanguage}) =>
      throw UnimplementedError();
}

class _Reviews implements ReviewRepository {
  _Reviews(this.comments);

  final Future<List<TakeComment>> comments;

  @override
  Future<List<TakeComment>> fetchComments(int takeId) => comments;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

TakeComment _reply(int id, String body) => TakeComment(
      id: id,
      authorId: id,
      authorName: 'p$id',
      isWriter: false,
      isMine: false,
      body: body,
      createdAt: DateTime.utc(2026, 12, 1).subtract(Duration(minutes: id)),
    );

final _take = Take(
  id: 42,
  authorId: 7,
  authorName: 'maya',
  isMine: false,
  reaction: null,
  title: 'Titre',
  body: 'Texte',
  votes: const {},
  myVotes: const {},
  commentCount: 2,
  isMostHelpful: false,
  tag: TakeTag.poll,
  pollOptions: const [PollOption(id: 3, label: 'Oui', votes: 0)],
);

Future<void> _pump(
  WidgetTester tester,
  _Translations translations, {
  Future<List<TakeComment>>? comments,
  Size size = const Size(390, 1600),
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
    home: TopicDetailScreen(
      item: FeedItem(film: const Film(imdbId: ''), take: _take),
      repository: _Reviews(
          comments ?? Future.value([_reply(1, 'Bonjour'), _reply(2, 'Salut')])),
      translations: translations,
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

final _button = find.byKey(const ValueKey('discussion-translate'));

Future<void> _tapButton(WidgetTester tester) async {
  await tester.tap(_button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUp(() => Session.token = 'token');
  tearDown(() => Session.token = '');

  testWidgets('one tap translates the post and every reply, one brings it back',
      (tester) async {
    final translations = _Translations();
    await _pump(tester, translations);
    expect(find.descendant(of: _button, matching: find.text(_en.translateAll)),
        findsOneWidget);
    await _tapButton(tester);
    expect(translations.asked, [
      ['title', 'body', 'option:3', 'comment:1', 'comment:2'],
    ]);
    for (final key in translations.asked.single) {
      expect(find.text('EN $key'), findsOneWidget, reason: key);
    }
    expect(find.text('Bonjour'), findsNothing);

    await _tapButton(tester);
    for (final own in ['Titre', 'Texte', 'Oui', 'Bonjour', 'Salut']) {
      expect(find.text(own), findsOneWidget, reason: own);
    }
    // What is known is not paid for twice.
    await _tapButton(tester);
    expect(translations.asked, hasLength(1));
    expect(find.text('EN title'), findsOneWidget);
  });

  testWidgets('a single reply can still be read as it was written',
      (tester) async {
    await _pump(tester, _Translations());
    await _tapButton(tester);
    await tester.tap(find
        .descendant(
          of: find.byKey(const ValueKey('discussion-reply-1')),
          matching: find.text(_en.reviewShowOriginal),
        )
        .first);
    await tester.pump();
    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.text('EN comment:2'), findsOneWidget);
  });

  testWidgets('replies that come in after the tap are translated too',
      (tester) async {
    final replies = Completer<List<TakeComment>>();
    final translations = _Translations();
    await _pump(tester, translations, comments: replies.future);
    await _tapButton(tester);
    expect(find.text('EN title'), findsOneWidget);
    replies.complete([_reply(9, 'Tard')]);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('EN comment:9'), findsOneWidget);
    expect(translations.asked.last, ['comment:9']);
  });

  testWidgets('says when everything is in your language already',
      (tester) async {
    final translations = _Translations()
      ..english.addAll(['title', 'body', 'option:3', 'comment:1', 'comment:2']);
    await _pump(tester, translations);
    await _tapButton(tester);
    expect(find.text(_en.translateNothing), findsOneWidget);
    expect(find.text('Titre'), findsOneWidget);
    expect(find.descendant(of: _button, matching: find.text(_en.translateAll)),
        findsOneWidget);
  });

  testWidgets('keeps what worked and asks again only for the rest',
      (tester) async {
    final translations = _Translations()..broken.add('comment:2');
    await _pump(tester, translations);
    await _tapButton(tester);
    expect(find.text('EN comment:1'), findsOneWidget);
    expect(find.text('Salut'), findsOneWidget);
    expect(find.text(_en.translatePartly), findsOneWidget);
    translations.broken.clear();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text(_en.homeSectionErrorRetry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(translations.asked.last, ['comment:2']);
    expect(find.text('EN comment:2'), findsOneWidget);
  });

  testWidgets('a failure leaves the page as it was, and says so',
      (tester) async {
    await _pump(tester, _Translations()..offline = true);
    await _tapButton(tester);
    expect(find.text(_en.reviewTranslateFailed), findsOneWidget);
    expect(find.text('Titre'), findsOneWidget);
    expect(find.descendant(of: _button, matching: find.text(_en.translateAll)),
        findsOneWidget);
  });

  testWidgets('guests do not see it', (tester) async {
    Session.token = '';
    Session.isGuest = true;
    addTearDown(() => Session.isGuest = false);
    await _pump(tester, _Translations());
    expect(_button, findsNothing);
  });

  test('long pages go a few at a time, two requests at once', () async {
    final translations = _Translations()..gate = Completer();
    final page = PageTranslation(takeId: 1, repository: translations);
    final keys = [for (var i = 0; i < 40; i++) 'comment:$i'];
    final done = page.show(keys, 'en');
    await Future<void>.delayed(Duration.zero);
    expect(translations.asked, hasLength(2));
    expect(page.busy, isTrue);
    translations.gate!.complete();
    expect(await done, PageTranslationResult.done);
    expect([for (final group in translations.asked) group.length],
        [12, 12, 12, 4]);
    expect(translations.asked.expand((group) => group), keys);
    expect(page.busy, isFalse);
  });

  test('turning it off while it works is not undone by late answers', () async {
    final translations = _Translations()..gate = Completer();
    final page = PageTranslation(takeId: 1, repository: translations);
    final done = page.show(['title'], 'en');
    page.hide();
    translations.gate!.complete();
    expect(await done, PageTranslationResult.dropped);
    expect(page.on, isFalse);
    expect(page.text('title'), isNull);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone with large text in $locale',
        (tester) async {
      await _pump(tester, _Translations(),
          size: const Size(320, 1600), locale: locale, textScale: 2);
      expect(tester.takeException(), isNull);
      await _tapButton(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
