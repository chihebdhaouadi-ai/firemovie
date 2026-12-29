import 'package:film_wise_mobile/core/widgets/avatar_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the letter reads on pale and on dark grounds', (tester) async {
    for (final ground in const [
      Color(0xFFF1EFEA),
      Color(0xFF1C1C1A),
      Color(0xFFA9C6B1),
      Color(0xFF41604B),
    ]) {
      await tester.pumpWidget(MaterialApp(
        home: AvatarFrame(
          size: 40,
          avatarUrl: null,
          initial: 'C',
          backgroundColor: ground,
          ringWidth: 0,
          animate: false,
        ),
      ));
      final letter = tester.widget<Text>(find.text('C')).style!.color!;
      final a = letter.computeLuminance(), b = ground.computeLuminance();
      final contrast = ((a > b ? a : b) + .05) / ((a > b ? b : a) + .05);
      expect(contrast, greaterThan(4.5), reason: '$ground');
    }
  });
}
