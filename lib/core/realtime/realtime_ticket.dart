import '../../features/find/data/api_client.dart';

/// Where to connect, and the short-lived token that proves who is connecting.
class RealtimeTicket {
  const RealtimeTicket(this.url, this.token);

  final Uri url;
  final String token;
}

typedef RealtimeTicketSource = Future<RealtimeTicket> Function();

/// A new ticket from the backend (`POST /api/realtime/ticket/`).
Future<RealtimeTicket> fetchRealtimeTicket([ApiClient? client]) async {
  final json = await (client ?? ApiClient()).postJson('/api/realtime/ticket/');
  return RealtimeTicket(
      Uri.parse(json['url'] as String), json['token'] as String);
}
