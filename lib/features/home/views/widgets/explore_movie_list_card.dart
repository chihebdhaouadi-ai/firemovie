import 'dart:math' as math;
import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/ios_icons.dart';

import '../../../../core/session.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../core/theme/post_look.dart';
import '../../../film_reviews/presentation/widgets/post_tag.dart';
import '../../../film_reviews/presentation/widgets/post_action.dart';
import '../../../film_reviews/presentation/widgets/take_heart.dart'
    show heartColor;
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../find/data/movie.dart';
import '../../../find/views/film_detail_screen.dart';
import 'calm/cover_reel.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../movie_lists/presentation/list_thread_comment.dart';
import '../../../film_reviews/presentation/widgets/take_actions.dart'
    show showReportSheet;
import '../../../movie_lists/presentation/create_movie_list_screen.dart';
import '../../../movie_lists/presentation/widgets/list_menu.dart';
import '../../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../../profile/views/profile_screen.dart';
import 'explore_thread_sheet.dart';
import 'take_summary_card.dart' show TakeAvatar, relativeTakeTime;

class ExploreMovieListCard extends StatefulWidget {
  const ExploreMovieListCard({
    super.key,
    required this.list,
    required this.repository,
    required this.onOpenList,
    this.onOpenComments,
    this.onRemoved,
    this.reviews,
  });

  final MovieList list;
  final MovieListRepository repository;
  final VoidCallback onOpenList;

  /// The comment button and "View comments" link. Left out, they open the
  /// Explore comment sheet, like a take's.
  final VoidCallback? onOpenComments;

  /// Its owner deleted it.
  final VoidCallback? onRemoved;

  /// Where a cover's film takes load from; the real API when left out.
  final ReviewRepository? reviews;

  @override
  State<ExploreMovieListCard> createState() => _ExploreMovieListCardState();
}

