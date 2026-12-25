import 'dart:convert';

import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/captcha/captcha.dart';
import 'package:film_wise_mobile/account/data/auth_entity.dart';
import 'package:film_wise_mobile/account/data/login_model.dart' as model;
import 'package:film_wise_mobile/account/data/login_repo.dart';
import 'package:film_wise_mobile/account/views/pages/login.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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
final _frame = find.byKey(const ValueKey('captcha-frame'));

/// Stands in for `web/captcha.html`, which only a browser can run.
class _Page {
  late Map<String, String> query;
  late ValueChanged<String> _onMessage;
  int loads = 0;
  Key? _key;

  late final captcha = Captcha(
    siteKey: '1x00000000000000000000AA',
    frame: ({required key, required query, required onMessage}) {
      if (key != _key) loads++;
      _key = key;
      this.query = query;
      _onMessage = onMessage;
      return SizedBox(key: key);
    },
  );

  void say(String type, [Map<String, Object> extra = const {}]) =>
      _onMessage(jsonEncode({'captcha': type, ...extra}));
  void solve(String token) => say('token', {'token': token});
}

Future<void> _pump(WidgetTester tester, LoginRepo repo, _Page page) async {
  tester.view.physicalSize = const Size(320, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<LoginBLoc>(
      create: (_) => LoginBLoc(repo, captcha: page.captcha),
      child: const Login(),
    ),
  ));
  await tester.pumpAndSettle();
}

/// The button's circle turns while waiting, so nothing settles then.
Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.ensureVisible(_submit);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(_submit);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(_email, 'fan@example.com');
  await tester.enterText(_password, 'secret1');
  await _tapSubmit(tester);
}

model.Login _refused(String code) =>
    model.Login(message: 'no', feature: 'login', status: 400, errorCode: code);

