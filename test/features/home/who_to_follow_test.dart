import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/explore_side.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/who_to_follow.dart';
import 'package:film_wise_mobile/features/leaderboard/data/leaderboard_models.dart';
import 'package:film_wise_mobile/features/profile/data/profile_models.dart'
    show Friendship;
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Social extends SocialRepository {
  final sent = <String>[];
  bool fail = false;

  @override
  Future<Connections> connections() async => const Connections(
        following: [SocialUser(id: 2, username: 'known')],
        followers: [SocialUser(id: 3, username: 'fan')],
      );

  @override
  Future<Friendship> follow(int userId) async {
    if (fail) throw Exception('offline');
    sent.add('follow $userId');
    return Friendship.none;
  }

  @override
  Future<Friendship> unfollow(int userId) async {
    sent.add('unfollow $userId');
    return Friendship.none;
  }
}

LeaderboardEntry _entry(int id, String name) => LeaderboardEntry(
    rank: id,
    userId: id,
    username: name,
    reviews: id,
    reactions: 1,
    watched: id == 5 ? 35 : null);

Future<void> _pump(WidgetTester tester, _Social social,
    {List<LeaderboardEntry>? entries,
    Locale locale = const Locale('en')}) async {
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: ExploreSide.width,
          child: WhoToFollow(
            social: social,
            board: () async => LeaderboardBoard(
              period: LeaderboardPeriod.all,
              entries: entries ??
                  [
                    _entry(1, 'me'),
                    _entry(2, 'known'),
                    _entry(3, 'fan'),
                    _entry(4, 'someone with quite a long name'),
                    _entry(5, 'five'),
                    _entry(6, 'six'),
                  ],
              me: _entry(1, 'me'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('three people, without you and those you follow', (tester) async {
    await _pump(tester, _Social());
    expect(find.text(en.whoToFollow), findsOneWidget);
    expect(find.text(en.profileFollow), findsNWidgets(3));
    for (final name in ['me', 'known', 'six']) {
      expect(find.text(name), findsNothing, reason: name);
    }
    expect(find.text('fan'), findsOneWidget);
  });

  testWidgets('Follow follows, a second press takes it back', (tester) async {
    final social = _Social();
    await _pump(tester, social);
    final button = find.byKey(const ValueKey('follow-5'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text(en.followOn), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text(en.followOn), findsNothing);
    expect(social.sent, ['follow 5', 'unfollow 5']);

    social.fail = true;
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text(en.followOn), findsNothing);
    expect(find.text(en.friendActionFailed), findsOneWidget);
  });

  testWidgets('nobody left, nothing shown; fits every language',
      (tester) async {
    await _pump(tester, _Social(), entries: [_entry(1, 'me')]);
    expect(find.byKey(const ValueKey('who-to-follow')), findsNothing);
    for (final locale in AppLocalizations.supportedLocales) {
      await _pump(tester, _Social(), locale: locale);
      await tester.tap(find.byKey(const ValueKey('follow-5')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  testWidgets('says films and takes; an older server only takes',
      (tester) async {
    await _pump(tester, _Social());
    expect(find.text('35 films, 5 takes'), findsOneWidget);
    expect(find.text('4 takes'), findsOneWidget);
  });
}
