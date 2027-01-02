import 'package:equatable/equatable.dart';

import 'film_reaction.dart';
import 'poll_option.dart';
import 'review_stance.dart';
import 'take_tag.dart';
import 'topic_person.dart';
import 'topic_vote.dart';
import 'vote_kind.dart';

class Take extends Equatable {
  const Take({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.isMine,
    required this.reaction,
    required this.body,
    required this.votes,
    required this.myVotes,
    required this.commentCount,
    required this.isMostHelpful,
    this.createdAt,
    this.authorAvatarUrl,
    this.tag = TakeTag.review,
    this.imageUrl,
    this.topicVotes = const {},
    this.myTopicVotes = const {},
    this.spoiler = false,
    this.scene = '',
    this.timecode = '',
    this.pollOptions = const [],
    this.myPollOptionId,
    this.authorReactions = const [],
    this.edited = false,
    this.title = '',
    this.isSaved = false,
    this.person,
    this.videoUrl,
    this.archived,
    DateTime? editableUntil,
  }) : _editableUntil = editableUntil;

  /// How long an author can change the words of a take.
  static const editWindow = Duration(hours: 24);

  final DateTime? _editableUntil;

  /// Whether only its author sees it. Null from a server that cannot archive
  /// yet, which also takes only one take on a film from each person.
  final bool? archived;

  bool get isArchived => archived ?? false;

  /// The end of a take's first day; null for topics, which stay open.
  DateTime? get editableUntil => tag != TakeTag.review
      ? null
      : _editableUntil ?? createdAt?.add(editWindow);

  /// Whether the author can still change the words. The server has the last
  /// word, where the clocks differ.
  bool get isEditable => editableUntil?.isAfter(DateTime.now()) ?? true;

  /// The topic's video, when it has one.
  final String? videoUrl;

  /// The person a topic is about; null when it is about a film or nothing.
  final TopicPerson? person;

  /// Whether the viewer saved this take to come back to (from their profile).
  final bool isSaved;

  /// Topics only, optional: a short headline shown above the body; empty
  /// when the topic has none.
  final String title;

  final int id;
  final int authorId;
  final String authorName;
  final bool isMine;

  /// Null for questions and discussions, which have no reaction.
  final FilmReaction? reaction;
  final String body;
  final Map<VoteKind, int> votes;
  final Set<VoteKind> myVotes;
  final int commentCount;
  final bool isMostHelpful;
  final DateTime? createdAt;
  final String? authorAvatarUrl;
  final TakeTag tag;

  /// Photo attached to a question or discussion, when there is one.
  final String? imageUrl;

  /// Likes and dislikes on a question or discussion (empty for reviews).
  final Map<TopicVote, int> topicVotes;
  final Set<TopicVote> myTopicVotes;

  /// Whether the body should be hidden behind a spoiler warning.
  final bool spoiler;

  /// Name of the moment a scene post is about. Empty for other tags.
  final String scene;

  /// Optional position in the film, such as `1h 12m`. Empty when none.
  final String timecode;

  /// Choices on a poll. Empty for other tags.
  final List<PollOption> pollOptions;

  /// The option the viewer picked on a poll, if they have voted.
  final int? myPollOptionId;

  /// The author's current feelings for the film (up to three, pick order).
  /// Empty when the server did not send them.
  final List<FilmReaction> authorReactions;

  /// Whether the author changed the body after posting.
  final bool edited;

  /// The author's feelings, falling back to the one stored on the take.
  List<FilmReaction> get authorFeelings => authorReactions.isNotEmpty
      ? authorReactions
      : [if (reaction case final reaction?) reaction];

  int votesOf(VoteKind kind) => votes[kind] ?? 0;

  int topicVotesOf(TopicVote kind) => topicVotes[kind] ?? 0;

  int get totalVotes => votes.values.fold(0, (sum, count) => sum + count);

  int get totalPollVotes =>
      pollOptions.fold(0, (sum, option) => sum + option.votes);

  bool hasVoted(VoteKind kind) => myVotes.contains(kind);

  /// This poll with the viewer's choice moved to [optionId] (null clears it).
  /// Counts move with it, so the UI can update before the server answers.
  Take withPollVote(int? optionId) {
    final previous = myPollOptionId;
    if (previous == optionId) return this;
    return copyWith(
      pollOptions: [
        for (final option in pollOptions)
          PollOption(
            id: option.id,
            label: option.label,
            votes: option.votes -
                (option.id == previous ? 1 : 0) +
                (option.id == optionId ? 1 : 0),
          ),
      ],
      myPollOptionId: optionId,
      clearMyPollOptionId: optionId == null,
    );
  }

