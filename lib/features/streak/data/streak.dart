import 'package:equatable/equatable.dart';

/// Someone's popcorn bucket: the days in a row on which they did something.
class Streak extends Equatable {
  const Streak({
    required this.date,
    this.days = 0,
    this.today = false,
    this.best = 0,
    this.recent = const [],
    this.spilled,
    this.onProfile = true,
  });

  factory Streak.fromJson(Map<String, dynamic> json) {
    final spilled = json['spilled'];
    return Streak(
      date: _day(json['date']) ?? DateTime(1970),
      days: json['days'] as int? ?? 0,
      today: json['today'] as bool? ?? false,
      best: json['best'] as int? ?? 0,
      recent: [
        for (final day in json['recent'] as List? ?? const [])
          if (_day(day) case final day?) day,
      ],
      spilled: spilled is Map<String, dynamic>
          ? Spill(
              days: spilled['days'] as int? ?? 0,
              date: _day(spilled['date']) ?? DateTime(1970),
            )
          : null,
      onProfile: json['on_profile'] as bool? ?? true,
    );
  }

  static DateTime? _day(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  /// Today, where the person is.
  final DateTime date;

  /// The number: 0 after a missed day.
  final int days;

  /// Something was done today already.
  final bool today;
  final int best;

  /// The days that counted among the last seven, oldest first.
  final List<DateTime> recent;

  /// What a missed day cost. Null once they started again.
  final Spill? spilled;

  /// The number stands next to their name for everybody.
  final bool onProfile;

  /// Full on the seventh day; it stays full while the number grows.
  static const full = 7;

  /// How full the bucket is, from 0 to [full].
  int get level => days < full ? days : full;

  /// Days until it is full.
  int get left => full - level;

  /// Today's popcorn is still missing from a bucket that could spill.
  bool get atRisk => days > 0 && !today;

  Streak withProfile(bool shown) => Streak(
        date: date,
        days: days,
        today: today,
        best: best,
        recent: recent,
        spilled: spilled,
        onProfile: shown,
      );

  @override
  List<Object?> get props =>
      [date, days, today, best, recent, spilled, onProfile];
}

/// A bucket that was lost: how many days it held, and the day that was missed.
class Spill extends Equatable {
  const Spill({required this.days, required this.date});

  final int days;
  final DateTime date;

  @override
  List<Object?> get props => [days, date];
}
