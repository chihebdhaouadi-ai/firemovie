import 'take.dart';

/// One reply as the page lists it: how deep it answers, and how many
/// answers it has under it.
class ReplyRow {
  const ReplyRow(this.comment, this.depth, this.answers);

  final TakeComment comment;
  final int depth;
  final int answers;
}

/// The replies in reading order. Conversations are ordered by [byTop] (best
/// liked first) or newest first, and stay as they came when it is null; inside
/// one, answers stay in the order they were given so it reads as it happened.
/// Answers under a [folded] reply are left out.
List<ReplyRow> replyRows(
  List<TakeComment> comments, {
  required bool? byTop,
  Set<int> folded = const {},
}) {
  final ids = {for (final comment in comments) comment.id};
  final roots = <TakeComment>[];
  final answers = <int, List<TakeComment>>{};
  for (final comment in comments) {
    final parent = comment.parentId;
    if (parent != null && parent != comment.id && ids.contains(parent)) {
      (answers[parent] ??= []).add(comment);
    } else {
      roots.add(comment);
    }
  }
  int byAge(TakeComment a, TakeComment b) {
    final (first, second) = (a.createdAt, b.createdAt);
    if (first == null || second == null) return a.id.compareTo(b.id);
    final order = first.compareTo(second);
    return order != 0 ? order : a.id.compareTo(b.id);
  }

  if (byTop != null) {
    roots.sort((a, b) {
      if (byTop) {
        final order = b.likes.compareTo(a.likes);
        if (order != 0) return order;
      }
      return byAge(b, a);
    });
  }
  for (final group in answers.values) {
    group.sort(byAge);
  }
  int below(int id) => (answers[id] ?? const [])
      .fold(0, (sum, answer) => sum + 1 + below(answer.id));

  final rows = <ReplyRow>[];
  void add(TakeComment comment, int depth) {
    rows.add(ReplyRow(comment, depth, below(comment.id)));
    if (folded.contains(comment.id)) return;
    for (final answer in answers[comment.id] ?? const <TakeComment>[]) {
      add(answer, depth + 1);
    }
  }

  for (final root in roots) {
    add(root, 0);
  }
  return rows;
}
