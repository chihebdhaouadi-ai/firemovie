import 'dart:math' as math;
import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/session.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/presentation/widgets/take_heart.dart'
    show heartColor;
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/widgets/movie_list_card.dart'
    show MovieListPosterGrid;
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../movie_lists/presentation/list_thread_comment.dart';
import '../../../movie_lists/presentation/widgets/share_list_sheet.dart';
import '../../../profile/views/profile_screen.dart';
import 'explore_thread_sheet.dart';
import 'list_film_popup.dart';
import 'take_summary_card.dart' show TakeAvatar, relativeTakeTime;

class ExploreMovieListCard extends StatefulWidget {
  const ExploreMovieListCard({
    super.key,
    required this.list,
    required this.repository,
    required this.onOpenList,
    this.onOpenComments,
    this.reviews,
  });

  final MovieList list;
  final MovieListRepository repository;
  final VoidCallback onOpenList;

  /// The comment button and "View comments" link. Left out, they open the
  /// Explore comment sheet, like a take's.
  final VoidCallback? onOpenComments;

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
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.l10n.reviewVoteFailed)),
      );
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
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(saved ? l10n.listSavedToast : l10n.listUnsavedToast),
        ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.listSaveFailed)),
      );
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

  /// A cover opens its film's pop-up; the "+N" cover opens the whole list.
  void _openCover(int index) {
    final last = math.min(_list.posters.length, 5) - 1;
    if (index == last && _list.filmCount > last + 1) {
      widget.onOpenList();
      return;
    }
    unawaited(showListFilmPopup(
      context,
      list: _list,
      index: index,
      lists: widget.repository,
      reviews: widget.reviews,
    ));
  }

  Future<void> _share() => showShareListSheet(
        context,
        list: _list,
        repository: widget.repository,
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

  void _selectMenuAction(_CollectionMenuAction action) {
    switch (action) {
      case _CollectionMenuAction.open:
        widget.onOpenList();
        break;
      case _CollectionMenuAction.share:
        unawaited(_share());
        break;
    }
  }

  Widget _action({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    int? count,
    Color? color,
    bool selected = false,
  }) {
    final foreground = color ?? LuxeColors.muted;
    return Tooltip(
      message: label,
      child: Semantics(
        button: onTap != null,
        selected: selected,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: InkResponse(
          key: key,
          onTap: onTap,
          radius: 24,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: motionDuration(
                        context, const Duration(milliseconds: 200)),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      icon,
                      key: ValueKey(icon),
                      size: 22,
                      color: foreground,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _list;
    final owner = list.owner;
    final createdAt = list.createdAt;

    return Padding(
      key: Key('explore-list-${list.id}'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ownerTarget(
            key: Key('explore-list-avatar-${list.id}'),
            child: TakeAvatar(
              name: owner.username,
              url: owner.avatarUrl,
              frame: owner.frame,
              size: 42,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _ownerTarget(
                            key: Key('explore-list-owner-name-${list.id}'),
                            child: Text(
                              owner.username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: LuxeColors.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            key: Key('explore-list-tag-${list.id}'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: LuxeColors.hair),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              l10n.exploreCollectionTag,
                              style: TextStyle(
                                color: LuxeColors.muted,
                                fontSize: 12,
                                height: 1,
                              ),
                            ),
                          ),
                          if (createdAt != null)
                            Text(
                              relativeTakeTime(context, createdAt),
                              style: TextStyle(
                                color: LuxeColors.muted,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    PopupMenuButton<_CollectionMenuAction>(
                      key: Key('explore-list-more-${list.id}'),
                      tooltip: l10n.homeListMore,
                      icon: Icon(
                        BootstrapIcons.three_dots_vertical,
                        color: LuxeColors.muted,
                        size: 20,
                      ),
                      onSelected: _selectMenuAction,
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _CollectionMenuAction.open,
                          child: Text(l10n.exploreCollectionOpen),
                        ),
                        PopupMenuItem(
                          value: _CollectionMenuAction.share,
                          child: Text(l10n.listShare),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Short enough that posters are not blown up past
                    // their detail.
                    final artworkHeight =
                        math.min(constraints.maxWidth * 0.62, 520.0);
                    return InkWell(
                      key: Key('explore-list-posters-${list.id}'),
                      onTap: widget.onOpenList,
                      borderRadius: BorderRadius.circular(12),
                      child: MovieListPosterGrid(
                        posters: list.posters,
                        filmCount: list.filmCount,
                        height: artworkHeight,
                        onPosterTap: _openCover,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  key: Key('explore-list-title-${list.id}'),
                  onTap: widget.onOpenList,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      list.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.35,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${l10n.listFilmCount(list.filmCount)} · '
                  '${l10n.exploreCollectionBy('@${owner.username}')}',
                  style: TextStyle(
                    color: LuxeColors.muted,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _action(
                      key: Key('explore-list-like-${list.id}'),
                      icon: list.liked
                          ? BootstrapIcons.heart_fill
                          : BootstrapIcons.heart,
                      label: l10n.takeHeartCount(list.likes),
                      count: list.likes,
                      color: list.liked ? heartColor : LuxeColors.muted,
                      selected: list.liked,
                      onTap: _busy ? null : _toggleLike,
                    ),
                    _action(
                      key: Key('explore-list-comments-${list.id}'),
                      icon: BootstrapIcons.chat,
                      label: l10n.listCommentCount(list.comments),
                      count: list.comments,
                      onTap: _openComments,
                    ),
                    _action(
                      key: Key('explore-list-share-${list.id}'),
                      icon: BootstrapIcons.send,
                      label: l10n.listShare,
                      onTap: () => unawaited(_share()),
                    ),
                    const Spacer(),
                    _action(
                      key: Key('explore-list-save-${list.id}'),
                      icon: list.saved
                          ? BootstrapIcons.bookmark_fill
                          : BootstrapIcons.bookmark,
                      label: list.saved ? l10n.listUnsave : l10n.listSave,
                      color: list.saved ? LuxeColors.text : LuxeColors.muted,
                      selected: list.saved,
                      onTap: _busy || list.isMine ? null : _toggleSave,
                    ),
                  ],
                ),
                if (list.comments > 0)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: Key('explore-list-view-comments-${list.id}'),
                      onPressed: _openComments,
                      style: TextButton.styleFrom(
                        foregroundColor: LuxeColors.muted,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        l10n.exploreCollectionViewComments(list.comments),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _CollectionMenuAction { open, share }

/// A collection's comments for the Explore comment sheet.
class _ListThreadSource extends ExploreThreadSource {
  const _ListThreadSource({
    required this.list,
    required this.repository,
    required this.onPosted,
    required this.postBuilder,
  });

  final MovieList list;
  final MovieListRepository repository;
  final VoidCallback onPosted;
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
  Widget buildPost(BuildContext context, VoidCallback focusComposer) =>
      postBuilder(context, focusComposer);
}
