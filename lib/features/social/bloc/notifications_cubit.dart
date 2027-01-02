import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../find/data/movie.dart' show FindFailure, ServerFailure;
import '../../movie_lists/data/movie_list_repository.dart';
import '../../profile/data/challenge_repository.dart';
import '../data/social_models.dart';
import '../data/social_repository.dart';

/// How something asked for on a card went.
enum NoticeOutcome {
  done,

  /// What it was about is not there any more.
  gone,
  failed,
}

class NotificationsState {
  const NotificationsState({
    this.items = const [],
    this.fresh = const {},
    this.arrived = const {},
    this.leaving = const {},
    this.busy = const {},
    this.kept = const {},
    this.replies = const {},
    this.group,
    this.loading = true,
    this.failed = false,
  });

  final List<NotificationItem> items;

  /// Unread when they came. They stay under "New" once opened, so nothing
  /// jumps between sections while you read.
  final Set<int> fresh;

  /// Came in while the page was open.
  final Set<int> arrived;

  /// On their way off the page.
  final Set<int> leaving;

  /// Waiting for the server.
  final Set<int> busy;

  /// Films put on To Watch on this page.
  final Set<int> kept;

  /// What was answered on this page, by card.
  final Map<int, String> replies;

  /// The part that is shown; null for all of them.
  final NotificationGroup? group;
  final bool loading;
  final bool failed;

  List<NotificationItem> get shown => group == null
      ? items
      : items.where((item) => item.kind.group == group).toList();

  /// What is pushed aside does not count any more, unless it comes back.
  int unread(NotificationGroup? group) => items
      .where((item) =>
          !item.read &&
          !leaving.contains(item.id) &&
          (group == null || item.kind.group == group))
      .length;

  /// The parts that hold something, and the open one; the others are not
  /// offered.
  List<NotificationGroup> get groups => [
        for (final part in NotificationGroup.values)
          if (part == group || items.any((item) => item.kind.group == part))
            part,
      ];

  NotificationsState copyWith({
    List<NotificationItem>? items,
    Set<int>? fresh,
    Set<int>? arrived,
    Set<int>? leaving,
    Set<int>? busy,
    Set<int>? kept,
    Map<int, String>? replies,
    NotificationGroup? Function()? group,
    bool? loading,
    bool? failed,
  }) =>
      NotificationsState(
        items: items ?? this.items,
        fresh: fresh ?? this.fresh,
        arrived: arrived ?? this.arrived,
        leaving: leaving ?? this.leaving,
        busy: busy ?? this.busy,
        kept: kept ?? this.kept,
        replies: replies ?? this.replies,
        group: group == null ? this.group : group(),
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
      );
}

