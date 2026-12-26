import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/profile/data/profile_models.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/account_settings.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Profiles extends ProfileRepository {
  _Profiles({this.hasPassword = true});

  bool hasPassword;
  String email = 'ana@example.com';
  String name = 'ana';

  /// Thrown at the next change.
  String? refuse;
  final sent = <String>[];

  void _answer(String what) {
    if (refuse case final code?) {
      refuse = null;
      throw ServerFailure(code, 'no');
    }
    sent.add(what);
  }

  @override
  Future<({String email, bool hasPassword})> fetchAccount() async =>
      (email: email, hasPassword: hasPassword);

  @override
  Future<void> saveName(String name) async {
    _answer('name $name');
    this.name = name;
  }

  @override
  Future<void> saveBio(String bio) async => _answer('bio $bio');

  @override
  Future<void> saveEmail(String email, {required String password}) async {
    _answer('email $email $password');
    this.email = email;
  }

  @override
  Future<String> savePassword(String next, {String current = ''}) async {
    _answer('password $current>$next');
    hasPassword = true;
    return 'fresh';
  }
}

UserProfile _profile(String name) =>
    UserProfile(id: 1, username: name, watched: 0, watchlist: 0, reviews: 0);

void main() {
  final tokens = <String>[];

  Future<void> pump(WidgetTester tester, _Profiles profiles,
      {Size size = const Size(520, 1200),
      Locale locale = const Locale('en')}) async {
    tokens.clear();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: AccountSettings(
            profile: _profile('ana'),
            repository: profiles,
            onPhoto: () async => _profile('ana'),
            onCover: () async => null,
            onChanged: () async => _profile(profiles.name),
            onToken: (token) async => tokens.add(token),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder row(String name) => find.byKey(Key('account-$name'));
  Finder field(String name) => find.byKey(Key('account-field-$name'));
  Future<void> open(WidgetTester tester, String name) async {
    await tester.tap(row(name));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('account-save')));
    await tester.pumpAndSettle();
  }

  testWidgets('a new name is checked, sent and shown', (tester) async {
    final profiles = _Profiles();
    await pump(tester, profiles);
    await open(tester, 'name');
    await tester.enterText(field('value'), 'two words');
    await save(tester);
    expect(find.text(_en.settingsNameRules), findsOneWidget);
    expect(profiles.sent, isEmpty);

    profiles.refuse = 'username_taken';
    await tester.enterText(field('value'), 'bo');
    await save(tester);
    expect(find.text(_en.settingsNameTaken), findsOneWidget);

    await tester.enterText(field('value'), 'ana_films');
    await save(tester);
    expect(profiles.sent, ['name ana_films']);
    expect(field('value'), findsNothing);
    expect(find.text(_en.settingsSaved), findsOneWidget);
  });

  testWidgets('the email asks for the current password', (tester) async {
    final profiles = _Profiles();
    await pump(tester, profiles);
    expect(find.text('ana@example.com'), findsOneWidget);
    await open(tester, 'email');
    await tester.enterText(field('value'), 'new@example.com');
    await save(tester);
    expect(find.text(_en.authPasswordRequired), findsOneWidget);
    profiles.refuse = 'wrong_password';
    await tester.enterText(field('current'), 'guess');
    await save(tester);
    expect(find.text(_en.settingsWrongPassword), findsOneWidget);
    // Nothing typed is lost.
    expect(find.text('new@example.com'), findsOneWidget);
    await tester.enterText(field('current'), 'secret');
    await save(tester);
    expect(profiles.sent, ['email new@example.com secret']);
  });

  testWidgets('a new password goes on with the new token', (tester) async {
    final profiles = _Profiles();
    await pump(tester, profiles);
    await open(tester, 'password');
    for (final name in ['current', 'value']) {
      expect(tester.widget<TextField>(field(name)).obscureText, isTrue);
    }
    await tester.enterText(field('current'), 'old-pass');
    await tester.enterText(field('value'), 'short');
    await save(tester);
    expect(find.text(_en.authPasswordTooShort), findsOneWidget);
    await tester.enterText(field('value'), 'new-pass');
    await save(tester);
    expect(profiles.sent, ['password old-pass>new-pass']);
    expect(tokens, ['fresh']);
  });

  testWidgets('people from Google set a password before their email',
      (tester) async {
    final profiles = _Profiles(hasPassword: false);
    await pump(tester, profiles);
    expect(find.text(_en.settingsSetPassword), findsOneWidget);
    await open(tester, 'email');
    expect(find.text(_en.settingsPasswordFirst), findsOneWidget);
    expect(field('value'), findsNothing);
    await open(tester, 'password');
    expect(field('current'), findsNothing);
    await tester.enterText(field('value'), 'new-pass');
    await save(tester);
    expect(profiles.sent, ['password >new-pass']);
    await open(tester, 'email');
    expect(field('current'), findsOneWidget);
  });

  testWidgets('one row is open at a time, and pictures save themselves',
      (tester) async {
    await pump(tester, _Profiles());
    await open(tester, 'bio');
    await open(tester, 'name');
    expect(field('value'), findsOneWidget);
    await open(tester, 'photo');
    expect(field('value'), findsNothing);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone in $locale', (tester) async {
      await pump(tester, _Profiles(),
          size: const Size(320, 900), locale: locale);
      for (final name in ['name', 'bio', 'email', 'password']) {
        await open(tester, name);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
