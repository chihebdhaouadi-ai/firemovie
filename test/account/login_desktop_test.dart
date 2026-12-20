import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/data/login_repo.dart';
import 'package:film_wise_mobile/account/views/pages/login.dart';
import 'package:film_wise_mobile/account/views/widgets/cinema_slideshow.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Future<void> _pumpLogin(
  WidgetTester tester,
  Size size, {
  bool noMotion = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The web build runs with animations off for everyone.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: noMotion),
        child: child!,
      ),
      home: BlocProvider<LoginBLoc>(
        create: (_) => LoginBLoc(LoginRepo()),
        child: const Login(),
      ),
    ),
  );
  // The slideshow keeps going; pump past the entrance instead of settling.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('a wide window: photos, headline, and the form in a card',
      (tester) async {
    await _pumpLogin(tester, const Size(1280, 800));

    expect(find.byType(CinemaSlideshow), findsOneWidget);
    expect(find.text(_en.authDesktopHeadline), findsOneWidget);

    final card = find.byKey(const ValueKey('auth-card'));
    expect(card, findsOneWidget);
    // The sign-in form sits inside the card, on the end side.
    expect(
      find.descendant(of: card, matching: find.text('Welcome back')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text(_en.authSignIn)),
      findsOneWidget,
    );
    final cardRect = tester.getRect(card);
    // The form is on screen inside the card, not pushed out of it.
    final title = tester.getRect(find.text('Welcome back'));
    expect(cardRect.contains(title.center), isTrue);
    final headline = tester.getRect(find.text(_en.authDesktopHeadline));
    expect(cardRect.left, greaterThan(headline.right));
  });

  testWidgets('a phone keeps the photo-on-top layout without the card',
      (tester) async {
    await _pumpLogin(tester, const Size(390, 844));

    expect(find.byType(CinemaSlideshow), findsNothing);
    expect(find.byKey(const ValueKey('auth-card')), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('the photos change on their own and can be paused',
      (tester) async {
    await _pumpLogin(tester, const Size(1280, 800));

    Image current() => tester
        .widgetList<Image>(find.descendant(
          of: find.byType(CinemaSlideshow),
          matching: find.byType(Image),
        ))
        .last;
    expect((current().image as AssetImage).assetName, loginSlides.first);

    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 2));
    expect((current().image as AssetImage).assetName, loginSlides[1]);

    await tester.tap(find.byTooltip(_en.authSlideshowPause));
    await tester.pump();
    expect(find.byTooltip(_en.authSlideshowPlay), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect((current().image as AssetImage).assetName, loginSlides[1]);
  });

  testWidgets('Sign up and Sign in switch pages with motion off (web)',
      (tester) async {
    await _pumpLogin(tester, const Size(1280, 800), noMotion: true);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, _en.authSignUp));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_en.authCreateAccountSubtitle), findsOneWidget);

    final signIn = find.widgetWithText(TextButton, _en.authSignIn);
    // The sign-up form is taller than the card: scroll to the link.
    await tester.ensureVisible(signIn);
    await tester.pump();
    await tester.tap(signIn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('the card shows the FILMSAGE wordmark, not the old logo',
      (tester) async {
    await _pumpLogin(tester, const Size(1280, 800));
    expect(find.byKey(const ValueKey('auth-wordmark')), findsWidgets);
    expect(find.text('FILMSAGE'), findsWidgets);
    expect(
      find.byWidgetPredicate((w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/LogoWise.png'),
      findsNothing,
    );
  });
}
