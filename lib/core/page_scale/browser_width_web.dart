import 'package:web/web.dart' as web;

/// Width of the browser window. Zooming the page does not change it.
double? browserWidth() {
  final width = web.window.outerWidth.toDouble();
  return width > 0 ? width : null;
}
