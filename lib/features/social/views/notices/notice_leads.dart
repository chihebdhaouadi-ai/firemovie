import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/routing/app_address.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../film_reviews/data/take_actions_repository.dart';
import '../../../film_reviews/presentation/open_take.dart';
import '../../../film_reviews/presentation/widgets/take_actions.dart'
    show editTake;
import '../../../find/data/find_repository.dart';
import '../../../find/data/movie.dart' show Movie, ServerFailure;
import '../../../find/views/film_detail_screen.dart';
import '../../../home/data/home_models.dart' show FeedItem;
import '../../../home/views/explore_link.dart';
import '../../../home/views/widgets/calm/page_bar.dart';
import '../../../leaderboard/views/leaderboard_screen.dart';
import '../../../messaging/data/messaging_models.dart' show Conversation;
import '../../../messaging/data/messaging_repository.dart';
import '../../../messaging/views/chat_drafts.dart';
import '../../../messaging/views/chat_options.dart' show friendLoader;
import '../../../messaging/views/chat_screen.dart';
import '../../../messaging/views/chat_to_open.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../../profile/data/profile_repository.dart';
import '../../../profile/views/challenge_screen.dart';
import '../../../profile/views/profile_screen.dart';
import '../../../streak/views/streak_page.dart';
import '../../data/social_models.dart';
import '../../data/social_repository.dart';
import '../movie_suggestion_screen.dart';
import '../user_search_screen.dart';
import 'notice_copy.dart';

/// Where the cards lead: the page a card is about, and the places its button
/// goes to. The same from the list and from a banner.
class NoticeLeads {
  NoticeLeads({
    required this.social,
    MessagingRepository? messaging,
    ProfileRepository? profile,
    TakeActionsRepository? actions,
    this.onOpenUser,
    this.onOpenTake,
  })  : _messaging = messaging,
        _profile = profile,
        _actions = actions;

  final SocialRepository social;
  final ValueChanged<SocialUser>? onOpenUser;

  /// Opens the post a card points to. Defaults to its page.
  final void Function(TakeRef take, int? commentId)? onOpenTake;

  MessagingRepository? _messaging;
  ProfileRepository? _profile;
  TakeActionsRepository? _actions;

  /// Opens what the card is about.
  Future<void> open(BuildContext context, NotificationItem item) async {
    if (item.challengeKey.isNotEmpty) {
      return _push(context, ChallengeScreen(challengeKey: item.challengeKey));
    }
    if (item.list case final list?) return _openList(context, list.id);
    switch (item.kind) {
      // Films talked about lead to the talk.
      case NotificationKind.filmBusy when item.take != null:
        return _openTake(context, item);
      case NotificationKind.bucketShaky ||
            NotificationKind.bucketFull ||
            NotificationKind.bucketSpilled:
        return showStreak(context);
      case NotificationKind.week || NotificationKind.filmCount:
        return act(context, item, NoticeAct.stats);
      case NotificationKind.topThree:
        return act(context, item, NoticeAct.board);
      case NotificationKind.findPeople:
        return act(context, item, NoticeAct.findPeople);
      case NotificationKind.passwordChanged || NotificationKind.emailChanged:
        return act(context, item, NoticeAct.secure);
      case NotificationKind.friendsAway:
        final film = item.films.firstOrNull;
        return film == null ? openExplore(context) : _openFilm(context, film);
      default:
        break;
    }
    if (item.take != null) return _openTake(context, item);
    if (item.film case final film?) return _openFilm(context, film);
    if (item.suggestion case final film?) {
      return _openFilm(
          context,
          NoticeFilm(
              id: film.filmId, title: film.title, posterUrl: film.posterUrl));
    }
    if (item.actor case final actor?) _openUser(context, actor);
  }

