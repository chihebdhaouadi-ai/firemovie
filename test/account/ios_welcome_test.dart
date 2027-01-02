import 'dart:io';

import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/data/auth_entity.dart';
import 'package:film_wise_mobile/account/data/login_model.dart' as model;
import 'package:film_wise_mobile/account/data/login_repo.dart';
import 'package:film_wise_mobile/account/views/pages/login.dart';
import 'package:film_wise_mobile/account/views/widgets/ios_welcome.dart';
import 'package:film_wise_mobile/account/views/widgets/login_promo.dart';
import 'package:film_wise_mobile/core/auth/auth_cubit.dart';
import 'package:film_wise_mobile/core/auth/auth_gate.dart';
import 'package:film_wise_mobile/core/auth/auth_state.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements LoginRepo {}

class _MockAuth extends Mock implements AuthCubit {}

final _en = lookupAppLocalizations(const Locale('en'));
final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);
final _join = find.byKey(const ValueKey('welcome-join'));
final _signIn = find.byKey(const ValueKey('welcome-sign-in'));
final _email = find.byKey(const ValueKey('auth-email'));
final _password = find.byKey(const ValueKey('auth-password'));
final _username = find.byKey(const ValueKey('auth-username'));
final _submit = find.byKey(const ValueKey('auth-submit'));
final _leave = find.byKey(const ValueKey('auth-leave'));

/// The app as it starts: Home, with the sign-in page over it.
Future<void> _start(
  WidgetTester tester, {
  LoginRepo? repo,
  LoginRouteArgs? asked,
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double text = 1,
  double keyboard = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final auth = _MockAuth();
  when(() => auth.stream).thenAnswer((_) => const Stream<AuthState>.empty());
  when(() => auth.signIn(any())).thenAnswer((_) async {});
  when(auth.close).thenAnswer((_) async {});
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(BlocProvider<AuthCubit>(
    create: (_) => auth,
    child: MaterialApp(
      navigatorKey: navigator,
      locale: locale,
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Text('home')),
      routes: {
        loginRouteName: (_) => BlocProvider(
              create: (_) => LoginBLoc(repo ?? _MockRepo()),
              child: const Login(),
            ),
        onboardingRouteName: (_) => const Scaffold(body: Text('first steps')),
      },
    ),
  ));
  navigator.currentState!.pushNamed(loginRouteName, arguments: asked);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => registerFallbackValue(
      const RegisterEntity(username: '', email: '', password: '')));
  setUp(() => BrandMotion.enabled = false);

  test('every scene is a drawing Lottie can play', () async {
    for (final name in [
      'welcome_hello',
      'welcome_take',
      'welcome_shelf',
      'welcome_race',
      'welcome_chat',
      'mail',
      'done',
      'confetti',
    ]) {
      final drawing = await LottieComposition.fromBytes(
          File('assets/lottie/ios_$name.json').readAsBytesSync());
      expect(drawing.warnings, isEmpty, reason: name);
      final loops = drawing.markers.where((marker) => marker.name == 'loop');
      expect(loops.length, name == 'done' || name == 'confetti' ? 0 : 1,
          reason: name);
    }
  });

  testWidgets('the app starts with the welcome, and leads both ways',
      variant: _ios, (tester) async {
    await _start(tester);
    expect(find.byType(IosWelcome), findsOneWidget);
    expect(find.byType(LoginPromo), findsNothing);
    expect(find.text(_en.guideTitle), findsOneWidget);

    await tester.fling(find.text(_en.guideTitle), const Offset(-300, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text(_en.authPromoTake), findsOneWidget);

    await _tap(tester, _signIn);
    expect(find.text(_en.authWelcomeBack), findsOneWidget);
    await _tap(tester, _leave);
    await _tap(tester, _join);
    expect(find.text(_en.authCreateAccountSubtitle), findsOneWidget);
    await _tap(tester, _leave);
    expect(find.byType(IosWelcome), findsOneWidget);

    // Looking around first.
    await _tap(tester, _leave);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('asked for by the app, it goes straight to the form',
      variant: _ios, (tester) async {
    await _start(tester, asked: LoginRouteArgs(reason: _en.authReasonSearch));
    expect(find.byType(IosWelcome), findsNothing);
    expect(find.text(_en.authReasonSearch), findsOneWidget);
    await _tap(tester, _leave);
    expect(find.text('home'), findsOneWidget);
  });

  for (final (asked, page) in [
    // Nobody waits for the answer: its first steps come from here.
    (null, 'first steps'),
    // Whoever asked takes it from there.
    (const LoginRouteArgs(startOnSignUp: true), 'home'),
  ]) {
    testWidgets('a new account goes on to $page', variant: _ios,
        (tester) async {
      final repo = _MockRepo();
      when(() => repo.register(any())).thenAnswer((_) async => model.Login(
          message: 'ok', feature: 'register', status: 200, token: 'new'));
      await _start(tester, repo: repo, asked: asked);
      if (asked == null) await _tap(tester, _join);
      await tester.enterText(_email, 'fan@example.com');
      await tester.enterText(_password, 'secret1');
      await _tap(tester, _submit);
      expect(find.text(_en.authChooseUsername), findsOneWidget);

      // The way back keeps what was typed.
      await _tap(tester, _leave);
      expect(find.text('fan@example.com'), findsOneWidget);
      await _tap(tester, _submit);
      await tester.enterText(_username, 'noir_fan');
      await _tap(tester, _submit);
      expect(find.text(page), findsOneWidget);
    });
  }

  testWidgets('the button stays over the keyboard', variant: _ios,
      (tester) async {
    // An iPhone 16e, with the keyboard and its suggestions.
    await _start(tester, keyboard: 414);
    await _tap(tester, _join);
    // The test font is wide: the title takes a line more than it does.
    expect(tester.getRect(_submit).bottom, lessThanOrEqualTo(844 - 414));
  });

  for (final (size, text, locale) in [
    (const Size(320, 568), 1.0, 'de'),
    (const Size(375, 667), 1.0, 'fr'),
    (const Size(390, 844), 1.8, 'ru'),
    (const Size(320, 568), 1.4, 'ar'),
    (const Size(390, 844), 1.0, 'ja'),
  ]) {
    testWidgets('fits ${size.width} in $locale at $text', variant: _ios,
        (tester) async {
      await _start(tester, size: size, text: text, locale: Locale(locale));
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 4; i++) {
        await tester.fling(
            find.byType(PageView), Offset(locale == 'ar' ? 200 : -200, 0), 900);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'scene ${i + 2}');
      }
      await _tap(tester, _join);
      expect(tester.takeException(), isNull);
      await _tap(tester, find.byKey(const ValueKey('auth-switch')));
      expect(tester.takeException(), isNull);
    });
  }
}
