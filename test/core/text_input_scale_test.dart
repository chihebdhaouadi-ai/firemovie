import 'package:film_wise_mobile/core/page_scale/text_input_scale.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const codec = JSONMethodCodec();

  ByteData place(Matrix4 transform) => codec.encodeMethodCall(MethodCall(
        'TextInput.setEditableSizeAndTransform',
        {'width': 400.0, 'height': 24.0, 'transform': transform.storage},
      ));

  Map<dynamic, dynamic> read(ByteData message) =>
      codec.decodeMethodCall(message).arguments as Map;

  test('a field is put where the scaled page draws it', () {
    final sent = scaleTextInputMessage(
        place(Matrix4.translationValues(1500, 600, 0)), .8)!;
    final transform = Matrix4.fromList([
      for (final value in read(sent)['transform'] as List)
        (value as num).toDouble(),
    ]);

    final corner = MatrixUtils.transformPoint(transform, Offset.zero);
    expect(corner.dx, closeTo(1200, .001));
    expect(corner.dy, closeTo(480, .001));
    // Its far end too: the size is scaled with the place.
    final end = MatrixUtils.transformPoint(transform, const Offset(400, 24));
    expect(end.dx, closeTo(1520, .001));
    expect(end.dy, closeTo(499.2, .001));
    expect(read(sent)['width'], 400);
  });

  test('nothing else changes', () {
    final moved = place(Matrix4.translationValues(10, 10, 0));
    expect(scaleTextInputMessage(moved, 1), same(moved));

    final other = codec.encodeMethodCall(const MethodCall('TextInput.show'));
    expect(scaleTextInputMessage(other, .8), same(other));
  });
}
