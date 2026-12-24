import 'package:image_picker/image_picker.dart';

import '../../find/data/api_client.dart';
import 'friend_activity.dart';
import 'profile_models.dart';
import 'public_profile_content.dart';

class ProfileRepository {
  ProfileRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<UserProfile> fetchMe() async {
    final me = await _client.getJson('/api/account/profile');
    return fetchUser(me['id'] as int);
  }

  Future<UserProfile> fetchUser(int userId) async {
    final json = await _client.getJson('/api/account/users/$userId');
    return UserProfile.fromJson(json);
  }

  Future<PublicProfileContent> fetchContent(int userId) async =>
      PublicProfileContent.fromJson(
          await _client.getJson('/api/account/users/$userId/content'));

  /// What a friend did, or you did yourself, newest first; the page after
  /// [before] when given. The server refuses it to anyone else.
  Future<ActivityPage> fetchActivity(int userId, {String? before}) async =>
      ActivityPage.fromJson(await _client.getJson(
        '/api/account/users/$userId/activity',
        query: {if (before != null) 'before': before},
      ));

  Future<void> saveBio(String bio) async {
    await _client.patchJson('/api/account/profile', body: {'bio': bio});
  }

  Future<void> uploadAvatar(XFile file) async {
    await _client.patchMultipart(
      '/api/account/profile',
      fileField: 'avatar',
      file: file,
    );
  }

  /// Uploads a new cover picture for the profile header.
  Future<void> uploadCover(XFile file) async {
    await _client.patchMultipart(
      '/api/account/profile',
      fileField: 'cover',
      file: file,
    );
  }

  /// Takes the cover away; the profile shows its plain strip again.
  Future<void> removeCover() =>
      _client.patchJson('/api/account/profile', body: {'cover': null});

  Future<void> setEquippedFrame(String frameKey) async {
    await _client.patchJson(
      '/api/account/profile',
      body: {'equipped_frame': frameKey},
    );
  }
}
