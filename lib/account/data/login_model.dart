class Login {
  String message;
  String feature;
  int status;
  String token;

  /// The form field the server complains about, such as `username`.
  String field;

  Login({
    required this.message,
    required this.feature,
    required this.status,
    this.token = '',
    this.field = '',
  });
}

/// The server's answer to a Google sign-in: a [token], or the [errorCode].
class GoogleLogin {
  const GoogleLogin({
    this.token = '',
    this.isNewAccount = false,
    this.errorCode = '',
  });

  final String token;
  final bool isNewAccount;
  final String errorCode;
}
