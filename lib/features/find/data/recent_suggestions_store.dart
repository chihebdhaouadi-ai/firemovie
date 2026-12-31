import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'suggestion.dart';

/// The films and people Explore was narrowed to lately, newest first. Kept on
/// the device with what it takes to show them again.
class RecentSuggestionsStore {
  static const _key = 'recent_explore_names';
  static const maxEntries = 6;

  Future<List<Suggestion>> load() async {
    try {
      final kept = (await SharedPreferences.getInstance()).getString(_key);
      if (kept == null) return const [];
      return Suggestion.listFromJson({'results': jsonDecode(kept)});
    } catch (_) {
      return const [];
    }
  }

  Future<void> add(Suggestion picked) async {
    final others = (await load()).where((row) => row.id != picked.id);
    final rows = [picked, ...others].take(maxEntries);
    try {
      await (await SharedPreferences.getInstance())
          .setString(_key, jsonEncode([for (final row in rows) row.toJson()]));
    } catch (_) {
      // Without storage there are none to show.
    }
  }

  Future<void> clear() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_key);
    } catch (_) {}
  }
}
