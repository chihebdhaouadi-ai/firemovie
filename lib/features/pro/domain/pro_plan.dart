/// FilmSage plans and the public formula that prices them.
///
/// Every price comes from [PricingFormula]: each thing that costs money to
/// run has a weight, a plan's monthly price is the weighted sum of what it
/// includes, rounded up to the next $…99. Money is kept in US cents.
library;

/// How deep a plan goes for film data, search and support: 0, 1 or 2.
enum PlanLevel { basic, deep, archive }

enum ProPlanId { free, critic, auteur }

/// What a plan (or a person's usage) includes. The formula prices this.
class PlanAllowance {
  const PlanAllowance({
    required this.adFree,
    required this.wordsPerTake,
    required this.reviewsPerMonth,
    required this.hostedChallenges,
    required this.friends,
    required this.level,
  });

  final bool adFree;
  final int wordsPerTake;
  final int reviewsPerMonth;

  /// Challenges you can host each month. Everyone can join every challenge.
  final int hostedChallenges;
  final int friends;

  /// One level for film data, search and support together.
  final PlanLevel level;
}

/// P = 0.99A + 0.30W + 0.02R + 0.20C + 0.10F + 0.40L, rounded up to $…99.
///
/// A: 1 if ad-free. W: thousand words per take above 500. R: reviews a
/// month above 10. C: challenges hosted a month. F: hundreds of friends
/// above 50. L: film data + search + support levels, 0 to 2 each.
abstract final class PricingFormula {
  static const freeWords = 500;
  static const freeReviews = 10;
  static const freeFriends = 50;

  /// The unrounded sum, in cents.
  static int rawCents(PlanAllowance a) {
    final words = (a.wordsPerTake - freeWords).clamp(0, 1 << 30);
    final reviews = (a.reviewsPerMonth - freeReviews).clamp(0, 1 << 30);
    final friends = (a.friends - freeFriends).clamp(0, 1 << 30);
    final levels = a.level.index * 3; // data + search + support
    return (a.adFree ? 99 : 0) +
        _ceilDiv(30 * words, 1000) +
        2 * reviews +
        20 * a.hostedChallenges +
        _ceilDiv(10 * friends, 100) +
        40 * levels;
  }

  /// The monthly price in cents: the sum rounded up to the next $…99.
  static int monthlyCents(PlanAllowance a) {
    final raw = rawCents(a);
    if (raw <= 0) return 0;
    return _ceilDiv(raw - 99, 100) * 100 + 99;
  }

  static int _ceilDiv(int a, int b) => a <= 0 ? 0 : (a + b - 1) ~/ b;
}

class ProPlan {
  const ProPlan(this.id, this.allowance);

  final ProPlanId id;
  final PlanAllowance allowance;

  int get monthlyCents => PricingFormula.monthlyCents(allowance);

  /// A year costs ten months: two months free.
  int get yearlyCents => monthlyCents * 10;

  bool get isFree => monthlyCents == 0;

  static const free = ProPlan(
    ProPlanId.free,
    PlanAllowance(
      adFree: false,
      wordsPerTake: 500,
      reviewsPerMonth: 10,
      hostedChallenges: 0,
      friends: 50,
      level: PlanLevel.basic,
    ),
  );

  static const critic = ProPlan(
    ProPlanId.critic,
    PlanAllowance(
      adFree: true,
      wordsPerTake: 3000,
      reviewsPerMonth: 60,
      hostedChallenges: 3,
      friends: 500,
      level: PlanLevel.deep,
    ),
  );

  static const auteur = ProPlan(
    ProPlanId.auteur,
    PlanAllowance(
      adFree: true,
      wordsPerTake: 8000,
      reviewsPerMonth: 120,
      hostedChallenges: 5,
      friends: 1000,
      level: PlanLevel.archive,
    ),
  );

  static const all = [free, critic, auteur];
}
