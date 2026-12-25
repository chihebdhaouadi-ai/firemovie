import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_config.dart';
import 'auth_entity.dart';
import 'login_model.dart';

class LoginRepo {
  static const _timeout = Duration(seconds: 30);

  /// [captcha] is a token of `Captcha`, where the captcha is set up.
  Future<Login> login(LoginEntity entity, {String? captcha}) {
    return _post('/api/account/login', {
      'email': entity.email,
      'password': entity.password,
      if (captcha != null) 'captcha_token': captcha,
    });
  }

  Future<Login> register(RegisterEntity entity, {String? captcha}) {
    return _post('/api/account/register', {
      'username': entity.username,
      'email': entity.email,
      'password': entity.password,
      if (captcha != null) 'captcha_token': captcha,
    });
  }

  /// Signs in with a Google ID token. [password] connects Google to an account
  /// that already uses the same email; the server asks for it when needed.
  Future<GoogleLogin> google(String idToken, {String? password}) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/account/google'),
      body: {
        'id_token': idToken,
        if (password != null) 'password': password,
      },
    ).timeout(_timeout);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return GoogleLogin(
      token: _text(json['token']),
      isNewAccount: json['is_new'] == true,
      errorCode: _text(json['code']),
    );
  }

  Future<Login> _post(String path, Map<String, String> body) async {
    final response = await http
        .post(Uri.parse('${ApiConfig.baseUrl}$path'), body: body)
        .timeout(_timeout);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final status = json['status'];

    return Login(
      message: _text(json['message']),
      feature: _text(json['feature']),
      status: status is int ? status : response.statusCode,
      token: _text(json['token']),
      errorCode: _text(json['code']),
      field: switch (json['message']) {
        final Map<String, dynamic> errors when errors.isNotEmpty =>
          errors.keys.first,
        _ => '',
      },
    );
  }

  /// Field-level validation errors arrive as a map of lists; surface the first.
  static String _text(Object? value) {
    if (value is Map && value.isNotEmpty) return _text(value.values.first);
    if (value is List && value.isNotEmpty) return _text(value.first);
    return value?.toString() ?? '';
  }
}