/// The cards under the bell and everything that can be answered on them.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required this.social,
    ChallengeRepository? challenges,
    ReviewRepository? reviews,
    MovieListRepository? lists,
  })  : _challenges = challenges,
        _reviews = reviews,
        _lists = lists,
        super(const NotificationsState());

  final SocialRepository social;

  // Made when first needed.
  ChallengeRepository? _challenges;
  ReviewRepository? _reviews;
  MovieListRepository? _lists;

  /// Gone from this page for good. A list that was on its way at that moment
  /// does not put them back.
  final _forgotten = <int>{};

  @override
  void emit(NotificationsState state) {
    if (!isClosed) super.emit(state);
  }

  /// The first look, and another try when that failed.
  Future<void> load() async {
    emit(state.copyWith(loading: true, failed: false));
    try {
      final page = await social.notifications();
      emit(NotificationsState(
        items: page.items,
        fresh: {
          for (final item in page.items)
            if (!item.read) item.id,
        },
        group: state.group,
        loading: false,
      ));
    } catch (_) {
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  /// Reads the list again while it is on show. Nothing goes away for it, and
  /// what is new comes in on top. False when the server could not be asked.
  Future<bool> refresh() async {
    if (state.loading) return true;
    if (state.failed) {
      // There is nothing to keep, and the page says so itself.
      await load();
      return true;
    }
    try {
      final page = await social.notifications();
      final known = {
        for (final item in state.items) item.id: item.createdAt,
      };
      // One more like brings an older card up again.
      final news = {
        for (final item in page.items)
          if (!item.read &&
              (!known.containsKey(item.id) || known[item.id] != item.createdAt))
            item.id,
      };
      emit(state.copyWith(
        // Those on their way out stay in the list, unseen: Undo may ask for
        // them back.
        items: [
          for (final item in page.items)
            if (!_forgotten.contains(item.id)) item,
        ],
        fresh: {...state.fresh, ...news},
        arrived: news,
        replies: {...state.replies}..removeWhere((id, _) => news.contains(id)),
      ));
      return true;
    } catch (_) {
      // What is shown stays.
      return false;
    }
  }

  void show(NotificationGroup? group) =>
      emit(state.copyWith(group: () => group, arrived: const {}));

  // --- Read ---------------------------------------------------------------

  /// Read state is cosmetic; a failed save just shows the dot again next time.
  Future<void> read(NotificationItem item) async {
    if (item.read) return;
    _put(item.id, (now) => now.copyWith(read: true));
    try {
      await social.markNotificationRead(item.id);
    } catch (_) {}
  }

  Future<void> readAll() async {
    emit(state.copyWith(
        items: [for (final item in state.items) item.copyWith(read: true)]));
    try {
      await social.markNotificationsRead();
    } catch (_) {}
  }

  // --- Answers ------------------------------------------------------------

  Future<NoticeOutcome> followBack(NotificationItem item) => _ask(
        item,
        () async => switch (item.friendRequestId) {
          final request? => await social.acceptFriendRequest(request),
          // Once friends, and not any more.
          null => await social.follow(item.actor!.id),
        },
        (now) => now.copyWith(isFriend: true),
      );

  Future<NoticeOutcome> keep(NotificationItem item) async {
    final outcome = await _ask(
      item,
      () => social.keepFilm(item.id),
      (now) =>
          now.copyWith(film: (now.film ?? NoticeFilm(id: item.filmId)).kept()),
    );
    if (outcome == NoticeOutcome.done) {
      emit(state.copyWith(kept: {...state.kept, item.id}));
    }
    return outcome;
  }

  Future<NoticeOutcome> join(NotificationItem item) => _ask(
        item,
        () => (_challenges ??= ChallengeRepository()).join(item.challengeKey),
        (now) => now.copyWith(
            race: (now.race ?? const NoticeRace(total: 0))
                .copyWith(joined: true)),
      );

  /// Shows the choice at once and takes it back if the server says no.
  Future<NoticeOutcome> vote(NotificationItem item, int option) async {
    final poll = item.poll;
    final take = item.take;
    if (poll == null || take == null || poll.mine == option) {
      return NoticeOutcome.done;
    }
    _put(item.id, (now) => now.copyWith(poll: poll.choose(option), read: true));
    try {
      await (_reviews ??= ApiReviewRepository()).setPollVote(take.id, option);
      unawaited(read(item));
      return NoticeOutcome.done;
    } catch (error) {
      _put(item.id, (now) => now.copyWith(poll: poll));
      return _gone(error) ? NoticeOutcome.gone : NoticeOutcome.failed;
    }
  }

  /// Answers the comment on a card, under the post or the list it is on.
  Future<NoticeOutcome> reply(NotificationItem item, String text) async {
    try {
      if (item.list case final list?) {
        await (_lists ??= ApiMovieListRepository())
            .postComment(list.id, body: text, parentId: item.words?.id);
      } else {
        await (_reviews ??= ApiReviewRepository())
            .postComment(item.take!.id, body: text, parentId: item.commentId);
      }
      emit(state.copyWith(replies: {...state.replies, item.id: text}));
      unawaited(read(item));
      return NoticeOutcome.done;
    } catch (error) {
      return _gone(error) ? NoticeOutcome.gone : NoticeOutcome.failed;
    }
  }

  // --- Taking a card off ----------------------------------------------------

  /// Lets the card leave the page. It is still there on the server until
  /// [forget], so that it can come back.
  void hide(NotificationItem item) =>
      emit(state.copyWith(leaving: {...state.leaving, item.id}));

  void bringBack(NotificationItem item) =>
      emit(state.copyWith(leaving: {...state.leaving}..remove(item.id)));

  /// Nobody changed their mind: a follower or a challenge is told no, anything
  /// else is only taken off the list.
  Future<NoticeOutcome> forget(NotificationItem item) async {
    try {
      if (item.friendRequestId case final request? when !item.isFriend) {
        await social.declineFriendRequest(request);
      } else {
        if (item.kind == NotificationKind.challenge &&
            !(item.race?.joined ?? false)) {
          await (_challenges ??= ChallengeRepository())
              .decline(item.challengeKey);
        }
        await social.removeNotification(item.id);
      }
      _drop(item.id);
      return NoticeOutcome.done;
    } catch (error) {
      if (_gone(error)) {
        _drop(item.id);
        return NoticeOutcome.done;
      }
      bringBack(item);
      return NoticeOutcome.failed;
    }
  }

  /// Turns a part off: it goes on filling the list, without a number.
  Future<bool> quiet(NotificationGroup group) async {
    try {
      await social.setNotificationSwitches({group.name: false});
      return true;
    } catch (_) {
      return false;
    }
  }

  // --------------------------------------------------------------------------

  static bool _gone(Object error) =>
      error is ServerFailure &&
      (error.code == 'not_found' || error.code == 'challenge_not_found');

  void _put(int id, NotificationItem Function(NotificationItem now) change) =>
      emit(state.copyWith(items: [
        for (final item in state.items) item.id == id ? change(item) : item,
      ]));

  void _drop(int id) {
    _forgotten.add(id);
    emit(state.copyWith(
      items: state.items.where((item) => item.id != id).toList(),
      leaving: {...state.leaving}..remove(id),
    ));
  }

  Future<NoticeOutcome> _ask(
    NotificationItem item,
    Future<void> Function() ask,
    NotificationItem Function(NotificationItem now) after,
  ) async {
    if (state.busy.contains(item.id)) return NoticeOutcome.done;
    emit(state.copyWith(busy: {...state.busy, item.id}));
    try {
      await ask();
      _put(item.id, after);
      unawaited(read(item));
      return NoticeOutcome.done;
    } on FindFailure catch (error) {
      if (!_gone(error)) return NoticeOutcome.failed;
      _drop(item.id);
      return NoticeOutcome.gone;
    } catch (_) {
      return NoticeOutcome.failed;
    } finally {
      emit(state.copyWith(busy: {...state.busy}..remove(item.id)));
    }
  }
}
