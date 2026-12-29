import 'package:film_wise_mobile/features/pro/domain/pro_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Free costs nothing; Pro is \$2.99 a month or \$24.99 a year', () {
    expect(ProPlan.all, [ProPlan.free, ProPlan.pro]);
    expect(ProPlan.free.isFree, isTrue);
    expect(ProPlan.free.yearlyCents, 0);
    expect(ProPlan.pro.monthlyCents, 299);
    expect(ProPlan.pro.yearlyCents, 2499);
  });
}
