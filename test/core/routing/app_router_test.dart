import 'package:film_wise_mobile/core/routing/app_address.dart';
import 'package:film_wise_mobile/core/routing/app_router.dart';
import 'package:film_wise_mobile/core/routing/linked_pages.dart';
import 'package:film_wise_mobile/core/routing/page_stack.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/articles/data/article.dart';
import 'package:film_wise_mobile/features/articles/data/article_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/take_actions.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart'
    show ServerFailure;
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// The browser's address bar and history, as the engine talks to it.
class _Browser {
  _Browser(this.tester, this.start) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method != 'routeInformationUpdated') return null;
        final args = call.arguments as Map;
        final entry = ('${args['uri']}', args['state'] as Object?);
        if (args['replace'] == true && _entries.isNotEmpty) {
          _entries[_at] = entry;
        } else {
          _entries
            ..removeRange(_entries.isEmpty ? 0 : _at + 1, _entries.length)
            ..add(entry);
          _at = _entries.length - 1;
        }
        return null;
      },
    );
  }

  final WidgetTester tester;
  final String start;
  final List<(String, Object?)> _entries = [];
  int _at = 0;
  late PageTrailProvider provider;

  String get address => _entries[_at].$1;
  List<String> get history => [for (final (uri, _) in _entries) uri];

  void _go(int by) {
    _at += by;
    final (uri, state) = _entries[_at];
    provider.didPushRouteInformation(
      RouteInformation(uri: Uri.parse(uri), state: state),
    );
  }

  /// What `history.back()` does for the app: it answers a moment later.
  bool stepBack() {
    Future<void>.microtask(() => _go(-1));
    return true;
  }

  Future<void> back() async {
    _go(-1);
    await settle(tester);
  }

  Future<void> forward() async {
    _go(1);
    await settle(tester);
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A stand-in page with an address, a field that keeps its text, and a
/// button that opens another page.
class _Page extends StatelessWidget implements AddressedPage {
  const _Page(this.address);

  @override
  final String? address;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('page $address')),
        body: TextField(key: ValueKey('field $address')),
      );
}

class _NoArticles implements ArticleRepository {
  const _NoArticles();

  @override
  Future<List<LatestArticle>> fetchLatest() async => const [];
}

class _App {
  _App(this.browser, this.router);

  final _Browser browser;
  final AppRouter router;

  /// Where pages open: the centre column when the window is wide.
  NavigatorState get pages =>
      tester.stateList<NavigatorState>(find.byType(Navigator)).last;

  WidgetTester get tester => browser.tester;

  Future<void> open(String? address) async {
    pages.push(MaterialPageRoute<void>(builder: (_) => _Page(address)));
    await settle(tester);
  }
}

class _OtherShell implements PageHost {
  @override
  String get rootAddress => AppAddress.home;

  @override
  final PageStack pages = PageStack(onChanged: () {});

  @override
  NavigatorState? get navigator => null;

  @override
  void openRoot(String address) {}
}

bool _signedIn = true;

