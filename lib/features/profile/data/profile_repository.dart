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

  static Map<String, String> _span(DateTime from, DateTime to) => {
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
      };

  /// All they did on [day], by this device's clock.
  Future<List<ActivityItem>> fetchActivityDay(int userId, DateTime day) async =>
      ActivityPage.fromJson(await _client.getJson(
        '/api/account/users/$userId/activity',
        query: _span(DateTime(day.year, day.month, day.day),
            DateTime(day.year, day.month, day.day + 1)),
      ))
          .items;

  /// What they did in the month of [month] in short, newest first.
  Future<List<ActivityMark>> fetchActivityMonth(
      int userId, DateTime month) async {
    final body = await _client.getJson(
      '/api/account/users/$userId/activity/calendar',
      query: _span(DateTime(month.year, month.month),
          DateTime(month.year, month.month + 1)),
    );
    return [
      for (final row in body['items'] as List? ?? const [])
        // As on the day itself: only what they did, not what they plan.
        if (row is Map<String, dynamic> && row['kind'] != 'watchlist')
          (
            at: DateTime.parse(row['created_at'] as String).toLocal(),
            posterUrl: row['poster_url'] as String?,
          ),
    ];
  }

  /// Your email, and whether there is a password: people who only signed in
  /// with Google have none.
  Future<({String email, bool hasPassword})> fetchAccount() async {
    final me = await _client.getJson('/api/account/profile');
    return (
      email: me['email'] as String? ?? '',
      hasPassword: me['has_password'] as bool? ?? true,
    );
  }

  Future<void> saveName(String name) =>
      _client.patchJson('/api/account/profile', body: {'username': name});

  Future<void> saveEmail(String email, {required String password}) =>
      _client.postJson('/api/account/email',
          body: {'email': email, 'password': password});

  /// Gives back the token this device goes on with: the old one ends.
  Future<String> savePassword(String next, {String current = ''}) async =>
      (await _client.postJson('/api/account/password',
          body: {'current': current, 'new': next}))['token'] as String;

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
