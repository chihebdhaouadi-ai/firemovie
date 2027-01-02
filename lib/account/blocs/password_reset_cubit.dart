import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/find/data/movie.dart';
import '../data/password_reset_repo.dart';

enum ResetStep { email, code, password, done }

enum ResetError { badCode, tooMany, unavailable, network }

class PasswordResetState {
  const PasswordResetState({
    this.step = ResetStep.email,
    this.email = '',
    this.busy = false,
    this.error,
    this.fails = 0,
    this.wait = 0,
    this.token,
  });

  final ResetStep step;
  final String email;
  final bool busy;
  final ResetError? error;

  /// Goes up with each refusal, also when the reason is the same.
  final int fails;

  /// Seconds before another code can be asked for.
  final int wait;

  /// Signs the person in once the step is [ResetStep.done].
  final String? token;

  PasswordResetState copyWith({
    ResetStep? step,
    String? email,
    bool? busy,
    ResetError? Function()? error,
    int? fails,
    int? wait,
    String? token,
  }) =>
      PasswordResetState(
        step: step ?? this.step,
        email: email ?? this.email,
        busy: busy ?? this.busy,
        error: error == null ? this.error : error(),
        fails: fails ?? this.fails,
        wait: wait ?? this.wait,
        token: token ?? this.token,
      );
}

/// The way to a new password: an email, the code sent there, the password.
class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit(this._repo, {required this.language})
      : super(const PasswordResetState());

  final PasswordResetRepo _repo;

  /// The app's language, for the email.
  final String language;

  Timer? _clock;
  String? _ticket;

  Future<void> send(String email) => _try(() async {
        final wait = await _repo.send(email, language: language);
        if (isClosed) return;
        emit(state.copyWith(
            step: ResetStep.code, email: email, busy: false, wait: wait));
        _clock?.cancel();
        _clock = Timer.periodic(const Duration(seconds: 1), (clock) {
          if (state.wait <= 1) clock.cancel();
          emit(state.copyWith(wait: state.wait - 1));
        });
      });

  Future<void> sendAgain() async {
    if (state.wait <= 0) await send(state.email);
  }

  Future<void> check(String code) => _try(() async {
        _ticket = await _repo.check(state.email, code);
        if (isClosed) return;
        emit(state.copyWith(step: ResetStep.password, busy: false));
      });

  Future<void> save(String password) => _try(() async {
        final token = await _repo.save(_ticket!, password);
        if (isClosed) return;
        emit(state.copyWith(step: ResetStep.done, busy: false, token: token));
      });

  /// Another email, or another code.
  void back() => emit(state.copyWith(
        step:
            state.step == ResetStep.password ? ResetStep.code : ResetStep.email,
        error: () => null,
      ));

  void typed() {
    if (state.error != null) emit(state.copyWith(error: () => null));
  }

  Future<void> _try(Future<void> Function() work) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, error: () => null));
    try {
      await work();
    } on FindFailure catch (failure) {
      _fail(switch (failure) {
        NetworkFailure() || OfflineFailure() => ResetError.network,
        FindFailure(code: 'bad_code') => ResetError.badCode,
        FindFailure(code: 'throttled') => ResetError.tooMany,
        // No email service yet, or a server without this at all.
        _ => ResetError.unavailable,
      });
    } catch (_) {
      _fail(ResetError.unavailable);
    }
  }

  void _fail(ResetError error) {
    if (isClosed) return;
    // The ticket ran out: only a new code helps.
    final lost =
        error == ResetError.badCode && state.step == ResetStep.password;
    emit(state.copyWith(
      step: lost ? ResetStep.code : null,
      busy: false,
      error: () => error,
      fails: state.fails + 1,
    ));
  }

  @override
  Future<void> close() {
    _clock?.cancel();
    return super.close();
  }
}