class _ExploreMovieListCardState extends State<ExploreMovieListCard> {
  late MovieList _list = widget.list;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant ExploreMovieListCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_busy && widget.list != oldWidget.list) _list = widget.list;
  }

  Future<void> _toggleLike() async {
    if (_busy) return;
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReact)) {
      return;
    }
    if (!mounted) return;
    final before = _list;
    final liked = !before.liked;
    setState(() {
      _busy = true;
      _list = before.copyWith(
        liked: liked,
        likes: before.likes + (liked ? 1 : -1),
      );
    });
    try {
      final result = await widget.repository.setLike(before.id, active: liked);
      if (!mounted) return;
      setState(() => _list = _list.copyWith(
            liked: result.liked,
            likes: result.likes,
          ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      ScaffoldMessenger.maybeOf(context)
          ?.toastFailed(context.l10n.reviewVoteFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSave() async {
    if (_busy) return;
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonSave)) {
      return;
    }
    if (!mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final before = _list;
    final saved = !before.saved;
    setState(() {
      _busy = true;
      _list = before.copyWith(
        saved: saved,
        saves: math.max(0, before.saves + (saved ? 1 : -1)).toInt(),
      );
    });
    try {
      final result = await widget.repository.setSaved(before.id, active: saved);
      if (!mounted) return;
      setState(() => _list = _list.copyWith(
            saved: result.saved,
            saves: result.saves,
          ));
      messenger?.toastSaved(saved ? l10n.listSavedToast : l10n.listUnsavedToast,
          saved: saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      messenger?.toastFailed(l10n.listSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The same comment sheet takes use: the collection beside its comments
  /// on wide windows, comments only on narrow ones.
  void _openComments() {
    final custom = widget.onOpenComments;
    if (custom != null) return custom();
    unawaited(showExploreThread(
      context,
      _ListThreadSource(
        list: _list,
        repository: widget.repository,
        onPosted: () {
          if (mounted) {
            setState(
                () => _list = _list.copyWith(comments: _list.comments + 1));
          }
        },
        // Its replies went too: only the server knows how many are left.
        onDeleted: () async {
          try {
            final saved = await widget.repository.fetchList(_list.id);
            if (mounted) {
              setState(() => _list = _list.copyWith(comments: saved.comments));
            }
          } catch (_) {
            // The number is right the next time the page loads.
          }
        },
        postBuilder: (context, focusComposer) => ExploreMovieListCard(
          key: const ValueKey('explore-thread-post'),
          list: _list,
          repository: widget.repository,
          reviews: widget.reviews,
          onOpenList: () {
            Navigator.of(context).pop();
            widget.onOpenList();
          },
          onOpenComments: focusComposer,
        ),
      ),
    ));
  }

  Future<void> _share() => showShareListSheet(
        context,
        list: _list,
        repository: widget.repository,
      );

  Future<List<ListFilm>> _films() async => _list.films.isNotEmpty
      ? _list.films
      : (await widget.repository.fetchList(_list.id)).films;

  void _openFilm(ListFilm film) => unawaited(
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => FilmDetailScreen(
              movie: Movie(
                id: film.filmId,
                title: film.title,
                posterUrl: film.posterUrl,
              ),
              reviewRepository: widget.reviews,
            ),
          ),
        ),
      );

  void _openOwnerProfile() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          userId: _list.isMine ? null : _list.owner.id,
        ),
      ),
    );
  }

  Widget _ownerTarget({required Key key, required Widget child}) => Semantics(
        button: true,
        label: context.l10n.exploreOpenProfile(_list.owner.username),
        excludeSemantics: true,
        child: InkWell(
          key: key,
          onTap: _openOwnerProfile,
          child: child,
        ),
      );

  Future<void> _openMenu() async {
    final choice = await showListMenu(context, _list);
    if (choice == null || !mounted) return;
    switch (choice) {
      case ListMenuAction.share:
        await _share();
      case ListMenuAction.edit:
        await _edit();
      case ListMenuAction.delete:
        await _delete();
      case ListMenuAction.save:
        await _toggleSave();
      case ListMenuAction.report:
        final list = _list;
        await showReportSheet(
          context,
          title: context.l10n.listReportTitle,
          send: (reason, details) => widget.repository
              .report(list.id, reason: reason, details: details),
        );
    }
  }

  void _failed() => ScaffoldMessenger.maybeOf(context)
      ?.toastFailed(context.l10n.challengeFailed);

  Future<void> _edit() async {
    // The feed brings covers only; the form needs every film.
    final MovieList full;
    try {
      full = await widget.repository.fetchList(_list.id);
    } catch (_) {
      if (mounted) _failed();
      return;
    }
    if (!mounted) return;
    final edited =
        await Navigator.of(context, rootNavigator: true).push<MovieList>(
      CreateMovieListScreen.route(repository: widget.repository, editing: full),
    );
    if (edited != null && mounted) setState(() => _list = edited);
  }

  Future<void> _delete() async {
    if (!await confirmDeleteList(context) || !mounted) return;
    try {
      await widget.repository.delete(_list.id);
      widget.onRemoved?.call();
    } catch (_) {
      if (mounted) _failed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _list;
    final owner = list.owner;
    final createdAt = list.createdAt;

    // As the other posts: phones give the name a line of its own.
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final photo = narrow ? 40.0 : 32.0;
    final name = _ownerTarget(
      key: Key('explore-list-owner-name-${list.id}'),
      child: Text(
        owner.username,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: PostLook.name,
      ),
    );
    final kind = PostTag(
      l10n.exploreCollectionTag,
      key: Key('explore-list-tag-${list.id}'),
    );
    final age = createdAt == null
        ? const SizedBox.shrink()
        : Text(
            relativeTakeTime(context, createdAt),
            maxLines: 1,
            style: PostLook.detail,
          );
    // Anywhere on the card opens the list; its buttons keep their own taps.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Screen readers have the covers and the title for this.
        excludeFromSemantics: true,
        onTap: widget.onOpenList,
        child: PostTextSize(
          child: _card(l10n, list,
              narrow: narrow, name: name, kind: kind, age: age, photo: photo),
        ),
      ),
    );
  }

  Widget _card(
    AppLocalizations l10n,
    MovieList list, {
    required bool narrow,
    required Widget name,
    required Widget kind,
    required Widget age,
    required double photo,
  }) {
    final owner = list.owner;
    return Padding(
      key: Key('explore-list-${list.id}'),
      padding: PostLook.paddingOf(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _ownerTarget(
                key: Key('explore-list-avatar-${list.id}'),
                child: TakeAvatar(
                  name: owner.username,
                  url: owner.avatarUrl,
                  size: photo,
                ),
              ),
              SizedBox(width: narrow ? 12 : 10),
              Expanded(
                child: narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          name,
                          const SizedBox(height: 3),
                          Row(children: [
                            kind,
                            const SizedBox(width: 8),
                            Flexible(child: age),
                          ]),
                        ],
                      )
                    : Row(
                        children: [
                          Flexible(child: name),
                          const SizedBox(width: 10),
                          kind,
                          const SizedBox(width: 10),
                          age,
                        ],
                      ),
              ),
              IconButton(
                key: Key('explore-list-more-${list.id}'),
                tooltip: l10n.homeListMore,
                onPressed: () => unawaited(_openMenu()),
                icon: Icon(
                  platformIcon(context, BootstrapIcons.three_dots_vertical),
                  color: LuxeColors.muted,
                  size: 22,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: InkWell(
                        key: Key('explore-list-title-${list.id}'),
                        onTap: widget.onOpenList,
                        child: Text(
                          list.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PostLook.title,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(l10n.listFilmCount(list.filmCount),
                        style: PostLook.detail),
                  ],
                ),
                const SizedBox(height: 12),
                Semantics(
                  button: true,
                  label: '${l10n.exploreCollectionOpen}: ${list.name}',
                  onTap: widget.onOpenList,
                  child: CoverReel(
                    key: Key('explore-list-posters-${list.id}'),
                    posters: list.posters,
                    total: list.filmCount,
                    loadFilms: _films,
                    onOpenFilm: _openFilm,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    PostAction(
                      key: Key('explore-list-like-${list.id}'),
                      icon: list.liked
                          ? BootstrapIcons.heart_fill
                          : BootstrapIcons.heart,
                      label: l10n.takeHeartCount(list.likes),
                      text: PostAction.count(list.likes),
                      color: heartColor,
                      selected: list.liked,
                      onTap: _busy ? null : _toggleLike,
                    ),
                    const SizedBox(width: 8),
                    PostAction(
                      key: Key('explore-list-comments-${list.id}'),
                      icon: BootstrapIcons.chat,
                      label: l10n.listCommentCount(list.comments),
                      // Phones: the number alone, there is no room for the word.
                      text: !narrow && list.comments > 0
                          ? l10n.listCommentCount(list.comments)
                          : PostAction.count(list.comments),
                      onTap: _openComments,
                    ),
                    const SizedBox(width: 8),
                    PostAction(
                      key: Key('explore-list-share-${list.id}'),
                      icon: AppIcons.share,
                      label: l10n.listShare,
                      onTap: () => unawaited(_share()),
                    ),
                    const Spacer(),
                    // Your own is yours already.
                    if (!list.isMine)
                      PostAction(
                        key: Key('explore-list-save-${list.id}'),
                        icon: list.saved
                            ? BootstrapIcons.bookmark_fill
                            : BootstrapIcons.bookmark,
                        label: list.saved ? l10n.listUnsave : l10n.listSave,
                        selected: list.saved,
                        onTap: _busy ? null : _toggleSave,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A collection's comments for the Explore comment sheet.
class _ListThreadSource extends ExploreThreadSource {
  const _ListThreadSource({
    required this.list,
    required this.repository,
    required this.onPosted,
    required this.onDeleted,
    required this.postBuilder,
  });

  final MovieList list;
  final MovieListRepository repository;
  final VoidCallback onPosted;
  final VoidCallback onDeleted;
  final Widget Function(BuildContext context, VoidCallback focusComposer)
      postBuilder;

  @override
  int get initialCount => list.comments;

  @override
  Future<List<TakeComment>> fetch() async => [
        for (final comment in await repository.fetchComments(list.id))
          listCommentAsThreadComment(comment),
      ];

  @override
  Future<TakeComment> post(String body, {int? parentId}) async {
    final comment =
        await repository.postComment(list.id, body: body, parentId: parentId);
    onPosted();
    return listCommentAsThreadComment(comment);
  }

  @override
  Future<TakeComment> edit(TakeComment comment, String body) async =>
      listCommentAsThreadComment(
          await repository.editComment(list.id, comment.id, body: body));

  @override
  Future<void> delete(TakeComment comment) async {
    await repository.deleteComment(list.id, comment.id);
    onDeleted();
  }

  @override
  Widget buildPost(BuildContext context, VoidCallback focusComposer) =>
      postBuilder(context, focusComposer);
}
