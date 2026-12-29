import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether spoilers show without the alert, everywhere in the app. Kept on
/// the device; off until someone turns it on.
abstract final class ShowSpoilers {
  static const _key = 'show_spoilers';

  static final ValueNotifier<bool> current = ValueNotifier(false);

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      current.value = prefs.getBool(_key) ?? false;
    } catch (_) {
      // Without storage spoilers stay covered.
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

/// Rebuilds a widget that covers spoilers when the choice changes.
mixin FollowsShowSpoilers<T extends StatefulWidget> on State<T> {
  bool get showSpoilers => ShowSpoilers.current.value;

  void _changed() => setState(() {});

  @override
  void initState() {
    super.initState();
    ShowSpoilers.current.addListener(_changed);
  }

  @override
  void dispose() {
    ShowSpoilers.current.removeListener(_changed);
    super.dispose();
  }
}
