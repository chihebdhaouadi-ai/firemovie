import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:film_wise_mobile/features/home/views/widgets/filmsage_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('notification tap works when animations are disabled',
      (tester) async {
    var opened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: FilmsageHeader(
              progress: 0,
              tabBarVerticalPadding: 0,
              notificationCount: 0,
              onOpenNotifications: () => opened = true,
              notificationsLabel: 'Notifications',
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(BootstrapIcons.bell));
    await tester.pump();

    expect(opened, isTrue);
  });
}
