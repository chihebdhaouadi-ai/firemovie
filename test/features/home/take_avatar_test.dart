import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/take_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  testWidgets('an author has a plain avatar that fills its space',
      (tester) async {
    await _pump(tester, const TakeAvatar(name: 'ana', size: 40));

    expect(find.byType(Lottie), findsNothing);
    expect(find.text('A'), findsOneWidget);
    expect(tester.getSize(find.byType(TakeAvatar)), const Size(40, 40));
  });
}
