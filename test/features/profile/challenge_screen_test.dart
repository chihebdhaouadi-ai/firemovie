import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/avatar_frame.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/views/challenge_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'challenge_fakes.dart';

class _Social extends Mock implements SocialRepository {}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late MockChallenges repository;
  late _Social social;
  late WatchChallenge shown;

  setUp(() {
    repository = MockChallenges();
    social = _Social();
    shown = challenge('c1', name: 'Heist month', watched: 1, joined: true);
    when(() => repository.fetch('c1')).thenAnswer((_) async => shown);
    when(() => repository.members('c1')).thenAnswer((_) async => const [
          ChallengeMember(user: bo, watched: 2),
          ChallengeMember(user: meUser, watched: 1, isMe: true),
          ChallengeMember(user: ana, watched: 0),
        ]);
    when(() => repository.activity('c1')).thenAnswer((_) async => const [
          ChallengeEvent(
            kind: ChallengeEventKind.joined,
            user: bo,
            challenge: 'c1',
          ),
        ]);
  });

  Future<FakeHome> pump(
    WidgetTester tester, {
    Size size = const Size(1200, 2400),
    Locale locale = const Locale('en'),
    FakeHome? home,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = home ?? FakeHome();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChallengeScreen(
        challengeKey: 'c1',
        repository: repository,
        home: fake,
        social: social,
      ),
    ));
    await tester.pumpAndSettle();
    return fake;
  }

  double at(WidgetTester tester, SocialUser user) =>
      tester.getCenter(find.byKey(ValueKey('racer-${user.id}'))).dx;

  testWidgets('everyone stands at the films they have watched', (tester) async {
    await pump(tester);
    expect(at(tester, ana), lessThan(at(tester, meUser)));
    expect(at(tester, meUser), lessThan(at(tester, bo)));
    expect(find.text(l10n.challengeEventJoined('bo_films')), findsOneWidget);
  });

  testWidgets('marking a film moves you along the track', (tester) async {
    final home = await pump(tester);
    final before = at(tester, meUser);
    // The server knows it once it is saved.
    shown = challenge('c1', name: 'Heist month', watched: 2, joined: true);
    await tester.tap(find.byKey(const ValueKey('challenge-check-c1-1')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(home.calls, ['add watched c1-1']);
    expect(at(tester, meUser), greaterThan(before));
    expect(at(tester, meUser), at(tester, bo));

    await tester.tap(find.text(l10n.challengesUndo));
    await tester.pump();
    expect(home.calls.last, 'remove watched c1-1');
    await tester.pumpAndSettle();
  });

  testWidgets('marking a film of one you are not in joins it first',
      (tester) async {
    shown = challenge('c1', name: 'Heist month');
    final home = await pump(tester);
    var joinedBefore = false;
    when(() => repository.join('c1')).thenAnswer((_) async {
      joinedBefore = home.calls.isEmpty;
      return shown = challenge('c1', name: 'Heist month', joined: true);
    });
    await tester.tap(find.byKey(const ValueKey('challenge-check-c1-1')));
    await tester.pumpAndSettle();
    expect(joinedBefore, isTrue);
    expect(home.calls, ['add watched c1-1']);
    expect(find.byKey(const Key('challenge-join')), findsNothing);
    // Taking it back does not join again.
    await tester.tap(find.byKey(const ValueKey('challenge-check-c1-1')));
    await tester.pumpAndSettle();
    verify(() => repository.join('c1')).called(1);
  });

  testWidgets('Join stands beside the name', (tester) async {
    shown = challenge('c1', name: 'Heist month');
    await pump(tester);
    final name = tester.getRect(find.text('Heist month').first);
    final join = tester.getRect(find.byKey(const Key('challenge-join')));
    expect(join.left, greaterThan(name.right));
    expect(join.center.dy, closeTo(name.center.dy, 2));
  });

  testWidgets('a film that cannot be saved goes back', (tester) async {
    await pump(tester, home: FakeHome(fail: true));
    final before = at(tester, meUser);
    await tester.tap(find.byKey(const ValueKey('challenge-check-c1-1')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengesMarkFailed), findsOneWidget);
    expect(at(tester, meUser), before);
  });

  testWidgets('joining says who will see what', (tester) async {
    shown = challenge('c1', name: 'Heist month');
    await pump(tester);
    expect(find.text(l10n.challengeJoinNote), findsOneWidget);
    expect(find.byKey(const Key('challenge-menu')), findsNothing);
    when(() => repository.join('c1')).thenAnswer(
        (_) async => challenge('c1', name: 'Heist month', joined: true));
    await tester.tap(find.byKey(const Key('challenge-join')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengeJoined(3)), findsOneWidget);
    expect(find.text(l10n.challengeJoinNote), findsNothing);
    // Nothing beside the name once you are in.
    expect(find.byKey(const Key('challenge-continue')), findsNothing);
  });

  testWidgets('a line from one of its films stands under the name',
      (tester) async {
    shown = const WatchChallenge(
      key: 'de_niro',
      name: 'Robert De Niro',
      group: 'actors',
      total: 1,
      watched: 0,
      joined: true,
      completed: false,
      films: [ChallengeFilm(filmId: 'tt0075314', title: 'Taxi Driver')],
    );
    await pump(tester);
    final line = find.byKey(const ValueKey('collection-quote'));
    expect(tester.widget<Text>(line).textSpan!.toPlainText(),
        allOf(contains('talkin'), contains('Taxi Driver')));
    expect(tester.getTopLeft(line).dy,
        greaterThan(tester.getBottomLeft(find.text('Robert De Niro')).dy - 1));
    expect(
        tester.getBottomLeft(line).dy,
        lessThan(
            tester.getTopLeft(find.byKey(const ValueKey('tour-track'))).dy));
  });

  testWidgets('without a line it says to watch them all', (tester) async {
    shown = const WatchChallenge(
      key: 'the_raid',
      name: 'The Raid',
      group: 'action',
      total: 1,
      watched: 0,
      joined: true,
      completed: false,
    );
    await pump(tester);
    expect(find.text(l10n.collectionWatchAll), findsOneWidget);
  });

  testWidgets('Join stands beside the name', (tester) async {
    shown = challenge('c1', name: 'Noir');
    await pump(tester);
    final name = tester.getRect(find.text('Noir'));
    final join = tester.getRect(find.byKey(const Key('challenge-join')));
    expect(join.left, greaterThan(name.right));
    expect(join.center.dy, closeTo(name.center.dy, 6));
  });

  testWidgets('leaving asks first', (tester) async {
    when(() => repository.leave('c1')).thenAnswer((_) async {});
    await pump(tester);
    await tester.tap(find.byKey(const Key('challenge-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('challenge-delete')), findsNothing);
    await tester.tap(find.byKey(const Key('challenge-leave')));
    await tester.pumpAndSettle();
    verifyNever(() => repository.leave('c1'));
    await tester.tap(find.byKey(const Key('challenge-confirm')));
    await tester.pumpAndSettle();
    verify(() => repository.leave('c1')).called(1);
  });

  testWidgets('only its maker passes a private one on', (tester) async {
    shown = challenge('c1', name: 'Noir', private: true, joined: true);
    await pump(tester);
    expect(find.byKey(const Key('challenge-share')), findsNothing);
    expect(find.text(l10n.challengePrivate), findsOneWidget);
  });

  testWidgets('its maker invites friends', (tester) async {
    shown =
        challenge('c1', name: 'Noir', private: true, mine: true, joined: true);
    when(social.connections).thenAnswer((_) async =>
        const Connections(following: [], followers: [], friends: [bo]));
    when(() => repository.share('c1',
        recipientIds: [bo.id],
        title: 'Noir',
        message: '')).thenAnswer((_) async => 1);
    await pump(tester);
    await tester.tap(find.byKey(const Key('challenge-share')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('share-list-friend-${bo.id}')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('share-list-send')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.takeShareSent(1)), findsOneWidget);
  });

  testWidgets('a private one you may not see is simply not there',
      (tester) async {
    when(() => repository.fetch('c1')).thenThrow(
        const ServerFailure('challenge_not_found', 'No such challenge.'));
    await pump(tester);
    expect(find.text(l10n.linkGone), findsOneWidget);
  });

  testWidgets('friends stand above the others', (tester) async {
    when(() => repository.members('c1')).thenAnswer((_) async => const [
          ChallengeMember(user: ana, watched: 2),
          ChallengeMember(user: meUser, watched: 1, isMe: true),
          ChallengeMember(user: bo, watched: 0, isFriend: true),
        ]);
    await pump(tester);
    double top(SocialUser user) => tester
        .getTopLeft(find.byKey(ValueKey('challenge-member-${user.id}')))
        .dy;
    expect(top(bo), lessThan(top(ana)));
    expect(top(ana), lessThan(top(meUser)));
    expect(find.byKey(const Key('challenge-ask-friends')), findsNothing);
  });

  testWidgets('the race can be friends only', (tester) async {
    when(() => repository.members('c1')).thenAnswer((_) async => const [
          ChallengeMember(user: ana, watched: 2),
          ChallengeMember(user: meUser, watched: 1, isMe: true),
          ChallengeMember(user: bo, watched: 0, isFriend: true),
        ]);
    await pump(tester);
    // Friends first: you among them, nobody else.
    expect(find.byKey(ValueKey('racer-${bo.id}')), findsOneWidget);
    expect(find.byKey(ValueKey('racer-${meUser.id}')), findsOneWidget);
    expect(find.byKey(ValueKey('racer-${ana.id}')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('race-everyone')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('racer-${ana.id}')), findsOneWidget);
  });

  testWidgets('no prize, line or Share on one of the app\'s own',
      (tester) async {
    shown = challenge('batman', joined: true);
    await pump(tester);
    expect(find.text(l10n.challengeBatmanBlurb), findsNothing);
    expect(find.byKey(const Key('challenge-share')), findsNothing);
    expect(find.byType(AvatarFrame), findsNothing);
    expect(find.byKey(const ValueKey('race-friends')), findsNothing);
  });

  testWidgets('without friends in it, you can challenge them', (tester) async {
    when(social.connections).thenAnswer((_) async =>
        const Connections(following: [], followers: [], friends: [bo]));
    await pump(tester);
    expect(find.text(l10n.challengeNoFriends), findsOneWidget);
    await tester.tap(find.byKey(const Key('challenge-ask-friends')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('share-list-friend-${bo.id}')), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in [340.0, 900.0, 1200.0]) {
      testWidgets('fits $width wide in $locale', (tester) async {
        await pump(tester, size: Size(width, 2400), locale: locale);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
