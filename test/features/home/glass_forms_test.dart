import 'dart:convert';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/glass_alert.dart';
import 'package:film_wise_mobile/core/widgets/glass_menu.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_person.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/take_form.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/suggestion.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_composer.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _iphone = TargetPlatformVariant.only(TargetPlatform.iOS);
final _mac = TargetPlatformVariant.only(TargetPlatform.macOS);

const _wide = Size(1280, 900);
const _phone = Size(390, 844);

/// One clear pixel.
final Uint8List _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

class _Reviews implements ReviewRepository {
  final sent = <String>[];
  bool fail = false;

  @override
  Future<Take> postTopic({
    String? filmId,
    String? personId,
    String title = '',
    required String body,
    required TakeTag tag,
    XFile? image,
    XFile? video,
    List<String> options = const [],
    String? scene,
    String? timecode,
    bool spoiler = false,
  }) async {
    if (fail) throw Exception('offline');
    sent.add([
      tag.apiValue,
      filmId ?? personId ?? '-',
      title,
      body,
      if (options.isNotEmpty) options.join('/'),
      if (scene != null) '$scene $timecode',
      if (image != null) 'photo',
      if (spoiler) 'spoiler',
    ].join(', '));
    return Take(
      id: 1,
      authorId: 1,
      authorName: 'me',
      isMine: true,
      reaction: null,
      title: title,
      body: body,
      votes: const {},
      myVotes: const {},
      commentCount: 0,
      isMostHelpful: false,
      tag: tag,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Finder extends FindRepository {
  static const _all = <Suggestion>[
    FilmSuggestion(Movie(id: 'ttParasite', title: 'Parasite', year: 2019)),
    FilmSuggestion(Movie(id: 'ttParadise', title: 'Paradise', year: 2023)),
    PersonSuggestion(
        TopicPerson(id: 'nm1', name: 'Bong Joon Ho', job: 'Director')),
  ];

  @override
  Future<List<Suggestion>> fetchPopularNames() async => [_all[0], _all[2]];

  @override
  Future<List<Suggestion>> suggest(String query,
          {SuggestionKind? kind}) async =>
      [
        for (final row in _all)
          if (row.name.toLowerCase().contains(query.toLowerCase()) &&
              (kind == null || row is FilmSuggestion))
            row,
      ];
}

/// The form as a phone or a wide window has it, with what it told the page.
class _Page extends StatelessWidget {
  const _Page({
    super.key,
    required this.reviews,
    required this.told,
    this.watched,
  });

  final _Reviews reviews;
  final List<String> told;
  final List<Film>? watched;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 640;
    final form = CalmComposer(
      reviews: reviews,
      finder: _Finder(),
      name: 'ana',
      page: phone,
      watched: watched == null ? null : () => watched!,
      pickPhoto: () async => XFile.fromData(_pixel, name: 'photo.png'),
      onPosted: (_) => told.add('posted'),
      onClose: () => told.add('closed'),
    );
    return Scaffold(
      body: phone ? form : SingleChildScrollView(child: form),
    );
  }
}

Future<void> _show(
  WidgetTester tester,
  Widget home, {
  Size size = _wide,
  Locale locale = const Locale('en'),
  bool light = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: light ? AppTheme.light() : AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ));
  await _settle(tester);
}

/// The wall of covers glimmers while it loads, so it never stands still.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await _settle(tester);
  await tester.tap(_key(key));
  await _settle(tester);
}

Future<(_Reviews, List<String>)> _form(
  WidgetTester tester, {
  Size size = _wide,
  List<Film>? watched,
}) async {
  final reviews = _Reviews();
  final told = <String>[];
  await _show(tester, _Page(reviews: reviews, told: told, watched: watched),
      size: size);
  return (reviews, told);
}

/// Nothing ran out of its place; says where it did.
void _fits(WidgetTester tester, String where) {
  final problem = tester.takeException();
  if (problem == null) return;
  fail(
      '$where: ${problem is FlutterError ? problem.toStringDeep().split('\n').take(9).join('\n') : problem}');
}