  Take copyWith({
    int? commentCount,
    List<PollOption>? pollOptions,
    int? myPollOptionId,
    bool clearMyPollOptionId = false,
    bool? isSaved,
  }) =>
      Take(
        id: id,
        authorId: authorId,
        authorName: authorName,
        isMine: isMine,
        reaction: reaction,
        body: body,
        votes: votes,
        myVotes: myVotes,
        commentCount: commentCount ?? this.commentCount,
        isMostHelpful: isMostHelpful,
        createdAt: createdAt,
        authorAvatarUrl: authorAvatarUrl,
        tag: tag,
        imageUrl: imageUrl,
        topicVotes: topicVotes,
        myTopicVotes: myTopicVotes,
        spoiler: spoiler,
        scene: scene,
        timecode: timecode,
        pollOptions: pollOptions ?? this.pollOptions,
        myPollOptionId: clearMyPollOptionId
            ? null
            : (myPollOptionId ?? this.myPollOptionId),
        authorReactions: authorReactions,
        edited: edited,
        title: title,
        isSaved: isSaved ?? this.isSaved,
        person: person,
        videoUrl: videoUrl,
        archived: archived,
        editableUntil: _editableUntil,
      );

  @override
  List<Object?> get props => [
        title,
        topicVotes,
        myTopicVotes,
        id,
        authorId,
        authorName,
        isMine,
        reaction,
        body,
        votes,
        myVotes,
        commentCount,
        isMostHelpful,
        createdAt,
        authorAvatarUrl,
        tag,
        imageUrl,
        spoiler,
        scene,
        timecode,
        pollOptions,
        myPollOptionId,
        authorReactions,
        edited,
        isSaved,
        person,
        videoUrl,
        archived,
        _editableUntil,
      ];
}

class FriendFilmActivity extends Equatable {
  const FriendFilmActivity({
    required this.userId,
    required this.username,
    required this.reaction,
    required this.updatedAt,
    this.takeId,
    this.takeBody,
    this.avatarUrl,
  });

  final int userId;
  final String username;

  /// Profile picture path or URL, when the friend has one.
  final String? avatarUrl;
  final FilmReaction reaction;
  final DateTime updatedAt;
  final int? takeId;
  final String? takeBody;

  @override
  List<Object?> get props => [
        userId,
        username,
        reaction,
        updatedAt,
        takeId,
        takeBody,
        avatarUrl,
      ];
}

/// The longest take, topic or comment the server accepts.
const maxWords = 15000;

/// [comments] without the one with [id] and everything under it.
List<TakeComment> withoutComment(List<TakeComment> comments, int id) {
  final gone = commentAndReplies(
      [for (final comment in comments) (comment.id, comment.parentId)], id);
  return [
    for (final comment in comments)
      if (!gone.contains(comment.id)) comment,
  ];
}

/// How many replies go with the comment [id], however deep.
int repliesUnder(Iterable<TakeComment> comments, int id) =>
    commentAndReplies(
            [for (final comment in comments) (comment.id, comment.parentId)],
            id)
        .length -
    1;

/// The ids that go when the comment [id] goes: its own and those of the replies
/// under it, however deep. Each of [comments] is an id and what it answers.
Set<int> commentAndReplies(Iterable<(int, int?)> comments, int id) {
  final gone = {id};
  for (var before = 0; before != gone.length;) {
    before = gone.length;
    for (final (comment, parent) in comments) {
      if (gone.contains(parent)) gone.add(comment);
    }
  }
  return gone;
}

class TakeComment extends Equatable {
  const TakeComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.body,
    required this.isWriter,
    this.parentId,
    this.createdAt,
    this.isMine = false,
    this.edited = false,
    this.likes = 0,
    this.dislikes = 0,
    this.myVote,
    this.stance,
    this.imageUrl,
    this.authorAvatarUrl,
  });

  /// The commenter's photo.
  final String? authorAvatarUrl;

  final int id;
  final int authorId;
  final String authorName;
  final String body;

  /// The photo sent with the comment, if any.
  final String? imageUrl;
  final bool isWriter;
  final int? parentId;
  final DateTime? createdAt;
  final bool isMine;

  /// Whether the words were changed after they were sent.
  final bool edited;
  final int likes;
  final int dislikes;

  /// The viewer's like or dislike on this comment, if any.
  final TopicVote? myVote;
  final ReviewStance? stance;

  int votesOf(TopicVote kind) => kind == TopicVote.like ? likes : dislikes;

  /// This comment with the viewer's vote moved to [vote] (null clears it).
  /// Counts move with it, so the UI can update before the server answers.
  TakeComment withMyVote(TopicVote? vote) {
    var likeCount = likes;
    var dislikeCount = dislikes;
    if (myVote == TopicVote.like) likeCount--;
    if (myVote == TopicVote.dislike) dislikeCount--;
    if (vote == TopicVote.like) likeCount++;
    if (vote == TopicVote.dislike) dislikeCount++;
    return TakeComment(
      id: id,
      authorId: authorId,
      authorName: authorName,
      body: body,
      isWriter: isWriter,
      parentId: parentId,
      createdAt: createdAt,
      isMine: isMine,
      edited: edited,
      likes: likeCount,
      dislikes: dislikeCount,
      myVote: vote,
      stance: stance,
      imageUrl: imageUrl,
      authorAvatarUrl: authorAvatarUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        body,
        isWriter,
        parentId,
        createdAt,
        isMine,
        edited,
        likes,
        dislikes,
        myVote,
        stance,
        imageUrl,
        authorAvatarUrl,
      ];
}
