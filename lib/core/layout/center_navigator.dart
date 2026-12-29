import 'package:flutter/widgets.dart';

/// Points widgets outside the centre column (the right rail, the side nav)
/// at the centre column's navigator on wide windows, so the pages they open
/// land between the side nav and the rail instead of covering the window.
///
/// Widgets inside the centre column don't need it: their nearest navigator
/// already is the centre one.
class CenterNavigatorScope extends InheritedWidget {
  const CenterNavigatorScope({
    super.key,
    required this.navigatorKey,
    required super.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;

  /// The navigator to open a page with: the centre column's on wide windows,
  /// else the nearest one.
  static NavigatorState of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CenterNavigatorScope>();
    return scope?.navigatorKey.currentState ?? Navigator.of(context);
  }

  @override
  bool updateShouldNotify(CenterNavigatorScope oldWidget) =>
      navigatorKey != oldWidget.navigatorKey;
}