bool _writes(WidgetTester tester, String key) =>
    tester.widget<TextField>(_key(key)).focusNode?.hasFocus ?? false;

void main() {
  group('a new post', () {
    for (final size in [_wide, _phone]) {
      testWidgets(
          'Post leads to what is missing, one after the other, at ${size.width}',
          (tester) async {
        final (reviews, told) = await _form(tester, size: size);
        await _tap(tester, 'calm-composer-post');
        expect(find.text(_en.composerMissingTitle), findsOneWidget);
        expect(_writes(tester, 'calm-composer-title'), isTrue);

        await tester.enterText(_key('calm-composer-title'), 'Who won?');
        await _tap(tester, 'calm-composer-post');
        expect(find.text(_en.composerMissingDetails), findsOneWidget);
        expect(_writes(tester, 'calm-composer-body'), isTrue);

        await tester.enterText(_key('calm-composer-body'), 'Nobody did.');
        await _tap(tester, 'calm-composer-post');
        // What it is about: the covers open by themselves.
        expect(_key('subject-picker'), findsOneWidget);
        await _tap(tester, 'subject-ttParasite');
        expect(_key('subject-picker'), findsNothing);
        expect(find.textContaining('Parasite'), findsWidgets);
        expect(reviews.sent, isEmpty);

        await _tap(tester, 'calm-composer-post');
        expect(reviews.sent, ['discussion, ttParasite, Who won?, Nobody did.']);
        expect(told, ['posted']);
      }, variant: _iphone);
    }

    testWidgets('another kind keeps what was written and the cursor',
        (tester) async {
      await _form(tester);
      await tester.tap(_key('calm-composer-title'));
      await tester.enterText(_key('calm-composer-title'), 'The stairs');
      await _tap(tester, 'calm-composer-kind-scene');
      expect(_writes(tester, 'calm-composer-title'), isTrue);
      expect(find.text('The stairs'), findsOneWidget);
      expect(_key('calm-composer-scene'), findsOneWidget);
      // A scene is from a film: nobody else is offered.
      await _tap(tester, 'calm-composer-cover');
      expect(_key('subject-ttParasite'), findsOneWidget);
      expect(_key('subject-nm1'), findsNothing);
    }, variant: _mac);

    testWidgets('a poll has two to four choices', (tester) async {
      final (reviews, _) = await _form(tester);
      await _tap(tester, 'calm-composer-kind-poll');
      await tester.enterText(_key('calm-composer-title'), 'Best one?');
      await tester.enterText(_key('calm-composer-body'), 'Choose.');
      await _tap(tester, 'calm-composer-post');
      expect(find.text(_en.createMissingOptions), findsOneWidget);
      await _tap(tester, 'calm-composer-add-option');
      await _tap(tester, 'calm-composer-add-option');
      expect(_key('calm-composer-add-option'), findsNothing);
      await _tap(tester, 'calm-composer-remove-option-3');
      await tester.enterText(_key('calm-composer-option-0'), 'A');
      await tester.enterText(_key('calm-composer-option-1'), 'B');
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, ['poll, -, Best one?, Choose., A/B']);
    }, variant: _iphone);

    testWidgets('Return goes on from the title to the details', (tester) async {
      await _form(tester, size: _phone);
      await tester.tap(_key('calm-composer-title'));
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(_writes(tester, 'calm-composer-body'), isTrue);
    }, variant: _iphone);

    testWidgets('a photo on a phone is in sight, not under the keyboard',
        (tester) async {
      await _form(tester, size: _phone);
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.enterText(
          _key('calm-composer-body'), 'One line after the other.\n' * 9);
      await _settle(tester);
      await tester.runAsync(() async {
        await tester.tap(_key('calm-composer-photo'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(_writes(tester, 'calm-composer-body'), isFalse);
      tester.view.viewInsets = FakeViewPadding.zero;
      await _settle(tester);
      expect(tester.getBottomLeft(find.byType(AspectRatio).last).dy,
          lessThanOrEqualTo(tester.getTopLeft(_key('calm-composer-photo')).dy));
    }, variant: _iphone);

    testWidgets('a photo comes along and can be taken off', (tester) async {
      await _form(tester);
      await tester.runAsync(() async {
        await tester.tap(_key('calm-composer-photo'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await _settle(tester);
      expect(_key('calm-composer-remove-photo'), findsOneWidget);
      await _tap(tester, 'calm-composer-remove-photo');
      expect(_key('calm-composer-remove-photo'), findsNothing);
    }, variant: _iphone);

    testWidgets('leaving asks only when something would be lost',
        (tester) async {
      final (_, told) = await _form(tester);
      await _tap(tester, 'calm-composer-cancel');
      expect(told, ['closed']);
      await tester.enterText(_key('calm-composer-title'), 'Half a thou');
      await _tap(tester, 'calm-composer-cancel');
      expect(find.text(_en.createDiscardTitle), findsOneWidget);
      await tester.tap(find.text(_en.createKeepEditing));
      await _settle(tester);
      expect(told, ['closed']);
      expect(find.text('Half a thou'), findsOneWidget);
      await _tap(tester, 'calm-composer-cancel');
      await _tap(tester, 'calm-composer-discard');
      expect(told, ['closed', 'closed']);
    }, variant: _iphone);

    testWidgets('a server that says no keeps the words', (tester) async {
      final (reviews, told) = await _form(tester);
      reviews.fail = true;
      await _tap(tester, 'calm-composer-kind-poll');
      await tester.enterText(_key('calm-composer-title'), 'Best one?');
      await tester.enterText(_key('calm-composer-body'), 'Choose.');
      await tester.enterText(_key('calm-composer-option-0'), 'A');
      await tester.enterText(_key('calm-composer-option-1'), 'B');
      await _tap(tester, 'calm-composer-post');
      expect(_key('calm-composer-error'), findsOneWidget);
      expect(find.text('Best one?'), findsOneWidget);
      expect(told, isEmpty);
    }, variant: _iphone);
  });

  group('what it is about', () {
    testWidgets('the films one watched come first, and only once',
        (tester) async {
      await _form(tester, watched: const [
        Film(imdbId: 'ttParasite', title: 'Parasite'),
        Film(imdbId: 'ttHeat', title: 'Heat'),
      ]);
      await _tap(tester, 'calm-composer-cover');
      expect(_key('subject-ttParasite'), findsOneWidget);
      expect(tester.getTopLeft(_key('subject-ttHeat')).dy,
          lessThan(tester.getTopLeft(_key('subject-nm1')).dy));
    }, variant: _iphone);

    testWidgets('words find it, arrows move and Enter picks', (tester) async {
      await _form(tester);
      await _tap(tester, 'calm-composer-cover');
      await tester.enterText(_key('subject-search'), 'para');
      await _settle(tester);
      expect(_key('subject-nm1'), findsNothing);
      // The first is marked already.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _settle(tester);
      expect(_key('subject-picker'), findsNothing);
      expect(find.textContaining('Paradise'), findsWidgets);
      await _tap(tester, 'calm-composer-remove-subject');
      expect(find.textContaining('Paradise'), findsNothing);
    }, variant: _mac);

    testWidgets('says so when nothing fits', (tester) async {
      await _form(tester);
      await _tap(tester, 'calm-composer-cover');
      await tester.enterText(_key('subject-search'), 'zzzz');
      await _settle(tester);
      expect(_key('subject-none'), findsOneWidget);
      await _tap(tester, 'subject-clear');
      expect(_key('subject-ttParasite'), findsOneWidget);
    }, variant: _iphone);
  });

  group('a take', () {
    Widget page(List<(String, bool)> sent, List<FilmReaction> feelings) =>
        StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: SingleChildScrollView(
              child: TakeForm(
                label: 'What did you think?',
                hint: 'What stayed with you?',
                submit: 'Post',
                name: 'ana',
                feelings: [...feelings],
                onFeeling: (feeling) => setState(() {
                  if (!feelings.remove(feeling)) feelings.add(feeling);
                }),
                onSend: (body, {required spoiler}) async {
                  sent.add((body, spoiler));
                  return null;
                },
              ),
            ),
          ),
        );

    testWidgets('Post leads to the words, then to the feelings',
        (tester) async {
      final sent = <(String, bool)>[];
      final feelings = <FilmReaction>[];
      await _show(tester, page(sent, feelings), size: _phone);
      await _tap(tester, 'take-form');
      await _tap(tester, 'take-send');
      expect(_writes(tester, 'take-field'), isTrue);
      await tester.enterText(_key('take-field'), 'It stays.');
      await _tap(tester, 'take-send');
      expect(sent, isEmpty);
      expect(find.text(_en.takeMissingFeeling), findsOneWidget);
      final first = FilmReaction.values.first;
      await _tap(tester, 'feeling-capsule-${first.apiValue}');
      // Choosing it leaves the cursor in the words.
      expect(_writes(tester, 'take-field'), isTrue);
      await _tap(tester, 'take-spoilers');
      await _tap(tester, 'take-send');
      expect(sent, [('It stays.', true)]);
    }, variant: _mac);

    testWidgets('leaving it asks in the same way', (tester) async {
      await _show(tester, page([], []));
      await _tap(tester, 'take-form');
      await tester.enterText(_key('take-field'), 'Half a thou');
      await _tap(tester, 'take-cancel');
      expect(find.text(_en.takeDiscardTitle), findsOneWidget);
      await _tap(tester, 'take-discard');
      expect(_key('take-send'), findsNothing);
      expect(find.text('Half a thou'), findsNothing);
    }, variant: _iphone);

    for (final size in [_wide, _phone]) {
      testWidgets('in a window it has the film beside it, at ${size.width}',
          (tester) async {
        await _show(
          tester,
          size: size,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTakeForm<bool>(
                  context,
                  builder: (window) => TakeForm(
                    title: 'Your take',
                    label: 'Your take',
                    hint: 'What stayed with you?',
                    submit: 'Post',
                    name: 'ana',
                    film: const Film(
                        imdbId: 'tt1', title: 'Heat', posterUrl: 'https://p/1'),
                    onClose: () => Navigator.of(window).pop(),
                    onSend: (body, {required spoiler}) async => null,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await _settle(tester);
        expect(find.text('Your take'), findsOneWidget);
        expect(find.text('Heat'), findsOneWidget);
        expect(find.text('ana'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _tap(tester, 'take-cancel');
        expect(_key('take-form'), findsNothing);
      }, variant: _iphone);
    }
  });

  group('the question before something goes', () {
    Widget page(void Function(bool) told) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => told(await askFirst(
                context,
                title: 'Delete this?',
                body: 'It goes for everyone.',
                about: const AlertQuote('My words'),
                yes: 'Delete',
                no: 'Cancel',
                yesKey: const ValueKey('yes'),
              )),
              child: const Text('open'),
            ),
          ),
        );

    testWidgets('only its own button means yes', (tester) async {
      final told = <bool>[];
      await _show(tester, page(told.add));
      Future<void> open() async {
        await tester.tap(find.text('open'));
        await _settle(tester);
        expect(find.text('My words'), findsOneWidget);
      }

      await open();
      await tester.tap(find.text('Cancel'));
      await _settle(tester);
      await open();
      await tester.tapAt(const Offset(5, 5));
      await _settle(tester);
      await open();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
      expect(told, [false, false, false]);
      await open();
      await tester.tap(_key('yes'));
      await _settle(tester);
      expect(told.last, isTrue);
    }, variant: _iphone);
  });

  group('a menu', () {
    for (final (size, atEnd) in [(_phone, false), (_phone, true)]) {
      testWidgets('stays on the page wherever it is opened, atEnd: $atEnd',
          (tester) async {
        for (final at in [Alignment.topCenter, Alignment.bottomCenter]) {
          final told = <String?>[];
          await _show(
            tester,
            size: size,
            Scaffold(
              body: Align(
                alignment: at,
                child: Builder(
                  builder: (context) => SizedBox(
                    width: 360,
                    height: 60,
                    child: TextButton(
                      onPressed: () async =>
                          told.add(await showGlassMenu<String>(
                        context,
                        atEnd: atEnd,
                        held: const SizedBox(height: 60, child: Text('held')),
                        choices: const [
                          MenuChoice('a', Icons.reply, 'Reply'),
                          MenuChoice('b', Icons.copy, 'Copy'),
                          MenuChoice('c', Icons.delete, 'Delete', harm: true),
                        ],
                      )),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('open'));
          await _settle(tester);
          final last = tester.getRect(find.text('Delete'));
          expect(last.bottom, lessThan(size.height));
          expect(tester.getRect(find.text('held')).bottom,
              lessThan(tester.getRect(find.text('Reply')).top));
          expect(last.center.dx, atEnd ? greaterThan(150) : lessThan(150));
          await tester.tap(find.text('Copy'));
          await _settle(tester);
          expect(told, ['b']);
        }
      }, variant: _iphone);
    }
  });

  for (final size in [_wide, _phone]) {
    testWidgets('the forms work without motion, at ${size.width}',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final (reviews, told) = await _form(tester, size: size);
      await tester.enterText(_key('calm-composer-title'), 'Who won?');
      await _tap(tester, 'calm-composer-cancel');
      await _tap(tester, 'calm-composer-discard');
      await tester.enterText(_key('calm-composer-body'), 'Nobody did.');
      await _tap(tester, 'calm-composer-kind-question');
      await _tap(tester, 'calm-composer-post');
      await _tap(tester, 'subject-nm1');
      await _tap(tester, 'calm-composer-spoiler');
      await _tap(tester, 'calm-composer-post');
      expect(reviews.sent, ['question, nm1, Who won?, Nobody did., spoiler']);
      expect(told, ['closed', 'posted']);
      _fits(tester, 'without motion');
    }, variant: _iphone);
  }

  group('every language fits', () {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('a new post in $locale', (tester) async {
        for (final (size, light) in [
          (const Size(320, 640), false),
          (const Size(390, 844), true),
          (const Size(820, 1180), false),
          (const Size(1280, 900), true),
        ]) {
          await _show(
            tester,
            _Page(key: ValueKey(size), reviews: _Reviews(), told: []),
            size: size,
            locale: locale,
            light: light,
          );
          for (final kind in ['question', 'poll', 'scene']) {
            await _tap(tester, 'calm-composer-kind-$kind');
            await _tap(tester, 'calm-composer-post');
            _fits(tester, '$kind at ${size.width}');
          }
          await tester.enterText(_key('calm-composer-title'), 'Half a thou');
          await _tap(tester, 'calm-composer-cancel');
          expect(_key('calm-composer-discard'), findsOneWidget);
          _fits(tester, 'the question at ${size.width}');
          await _tap(tester, 'calm-composer-discard');
        }
      }, variant: _iphone);
    }

    testWidgets('and large letters', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _show(tester, _Page(reviews: _Reviews(), told: []),
          size: const Size(360, 700), locale: const Locale('de'));
      for (final kind in ['poll', 'scene']) {
        await _tap(tester, 'calm-composer-kind-$kind');
        await _tap(tester, 'calm-composer-post');
        _fits(tester, kind);
      }
      await _tap(tester, 'calm-composer-cover');
      _fits(tester, 'covers');
    }, variant: _iphone);
  });
}
