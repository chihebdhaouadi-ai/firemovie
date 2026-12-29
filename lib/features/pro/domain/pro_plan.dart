/// BFilm's plans. The prices mirror the ones in Paddle, which is what charges.
library;

enum ProPlanId { free, pro }

class ProPlan {
  const ProPlan(this.id, {this.monthlyCents = 0, this.yearlyCents = 0});

  final ProPlanId id;

  /// US cents, before any sales tax.
  final int monthlyCents;
  final int yearlyCents;

  bool get isFree => monthlyCents == 0;

  static const free = ProPlan(ProPlanId.free);
  static const pro =
      ProPlan(ProPlanId.pro, monthlyCents: 299, yearlyCents: 2499);

  static const all = [free, pro];
}
