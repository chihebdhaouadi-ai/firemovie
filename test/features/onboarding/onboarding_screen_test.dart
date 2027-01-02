import 'dart:convert';
import 'dart:typed_data';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/bee_portrait.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:film_wise_mobile/features/onboarding/views/onboarding_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _continue = find.byKey(const ValueKey('onboarding-continue'));

// A 1x1 PNG.
final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Map<String, dynamic> _film(String id) => {
      'film_id': id,
      'title': 'Film $id',
      'year': 1999,
      'poster_url': 'https://example.com/$id.jpg',
      'in_lists': <String>[],
    };

/// The server, with what it was asked.
class _Server {
  _Server({
    this.people = true,
    this.failing = const {},
    this.collections = false,
  });

  final bool people;

  /// Whether it has the app's own collections.
  final bool collections;

  /// Paths that answer 502.
  Set<String> failing;
  final requests = <http.Request>[];

  Iterable<http.Request> sent(String method, String path) =>
      requests.where((r) => r.method == method && r.url.path == path);

  OnboardingRepository get repository =>
      OnboardingRepository(client: ApiClient(httpClient: MockClient(_answer)));

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status,
            headers: const {'content-type': 'application/json'});
    if (failing.contains(path)) return json({'detail': 'x', 'code': 'x'}, 502);
    return switch (path) {
      '/api/films/genres/' => json([
          {'id': 1, 'name': 'Action'},
          {'id': 11, 'name': 'Horror'},
        ]),
      '/api/films/browse/' => json({
          'page': 1,
          'total_pages': 1,
          'total_results': 7,
          'results': [for (var i = 1; i <= 7; i++) _film('tt$i')],
        }),
      '/api/challenges/' when collections => json({
          'data': [
            for (final group in ['horror', 'comedy'])
              {
                'key': group,
                'group': group,
                'films': [_film('${group}1'), _film('${group}2')],
              },
          ],
        }),
      '/api/films/suggest' => json({
          'results': [
            {..._film('tt99'), 'type': 'film'},
          ],
        }),
      '/api/takes/leaderboard/' => json({
          'period': 'all',
          'entries': [
            if (people)
              {'rank': 1, 'user_id': 5, 'username': 'cinephile', 'reviews': 3},
            {'rank': 2, 'user_id': 7, 'username': 'me', 'reviews': 1},
          ],
          'me': {'rank': 2, 'user_id': 7, 'username': 'me', 'reviews': 1},
        }),
      '/api/social/friend-requests' =>
        json({'id': 1, 'status': 'pending'}, 201),
      _ => json({'film_id': 'tt1', 'list_type': 'top_5', 'slot': 1}),
    };
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  Future<XFile?> Function()? pickImage,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: OnboardingScreen(
        repository: server.repository,
        pickImage: pickImage,
        beePicture: (look) async => _png,
      ),
      routes: {'/home': (_) => const Text('home screen')},
    ),
  );
  await tester.pumpAndSettle();
}

