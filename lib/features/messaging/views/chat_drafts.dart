import 'package:flutter/foundation.dart';

/// Words typed in a chat but not sent, kept while the app is open so that
/// looking at another chat does not lose them.
class ChatDrafts extends ChangeNotifier {
  ChatDrafts._();

  static final ChatDrafts instance = ChatDrafts._();

  final Map<int, String> _words = {};

  String? of(int conversationId) => _words[conversationId];

  void keep(int conversationId, String words) {
    final text = words.trim().isEmpty ? null : words;
    if (_words[conversationId] == text) return;
    text == null
        ? _words.remove(conversationId)
        : _words[conversationId] = text;
    notifyListeners();
  }

  /// Someone else signs in on this device.
  void clear() {
    if (_words.isEmpty) return;
    _words.clear();
    notifyListeners();
  }
}
