import 'package:flutter/material.dart';

import 'app_address.dart';

/// One open page: its route, and its address when it has one.
class PageEntry {
  PageEntry(this.route, this.address) : id = '$_session-${_next++}';

  /// Ids are saved in the browser's history, which outlives a reload, so
  /// they must not repeat between loads.
  static final String _session =
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  static int _next = 0;

  final Route<dynamic> route;
  final String? address;
  final String id;
}

/// Follows one navigator: the pages open on top of its first one, and
/// whether a dialog or sheet is over them.
class PageStack extends NavigatorObserver {
  PageStack({required this.onChanged});

  /// Called whenever [entries] changed. May run while a frame is building.
  final VoidCallback onChanged;

  final List<PageEntry> _entries = [];
  final List<Route<dynamic>> _popups = [];

  List<PageEntry> get entries => List.unmodifiable(_entries);

  bool get hasPopup => _popups.isNotEmpty;

  /// Forgets everything, for when the navigator itself went away (it does
  /// not report its routes then).
  void clear() {
    _entries.clear();
    _popups.clear();
  }

  static bool _isBase(Route<dynamic> route, Route<dynamic>? previous) {
    final name = route.settings.name;
    return previous == null || name == AppAddress.home || name == '/home';
  }

  /// The route's own name when it is an address, else what the page says.
  /// Building the page's widget only creates its description; nothing is
  /// mounted by it.
  String? _addressOf(Route<dynamic> route) {
    final name = route.settings.name;
    if (name != null && name.startsWith('/')) return name;
    final context = navigator?.context;
    if (route is! MaterialPageRoute || context == null) return null;
    try {
      final page = route.builder(context);
      return page is AddressedPage ? (page as AddressedPage).address : null;
    } catch (_) {
      return null;
    }
  }

  void _add(Route<dynamic> route, Route<dynamic>? previous) {
    if (route is PageRoute) {
      if (_isBase(route, previous)) return;
      _entries.add(PageEntry(route, _addressOf(route)));
      onChanged();
    } else if (route is PopupRoute) {
      _popups.add(route);
    }
  }

  void _remove(Route<dynamic> route) {
    _popups.remove(route);
    final before = _entries.length;
    _entries.removeWhere((entry) => entry.route == route);
    if (_entries.length != before) onChanged();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route, previousRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = _entries.indexWhere((entry) => entry.route == oldRoute);
    if (oldRoute != null) _remove(oldRoute);
    if (newRoute is! PageRoute) return;
    if (_isBase(newRoute, oldRoute)) return;
    final entry = PageEntry(newRoute, _addressOf(newRoute));
    if (index < 0) {
      _entries.add(entry);
    } else {
      _entries.insert(index, entry);
    }
    onChanged();
  }
}
