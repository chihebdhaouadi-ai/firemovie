import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:film_wise_mobile/features/home/views/widgets/filmsage_header.dart';
import 'package:film_wise_mobile/features/stories/data/friend_story.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('notification tap works when animations are disabled',
      (tester) async {
    var opened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: FilmsageHeader(
              progress: 0,
              tabBarVerticalPadding: 0,
              notificationCount: 0,
              onOpenNotifications: () => opened = true,
              notificationsLabel: 'Notifications',
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(BootstrapIcons.bell));
    await tester.pump();

    expect(opened, isTrue);
  });

  testWidgets('wide header: stories without the title row, solid when scrolled',
      (tester) async {
    final header = FilmsageHeaderDelegate(
      padding: EdgeInsets.zero,
      tabBarBuilder: (_) => const SizedBox(),
      tabBarVerticalPadding: 0,
      notificationCount: 0,
      onOpenNotifications: () {},
      notificationsLabel: 'Notifications',
      stories: const [FriendStory(userId: 1, username: 'ana', items: [])],
      showTopRow: false,
      showTabBar: false,
      enableScrollEffects: true,
    );
    // It can't collapse, so it never turns see-through.
    expect(header.minExtent, header.maxExtent);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CustomScrollView(slivers: [
          SliverPersistentHeader(pinned: true, delegate: header),
          const SliverToBoxAdapter(child: SizedBox(height: 2000)),
        ]),
      ),
    ));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pump();

    expect(find.byType(BrandLogo), findsNothing);
    expect(find.byIcon(BootstrapIcons.bell), findsNothing);
    expect(find.text('ana'), findsOneWidget);
    expect(
      find.ancestor(
          of: find.byType(FilmsageHeader), matching: find.byType(ColoredBox)),
      findsWidgets,
    );
    expect(find.byKey(const Key('home-top-bar')), findsNothing);
  });
}
