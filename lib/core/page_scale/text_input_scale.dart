import 'dart:ui' as ui;

import 'package:flutter/services.dart';

const _codec = JSONMethodCodec();

/// [message], to the text input channel, with the field's place moved to where
/// it is drawn on a page shown at [scale].
///
/// While someone types, the browser holds a hidden input over the field. The
/// framework places it in the scaled app's units and the browser reads them as
/// its own, so without this the input lands elsewhere, often outside the
/// window, and the browser scrolls the whole app to reach it.
ByteData? scaleTextInputMessage(ByteData? message, double scale) {
  if (message == null || scale == 1) return message;
  final call = _codec.decodeMethodCall(message);
  if (call.method != 'TextInput.setEditableSizeAndTransform') return message;
  final arguments =
      Map<String, dynamic>.of((call.arguments as Map).cast<String, dynamic>());
  // A 4 x 4 matrix, column by column: the first two rows are across and down.
  final transform = [
    for (final value in arguments['transform'] as List) (value as num) * 1.0,
  ];
  for (var i = 0; i < transform.length; i++) {
    if (i % 4 < 2) transform[i] *= scale;
  }
  arguments['transform'] = transform;
  return _codec.encodeMethodCall(MethodCall(call.method, arguments));
}

/// Passes everything on to [_inner], correcting where text fields are.
class PageScaleMessenger implements BinaryMessenger {
  const PageScaleMessenger(this._inner, this._scale);

  final BinaryMessenger _inner;
  final double Function() _scale;

  @override
  Future<ByteData?>? send(String channel, ByteData? message) => _inner.send(
        channel,
        channel == SystemChannels.textInput.name
            ? scaleTextInputMessage(message, _scale())
            : message,
      );

  @override
  void setMessageHandler(String channel, MessageHandler? handler) =>
      _inner.setMessageHandler(channel, handler);

  @override
  // ignore: deprecated_member_use
  Future<void> handlePlatformMessage(String channel, ByteData? data,
          ui.PlatformMessageResponseCallback? callback) =>
      // ignore: deprecated_member_use
      _inner.handlePlatformMessage(channel, data, callback);
}
