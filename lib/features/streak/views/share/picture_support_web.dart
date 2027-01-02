import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// What a browser can do with a picture: all of them save it, and most can
/// pass it on.
final pictureSupport = (canShare: _canShare(), canSave: true);

bool _canShare() {
  final navigator = web.window.navigator;
  if (!navigator.has('canShare')) return false;
  try {
    final file = web.File([Uint8List(1).toJS].toJS, 'popcorn.png',
        web.FilePropertyBag(type: 'image/png'));
    return navigator.canShare(web.ShareData(files: [file].toJS));
  } catch (_) {
    return false;
  }
}
