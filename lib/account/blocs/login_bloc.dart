import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../captcha/captcha.dart';
import '../data/google_auth.dart';
import '../data/login_repo.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBLoc extends Bloc<LoginEvent, LoginState> {
  LoginBLoc(this._repo, {this.google, this.captcha})
      : super(const LoginIdle()) {
    on<LoginSubmitted>(_onLogin);
    on<RegisterSubmitted>(_onRegister);
    on<GoogleSignInRequested>(_onGoogleRequested);
    on<GoogleTokenReceived>(_onGoogleToken);
    final google = this.google;
    if (google != null && google.usesGoogleButton) {
      _webTokens = google.webTokens.listen(
        (token) => add(GoogleTokenReceived(token)),
        // Closing Google's window: the login page is still there to use.
        onError: (Object _) {},
      );
    }
  }

  final LoginRepo _repo;

  /// Null where Google sign-in is not offered.
  final GoogleAuth? google;

  /// Null where the captcha is not set up. Closed with this bloc.
  final Captcha? captcha;
  StreamSubscription<String>? _webTokens;

  Future<void> _onGoogleRequested(
    GoogleSignInRequested event,
    Emitter<LoginState> emit,
  ) async {
    final google = this.google;
    if (google == null || state is LoginInProgress) return;
    emit(const LoginInProgress());
    try {
      final idToken = await google.signIn();
      if (idToken == null) {
        emit(const LoginIdle());
      } else {
        await _signInWithToken(idToken, null, emit);
      }
    } catch (_) {
      emit(const LoginFailed(LoginErrorKind.google));
    }
  }

  Future<void> _onGoogleToken(
    GoogleTokenReceived event,
    Emitter<LoginState> emit,
  ) async {
    if (state is LoginInProgress) return;
    emit(const LoginInProgress());
    await _signInWithToken(event.idToken, event.password, emit);
  }

  Future<void> _signInWithToken(
    String idToken,
    String? password,
    Emitter<LoginState> emit,
  ) async {
    try {
      final result = await _repo.google(idToken, password: password);
      if (result.token.isNotEmpty) {
        emit(LoginSucceeded(
          token: result.token,
          isNewAccount: result.isNewAccount,
        ));
        return;
      }
      emit(switch (result.errorCode) {
        'google_password_required' => GooglePasswordRequired(idToken),
        'google_wrong_password' =>
          GooglePasswordRequired(idToken, wrongPassword: true),
        _ => const LoginFailed(LoginErrorKind.google),
      });
    } catch (_) {
      emit(const LoginFailed(LoginErrorKind.network));
    }
  }

  @override
  Future<void> close() async {
    await _webTokens?.cancel();
    captcha?.dispose();
    return super.close();
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(const LoginInProgress());
    try {
      final result =
          await _repo.login(event.entity, captcha: await captcha?.take());
      if (result.token.isNotEmpty) {
        emit(LoginSucceeded(token: result.token, isNewAccount: false));
        return;
      }
      captcha?.renew();
      emit(LoginFailed(_isCaptcha(result.errorCode)
          ? LoginErrorKind.captcha
          : LoginErrorKind.invalidCredentials));
    } on CaptchaException {
      emit(const LoginFailed(LoginErrorKind.captcha));
    } catch (_) {
      captcha?.renew();
      emit(const LoginFailed(LoginErrorKind.network));
    }
  }

  Future<void> _onRegister(
      RegisterSubmitted event, Emitter<LoginState> emit) async {
    emit(const LoginInProgress());
    try {
      final result =
          await _repo.register(event.entity, captcha: await captcha?.take());
      if (result.status == 200 && result.token.isNotEmpty) {
        emit(LoginSucceeded(token: result.token, isNewAccount: true));
        return;
      }
      captcha?.renew();
      if (_isCaptcha(result.errorCode)) {
        emit(const LoginFailed(LoginErrorKind.captcha));
      } else {
        emit(LoginFailed(
          LoginErrorKind.registerFailed,
          serverMessage: result.message.isEmpty ? null : result.message,
          field: result.field,
        ));
      }
    } on CaptchaException {
      emit(const LoginFailed(LoginErrorKind.captcha));
    } catch (_) {
      captcha?.renew();
      emit(const LoginFailed(LoginErrorKind.network));
    }
  }
}

bool _isCaptcha(String errorCode) => errorCode.startsWith('captcha_');