final _bee = find.byKey(const ValueKey('onboarding-bee'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _skipTo(WidgetTester tester, OnboardingStep step) async {
  for (var i = 0; i < step.index; i++) {
    await _tap(tester, find.text(_en.onboardingSkip));
  }
}

void main() {
  testWidgets('skipping every step saves nothing and ends at Home',
      (tester) async {
    final server = _Server();
    await _pump(tester, server);

    for (final (index, title) in [
      _en.onboardingFaceTitle,
      _en.onboardingGenresTitle,
      _en.onboardingTop5Title,
      _en.onboardingPeopleTitle,
    ].indexed) {
      expect(find.text(title), findsOneWidget);
      expect(
          find.text(_en.onboardingStepCounter(index + 1, 4)), findsOneWidget);
      await _tap(tester, index < 3 ? find.text(_en.onboardingSkip) : _continue);
    }
    expect(find.text(_en.onboardingDoneTitle), findsOneWidget);
    await _tap(tester, _continue);

    expect(find.text('home screen'), findsOneWidget);
    expect(server.requests.where((r) => r.method != 'GET'), isEmpty);
  });

  testWidgets('the dressed-up bee becomes the profile picture, once',
      (tester) async {
    final server = _Server();
    await _pump(tester, server);
    await _tap(tester, find.byTooltip('Crown'));
    await _tap(tester, find.text(_en.onboardingBeeMood));
    await _tap(tester, find.byTooltip('Wink'));
    await _tap(tester, find.text(_en.onboardingBeeSkin));
    await _tap(tester, find.byTooltip('Mint'));
    await _tap(tester, find.text(_en.onboardingBeeColor));
    await _tap(tester, find.byTooltip('Plum'));
    expect(
      tester.widget<BeePortrait>(_bee).look,
      const BeeLook(
        skin: BeeSkin.mint,
        mood: BeeMood.wink,
        prop: BeeProp.crown,
        backdrop: BeeBackdrop.plum,
      ),
    );

    await _tap(tester, _continue);
    final upload = server.sent('PATCH', '/api/account/profile').single;
    expect(upload.headers['content-type'], startsWith('multipart/form-data'));
    expect(latin1.decode(upload.bodyBytes), contains('filename="bee.png"'));

    // Back and forth without a change does not send it again.
    await _tap(tester, find.byTooltip(_en.createBack));
    await _tap(tester, _continue);
    expect(server.sent('PATCH', '/api/account/profile'), hasLength(1));
  });

  testWidgets('a photo can take the place of the bee', (tester) async {
    final server = _Server();
    await _pump(
      tester,
      server,
      pickImage: () async => XFile.fromData(Uint8List.fromList(_png),
          name: 'me.png', path: 'me.png'),
    );
    await _tap(tester, find.text(_en.onboardingUploadPhoto));
    expect(_bee, findsNothing);
    expect(find.byKey(const ValueKey('onboarding-photo')), findsOneWidget);

    await _tap(tester, find.text(_en.onboardingUseBee));
    expect(_bee, findsOneWidget);
  });

  testWidgets('a failed save stays on the step and can be skipped',
      (tester) async {
    final server = _Server(failing: {'/api/account/profile'});
    await _pump(tester, server);
    await _tap(tester, _continue);

    expect(find.text(_en.onboardingSaveFailed), findsOneWidget);
    expect(find.text(_en.onboardingFaceTitle), findsOneWidget);
    await _tap(tester, find.text(_en.onboardingSkip));
    expect(find.text(_en.onboardingGenresTitle), findsOneWidget);
  });

  testWidgets('the genres choose the films, and the top 5 keeps its order',
      (tester) async {
    final server = _Server();
    await _pump(tester, server);
    await _skipTo(tester, OnboardingStep.genres);
    await _tap(tester, _continue);
    expect(find.text(_en.onboardingGenresTitle), findsOneWidget,
        reason: 'nothing chosen yet');
    await _tap(tester, find.text('Horror'));
    await _tap(tester, _continue);

    final asked = server.sent('GET', '/api/films/browse/');
    expect(asked, isNotEmpty);
    expect(asked.every((r) => r.url.queryParameters['genre'] == '11'), isTrue);

    for (final id in ['tt3', 'tt1', 'tt2', 'tt4', 'tt5', 'tt6']) {
      await _tap(tester, find.byKey(ValueKey('film-$id')));
    }
    // The sixth did not fit.
    expect(find.text(_en.onboardingTop5Progress(5)), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('film-tt4')));
    await _tap(tester, find.byKey(const ValueKey('film-tt5')));
    await _tap(tester, _continue);

    expect(
      [
        for (final r in server.sent('POST', '/api/lists/top5/'))
          (jsonDecode(r.body) as Map)['film_id'],
      ],
      ['tt3', 'tt1', 'tt2'],
    );
  });

  testWidgets('any film can be found by typing', (tester) async {
    final server = _Server();
    await _pump(tester, server);
    await _skipTo(tester, OnboardingStep.films);

    await tester.enterText(find.byType(TextField), 'film');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('film-tt1')), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('film-tt99')));

    // Back at the posters, with the found film among them.
    expect(find.byKey(const ValueKey('film-tt1')), findsOneWidget);
    expect(find.byKey(const ValueKey('film-tt99')), findsOneWidget);
    expect(find.text(_en.onboardingTop5Progress(1)), findsOneWidget);
  });

  testWidgets('films that fail to load can be asked again', (tester) async {
    final server = _Server(failing: {'/api/films/browse/'});
    await _pump(tester, server);
    await _skipTo(tester, OnboardingStep.films);
    expect(find.text(_en.onboardingLoadFailed), findsOneWidget);

    server.failing = {};
    await _tap(tester, find.text(_en.reviewRetry));
    expect(find.byKey(const ValueKey('film-tt1')), findsOneWidget);
  });

  testWidgets('the film source is out: genres and films all the same',
      (tester) async {
    final server = _Server(
        failing: {'/api/films/genres/', '/api/films/browse/'},
        collections: true);
    await _pump(tester, server);
    await _skipTo(tester, OnboardingStep.genres);
    expect(find.text(_en.onboardingLoadFailed), findsNothing);
    await _tap(tester, find.text(_en.genreName('g11', 'Horror')));
    await _tap(tester, _continue);
    // Close to what was picked.
    expect(find.byKey(const ValueKey('film-horror1')), findsOneWidget);
    expect(find.byKey(const ValueKey('film-comedy1')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('people that fail to load can be asked again', (tester) async {
    final server = _Server(failing: {'/api/takes/leaderboard/'});
    await _pump(tester, server);
    await _skipTo(tester, OnboardingStep.people);
    server.failing = {};
    await _tap(tester, find.text(_en.reviewRetry));
    expect(tester.takeException(), isNull);
    expect(find.text('cinephile'), findsOneWidget);
  });

  testWidgets('following sends one request; you are not in the list',
      (tester) async {
    final server = _Server();
    await _pump(tester, server);
    await _skipTo(tester, OnboardingStep.people);
    expect(find.text('me'), findsNothing);

    await _tap(tester, find.byKey(const ValueKey('follow-5')));
    expect(find.text(_en.onboardingRequested), findsOneWidget);
    final sent = server.sent('POST', '/api/social/friend-requests').single;
    expect(jsonDecode(sent.body), {'user_id': 5});
  });

  testWidgets('says so when nobody is there yet', (tester) async {
    await _pump(tester, _Server(people: false));
    await _skipTo(tester, OnboardingStep.people);
    expect(find.text(_en.onboardingPeopleEmpty), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in const [Size(320, 568), Size(1280, 800)]) {
      testWidgets(
          'every step fits ${size.width.round()} px in ${locale.languageCode}',
          (tester) async {
        final l10n = lookupAppLocalizations(locale);
        await _pump(tester, _Server(), size: size, locale: locale);
        for (var i = 0; i < 4; i++) {
          expect(tester.takeException(), isNull, reason: 'step ${i + 1}');
          await _tap(
              tester, i < 3 ? find.text(l10n.onboardingSkip) : _continue);
        }
        expect(find.text(l10n.onboardingDoneTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Surprise me always gives another bee', (tester) async {
    await _pump(tester, _Server());
    for (var i = 0; i < 5; i++) {
      final before = tester.widget<BeePortrait>(_bee).look;
      await _tap(tester, find.text(_en.onboardingBeeSurprise));
      expect(tester.widget<BeePortrait>(_bee).look, isNot(before));
    }
  });

  testWidgets('every part of the bee has its picture', (tester) async {
    await tester.runAsync(() async {
      final looks = [
        for (final prop in BeeProp.values) BeeLook(prop: prop),
        for (final mood in BeeMood.values) BeeLook(mood: mood),
        for (final skin in BeeSkin.values) BeeLook(skin: skin),
        for (final backdrop in BeeBackdrop.values) BeeLook(backdrop: backdrop),
      ];
      for (final look in looks) {
        final bytes = await BeePortrait.png(look, side: 32);
        expect(bytes.sublist(1, 4), 'PNG'.codeUnits);
      }
    });
  });
}
