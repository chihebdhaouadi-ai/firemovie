import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../data/translation_repository.dart';

/// How asking for a whole page ended.
enum PageTranslationResult {
  done,

  /// Everything is in the reader's language already.
  nothing,

  /// Some parts are still as they were written.
  partly,
  failed,

  /// The page moved on: another language, or it was closed.
  dropped,
}

/// A take's page in the reader's language: its own words and every reply,
/// asked for a few at a time so the first ones show while the rest are on
/// their way. What was translated once is kept while the page is open.
class PageTranslation extends ChangeNotifier {
  PageTranslation({required this.takeId, required this.repository});

  final int takeId;
  final TranslationRepository repository;

  static const _together = 12;

  /// The server is small; two requests keep the rest of the app quick.
  static const _requests = 2;

  final Map<String, TranslatedText> _parts = {};
  String? _language;
  bool _on = false;
  bool _busy = false;
  bool _disposed = false;
  int _run = 0;

  /// Showing translations, as far as they are in.
  bool get on => _on;
  bool get busy => _busy;

  /// The translation of [key] while the page is translated.
  TranslatedText? part(String key) => _on ? _parts[key] : null;

  /// The words to show for [key]; null for the ones they wrote.
  String? text(String key) {
    final part = this.part(key);
    return part == null || part.sourceLanguage == _language ? null : part.text;
  }

  Future<PageTranslationResult> show(
      Iterable<String> keys, String language) async {
    final run = ++_run;
    if (language != _language) _parts.clear();
    _language = language;
    final missing = [
      for (final key in keys)
        if (!_parts.containsKey(key)) key,
    ];
    _on = true;
    _busy = missing.isNotEmpty;
    notifyListeners();

    final groups = Queue.of([
      for (var i = 0; i < missing.length; i += _together)
        missing.skip(i).take(_together).toList(),
    ]);
    var failed = false;
    Future<void> work() async {
      while (groups.isNotEmpty && run == _run && !_disposed) {
        final group = groups.removeFirst();
        try {
          final parts = await repository.translatePage(takeId, group,
              targetLanguage: language);
          if (run != _run || _disposed) return;
          _parts.addAll(parts);
          if (group.any((key) => !parts.containsKey(key))) failed = true;
          notifyListeners();
        } on Exception {
          failed = true;
        }
      }
    }

    await Future.wait([for (var i = 0; i < _requests; i++) work()]);
    if (run != _run || _disposed) return PageTranslationResult.dropped;
    _busy = false;
    final foreign = keys.any((key) => text(key) != null);
    // Nothing to see: the button goes back to offering it.
    if (!foreign) _on = false;
    notifyListeners();
    return failed
        ? (foreign
            ? PageTranslationResult.partly
            : PageTranslationResult.failed)
        : foreign
            ? PageTranslationResult.done
            : PageTranslationResult.nothing;
  }

  /// Drops what was kept for [key], whose words changed. Does not redraw.
  void forget(String key) => _parts.remove(key);

  /// Back to what they wrote.
  void hide() {
    _run++;
    _on = false;
    _busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
