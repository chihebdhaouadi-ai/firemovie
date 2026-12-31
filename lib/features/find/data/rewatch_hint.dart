import 'package:shared_preferences/shared_preferences.dart';

/// Whether "Tap for a rewatch" was already said on this device: it is said
/// once, on the first page of a film watched before.
abstract final class RewatchHint {
  static const _key = 'rewatch_hint_seen';

  /// True the first time only.
  static Future<bool> take() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_key) ?? false) return false;
      return await prefs.setBool(_key, true);
    } catch (_) {
      // Without storage it would come back on every page.
      return false;
    }
  }
}
