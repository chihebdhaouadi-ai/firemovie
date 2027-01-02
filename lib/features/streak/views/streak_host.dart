import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/auth_cubit.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/l10n_context.dart';
import '../bloc/streak_cubit.dart';
import '../data/evening_reminder.dart';
import '../data/streak_repository.dart';
import 'streak_moment.dart';
import 'streak_page.dart';

/// Keeps the popcorn bucket for the whole app: pages under it read the
/// [StreakCubit], and what happens to the bucket is shown over whatever page
/// is open.
class StreakHost extends StatefulWidget {
  const StreakHost({
    super.key,
    required this.navigatorKey,
    required this.child,
    this.repository,
    this.cubit,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  /// The API when left out.
  final StreakRepository? repository;

  /// Made here when left out.
  final StreakCubit? cubit;

  @override
  State<StreakHost> createState() => _StreakHostState();
}

class _StreakHostState extends State<StreakHost> {
  late final StreakCubit _cubit = widget.cubit ??
      StreakCubit(repository: widget.repository ?? ApiStreakRepository());
  late final AppLifecycleListener _lifecycle =
      AppLifecycleListener(onResume: _cubit.resume);

  StreakMoment? _moment;
  int _shown = 0;

  /// Where the popcorn of the moment on show pops.
  Offset? _from;

  /// Where the finger was last, and when: that is what filled the bucket.
  Offset? _touch;
  DateTime _touchedAt = DateTime(0);

  @override
  void initState() {
    super.initState();
    _lifecycle;
    EveningReminder.wanted.addListener(_plan);
    _follow(context.read<AuthCubit>().state);
  }

  @override
  void dispose() {
    EveningReminder.wanted.removeListener(_plan);
    _lifecycle.dispose();
    if (widget.cubit == null) unawaited(_cubit.close());
    super.dispose();
  }

  void _follow(AuthState auth) =>
      auth.isAuthenticated ? _cubit.start() : _cubit.stop();

  void _onStreak(BuildContext context, StreakState state) {
    _plan();
    if (state.streak == null) {
      if (_moment != null) setState(() => _moment = null);
      return;
    }
    if (state.moments == _shown) return;
    _shown = state.moments;
    // On its own page the large bucket shows it.
    if (StreakPage.open) return;
    final recent =
        DateTime.now().difference(_touchedAt) < const Duration(seconds: 12);
    setState(() {
      _moment = state.moment;
      _from = recent ? _touch : null;
    });
  }

  /// The notice for the next evening on which something would be lost.
  void _plan() {
    final reminder = EveningReminder.instance;
    if (!reminder.available || !mounted) return;
    final streak = _cubit.state.streak;
    final now = DateTime.now();
    final tonight = DateTime(now.year, now.month, now.day, StreakCubit.evening);
    final late = !now.isBefore(tonight);
    if (!EveningReminder.wanted.value ||
        streak == null ||
        streak.days == 0 ||
        (late && !streak.today)) {
      unawaited(reminder.cancel());
      return;
    }
    final l10n = context.l10n;
    unawaited(reminder.plan(
      streak.today
          ? DateTime(now.year, now.month, now.day + 1, StreakCubit.evening)
          : tonight,
      title: l10n.streakAtRisk,
      body: l10n.streakAtRiskBody(streak.days),
    ));
  }

  void _open() {
    setState(() => _moment = null);
    final page = widget.navigatorKey.currentContext;
    if (page != null) unawaited(showStreak(page));
  }

  @override
  Widget build(BuildContext context) {
    final moment = _moment;
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
              listener: (_, auth) => _follow(auth)),
          BlocListener<StreakCubit, StreakState>(listener: _onStreak),
        ],
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            _touch = event.position;
            _touchedAt = DateTime.now();
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              if (moment != null)
                StreakMomentLayer(
                  key: ValueKey(_shown),
                  moment: moment,
                  touched: _from,
                  onOpen: _open,
                  onGone: () => setState(() => _moment = null),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
