import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/page_change.dart';
import 'app_address.dart';
import 'browser_back.dart';
import 'page_stack.dart';

/// The pages open at one point in the browser's history: the shell page
/// first, then the ones on top of it. A null address is a page without one
/// (settings, a chat): Back can return to it while it is still open, but it
/// can't be opened again from the history.
@immutable
class PageTrail {
  const PageTrail(this.addresses, {this.ids = const [], this.index = 0});

  /// A trail for an address typed or followed from outside.
  factory PageTrail.of(Uri uri) {
    final path = uri.path.length > 1 && uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    if (path.isEmpty || path == '/home') return const PageTrail(['/']);
    return PageTrail(
      AppAddress.roots.contains(path) ? [path] : [AppAddress.home, path],
    );
  }

  final List<String?> addresses;

  /// Which open pages these are, to tell two visits to one address apart.
  /// Empty for a trail that came from outside.
  final List<String> ids;

  /// Position in the browser's history since the app loaded.
  final int index;

  String get root => addresses.first ?? AppAddress.home;

  /// What the address bar shows: the top page that has an address.
  String get location => addresses.lastWhere((address) => address != null)!;

  bool sameAs(PageTrail other) => listEquals(ids, other.ids);

  PageTrail at(int index) => PageTrail(addresses, ids: ids, index: index);

  Object toState() => {'pages': addresses, 'ids': ids, 'index': index};

  static PageTrail? fromState(Object? state) {
    if (state is! Map) return null;
    final pages = state['pages'];
    final ids = state['ids'];
    final index = state['index'];
    if (pages is! List || ids is! List || pages.isEmpty) return null;
    if (pages.length != ids.length) return null;
    return PageTrail(
      [for (final page in pages) page is String ? page : null],
      ids: [for (final id in ids) '$id'],
      index: index is num ? index.toInt() : 0,
    );
  }
}

/// The shell that shows the root pages and holds the others (HomeScreen).
abstract interface class PageHost {
  /// The shell page on screen, one of [AppAddress.roots].
  String get rootAddress;
  void openRoot(String address);

  /// Pages open inside the shell on wide windows; empty when they open over
  /// the whole window instead.
  PageStack get pages;

  /// Where a page opens now.
  NavigatorState? get navigator;
}

/// Lets the shell find the router. Absent in tests that pump a screen alone.
class AppRouterScope extends InheritedWidget {
  const AppRouterScope({super.key, required this.router, required super.child});

  final AppRouter router;

  static AppRouter? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppRouterScope>()?.router;

  @override
  bool updateShouldNotify(AppRouterScope oldWidget) =>
      router != oldWidget.router;
}

/// Keeps the open pages and the browser's history the same thing.
///
/// Pages are opened and closed with [Navigator] as everywhere in Flutter;
/// this watches them and records each step, so Back and Forward retrace
/// them. Going back closes pages (a page still open keeps its scroll and
/// input); going forward, or loading an address, opens them from
/// [pageFor]. Off the web it only does what the plain root navigator did.
class AppRouter extends RouterDelegate<PageTrail> with ChangeNotifier {
  AppRouter({
    required this.navigatorKey,
    required this.isSignedIn,
    required this.onGenerateRoute,
    required this.pageFor,
    this.goBack = browserBack,
    this.guestsRead = false,
  });

  /// Lets people without an account in: the app opens on what they came for
  /// instead of on sign-in, which only pages that need it ask for.
  final bool guestsRead;

  final GlobalKey<NavigatorState> navigatorKey;
  final bool Function() isSignedIn;
  final RouteFactory onGenerateRoute;

  /// The page at an address; null when there is none.
  final Widget? Function(Uri address) pageFor;

  /// Steps the browser back; replaced in tests.
  final bool Function() goBack;

  late final PageStack _rootPages = PageStack(onChanged: changed);

  /// The newest shell last. There are two for a moment when one replaces
  /// the other.
  final List<PageHost> _hosts = [];
  PageHost? get _host => _hosts.lastOrNull;

  /// Asked for but not open yet: the shell is starting, or the visitor has
  /// to sign in first.
  PageTrail? _pending;

  PageTrail? _recorded;
  final Map<int, PageTrail> _history = {};
  bool _replace = true;
  bool _busy = false;
  bool _scheduled = false;

  /// The browser is stepping back to match a page closed in the app.
  bool _steppingBack = false;

  /// True once while the next report should add a history entry.
  bool takeNewEntry() {
    final add = !_replace;
    _replace = true;
    return add;
  }

  /// Whether the browser's current entry is about to change by itself.
  bool get steppingBack => _steppingBack;

  // --- What the shell tells us -------------------------------------------

  void attach(PageHost host) {
    _hosts.add(host);
    changed();
  }

