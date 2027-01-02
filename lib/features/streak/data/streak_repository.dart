import '../../find/data/api_client.dart';
import 'streak.dart';

abstract class StreakRepository {
  /// The signed-in person's streak. Looking at it also counts what they did
  /// since the last look.
  Future<Streak> fetch();

  /// Whether the number stands next to their name.
  Future<Streak> showOnProfile(bool shown);
}

class ApiStreakRepository implements StreakRepository {
  ApiStreakRepository({ApiClient? client, DateTime Function()? now})
      : _client = client ?? ApiClient(),
        _now = now ?? DateTime.now;

  final ApiClient _client;
  final DateTime Function() _now;

  /// A day goes from midnight to midnight where the person is.
  String get _path => '/api/streak/?offset=${_now().timeZoneOffset.inMinutes}';

  @override
  Future<Streak> fetch() async => Streak.fromJson(await _client.getJson(_path));

  @override
  Future<Streak> showOnProfile(bool shown) async => Streak.fromJson(
      await _client.patchJson(_path, body: {'on_profile': shown}));
}

/// Keeps a streak in memory, for tests and previews.
class FakeStreakRepository implements StreakRepository {
  FakeStreakRepository(this.streak);

  Streak? streak;
  int asked = 0;

  /// What goes wrong when it is asked; nothing when null.
  Object? error;

  Streak _answer() {
    if (error case final error?) throw error;
    return streak!;
  }

  @override
  Future<Streak> fetch() async {
    asked++;
    return _answer();
  }

  @override
  Future<Streak> showOnProfile(bool shown) async =>
      streak = _answer().withProfile(shown);
}
