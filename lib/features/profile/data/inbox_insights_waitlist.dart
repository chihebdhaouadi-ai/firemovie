import 'package:shared_preferences/shared_preferences.dart';

/// Inbox insights are not built yet. This remembers, on this device, that
/// you asked for early access, so the button can say you're on the list.
abstract class InboxInsightsWaitlist {
  Future<bool> isRequested();

  Future<void> request();
}

class LocalInboxInsightsWaitlist implements InboxInsightsWaitlist {
  static const _key = 'inbox_insights_early_access_requested';

  @override
  Future<bool> isRequested() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  @override
  Future<void> request() async =>
      (await SharedPreferences.getInstance()).setBool(_key, true);
}

class FakeInboxInsightsWaitlist implements InboxInsightsWaitlist {
  FakeInboxInsightsWaitlist({this.requested = false});

  bool requested;

  @override
  Future<bool> isRequested() async => requested;

  @override
  Future<void> request() async => requested = true;
}
