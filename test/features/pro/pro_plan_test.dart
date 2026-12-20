import 'package:film_wise_mobile/features/pro/domain/pro_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PricingFormula', () {
    test('Free includes nothing priced, so it costs nothing', () {
      expect(PricingFormula.rawCents(ProPlan.free.allowance), 0);
      expect(ProPlan.free.monthlyCents, 0);
      expect(ProPlan.free.isFree, isTrue);
    });

    test('Critic sums to exactly \$4.99', () {
      // 0.99 + 0.75 + 1.00 + 0.60 + 0.45 + 1.20
      expect(PricingFormula.rawCents(ProPlan.critic.allowance), 499);
      expect(ProPlan.critic.monthlyCents, 499);
    });

    test('Auteur sums to \$9.79 and rounds up to \$9.99', () {
      // 0.99 + 2.25 + 2.20 + 1.00 + 0.95 + 2.40
      expect(PricingFormula.rawCents(ProPlan.auteur.allowance), 979);
      expect(ProPlan.auteur.monthlyCents, 999);
    });

    test('a year costs ten months', () {
      expect(ProPlan.critic.yearlyCents, 4990);
      expect(ProPlan.auteur.yearlyCents, 9990);
    });

    test('any priced extra lands on the next \$…99', () {
      const adFreeOnly = PlanAllowance(
        adFree: true,
        wordsPerTake: 500,
        reviewsPerMonth: 10,
        hostedChallenges: 0,
        friends: 50,
        level: PlanLevel.basic,
      );
      expect(PricingFormula.monthlyCents(adFreeOnly), 99);

      const oneChallenge = PlanAllowance(
        adFree: false,
        wordsPerTake: 500,
        reviewsPerMonth: 10,
        hostedChallenges: 1,
        friends: 50,
        level: PlanLevel.basic,
      );
      expect(PricingFormula.rawCents(oneChallenge), 20);
      expect(PricingFormula.monthlyCents(oneChallenge), 99);
    });

    test('allowances under the free amounts never lower the price', () {
      const below = PlanAllowance(
        adFree: false,
        wordsPerTake: 100,
        reviewsPerMonth: 0,
        hostedChallenges: 0,
        friends: 10,
        level: PlanLevel.basic,
      );
      expect(PricingFormula.rawCents(below), 0);
    });

    test('plans are listed cheapest first', () {
      final prices = ProPlan.all.map((p) => p.monthlyCents).toList();
      expect(prices, [0, 499, 999]);
    });
  });
}
