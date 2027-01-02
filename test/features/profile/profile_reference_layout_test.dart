import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/own_profile_header.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_layout.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in manifest) {
      final family = entry['family'] as String;
      if (!family.startsWith('IBM Plex') && !family.contains('bootstrap_icons'))
        continue;
      final loader = FontLoader(family);
      for (final font in entry['fonts'] as List) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  for (final width in [390.0, 935.0]) {
    testWidgets('reference profile layout at ${width.round()} px',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      var selected = 0;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark().copyWith(
          textTheme:
              AppTheme.dark().textTheme.apply(fontFamily: 'IBM Plex Sans'),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
                  backgroundColor: ProfileColors.background(context),
                  body: RepaintBoundary(
                      key: boundary,
                      child: ListView(children: [
                        OwnProfileHeader(
                            username: 'chiheb07',
                            avatarUrl: null,
                            bio: '',
                            takes: 1,
                            followers: 1,
                            following: 1,
                            avatarBusy: false,
                            onAvatar: () {},
                            onSettings: () {},
                            onBio: () {},
                            onFollowers: () {},
                            onFollowing: () {}),
                        ProfileTabBar(
                            labels: const [
                              'Collections',
                              'Takes',
                              'Saved',
                              'Rewards'
                            ],
                            selected: selected,
                            onChanged: (i) => setState(() => selected = i)),
                      ])),
                )),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('chiheb07'), findsOneWidget);
      expect(find.byType(ProfileTabBar), findsOneWidget);
      if (const bool.fromEnvironment('PROFILE_PREVIEW')) {
        await tester.runAsync(() async {
          final render = boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final image = await render.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('/tmp/filmsage-profile-${width.round()}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find
          .descendant(
              of: find.byType(ProfileTabBar), matching: find.byType(InkWell))
          .at(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
          tester.widget<ProfileTabBar>(find.byType(ProfileTabBar)).selected, 1);
    });
  }
}
