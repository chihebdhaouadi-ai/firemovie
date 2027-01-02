import '../../find/data/api_client.dart';
import '../../home/data/home_models.dart';
import '../domain/report_reason.dart';
import '../domain/take.dart';
import 'review_parser.dart';

/// What a take said, from [writtenAt] until it was changed.
typedef TakeVersion = ({String body, DateTime writtenAt});

/// What a viewer can do to a take beyond voting and commenting: open it on
/// its own, edit or delete their own, report someone else's, or send it to
/// friends.
abstract interface class TakeActionsRepository {
  /// One take with its film, for opening it from a notification.
  Future<FeedItem> fetchTake(int takeId);

  /// Rewrites the author's take. [spoiler] and [title] are kept when null.
  Future<Take> editTake(
    int takeId, {
    required String body,
    bool? spoiler,
    String? title,
  });

  /// Rewrites the viewer's own comment.
  Future<TakeComment> editComment(int commentId, {required String body});

  /// Removes the viewer's own comment, with the replies under it.
  Future<void> deleteComment(int commentId);

  /// What it said before it was edited, the latest first.
  Future<List<TakeVersion>> history(int takeId);

  Future<void> deleteTake(int takeId);

  /// Hides the author's take from everyone else, or with [archived] false
  /// brings it back.
  Future<Take> setArchived(int takeId, {required bool archived});

  /// The viewer's takes that only they see, newest first.
  Future<List<FeedItem>> archivedTakes();

  Future<void> reportTake(
    int takeId, {
    required ReportReason reason,
    String details = '',
  });

  /// Sends the take to friends; returns how many received it.
  Future<int> shareTake(
    int takeId, {
    required List<int> recipientIds,
    String message = '',
  });
}

class ApiTakeActionsRepository implements TakeActionsRepository {
  ApiTakeActionsRepository({ApiClient? client})
      : _client = client ?? ApiClient();

  final ApiClient _client;

  String _path(int takeId) => '/api/takes/takes/$takeId/';

  @override
  Future<FeedItem> fetchTake(int takeId) async {
    final json = await _client.getJson(_path(takeId));
    return ReviewParser.exploreItems([json]).single;
  }

  @override
  Future<Take> editTake(
    int takeId, {
    required String body,
    bool? spoiler,
    String? title,
  }) async {
    return ReviewParser.take(
      await _client.patchJson(
        _path(takeId),
        body: {
          'body': body,
          if (spoiler != null) 'spoiler': spoiler,
          if (title != null) 'title': title,
        },
      ),
    );
  }

  @override
  Future<TakeComment> editComment(int commentId,
          {required String body}) async =>
      ReviewParser.comment(
        await _client.patchJson(
          '/api/takes/comments/$commentId/',
          body: {'body': body},
        ),
      );

  @override
  Future<void> deleteComment(int commentId) =>
      _client.delete('/api/takes/comments/$commentId/');

  @override
  Future<List<TakeVersion>> history(int takeId) async {
    final json = await _client.getJson('${_path(takeId)}history/');
    return [
      for (final row in json['data'] as List? ?? const [])
        if (row case {'body': final String body, 'written_at': final String at})
          if (DateTime.tryParse(at) case final written?)
            (body: body, writtenAt: written),
    ];
  }

  @override
  Future<void> deleteTake(int takeId) => _client.delete(_path(takeId));

  @override
  Future<Take> setArchived(int takeId, {required bool archived}) async =>
      ReviewParser.take(
        await _client.putJson(
          '${_path(takeId)}archive/',
          body: {'active': archived},
        ),
      );

  @override
  Future<List<FeedItem>> archivedTakes() async {
    final items = ReviewParser.exploreItems(await _client
        .getList('/api/takes/me/takes/', query: {'archived': '1'}));
    // A server that has no archive yet answers with all of them.
    return [
      for (final item in items)
        if (item.take.isArchived) item,
    ];
  }

  @override
  Future<void> reportTake(
    int takeId, {
    required ReportReason reason,
    String details = '',
  }) async {
    await _client.postJson(
      '${_path(takeId)}report/',
      body: {
        'reason': reason.apiValue,
        if (details.isNotEmpty) 'details': details,
      },
    );
  }

  @override
  Future<int> shareTake(
    int takeId, {
    required List<int> recipientIds,
    String message = '',
  }) async {
    final json = await _client.postJson(
      '${_path(takeId)}share/',
      body: {
        'recipient_ids': recipientIds,
        if (message.isNotEmpty) 'message': message,
      },
    );
    return (json['sent'] as num?)?.toInt() ?? recipientIds.length;
  }
}
