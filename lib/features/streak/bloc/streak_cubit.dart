import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../find/data/api_client.dart';
import '../../find/data/movie.dart' show ServerFailure;
import '../data/streak.dart';
import '../data/streak_repository.dart';
import 'streak_state.dart';

export 'streak_state.dart';

/// What was already shown, so that it is not shown again: kept on the device.
abstract class StreakMemory {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class PrefsStreakMemory implements StreakMemory {
  const PrefsStreakMemory();

  @override
  Future<String?> read(String key) async {
    try {
      return (await SharedPreferences.getInstance()).getString(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await (await SharedPreferences.getInstance()).setString(key, value);
    } catch (_) {
      // Shown once more on the next start.
    }
  }
}

/// Keeps the signed-in person's popcorn bucket: looks at it when the app
/// opens, after everything that can fill it, in the evening and at midnight.
class StreakCubit extends Cubit<StreakState> {
  StreakCubit({
    required StreakRepository repository,
    StreakMemory memory = const PrefsStreakMemory(),
    Stream<String>? written,
    DateTime Function()? now,
  })  : _repository = repository,
        _memory = memory,
        _now = now ?? DateTime.now,
        super(const StreakState()) {
    _written = (written ?? ApiClient.written).listen(_onWritten);
  }

  final StreakRepository _repository;
  final StreakMemory _memory;
  final DateTime Function() _now;
  late final StreamSubscription<String> _written;

  /// The reminder comes at eight in the evening.
  static const evening = 20;

  /// The page that is opening comes first.
  static const _afterStart = Duration(milliseconds: 1500);

  /// A like and the comment after it are one look.
  static const _afterWriting = Duration(milliseconds: 350);

  Timer? _soon;
  Timer? _clock;
  bool _on = false;
  bool _looking = false;
  bool _again = false;

  /// The server does not know about buckets yet.
  bool _none = false;

  /// Someone signed in, or the app opened with them signed in.
  void start() {
    if (_on) return;
    _on = true;
    _none = false;
    _lookIn(_afterStart);
  }

  /// They signed out.
  void stop() {
    _on = false;
    _soon?.cancel();
    _clock?.cancel();
    if (!isClosed) emit(const StreakState());
  }

  /// The app is in front again: the day may have changed meanwhile.
  void resume() {
    final streak = state.streak;
    if (!_on || streak == null) return;
    if (!_sameDay(streak.date, _now()) || _isEvening != state.evening) {
      _lookIn(Duration.zero);
    } else {
      _wind();
    }
  }

  /// What can fill the bucket, by the address it is sent to.
  static const _counting = [
    '/reaction/',
    '/votes/',
    '/comments/',
    '/takes/films/',
    '/takes/topics/',
    '/poll/',
    '/like/',
    '/lists/watched/',
    '/add_watched_movies',
  ];

  void _onWritten(String path) {
    if (!_on || _none || !_counting.any(path.contains)) return;
    // One is enough: once today is in there is nothing more to find.
    if (state.streak case final streak?
        when streak.today && _sameDay(streak.date, _now())) {
      return;
    }
    _lookIn(_afterWriting);
  }

  void _lookIn(Duration wait) {
    _soon?.cancel();
    _soon = Timer(wait, () => unawaited(look()));
  }

  /// Asks the server, which counts what was done since the last time.
  Future<void> look() async {
    if (!_on || _none) return;
    if (_looking) {
      _again = true;
      return;
    }
    _looking = true;
    try {
      final found = await _repository.fetch();
      if (_on && !isClosed) await _take(found);
    } on ServerFailure catch (error) {
      _none = error.code == 'http_404' || error.code == 'not_found';
      _goOn();
    } catch (_) {
      // Offline: it is asked again with the next thing that happens.
      _goOn();
    } finally {
      _looking = false;
    }
    if (_again) {
      _again = false;
      _lookIn(_afterWriting);
    }
  }

  /// Without an answer the evening still comes, and the next look.
  void _goOn() {
    if (!_on || isClosed || state.streak == null) return;
    emit(StreakState(
      streak: state.streak,
      evening: _isEvening,
      moment: state.moment,
      moments: state.moments,
    ));
    _wind();
  }

  Future<void> _take(Streak found) async {
    final before = state.streak;
    final late = _isEvening;
    StreakMoment? moment;
    if (before != null &&
        found.today &&
        !(before.today && _sameDay(before.date, found.date))) {
      moment = BucketFilled(found.days);
    } else if (found.spilled case final spilled?
        when await _isNew('streak_spilled', spilled.date)) {
      moment = BucketSpilled(spilled.days);
    } else if (late &&
        found.atRisk &&
        await _isNew('streak_warned', found.date)) {
      moment = BucketAtRisk(found.days);
    }
    if (isClosed || !_on) return;
    emit(StreakState(
      streak: found,
      evening: late,
      moment: moment ?? state.moment,
      moments: state.moments + (moment == null ? 0 : 1),
    ));
    _wind();
  }

  /// Whether [day] was not shown for [key] yet; from now on it was.
  Future<bool> _isNew(String key, DateTime day) async {
    final name = '${day.year}-${day.month}-${day.day}';
    if (await _memory.read(key) == name) return false;
    await _memory.write(key, name);
    return true;
  }

  bool get _isEvening => _now().hour >= evening;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Looks again when the evening comes, and when the day is over.
  void _wind() {
    _clock?.cancel();
    final now = _now();
    final next = now.hour < evening
        ? DateTime(now.year, now.month, now.day, evening)
        : DateTime(now.year, now.month, now.day + 1);
    _clock = Timer(next.difference(now) + const Duration(seconds: 2),
        () => unawaited(look()));
  }

  /// Shows the number next to their name, or keeps it to themselves.
  Future<bool> showOnProfile(bool shown) async {
    final streak = state.streak;
    if (streak == null) return false;
    void put(Streak streak) => emit(StreakState(
          streak: streak,
          evening: state.evening,
          moment: state.moment,
          moments: state.moments,
        ));
    put(streak.withProfile(shown));
    try {
      await _repository.showOnProfile(shown);
      return true;
    } catch (_) {
      if (!isClosed && state.streak != null) {
        put(state.streak!.withProfile(!shown));
      }
      return false;
    }
  }

  @override
  Future<void> close() {
    _soon?.cancel();
    _clock?.cancel();
    unawaited(_written.cancel());
    return super.close();
  }

  /// The one over this page; null in tests of single pages.
  static StreakCubit? maybeOf(BuildContext context) =>
      context.read<StreakCubit?>();

  /// The state over this page, and again whenever it changes.
  static StreakState? watch(BuildContext context) =>
      context.watch<StreakCubit?>()?.state;
}
