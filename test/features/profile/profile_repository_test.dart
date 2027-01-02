import 'dart:convert';

import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/profile/data/profile_models.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  /// Sends one upload and returns the multipart field name the server saw.
  Future<String> uploadedField(
    Future<void> Function(ProfileRepository repo, XFile file) upload,
  ) async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response(jsonEncode({'id': 1}), 200,
          headers: {'content-type': 'application/json'});
    });
    final repo = ProfileRepository(client: ApiClient(httpClient: client));
    await upload(repo, XFile.fromData(utf8.encode('png'), name: 'pic.png'));

    expect(sent.method, 'PATCH');
    expect(sent.url.path, '/api/account/profile');
    final body = utf8.decode(sent.bodyBytes);
    return RegExp(r'name="([a-z_]+)"').firstMatch(body)!.group(1)!;
  }

  test('a new cover is sent as the cover field of the profile', () async {
    expect(await uploadedField((r, f) => r.uploadCover(f)), 'cover');
  });

  test('a new avatar is still sent as the avatar field', () async {
    expect(await uploadedField((r, f) => r.uploadAvatar(f)), 'avatar');
  });

  test('the profile reads its cover url, which survives copies', () {
    final profile = UserProfile.fromJson({
      'id': 1,
      'username': 'cinephile',
      'cover': 'http://x/media/covers/c.png',
      'stats': {'watched': 0, 'watchlist': 0, 'reviews': 0},
    });

    expect(profile.coverUrl, 'http://x/media/covers/c.png');
    expect(
        profile.withFriendship(Friendship.friends).coverUrl, profile.coverUrl);
  });
}
