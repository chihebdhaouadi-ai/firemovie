import '../../features/find/data/api_client.dart';

/// Sets a new password with a code from an email.
class PasswordResetRepo {
  PasswordResetRepo({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  static const _path = '/api/account/password/reset';

  /// Asks for a code. The server does not say whether the email has an
  /// account. Answers how many seconds to wait before asking again.
  Future<int> send(String email, {required String language}) async {
    final answer = await _client.postJson(_path, body: {
      'email': email,
      'language': language,
    });
    return answer['resend_in'] as int? ?? 60;
  }

  /// A ticket for [save], for whoever has the code.
  Future<String> check(String email, String code) async {
    final answer = await _client.postJson('$_path/check', body: {
      'email': email,
      'code': code,
    });
    return answer['ticket'] as String;
  }

  /// The token to sign in with.
  Future<String> save(String ticket, String password) async {
    final answer = await _client.postJson('$_path/confirm', body: {
      'ticket': ticket,
      'password': password,
    });
    return answer['token'] as String;
  }
}
