import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'evening_reminder_app.dart'
    if (dart.library.js_interop) 'evening_reminder_web.dart';

/// The notice at eight in the evening, for when the app is not in front.
abstract class EveningReminder {
  /// Set up for the device the app runs on.
  static EveningReminder instance = deviceReminder();

  /// This device can show notices at all.
  bool get available;

  /// They come only while the app is open somewhere, as in a browser.
  bool get needsApp;

  /// Asks the person, if they were not asked before. False when notices are
  /// off.
  Future<bool> allow();

  /// The one notice there is: at [at], in place of any earlier one.
  Future<void> plan(DateTime at, {required String title, required String body});

  Future<void> cancel();

  static const _key = 'streak_reminder';

  /// Whether the person wants it; kept on the device.
  static final ValueNotifier<bool> wanted = ValueNotifier(false);

  static Future<void> load() async {
    try {
      wanted.value =
          (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      // Without storage it stays off.
    }
  }

  static Future<void> want(bool on) async {
    wanted.value = on;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, on);
    } catch (_) {
      // The choice still holds until the app closes.
    }
  }
}

/// For devices without notices, and for tests.
class NoReminder implements EveningReminder {
  const NoReminder();

  @override
  bool get available => false;
  @override
  bool get needsApp => false;
  @override
  Future<bool> allow() async => false;
  @override
  Future<void> plan(DateTime at,
      {required String title, required String body}) async {}
  @override
  Future<void> cancel() async {}
}
