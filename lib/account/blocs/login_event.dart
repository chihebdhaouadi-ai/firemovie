import '../data/auth_entity.dart';

sealed class LoginEvent {
  const LoginEvent();
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted(this.entity);

  final LoginEntity entity;
}

final class RegisterSubmitted extends LoginEvent {
  const RegisterSubmitted(this.entity);

  final RegisterEntity entity;
}

/// "Continue with Google" was tapped (phones).
final class GoogleSignInRequested extends LoginEvent {
  const GoogleSignInRequested();
}

/// Google said who the person is. [password] connects Google to an account
/// that already uses the same email.
final class GoogleTokenReceived extends LoginEvent {
  const GoogleTokenReceived(this.idToken, {this.password});

  final String idToken;
  final String? password;
}
