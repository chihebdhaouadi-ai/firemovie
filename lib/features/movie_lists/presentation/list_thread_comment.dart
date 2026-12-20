import '../../film_reviews/domain/take.dart';
import '../data/movie_list.dart';

/// A list comment in the shape the shared comment thread draws (the list
/// page and the Explore comment sheet). Lists have no comment votes.
TakeComment listCommentAsThreadComment(ListComment comment) => TakeComment(
      id: comment.id,
      authorId: comment.author.id,
      authorName: comment.author.username,
      authorAvatarUrl: comment.author.avatarUrl,
      authorFrame: comment.author.frame,
      body: comment.body,
      imageUrl: comment.imageUrl,
      parentId: comment.parentId,
      createdAt: comment.createdAt,
      isWriter: comment.isWriter,
      isMine: comment.isMine,
    );