  /// Goes where the button leads. What is answered on the card itself is not
  /// for this.
  Future<void> act(
      BuildContext context, NotificationItem item, NoticeAct act) async {
    final l10n = context.l10n;
    final actor = item.actor;
    final film = item.film;
    switch (act) {
      case NoticeAct.suggestFilm when actor != null:
        final toasts = ScaffoldMessenger.maybeOf(context);
        final sent = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => MovieSuggestionScreen(
              socialRepository: social,
              findRepository: FindRepository(),
              preselectedUserIds: {actor.id},
            ),
          ),
        );
        if (sent ?? false) toasts?.toast(l10n.suggestionSent);
      case NoticeAct.ask when actor != null:
        await openChat(context, actor.id,
            draft: film == null ? '' : l10n.noticeDraftAsk(film.title));
      case NoticeAct.movieNight when actor != null:
        await openChat(context, actor.id,
            draft: film == null ? '' : l10n.noticeDraftNight(film.title));
      case NoticeAct.congratulate when actor != null:
        await openChat(context, actor.id,
            draft: l10n.noticeDraftWellDone(noticeChallenge(l10n, item)));
      case NoticeAct.talk when actor != null:
        await openChat(context, actor.id);
      case NoticeAct.nextFilm when item.race?.next != null:
        await _openFilm(context, item.race!.next!);
      case NoticeAct.writeTake when film != null:
        await _openFilm(context, film, start: FilmPageStart.writeTake);
      case NoticeAct.edit when item.take != null:
        await _editTake(context, item);
      case NoticeAct.bucket:
        await showStreak(context);
      case NoticeAct.stats:
        await _push(context, const ProfileScreen(start: ProfileStart.stats));
      case NoticeAct.secure:
        await _push(context, const ProfileScreen(start: ProfileStart.settings));
      case NoticeAct.board:
        await _push(
          context,
          Builder(
            builder: (context) => isGlassLook(context)
                // It has a bar of its own there.
                ? const LeaderboardScreen()
                : Scaffold(
                    backgroundColor: HomeLook.background,
                    appBar: const SubpageAppBar(),
                    body:
                        const SafeArea(top: false, child: LeaderboardScreen()),
                  ),
          ),
        );
      case NoticeAct.findPeople:
        await _push(
          context,
          Builder(
            builder: (context) => UserSearchScreen(
              repository: social,
              onOpenUser: (user) => _openUser(context, user),
            ),
          ),
        );
      default:
        await open(context, item);
    }
  }

  /// The chat with a friend, with a few words in the field to send or change.
  Future<void> openChat(BuildContext context, int userId,
      {String draft = ''}) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final router = AppRouterScope.maybeOf(context);
    final toasts = ScaffoldMessenger.maybeOf(context);
    final messaging = _messaging ??= ApiMessagingRepository();
    final Conversation chat;
    final int me;
    try {
      final (opened, viewer) = await (
        messaging.openDirect(userId),
        (_profile ??= ProfileRepository()).fetchMe(),
      ).wait;
      chat = opened;
      me = viewer.id;
    } catch (_) {
      toasts?.toastFailed(l10n.friendActionFailed);
      return;
    }
    // What they were writing there themselves comes first.
    if (draft.isNotEmpty && ChatDrafts.instance.of(chat.id) == null) {
      ChatDrafts.instance.keep(chat.id, draft);
    }
    openConversation(chat,
        navigator: navigator, router: router, messaging: messaging, me: me);
  }

  /// Shows [chat] in the Inbox, or as a page where there is none.
  void openConversation(
    Conversation chat, {
    required NavigatorState navigator,
    required AppRouter? router,
    required MessagingRepository messaging,
    required int? me,
  }) {
    if (router?.openRoot(AppAddress.inbox) ?? false) {
      ChatToOpen.instance.value = chat;
      return;
    }
    unawaited(navigator.push<void>(MaterialPageRoute<void>(
      builder: (_) => ChatScreen(
        conversation: chat,
        repository: messaging,
        meId: me,
        loadFriends: friendLoader(social),
      ),
    )));
  }

  Future<void> _openTake(BuildContext context, NotificationItem item) async {
    final take = item.take!;
    if (onOpenTake case final open?) return open(take, item.commentId);
    await openTakeById(context, take.id, replyToCommentId: item.commentId);
  }

  /// The editor at once: there is less than an hour left.
  Future<void> _editTake(BuildContext context, NotificationItem item) async {
    final l10n = context.l10n;
    final toasts = ScaffoldMessenger.maybeOf(context);
    final actions = _actions ??= ApiTakeActionsRepository();
    final FeedItem post;
    try {
      post = await actions.fetchTake(item.take!.id);
    } catch (error) {
      toasts?.toastFailed(error is ServerFailure
          ? l10n.notificationTakeGone
          : l10n.reviewTakesFailed);
      return;
    }
    if (!context.mounted) return;
    // The hour may have run out meanwhile.
    if (!post.take.isEditable) return _openTake(context, item);
    await editTake(context,
        take: post.take, film: post.film, onEdited: (_) {}, actions: actions);
  }

  void _openUser(BuildContext context, SocialUser user) {
    if (onOpenUser case final open?) return open(user);
    unawaited(_push(
        context, ProfileScreen(userId: user.id, socialRepository: social)));
  }

  Future<void> _openFilm(BuildContext context, NoticeFilm film,
          {FilmPageStart start = FilmPageStart.top}) =>
      _push(
        context,
        FilmDetailScreen(
          movie:
              Movie(id: film.id, title: film.title, posterUrl: film.posterUrl),
          start: start,
        ),
      );

  Future<void> _openList(BuildContext context, int id) async {
    final navigator = Navigator.of(context);
    final toasts = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    final lists = ApiMovieListRepository();
    final MovieList list;
    try {
      list = await lists.fetchList(id);
    } on ServerFailure {
      toasts?.toastFailed(l10n.linkGone);
      return;
    } catch (_) {
      toasts?.toastFailed(l10n.listLoadFailed);
      return;
    }
    await navigator.push<void>(MaterialPageRoute<void>(
      builder: (_) => MovieListScreen(list: list, repository: lists),
    ));
  }

  Future<void> _push(BuildContext context, Widget page) => Navigator.of(context)
      .push<void>(MaterialPageRoute<void>(builder: (_) => page));
}
