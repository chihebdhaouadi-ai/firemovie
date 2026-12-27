import 'package:flutter/foundation.dart';

import '../data/messaging_models.dart';

/// The chat another page wants open in the Inbox, such as a profile's Chat
/// button. The Inbox takes it as soon as it is on screen.
class ChatToOpen extends ValueNotifier<Conversation?> {
  ChatToOpen._() : super(null);

  static final instance = ChatToOpen._();

  /// Hands the chat over once.
  Conversation? take() {
    final chat = value;
    value = null;
    return chat;
  }
}
