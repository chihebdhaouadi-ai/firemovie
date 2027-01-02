import 'dart:convert';

import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/data/login_repo.dart';
import 'package:film_wise_mobile/account/data/password_reset_repo.dart';
import 'package:film_wise_mobile/account/views/pages/forgot_password.dart';
import 'package:film_wise_mobile/account/views/pages/login.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _email = find.byKey(const ValueKey('auth-email'));
final _code = find.byKey(const ValueKey('auth-code'));
final _password = find.byKey(const ValueKey('auth-password'));
final _submit = find.byKey(const ValueKey('auth-submit'));
final _again = find.byKey(const ValueKey('auth-code-again'));

final _everywhere =
    TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

/// A server that sent 123456, with what it was asked.
class _Server {
  _Server({this.sending = 200, this.offline = false});

  final int sending;
  final bool offline;
  final asked = <(String, Map<String, dynamic>)>[];

  PasswordResetRepo get repository =>
      PasswordResetRepo(client: ApiClient(httpClient: MockClient(_answer)));

  Future<http.Response> _answer(http.Request request) async {
    if (offline) throw http.ClientException('no network');
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    asked.add((request.url.path, body));
    http.Response json(Map<String, Object> answer, [int status = 200]) =>
        http.Response(jsonEncode(answer), status,
            headers: const {'content-type': 'application/json'});
    return switch (request.url.path.split('/').last) {
      'reset' => switch (sending) {
          200 => json({'resend_in': 60, 'valid_minutes': 15}),
          404 => http.Response('<h1>Not Found</h1>', 404),
          429 => json({'code': 'throttled', 'detail': 'x'}, 429),
          _ => json({'code': 'reset_not_configured', 'detail': 'x'}, sending),
        },
      'check' => body['code'] == '123456'
          ? json({'ticket': 'the-ticket'})
          : json({'code': 'bad_code', 'detail': 'x'}, 400),
      _ => json({'token': 'the-token'}),
    };
  }
}

/// Opens the page from another one, and keeps what it answers.
Future<List<String?>> _open(
  WidgetTester tester,
  _Server server, {
  String email = '',
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double text = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final answers = <String?>[];
  await tester.pumpWidget(MaterialApp(
    locale: locale,
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async => answers.add(
          await Navigator.of(context).push<String>(MaterialPageRoute(
            builder: (_) =>
                ForgotPassword(email: email, repository: server.repository),
          )),
        ),
        child: const Text('open'),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return answers;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  // Not until everything settles: a clock counts down for a minute.
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _typeCode(WidgetTester tester, String code) async {
  await tester.enterText(_code, code);
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() => BrandMotion.enabled = false);

  testWidgets('email, code, new password: signed in', variant: _everywhere,
      (tester) async {
    final server = _Server();
    final answers = await _open(tester, server, email: 'fan@example.com');
    expect(find.text('fan@example.com'), findsOneWidget);

    await _tap(tester, _submit);
    expect(find.text(_en.authCodeTitle), findsOneWidget);
    expect(find.text(_en.authCodeBody('fan@example.com')), findsOneWidget);
    // Ready to type in.
    expect(tester.widget<TextField>(_code).focusNode!.hasFocus, isTrue);

    // Goes on by itself with the sixth digit.
    await _typeCode(tester, '123456');
    expect(find.text(_en.authNewPasswordTitle), findsOneWidget);

    await tester.enterText(_password, 'short');
    await _tap(tester, _submit);
    expect(find.text(_en.authPasswordTooShort), findsOneWidget);

    await tester.enterText(_password, 'long enough');
    await _tap(tester, _submit);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(answers, ['the-token']);
    expect(server.asked.map((ask) => ask.$2), [
      {'email': 'fan@example.com', 'language': 'en'},
      {'email': 'fan@example.com', 'code': '123456'},
      {'ticket': 'the-ticket', 'password': 'long enough'},
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wrong code is said, and typed again from the start',
      variant: _everywhere, (tester) async {
    await _open(tester, _Server(), email: 'fan@example.com');
    await _tap(tester, _submit);
    await _typeCode(tester, '000000');
    expect(find.text(_en.authCodeWrong), findsOneWidget);
    expect(tester.widget<TextField>(_code).controller!.text, isEmpty);
    await _typeCode(tester, '1');
    expect(find.text(_en.authCodeWrong), findsNothing);
    await _typeCode(tester, '123456');
    expect(find.text(_en.authNewPasswordTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('codes are taken however they are pasted or typed',
      (tester) async {
    for (final written in ['123 456', 'Code: 123456.', '١٢٣٤٥٦']) {
      final server = _Server();
      await _open(tester, server, email: 'fan@example.com');
      await _tap(tester, _submit);
      await _typeCode(tester, written);
      expect(server.asked.last.$2['code'], '123456', reason: written);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('another code can be asked for after a minute', (tester) async {
    final server = _Server();
    await _open(tester, server, email: 'fan@example.com');
    await _tap(tester, _submit);
    expect(find.textContaining(RegExp(r'code in \d+s')), findsOneWidget);
    await _tap(tester, _again);
    expect(server.asked, hasLength(1));

    await tester.pump(const Duration(seconds: 61));
    for (var i = 0; i < 61; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text(_en.authCodeAgain), findsOneWidget);
    await _tap(tester, _again);
    expect(server.asked, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Back goes to the email, then away', (tester) async {
    final answers = await _open(tester, _Server(), email: 'fan@example.com');
    await _tap(tester, _submit);
    await _tap(tester, find.text(_en.createBack));
    expect(find.text(_en.authForgotTitle), findsOneWidget);
    await _tap(tester, find.text(_en.createBack));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(answers, [null]);
  });

  for (final (server, message) in [
    (_Server(sending: 503), _en.authResetUnavailable),
    // The app is newer than the server.
    (_Server(sending: 404), _en.authResetUnavailable),
    (_Server(sending: 429), _en.authResetTooMany),
    (_Server(offline: true), _en.authErrorNetwork),
  ]) {
    testWidgets('says why it cannot: ${server.sending} ${server.offline}',
        (tester) async {
      await _open(tester, server, email: 'fan@example.com');
      await _tap(tester, _submit);
      expect(find.text(message), findsOneWidget);
      expect(_code, findsNothing);
    });
  }

  testWidgets('sign-in leads there and brings the email along',
      variant: _everywhere, (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(
        create: (_) => LoginBLoc(LoginRepo()),
        child: const Login(),
      ),
    ));
    await tester.pumpAndSettle();
    if (find.byKey(const ValueKey('welcome-sign-in')).evaluate().isNotEmpty) {
      await _tap(tester, find.byKey(const ValueKey('welcome-sign-in')));
    }
    await tester.enterText(_email, 'fan@example.com');
    await _tap(tester, find.byKey(const ValueKey('auth-forgot')));
    await tester.pumpAndSettle();
    expect(find.text(_en.authForgotBody), findsOneWidget);
    expect(find.text('fan@example.com'), findsOneWidget);
  });

  for (final (size, text, locale) in [
    (const Size(320, 568), 1.0, 'de'),
    (const Size(390, 844), 1.6, 'ru'),
    (const Size(320, 568), 1.4, 'ar'),
    (const Size(1280, 800), 1.0, 'fr'),
  ]) {
    testWidgets('fits ${size.width} in $locale at $text', variant: _everywhere,
        (tester) async {
      await _open(tester, _Server(),
          email: 'somebody.with.a.long.name@example.com',
          size: size,
          text: text,
          locale: Locale(locale));
      await _tap(tester, _submit);
      await _typeCode(tester, '123456');
      expect(_password, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