  /// Switches the shell to one of its own pages; false without a shell.
  bool openRoot(String address) {
    final host = _host;
    if (host == null) return false;
    // Pages over the whole window (phones) would hide it.
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
    host.openRoot(address);
    return true;
  }

  /// The address of the page on top; null when it has none.
  String? get top => _live.addresses.last;

  /// Whether [root] is on show, or a page over it without an address of its
  /// own, such as a chat over the Inbox.
  bool isAt(String root) {
    final pages = _live.addresses;
    return pages.first == root && pages.skip(1).every((page) => page == null);
  }

  /// Where the shell opens a page now: beside its panel on wide windows, over
  /// the whole window on phones. Null without a shell.
  NavigatorState? get pages => _host?.navigator;

  void detach(PageHost host) {
    _hosts.remove(host);
  }

  /// Something opened, closed or switched: record it after this frame, so
  /// one action that does several of these is one step in the history.
  void changed() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _scheduled = false;
        _record();
      })
      ..scheduleFrame();
  }

  /// The window crossed into the other layout, whose pages live in another
  /// navigator: takes note of the open ones before it happens, and opens
  /// them again after.
  void layoutChanging() {
    final host = _host;
    if (host == null || _busy) return;
    final open = [...host.pages.entries, ..._addressedRootPages];
    host.pages.clear();
    if (open.isEmpty) return;
    _busy = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final entry in open) {
        if (entry.route.isActive && entry.route.navigator != null) {
          entry.route.navigator!.removeRoute(entry.route);
        }
      }
      // A composer or other full-window page stays on top, untouched.
      if (_rootPages.entries.isEmpty || host.pages.navigator != null) {
        _open([for (final entry in open) entry.address]);
      }
      await WidgetsBinding.instance.endOfFrame;
      _busy = false;
      _save(_live, newEntry: false);
    });
  }

  Iterable<PageEntry> get _addressedRootPages => _rootPages.entries.where(
        (entry) =>
            entry.address != null &&
            !AppAddress.passing.contains(entry.address),
      );

  // --- App to browser ----------------------------------------------------

  PageTrail get _live {
    final host = _host;
    final root = host?.rootAddress ?? AppAddress.home;
    final entries = [...?host?.pages.entries, ..._rootPages.entries];
    return PageTrail(
      [root, for (final entry in entries) entry.address],
      ids: [root, for (final entry in entries) entry.id],
    );
  }

  bool _mayOpen(PageTrail trail) =>
      isSignedIn() ||
      (guestsRead &&
          !trail.addresses
              .any((page) => page != null && AppAddress.needsAccount(page)));

  /// Sign-in first, or straight to the pages.
  String get _firstRoute {
    final pending = _pending;
    final open =
        isSignedIn() || (guestsRead && (pending == null || _mayOpen(pending)));
    return open ? AppAddress.home : AppAddress.login;
  }

  static bool _isPassing(PageTrail trail) =>
      trail.addresses.any(AppAddress.passing.contains);

  void _record() {
    if (_busy) return;
    if (_pending != null) {
      if (_mayOpen(_pending!) && _host != null && !_isPassing(_live)) {
        final target = _pending!;
        _pending = null;
        unawaited(_follow(target));
        return;
      }
      // Closed sign-in without signing in: they chose to look around.
      if (_recorded != null && _isPassing(_recorded!) && !_isPassing(_live)) {
        _pending = null;
      }
    }
    final live = _live;
    final recorded = _recorded;
    if (recorded == null) {
      _save(live, newEntry: false);
      return;
    }
    if (live.sameAs(recorded)) return;
    final previous = _history[recorded.index - 1];
    if (previous != null && previous.sameAs(live)) {
      // Closed what was opened last: that is one step back, not a new step.
      _recorded = previous;
      _steppingBack = goBack();
      return;
    }
    // Nobody should land on the sign-in page by going back.
    _save(live, newEntry: !_isPassing(recorded));
  }

  void _save(PageTrail trail, {required bool newEntry}) {
    final index = (_recorded?.index ?? 0) + (newEntry ? 1 : 0);
    final saved = trail.at(index);
    _history
      ..removeWhere((i, _) => i > index)
      ..[index] = saved;
    _recorded = saved;
    _replace = !newEntry;
    notifyListeners();
  }

  // --- Browser to app ----------------------------------------------------

  @override
  PageTrail? get currentConfiguration => _recorded;

  @override
  Future<void> setInitialRoutePath(PageTrail configuration) {
    if (configuration.addresses.length > 1 ||
        configuration.root != AppAddress.home) {
      if (!_isPassing(configuration)) _pending = configuration;
    }
    return SynchronousFuture(null);
  }

  @override
  Future<void> setNewRoutePath(PageTrail configuration) {
    if (_steppingBack) {
      _steppingBack = false;
      return SynchronousFuture(null);
    }
    unawaited(_follow(configuration));
    return SynchronousFuture(null);
  }

  /// Makes the open pages match [target], which the browser already shows.
  Future<void> _follow(PageTrail target) async {
    if (_busy) return;
    _busy = true;
    BrowserStep.running = true;
    final recorded = _recorded;
    try {
      // The history entry we are on now.
      _recorded = target;
      if (!_history.containsKey(target.index) ||
          !_history[target.index]!.sameAs(target)) {
        // From before a reload: its neighbours are unknown.
        _history
          ..clear()
          ..[target.index] = target;
      }

      // Back answers an open dialog or sheet first.
      final host = _host;
      if (await _closePopup()) {
        _busy = false;
        _save(_live, newEntry: recorded != null);
        return;
      }

      final entries = [...?host?.pages.entries, ..._rootPages.entries];
      final live = _live;
      var shared = 0;
      if (live.root == target.root) {
        shared = 1;
        while (shared < live.ids.length &&
            shared < target.ids.length &&
            live.ids[shared] == target.ids[shared]) {
          shared++;
        }
      }

      for (var i = entries.length - 1;
          i >= (shared == 0 ? 0 : shared - 1);
          i--) {
        if (!await _close(entries[i].route)) {
          // A draft asked to stay: keep it, and its place in the history.
          _busy = false;
          _save(_live, newEntry: recorded != null);
          return;
        }
      }
      if (shared == 0) {
        host?.openRoot(target.root);
        await WidgetsBinding.instance.endOfFrame;
        shared = 1;
      }
      _open(target.addresses.skip(shared));
      await WidgetsBinding.instance.endOfFrame;
      _busy = false;
      _save(_live, newEntry: false);
    } finally {
      _busy = false;
      BrowserStep.running = false;
    }
  }

  Future<bool> _closePopup() async {
    for (final stack in [_rootPages, _host?.pages]) {
      if (stack != null && stack.hasPopup) {
        await stack.navigator?.maybePop();
        await WidgetsBinding.instance.endOfFrame;
        return true;
      }
    }
    return false;
  }

  /// Closes [route]; false when it wants to stay open.
  Future<bool> _close(Route<dynamic> route) async {
    final navigator = route.navigator;
    if (navigator == null || !route.isActive) return true;
    if (!route.isCurrent) {
      navigator.removeRoute(route);
      return true;
    }
    await navigator.maybePop();
    await WidgetsBinding.instance.endOfFrame;
    return !route.isActive;
  }

  /// Opens the page at each address, stopping at the first that can't be.
  void _open(Iterable<String?> addresses) {
    final navigator = _host?.navigator;
    for (final address in addresses) {
      if (address == null || navigator == null) return;
      final page = pageFor(Uri.parse(address));
      if (page == null) return;
      unawaited(navigator.push<void>(
        MaterialPageRoute<void>(builder: (_) => page),
      ));
    }
  }

  // --- The root navigator ------------------------------------------------

  /// Android's back button, as the plain root navigator handled it.
  @override
  Future<bool> popRoute() =>
      navigatorKey.currentState?.maybePop() ?? SynchronousFuture(false);

  @override
  Widget build(BuildContext context) => AppRouterScope(
        router: this,
        child: Navigator(
          key: navigatorKey,
          observers: [_rootPages],
          initialRoute: _firstRoute,
          onGenerateRoute: onGenerateRoute,
        ),
      );
}

/// Turns addresses and saved history entries into trails and back.
class PageTrailParser extends RouteInformationParser<PageTrail> {
  const PageTrailParser();

  @override
  Future<PageTrail> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(PageTrail.fromState(routeInformation.state) ??
          PageTrail.of(routeInformation.uri));

  @override
  RouteInformation restoreRouteInformation(PageTrail configuration) =>
      RouteInformation(
        uri: Uri.parse(configuration.location),
        state: configuration.toState(),
      );
}

/// Reports to the browser exactly when [router] says: a new history entry
/// for a new step, otherwise the current entry is updated.
class PageTrailProvider extends PlatformRouteInformationProvider {
  PageTrailProvider({required this.router})
      : super(
          initialRouteInformation: RouteInformation(
            uri: Uri.parse(
                WidgetsBinding.instance.platformDispatcher.defaultRouteName),
          ),
        );

  final AppRouter router;

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    if (router.steppingBack) return;
    super.routerReportsNewRouteInformation(
      routeInformation,
      type: router.takeNewEntry()
          ? RouteInformationReportingType.navigate
          : RouteInformationReportingType.neglect,
    );
  }
}