void main() {
  setUpAll(() {
    registerFallbackValue(const LoginEntity(email: '', password: ''));
    registerFallbackValue(
        const RegisterEntity(username: '', email: '', password: ''));
  });

  late _MockRepo repo;
  late _Page page;
  final sent = <String?>[];

  void loginAnswers(model.Login answer) =>
      when(() => repo.login(any(), captcha: any(named: 'captcha')))
          .thenAnswer((call) async {
        sent.add(call.namedArguments[#captcha] as String?);
        return answer;
      });

  setUp(() {
    sent.clear();
    repo = _MockRepo();
    page = _Page();
  });

  testWidgets('sign-in sends the token, and a new check follows a refusal',
      (tester) async {
    loginAnswers(_refused(''));
    await _pump(tester, repo, page);
    expect(page.query, containsPair('action', 'login'));
    expect(page.query, containsPair('key', '1x00000000000000000000AA'));
    expect(page.query, containsPair('lang', 'en'));

    page.solve('one');
    await _signIn(tester);
    expect(sent, ['one']);
    expect(find.text(_en.authErrorInvalidCredentials), findsOneWidget);
    expect(page.loads, 2);

    page.solve('two');
    await _tapSubmit(tester);
    expect(sent, ['one', 'two']);
  });

  testWidgets('sign-up sends a token solved for signing up', (tester) async {
    when(() => repo.register(any(), captcha: any(named: 'captcha')))
        .thenAnswer((call) async {
      sent.add(call.namedArguments[#captcha] as String?);
      return _refused('');
    });
    await _pump(tester, repo, page);
    page.solve('for signing in');

    await tester.ensureVisible(_switch);
    await tester.tap(_switch);
    await tester.pumpAndSettle();
    expect(page.query, containsPair('action', 'register'));
    page.solve('for signing up');

    await tester.enterText(_email, 'fan@example.com');
    await tester.enterText(_password, 'secret1');
    await _tapSubmit(tester);
    await tester.enterText(_username, 'filmfan');
    await _tapSubmit(tester);
    expect(sent, ['for signing up']);
  });

  testWidgets('a tap before the check is done waits for it', (tester) async {
    loginAnswers(_refused(''));
    await _pump(tester, repo, page);
    await _signIn(tester);
    expect(sent, isEmpty);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    page.solve('late');
    await tester.pumpAndSettle();
    expect(sent, ['late']);
  });

  testWidgets('the box appears only when a person is asked, and waits for them',
      (tester) async {
    loginAnswers(_refused(''));
    await _pump(tester, repo, page);
    expect(tester.getSize(_frame).height, 1);
    expect(find.text(_en.authCaptchaPrompt), findsNothing);

    await _signIn(tester);
    page.say('interactive', {'height': 65});
    await tester.pump(const Duration(minutes: 1));
    expect(tester.getSize(_frame).height, 65);
    expect(find.text(_en.authCaptchaPrompt), findsOneWidget);
    expect(find.text(_en.authErrorCaptcha), findsNothing);
    expect(page.loads, 1);

    page.solve('ticked');
    await tester.pumpAndSettle();
    expect(sent, ['ticked']);
    expect(find.text(_en.authCaptchaPrompt), findsNothing);
  });

  testWidgets('a blocked check says so, and the next tap tries again',
      (tester) async {
    loginAnswers(_refused(''));
    await _pump(tester, repo, page);
    page.say('error', {'code': 'blocked'});
    await _signIn(tester);
    page.say('error', {'code': 'blocked'});
    await tester.pumpAndSettle();
    expect(find.text(_en.authErrorCaptcha), findsOneWidget);
    expect(sent, isEmpty);
    expect(page.loads, 2);

    await _tapSubmit(tester);
    expect(page.loads, 3);
    page.solve('better');
    await tester.pumpAndSettle();
    expect(sent, ['better']);
  });

  testWidgets('a check that never answers gives up', (tester) async {
    await _pump(tester, repo, page);
    await _signIn(tester);
    await tester.pump(const Duration(seconds: 21));
    await tester.pumpAndSettle();
    expect(find.text(_en.authErrorCaptcha), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a captcha the server refuses is not called a wrong password',
      (tester) async {
    loginAnswers(_refused('captcha_failed'));
    await _pump(tester, repo, page);
    page.solve('old');
    await _signIn(tester);
    expect(find.text(_en.authErrorCaptcha), findsOneWidget);
    expect(find.text(_en.authErrorInvalidCredentials), findsNothing);
    expect(page.loads, 2);
  });

  test('an expired token and messages of an earlier page are not used',
      () async {
    final captcha = page.captcha..start(CaptchaAction.login);
    final first = captcha.round;
    captcha.hear(first, '{"captcha":"token","token":"old"}');
    captcha.hear(first, '{"captcha":"expired"}');
    captcha.hear(first, 'not json');
    captcha.renew();
    final token = captcha.take();
    captcha.hear(first, '{"captcha":"token","token":"earlier page"}');
    captcha.hear(captcha.round, '{"captcha":"token","token":"new"}');
    expect(await token, 'new');
    captcha.dispose();
  });

  test('without a site key there is no captcha', () {
    expect(Captcha.fromEnvironment(), isNull);
  });

  test('the token goes in the body, and only when there is one', () async {
    final bodies = <Map<String, String>>[];
    final client = MockClient((request) async {
      bodies.add(request.bodyFields);
      return http.Response(
          '{"message":"m","status":400,"code":"captcha_failed"}', 400);
    });
    const entity = LoginEntity(email: 'fan@example.com', password: 'secret1');
    final answer = await http.runWithClient(() async {
      await LoginRepo().login(entity);
      return LoginRepo().login(entity, captcha: 'solved');
    }, () => client);
    expect(bodies.first.containsKey('captcha_token'), isFalse);
    expect(bodies.last['captcha_token'], 'solved');
    expect(answer.errorCode, 'captcha_failed');
  });
}
