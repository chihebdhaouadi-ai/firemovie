import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether "People are talking" is open beside Explore. Kept on the device.
abstract final class ShowTalking {
  static const _key = 'show_people_talking';

  static final ValueNotifier<bool> current = ValueNotifier(true);

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      current.value = prefs.getBool(_key) ?? true;
    } catch (_) {
      // Without storage it stays open.
    }
  }

  static Future<void> select(bool show) async {
    current.value = show;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, show);
    } catch (_) {
      // The choice still holds until the app closes.
    }
  }
}
