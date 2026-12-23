import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/data/auth_entity.dart';
import 'package:film_wise_mobile/account/data/login_model.dart' as model;
import 'package:film_wise_mobile/account/data/login_repo.dart';
import 'package:film_wise_mobile/account/views/pages/login.dart';
import 'package:film_wise_mobile/account/views/widgets/login_promo.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/bee_face.dart';
import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements LoginRepo {}

final _en = lookupAppLocalizations(const Locale('en'));
final _email = find.byKey(const ValueKey('auth-email'));
final _password = find.byKey(const ValueKey('auth-password'));
final _username = find.byKey(const ValueKey('auth-username'));
final _submit = find.byKey(const ValueKey('auth-submit'));
final _switch = find.byKey(const ValueKey('auth-switch'));

const _wide = Size(1280, 800);
const _small = Size(320, 568);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester, {
  LoginRepo? repo,
  Size size = _small,
  Locale locale = const Locale('en'),
  double keyboard = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<LoginBLoc>(
        create: (_) => LoginBLoc(repo ?? _MockRepo()),
        child: const Login(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Fills the first sign-up step and goes to the second.
Future<void> _toUsername(WidgetTester tester) async {
  await _tap(tester, _switch);
  await tester.enterText(_email, ' fan@example.com ');
  await tester.enterText(_password, 'secret1');
  await _tap(tester, _submit);
}

BeeEyes _eyes(WidgetTester tester) =>
    tester.widget<BeeFace>(find.byType(BeeFace)).eyes;

void main() {
  setUpAll(() {
    registerFallbackValue(
        const RegisterEntity(username: '', email: '', password: ''));
    registerFallbackValue(const LoginEntity(email: '', password: ''));
  });

  late _MockRepo repo;
  setUp(() => repo = _MockRepo());

  void registerAnswers(model.Login answer) =>
      when(() => repo.register(any())).thenAnswer((_) async => answer);

  testWidgets('wide windows put the promo beside the form', (tester) async {
    await _pump(tester, size: _wide);

    expect(find.byType(BrandLogo), findsOneWidget);
    final promo = tester.getRect(find.byType(LoginPromo));
    expect(tester.getRect(_email).left, greaterThan(promo.right));
    expect(tester.getRect(find.text(_en.authWelcomeBack)).left,
        greaterThan(promo.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('phones show the promo while signing in, not while signing up',
      (tester) async {
    await _pump(tester, size: const Size(390, 844));
    expect(tester.getRect(find.byType(LoginPromo)).bottom,
        lessThan(tester.getRect(_email).top));

    await _tap(tester, _switch);
    expect(find.byType(LoginPromo), findsNothing);
  });

  testWidgets('a scene of the promo can be picked, and it can be stopped',
      (tester) async {
    await _pump(tester, size: _wide);
    expect(find.text(_en.authPromoTop5), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel(_en.authPromoDebate));
    expect(find.text(_en.authPromoDebate), findsOneWidget);
    expect(find.text(_en.authPromoTop5), findsNothing);

    await _tap(tester, find.byTooltip(_en.authPromoPause));
    expect(find.byTooltip(_en.authPromoPlay), findsOneWidget);
  });

  testWidgets('Tab reaches the form before the promo', (tester) async {
    await _pump(tester, size: _wide);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    final focused = tester.getRect(
        find.byWidget(FocusManager.instance.primaryFocus!.context!.widget));
    expect(focused.left,
        greaterThanOrEqualTo(tester.getRect(find.byType(LoginPromo)).right));
  });

  testWidgets('sign-in says what is missing', (tester) async {
    await _pump(tester);
    await _tap(tester, _submit);

    expect(find.text(_en.authEmailRequired), findsOneWidget);
    expect(find.text(_en.authPasswordRequired), findsOneWidget);
  });

  testWidgets('a refused sign-in is explained on the page', (tester) async {
    when(() => repo.login(any())).thenAnswer((_) async =>
        model.Login(message: 'wrong', feature: 'login', status: 400));
    await _pump(tester, repo: repo);
    await tester.enterText(_email, 'fan@example.com');
    await tester.enterText(_password, 'secret1');
    await _tap(tester, _submit);

    expect(find.text(_en.authErrorInvalidCredentials), findsOneWidget);
    expect(find.text('fan@example.com'), findsOneWidget);
  });

  testWidgets('signing up asks for the account, then the username',
      (tester) async {
    registerAnswers(
        model.Login(message: 'no', feature: 'register', status: 400));
    await _pump(tester, repo: repo);
    await _tap(tester, _switch);
    expect(find.text(_en.onboardingStepCounter(1, 2)), findsOneWidget);

    // Not before the first step is right.
    await tester.enterText(_email, 'fan@example.com');
    await tester.enterText(_password, 'short');
    await _tap(tester, _submit);
    expect(find.text(_en.authPasswordTooShort), findsOneWidget);
    expect(_username, findsNothing);

    await tester.enterText(_password, 'secret1');
    await _tap(tester, _submit);
    expect(find.text(_en.onboardingStepCounter(2, 2)), findsOneWidget);
    verifyNever(() => repo.register(any()));

    await tester.enterText(_username, 'noir_fan');
    await _tap(tester, _submit);
    final sent = verify(() => repo.register(captureAny())).captured.single
        as RegisterEntity;
    expect(
      (sent.username, sent.email, sent.password),
      ('noir_fan', 'fan@example.com', 'secret1'),
    );
  });

  testWidgets('Back keeps what was typed', (tester) async {
    await _pump(tester);
    await _toUsername(tester);
    await _tap(tester, find.text(_en.createBack));

    expect(find.text(' fan@example.com '), findsOneWidget);
    expect(find.text(_en.onboardingStepCounter(1, 2)), findsOneWidget);
  });

  testWidgets('a taken username is said at the username', (tester) async {
    registerAnswers(model.Login(
      message: 'A user with that username already exists.',
      feature: 'register',
      status: 400,
      field: 'username',
    ));
    await _pump(tester, repo: repo);
    await _toUsername(tester);
    await tester.enterText(_username, 'noir_fan');
    await _tap(tester, _submit);

    expect(find.text(_en.authUsernameTaken), findsOneWidget);
    await tester.enterText(_username, 'noir_fan2');
    await tester.pumpAndSettle();
    expect(find.text(_en.authUsernameTaken), findsNothing);
  });

  testWidgets('a taken email goes back to the email', (tester) async {
    registerAnswers(model.Login(
      message: 'An account with this email already exists.',
      feature: 'register',
      status: 400,
      field: 'email',
    ));
    await _pump(tester, repo: repo);
    await _toUsername(tester);
    await tester.enterText(_username, 'noir_fan');
    await _tap(tester, _submit);

    expect(_email, findsOneWidget);
    expect(find.text(_en.authEmailTaken), findsOneWidget);
  });

  test('LoginRepo tells which field the server refused', () async {
    final answer = await http.runWithClient(
      () => LoginRepo().register(const RegisterEntity(
          username: 'a', email: 'a@example.com', password: 'secret1')),
      () => MockClient((_) async => http.Response(
          '{"message":{"username":["Taken."]},"feature":"register","status":400}',
          400)),
    );
    expect((answer.field, answer.message), ('username', 'Taken.'));
  });

  testWidgets('the bee shuts its eyes for the password', (tester) async {
    await _pump(tester);
    expect(_eyes(tester), BeeEyes.open);

    await _tap(tester, _password);
    expect(_eyes(tester), BeeEyes.shut);

    await _tap(tester, find.byTooltip(_en.authShowPassword));
    await _tap(tester, _password);
    expect(_eyes(tester), BeeEyes.peek);

    await _tap(tester, _email);
    expect(_eyes(tester), BeeEyes.open);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in const [_small, _wide]) {
      testWidgets(
          'fits ${size.width.round()} px in ${locale.languageCode}, '
          'with the keyboard open', (tester) async {
        await _pump(tester, locale: locale, size: size, keyboard: 260);
        await _toUsername(tester);

        expect(_username, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
