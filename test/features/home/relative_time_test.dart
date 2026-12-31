import 'package:film_wise_mobile/features/home/views/widgets/take_summary_card.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('past a week the day itself is said', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (found) {
        context = found;
        return const SizedBox();
      }),
    ));
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    String at(DateTime day) => relativeTakeTime(context, day);
    expect(at(now.subtract(const Duration(days: 7, hours: 1))),
        l10n.reviewTimeDays(7));
    final past = now.subtract(const Duration(days: 9));
    expect(at(past), isNot(l10n.reviewTimeDays(9)));
    expect(at(past), contains('${past.day}'));
    expect(at(DateTime(now.year - 2, 6, 30, 12)), 'Jun 30, ${now.year - 2}');
  });
}
