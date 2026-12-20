import 'package:film_wise_mobile/core/widgets/game_button.dart';
import 'package:film_wise_mobile/core/widgets/sage_nav_bar/sage_nav_bar.dart';
import 'package:film_wise_mobile/core/widgets/sage_nav_bar/sage_nav_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shared controls must expose a tap action to screen readers, not only a
/// label: VoiceOver and TalkBack activate a control through that action.
void main() {
  SageNavEntry entry(String label, VoidCallback onTap) => SageNavEntry(
        item: SageNavItem(icon: Icons.home_outlined, label: label),
        semanticsLabel: label,
        onTap: onTap,
      );

  testWidgets('every nav tab is a button a screen reader can activate',
      (tester) async {
    final handle = tester.ensureSemantics();
    final tapped = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        bottomNavigationBar: SageNavBar(
          leading: [
            entry('Home', () => tapped.add('Home')),
            entry('Explore', () => tapped.add('Explore')),
          ],
          trailing: [
            entry('Search', () => tapped.add('Search')),
            entry('Profile', () => tapped.add('Profile')),
          ],
          centerSemanticsLabel: 'Sage',
          closeLabel: 'Close',
          centerActions: [
            SageQuickAction(label: 'New', icon: Icons.add, onTap: () {})
          ],
        ),
      ),
    ));
    await tester.pumpAndSettle();

    for (final label in ['Home', 'Explore', 'Search', 'Profile', 'Sage']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasTapAction: true,
          // Nav bars announce selection state; these tabs are not selected.
          hasSelectedState: label != 'Sage',
          hasExpandedState: label == 'Sage',
        ),
        reason: '$label must be an activatable button',
      );
    }

    // Activating through the accessibility tree runs the tab's callback.
    tester.semantics.tap(find.semantics.byLabel('Explore'));
    await tester.pumpAndSettle();
    expect(tapped, ['Explore']);
    handle.dispose();
  });

  testWidgets('GameButton is a button, disabled when it has no callback',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          GameButton(label: 'Play', onPressed: () {}),
          const GameButton(label: 'Locked', onPressed: null),
        ]),
      ),
    ));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Play')),
      matchesSemantics(
        label: 'Play',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Locked')),
      matchesSemantics(
        label: 'Locked',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    // 44 pt minimum touch target.
    expect(tester.getSize(find.byType(GameButton).first).height,
        greaterThanOrEqualTo(44));
    handle.dispose();
  });
}