Future<_App> _start(
  WidgetTester tester, {
  String at = '/',
  bool signedIn = true,
  bool guestsRead = false,
  Size size = const Size(1280, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _signedIn = signedIn;
  final browser = _Browser(tester, at);
  tester.platformDispatcher.defaultRouteNameTestValue = at;
  addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  final bloc = HomeBloc(
    repository: FakeHomeRepository(),
    gateway: FakePointsGateway(),
  )..add(const HomeStarted());
  addTearDown(bloc.close);

  final router = AppRouter(
    navigatorKey: GlobalKey<NavigatorState>(),
    isSignedIn: () => _signedIn,
    goBack: browser.stepBack,
    guestsRead: guestsRead,
    pageFor: (uri) => pageForAddress(uri) == null ? null : _Page(uri.path),
    onGenerateRoute: (settings) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => settings.name == AppAddress.login
          ? const Scaffold(body: Text('sign in here'))
          : const HomeScreen(articles: _NoArticles()),
    ),
  );
  final provider = browser.provider = PageTrailProvider(router: router);
  await tester.pumpWidget(BlocProvider.value(
    value: bloc,
    child: MaterialApp.router(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: RouterConfig<PageTrail>(
        routerDelegate: router,
        routeInformationParser: const PageTrailParser(),
        routeInformationProvider: provider,
        backButtonDispatcher: RootBackButtonDispatcher(),
      ),
    ),
  ));
  await settle(tester);
  return _App(browser, router);
}

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  testWidgets(
      'opening a page shows its address; Back returns to the one '
      'before with what was typed', (tester) async {
    final app = await _start(tester);
    expect(app.browser.address, '/');

    await app.open('/search');
    await tester.enterText(find.byKey(const ValueKey('field /search')), 'heat');
    await app.open('/film/tt0113277');
    expect(app.browser.address, '/film/tt0113277');

    await app.browser.back();
    expect(app.browser.address, '/search');
    expect(find.text('page /film/tt0113277'), findsNothing);
    expect(find.text('heat'), findsOneWidget);

    await app.browser.back();
    expect(app.browser.address, '/');
    expect(find.text('page /search'), findsNothing);
  });

  testWidgets('Forward opens the page again', (tester) async {
    final app = await _start(tester);
    await app.open('/take/132');
    await app.browser.back();
    expect(find.text('page /take/132'), findsNothing);
    await app.browser.forward();
    expect(find.text('page /take/132'), findsOneWidget);
    expect(app.browser.address, '/take/132');
  });

  testWidgets('closing a page in the app is a step back, not a new entry',
      (tester) async {
    final app = await _start(tester);
    await app.open('/list/5');
    app.pages.pop();
    await settle(tester);
    expect(app.browser.address, '/');
    await app.open('/user/9');
    expect(app.browser.history, ['/', '/user/9']);
  });

  testWidgets('a page without an address still takes one Back to leave',
      (tester) async {
    final app = await _start(tester);
    await app.open('/profile');
    await app.open(null);
    expect(app.browser.address, '/profile');
    expect(app.browser.history, ['/', '/profile', '/profile']);
    await app.browser.back();
    expect(find.text('page null'), findsNothing);
    expect(find.text('page /profile'), findsOneWidget);
  });

  testWidgets('tabs have addresses, and Back switches between them',
      (tester) async {
    final app = await _start(tester);
    await tester.tap(find.text(_en.homeCollectionsTitle));
    await settle(tester);
    expect(app.browser.address, '/collections');
    await app.browser.back();
    expect(app.browser.address, '/');
    expect(find.byType(ExplorePage), findsOneWidget);
    await app.browser.forward();
    expect(app.browser.address, '/collections');
    // Explore is the front page of a wide window; choosing the page one came
    // from is a step back, not a new step.
    await tester.tap(find.text(_en.homeTabExplore));
    await settle(tester);
    expect(app.browser.address, '/');
  });

  testWidgets('Back closes an open dialog before leaving the page',
      (tester) async {
    final app = await _start(tester);
    await app.open('/film/tt1');
    showDialog<void>(
      context: tester.element(find.text('page /film/tt1')),
      builder: (_) => const AlertDialog(title: Text('dialog')),
    ).ignore();
    await settle(tester);
    await app.browser.back();
    expect(find.text('dialog'), findsNothing);
    expect(find.text('page /film/tt1'), findsOneWidget);
    expect(app.browser.address, '/film/tt1');
    await app.browser.back();
    expect(app.browser.address, '/');
  });

  testWidgets('a draft that asks to stay keeps its page and address',
      (tester) async {
    final app = await _start(tester);
    app.pages
        .push(MaterialPageRoute<void>(
          builder: (_) => const PopScope(canPop: false, child: _Page('/draft')),
        ))
        .ignore();
    await settle(tester);
    await app.browser.back();
    expect(find.text('page /draft'), findsOneWidget);
    expect(app.browser.history.length, 2);
  });

  testWidgets('loading an address opens its page over Home', (tester) async {
    final app = await _start(tester, at: '/film/tt0110912');
    expect(find.text('page /film/tt0110912'), findsOneWidget);
    expect(app.browser.history, ['/film/tt0110912']);
    // The page's own back arrow leads into the app.
    app.pages.pop();
    await settle(tester);
    expect(app.browser.address, '/');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('loading a tab opens that tab; nonsense opens Home',
      (tester) async {
    final app = await _start(tester, at: '/collections');
    expect(app.browser.address, '/collections');
    await tester.pumpWidget(const SizedBox());
    // Old Explore links still work: it is the front page at every width.
    final wide = await _start(tester, at: '/explore');
    expect(wide.browser.address, '/');
    expect(find.byType(ExplorePage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    final phone =
        await _start(tester, at: '/explore', size: const Size(390, 844));
    expect(phone.browser.address, '/');
    expect(find.byType(ExplorePage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    final other = await _start(tester, at: '/nothing/here');
    expect(other.browser.address, '/');
  });

  testWidgets('a signed-out visitor signs in, then lands on the link',
      (tester) async {
    final app = await _start(tester, at: '/take/132', signedIn: false);
    expect(find.text('sign in here'), findsOneWidget);
    expect(app.browser.address, '/login');
    _signedIn = true;
    app.router.navigatorKey.currentState!.pop();
    await settle(tester);
    expect(find.text('page /take/132'), findsOneWidget);
    // Going back never shows the sign-in page.
    expect(app.browser.history, ['/take/132']);
  });

  testWidgets('where guests may read, a link opens without signing in',
      (tester) async {
    final app = await _start(tester,
        at: '/take/132', signedIn: false, guestsRead: true);
    expect(find.text('sign in here'), findsNothing);
    expect(find.text('page /take/132'), findsOneWidget);
    expect(app.browser.history, ['/take/132']);
  });

  testWidgets('pages about an account still ask first', (tester) async {
    final app =
        await _start(tester, at: '/user/59', signedIn: false, guestsRead: true);
    expect(find.text('sign in here'), findsOneWidget);
    _signedIn = true;
    app.router.navigatorKey.currentState!.pop();
    await settle(tester);
    expect(find.text('page /user/59'), findsOneWidget);
  });

  testWidgets('a guest starts on Home where guests may read', (tester) async {
    final app = await _start(tester, signedIn: false, guestsRead: true);
    expect(find.text('sign in here'), findsNothing);
    expect(app.browser.address, '/');
  });

  testWidgets('closing sign-in forgets the link', (tester) async {
    final app = await _start(tester, at: '/take/132', signedIn: false);
    app.router.navigatorKey.currentState!.pop();
    await settle(tester);
    expect(app.browser.address, '/');
    _signedIn = true;
    app.router.changed();
    await settle(tester);
    expect(find.text('page /take/132'), findsNothing);
  });

  testWidgets('resizing across the layouts keeps the page and the address',
      (tester) async {
    final app = await _start(tester);
    await app.open('/user/59');
    for (final size in const [Size(600, 900), Size(1280, 800)]) {
      tester.view.physicalSize = size;
      await settle(tester);
      expect(find.text('page /user/59'), findsOneWidget, reason: '$size');
      expect(app.browser.history, ['/', '/user/59'], reason: '$size');
    }
    await app.browser.back();
    expect(find.text('page /user/59'), findsNothing);
    expect(app.browser.address, '/');
  });

  testWidgets('phone-width windows get addresses and Back too', (tester) async {
    final app = await _start(tester, size: const Size(390, 844));
    await app.open('/film/tt1');
    expect(app.browser.address, '/film/tt1');
    await app.browser.back();
    expect(find.text('page /film/tt1'), findsNothing);
  });

  testWidgets('Android\'s back button closes the page on phones',
      (tester) async {
    final app = await _start(tester, size: const Size(390, 844));
    await app.open('/film/tt1');
    expect(await app.router.popRoute(), isTrue);
    await settle(tester);
    expect(find.text('page /film/tt1'), findsNothing);
    expect(await app.router.popRoute(), isFalse);
  });

  testWidgets('a shell that comes and goes does not lose the open page',
      (tester) async {
    final app = await _start(tester);
    await app.open('/film/tt1');
    final passing = _OtherShell();
    app.router.attach(passing);
    app.router.detach(passing);
    await settle(tester);
    expect(app.browser.address, '/film/tt1');
    expect(app.browser.history, ['/', '/film/tt1']);
  });

  test('addresses lead to the right pages', () {
    String? addressAt(String path) {
      final page = pageForAddress(Uri.parse(path));
      return page is AddressedPage ? (page as AddressedPage).address : null;
    }

    for (final address in [
      AppAddress.search,
      AppAddress.challenges,
      AppAddress.notifications,
      AppAddress.profile,
      AppAddress.film('tt0110912'),
      AppAddress.take(132),
      AppAddress.list(5),
      AppAddress.challenge('c12'),
      AppAddress.person('nm0000233'),
      AppAddress.user(59),
    ]) {
      expect(addressAt(address), address);
    }
    for (final bad in [
      '/film/../x',
      '/film/heat',
      '/take/abc',
      '/x',
      '/a/b/c'
    ]) {
      expect(pageForAddress(Uri.parse(bad)), isNull, reason: bad);
    }
  });

  testWidgets('a linked page tells a missing page from a server problem',
      (tester) async {
    Future<void> show(Object error, List<int> tries) async {
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LinkedPage<String>(
          address: '/take/1',
          load: () async {
            tries.add(1);
            if (tries.length > 1) return 'loaded';
            throw error;
          },
          builder: Text.new,
        ),
      ));
      await tester.pump();
      await tester.pump();
    }

    await show(const ServerFailure('not_found', 'No Take'), []);
    expect(find.text(_en.linkGone), findsOneWidget);
    expect(find.text(_en.homeSectionErrorRetry), findsNothing);

    await show(const ServerFailure('server', 'Down'), []);
    expect(find.text(_en.linkGone), findsNothing);
    await tester.tap(find.text(_en.homeSectionErrorRetry));
    await tester.pump();
    await tester.pump();
    expect(find.text('loaded'), findsOneWidget);
  });

  test('a copied take link opens the take in the web app', () {
    const take = Take(
      id: 132,
      authorId: 1,
      authorName: 'a',
      isMine: false,
      reaction: null,
      body: 'b',
      votes: {},
      myVotes: {},
      commentCount: 0,
      isMostHelpful: false,
    );
    expect(takeShareLink(take), endsWith('/take/132'));
    expect(takeShareLink(take), isNot(contains('/t/')));
  });
}
