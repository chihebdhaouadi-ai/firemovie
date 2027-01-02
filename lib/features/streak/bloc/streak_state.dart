import 'package:equatable/equatable.dart';

import '../data/streak.dart';

/// Something the bucket shows once, when it happens.
sealed class StreakMoment extends Equatable {
  const StreakMoment(this.days);

  final int days;

  @override
  List<Object?> get props => [days];
}

/// Today's popcorn just went in. [days] counts today.
final class BucketFilled extends StreakMoment {
  const BucketFilled(super.days);
}

/// The evening came and nothing was done yet.
final class BucketAtRisk extends StreakMoment {
  const BucketAtRisk(super.days);
}

/// A day was missed: [days] were lost.
final class BucketSpilled extends StreakMoment {
  const BucketSpilled(super.days);
}

class StreakState extends Equatable {
  const StreakState({
    this.streak,
    this.evening = false,
    this.moment,
    this.moments = 0,
  });

  /// Null until it is known, for guests, and where the server has none yet.
  final Streak? streak;

  /// It is past eight.
  final bool evening;

  /// The last thing that happened, and how many there were: the same can
  /// happen twice.
  final StreakMoment? moment;
  final int moments;

  /// The popcorn is about to spill.
  bool get shaky => evening && (streak?.atRisk ?? false);

  @override
  List<Object?> get props => [streak, evening, moment, moments];
}
