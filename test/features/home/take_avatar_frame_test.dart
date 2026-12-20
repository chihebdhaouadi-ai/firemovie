import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/avatar_frame.dart';
import 'package:film_wise_mobile/features/home/views/widgets/take_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  testWidgets('an author with a frame wears it, in the same space',
      (tester) async {
    await _pump(
      tester,
      const TakeAvatar(name: 'ana', size: 40, frame: 'gotham'),
    );

    final frame = tester.widget<AvatarFrame>(find.byType(AvatarFrame));
    expect(frame.frame, 'gotham');
    // Still: feeds show many avatars at once.
    expect(frame.animate, isFalse);
    // The photo shrinks so the frame art fits the avatar's usual space.
    expect(frame.size, 30);
    expect(tester.getSize(find.byType(TakeAvatar)), const Size(40, 40));
  });

  testWidgets('without a frame it stays the plain avatar', (tester) async {
    await _pump(tester, const TakeAvatar(name: 'ana', size: 40));

    expect(find.byType(AvatarFrame), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });
}
