/// One event pushed by the backend over `/ws/`.
///
/// Events say what changed (ids and counts); the app re-fetches the data
/// through REST, which stays the source of truth. The protocol is in the
/// backend's `docs/api.md` ("Realtime").
class RealtimeEvent {
  const RealtimeEvent({
    required this.name,
    required this.topic,
    this.data = const {},
  });

  /// Parses a server frame of type `event`, or returns null for any other
  /// frame.
  static RealtimeEvent? tryParse(Map<String, dynamic> frame) {
    if (frame['type'] != 'event') return null;
    final name = frame['event'];
    if (name is! String) return null;
    final topic = frame['topic'];
    final data = frame['data'];
    return RealtimeEvent(
      name: name,
      topic: topic is String ? topic : 'user',
      data: data is Map ? Map<String, dynamic>.from(data) : const {},
    );
  }

  /// For example `message.created` or `notification.created`.
  final String name;

  /// Always `user`: the signed-in user's own notification and inbox events.
  final String topic;

  final Map<String, dynamic> data;

  /// An integer field of [data], or null.
  int? id(String key) {
    final value = data[key];
    return value is int ? value : null;
  }

  /// Whether this event is about chat [conversationId].
  bool isAboutConversation(int conversationId) =>
      id('conversation') == conversationId;

  @override
  String toString() => 'RealtimeEvent($name, $topic, $data)';
}
