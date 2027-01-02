import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

import 'picture_support.dart'
    if (dart.library.js_interop) 'picture_support_web.dart';

/// Hands a picture to other apps, or to the person's own folder.
class PictureSharer {
  const PictureSharer();

  static const _name = 'bfilm-popcorn.png';

  /// The system can pass pictures on. Some browsers on computers cannot.
  bool get canShare => pictureSupport.canShare;

  /// There is a folder to save it to. On an iPhone the share sheet does that.
  bool get canSave => pictureSupport.canSave;

  XFile _file(Uint8List picture) =>
      XFile.fromData(picture, mimeType: 'image/png', name: _name);

  /// [from] is the button, where a tablet's share sheet points.
  Future<void> share(Uint8List picture, String text, {Rect? from}) =>
      SharePlus.instance.share(ShareParams(
        files: [_file(picture)],
        fileNameOverrides: const [_name],
        text: text,
        sharePositionOrigin: from,
      ));

  Future<void> save(Uint8List picture) => _file(picture).saveTo(_name);
}
