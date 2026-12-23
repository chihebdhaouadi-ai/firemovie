import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/blocs/login_event.dart';
import 'package:film_wise_mobile/account/blocs/login_state.dart';
import 'package:film_wise_mobile/account/data/google_auth.dart';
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

class _FakeGoogle implements GoogleAuth {
  _FakeGoogle({this.token = 'id-token', this.error, this.web = false});

  final String? token;
  final Object? error;
  final bool web;
  final tokens = StreamController<String>.broadcast();

  @override
  bool get isAvailable => true;
  @override
  bool get usesGoogleButton => web;
  @override
  Future<void> prepare() async {}
  @override
  Stream<String> get webTokens => tokens.stream;
  @override
  Future<String?> signIn() async => error == null ? token : throw error!;
}

const _needsPassword = model.GoogleLogin(errorCode: 'google_password_required');
const _wrongPassword = model.GoogleLogin(errorCode: 'google_wrong_password');

final _isSignedInAsNew = isA<LoginSucceeded>()
    .having((s) => s.token, 'token', 'session')
    .having((s) => s.isNewAccount, 'isNewAccount', true);

Matcher _failedWith(LoginErrorKind kind) =>
    isA<LoginFailed>().having((s) => s.kind, 'kind', kind);

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  void answer(model.GoogleLogin login, {String? password}) =>
      when(() => repo.google('id-token', password: password))
          .thenAnswer((_) async => login);

  group('LoginBLoc', () {
    blocTest<LoginBLoc, LoginState>(
      'exchanges the Google token for a session',
      setUp: () =>
          answer(const model.GoogleLogin(token: 'session', isNewAccount: true)),
      build: () => LoginBLoc(repo, google: _FakeGoogle()),
      act: (bloc) => bloc.add(const GoogleSignInRequested()),
      expect: () => [isA<LoginInProgress>(), _isSignedInAsNew],
    );

    blocTest<LoginBLoc, LoginState>(
      'closing the account chooser is not an error',
      build: () => LoginBLoc(repo, google: _FakeGoogle(token: null)),
      act: (bloc) => bloc.add(const GoogleSignInRequested()),
      expect: () => [isA<LoginInProgress>(), isA<LoginIdle>()],
    );

    blocTest<LoginBLoc, LoginState>(
      'a Google failure is reported',
      build: () => LoginBLoc(repo, google: _FakeGoogle(error: StateError('x'))),
      act: (bloc) => bloc.add(const GoogleSignInRequested()),
      expect: () =>
          [isA<LoginInProgress>(), _failedWith(LoginErrorKind.google)],
    );

    blocTest<LoginBLoc, LoginState>(
      'an unreachable server is reported as a network error',
      setUp: () => when(() => repo.google('id-token'))
          .thenThrow(http.ClientException('down')),
      build: () => LoginBLoc(repo, google: _FakeGoogle()),
      act: (bloc) => bloc.add(const GoogleSignInRequested()),
      expect: () =>
          [isA<LoginInProgress>(), _failedWith(LoginErrorKind.network)],
    );

    final web = _FakeGoogle(web: true);
    blocTest<LoginBLoc, LoginState>(
      'signs in with tokens from the web button',
      setUp: () =>
          answer(const model.GoogleLogin(token: 'session', isNewAccount: true)),
      build: () => LoginBLoc(repo, google: web),
      act: (_) => web.tokens.add('id-token'),
      expect: () => [isA<LoginInProgress>(), _isSignedInAsNew],
    );
  });

  test('LoginRepo posts the token and reads the answer', () async {
    late http.Request sent;
    final login = await http.runWithClient(
      () => LoginRepo().google('id-token', password: 'pw'),
      () => MockClient((request) async {
        sent = request;
        return http.Response('{"token":"session","is_new":true}', 200);
      }),
    );

    expect(sent.url.path, '/api/account/google');
    expect(sent.bodyFields, {'id_token': 'id-token', 'password': 'pw'});
    expect((login.token, login.isNewAccount), ('session', true));
  });

  Future<void> pumpLogin(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LoginBLoc>(
          create: (_) => LoginBLoc(repo, google: _FakeGoogle()),
          child: const Login(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('an email with an account asks for its password, again if wrong',
      (tester) async {
    answer(_needsPassword);
    answer(_wrongPassword, password: 'nope');
    await pumpLogin(tester);

    await tap(tester, 'Continue with Google');
    expect(find.text('Connect Google'), findsOneWidget);

    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'nope');
    await tap(tester, 'Connect');

    expect(find.text('Wrong password. Please try again.'), findsOneWidget);
    await tap(tester, 'Cancel');
    expect(find.byType(AlertDialog), findsNothing);
    verify(() => repo.google('id-token', password: 'nope')).called(1);
    expect(tester.takeException(), isNull);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small screen in ${locale.languageCode}',
        (tester) async {
      answer(_needsPassword);
      await pumpLogin(tester, locale: locale);
      final l10n = await AppLocalizations.delegate.load(locale);

      await tap(tester, l10n.authContinueWithGoogle);

      expect(find.text(l10n.authConnectGoogleTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
