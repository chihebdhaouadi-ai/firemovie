sealed class LoginState {
  const LoginState();
}

final class LoginIdle extends LoginState {
  const LoginIdle();
}

final class LoginInProgress extends LoginState {
  const LoginInProgress();
}

final class LoginSucceeded extends LoginState {
  const LoginSucceeded({required this.token, required this.isNewAccount});

  final String token;
  final bool isNewAccount;
}

/// The email already has an account with a password: ask for it once to
/// connect Google.
final class GooglePasswordRequired extends LoginState {
  const GooglePasswordRequired(this.idToken, {this.wrongPassword = false});

  final String idToken;
  final bool wrongPassword;
}

enum LoginErrorKind {
  invalidCredentials,
  registerFailed,
  captcha,
  google,
  network
}

final class LoginFailed extends LoginState {
  const LoginFailed(this.kind, {this.serverMessage, this.field = ''});

  final LoginErrorKind kind;
  final String? serverMessage;

  /// The form field the server complains about: `email`, `username`, or empty.
  final String field;
}
