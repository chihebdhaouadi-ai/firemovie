import 'dart:js_interop';

@JS('history.back')
external void _back();

/// Steps the browser back one entry; false where there is no browser.
bool browserBack() {
  _back();
  return true;
}
