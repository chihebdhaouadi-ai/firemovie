import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_frame.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/domain/take.dart';
import '../../film_reviews/presentation/widgets/comment_thread.dart';
import '../../film_reviews/presentation/widgets/mention_suggestions.dart';
import '../../film_reviews/presentation/widgets/take_heart.dart'
    show heartColor;
import '../../find/data/movie.dart' show ServerFailure;
import '../../profile/data/profile_models.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/views/profile_screen.dart';
import '../../profile/views/widgets/profile_header.dart' show FriendActionRow;
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../home/data/home_models.dart';
import '../../home/views/home_navigation.dart';
import '../../home/views/widgets/film_tile.dart';
import '../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;
import '../data/movie_list.dart';
import '../data/movie_list_repository.dart';
import 'create_movie_list_screen.dart';
import 'widgets/share_list_sheet.dart';
import 'list_thread_comment.dart';

/// A posted list: who made it, its heart and comments, every film as a
/// poster, and the comment thread, laid out like a topic's (replies, photos,
/// and the same box at the bottom). Anyone can heart a list, its owner too.
/// The ⋮ menu top right sends the list to friends' chats; it also offers Edit
/// and Delete on your own list, and Save on someone else's.
class MovieListScreen extends StatefulWidget {
  const MovieListScreen({
    super.key,
    required this.list,
    required this.repository,
    this.social,
    this.profileRepository,
  });

  final MovieList list;
  final MovieListRepository repository;

  /// Social actions and friend lookups; the real API when left out.
  final SocialRepository? social;
  final ProfileRepository? profileRepository;

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  late MovieList _list = widget.list;
  late final SocialRepository _social;
  late final ProfileRepository _profileRepository;
  UserProfile? _ownerProfile;
  int? _ownerProfileRequestedId;
  bool _ownerProfileLoading = true;
  bool _ownerProfileFailed = false;
  bool _friendBusy = false;
  List<ListComment>? _comments;
  bool _loadingComments = true;
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  final _scroll = ScrollController();
  final _commentsKey = GlobalKey();
  bool _sending = false;
  bool _sendFailed = false;

  /// The comment being answered; the next comment is sent as its reply.
  ListComment? _replyTo;

  /// The photo picked for the next comment, previewed above the box.
  XFile? _photo;
  Uint8List? _photoBytes;

  /// Friends suggested while typing `@name`.
  List<SocialUser> _mentionFriends = const [];

  /// Whether the comments are on screen. Until they are, the bottom bar is a
  /// Comments button that slides down to them; then it is the comment box.
  bool _commentsInView = false;

  /// Whether the comments fill the whole page, hiding the owner row and posters.
  bool _commentsExpanded = false;

  @override
  void initState() {
    super.initState();
    _social = widget.social ?? SocialRepository();
    _profileRepository = widget.profileRepository ?? ProfileRepository();
    _scroll.addListener(_checkCommentsInView);
    _inputFocus.addListener(_checkCommentsInView);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCommentsInView());
    unawaited(_loadList());
    unawaited(_loadComments());
    if (!_list.isMine) unawaited(_loadOwnerProfile());
    unawaited(MentionFriends.load(_social).then((friends) {
      if (mounted) setState(() => _mentionFriends = friends);
    }));
  }

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadList() async {
    try {
      final list = await widget.repository.fetchList(_list.id);
      if (!mounted) return;
      final ownerChanged = list.owner.id != _list.owner.id;
      setState(() => _list = list);
      if (ownerChanged) {
        _ownerProfileRequestedId = null;
        setState(() {
          _ownerProfileLoading = true;
          _ownerProfileFailed = false;
        });
        if (!list.isMine) unawaited(_loadOwnerProfile());
      }
    } catch (_) {
      // Keep the card's copy of the list; its comments still load below.
    }
  }

  Future<void> _loadComments() async {
    try {
      final comments = await widget.repository.fetchComments(_list.id);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _loadingComments = false;
      });
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _checkCommentsInView());
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingComments = false);
    }
  }

  Future<void> _loadOwnerProfile() async {
    final ownerId = _list.owner.id;
    if (_list.isMine || ownerId <= 0) {
      if (mounted) setState(() => _ownerProfileLoading = false);
      return;
    }
    if (_ownerProfileRequestedId == ownerId) return;
    _ownerProfileRequestedId = ownerId;
    try {
      final profile = await _profileRepository.fetchUser(ownerId);
      if (!mounted) return;
      setState(() {
        _ownerProfile = profile;
        _ownerProfileLoading = false;
        _ownerProfileFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ownerProfileLoading = false;
        _ownerProfileFailed = true;
      });
    }
  }

  void _retryOwnerProfile() {
    _ownerProfileRequestedId = null;
    setState(() {
      _ownerProfileLoading = true;
      _ownerProfileFailed = false;
    });
    unawaited(_loadOwnerProfile());
  }

  Future<void> _refreshOwnerProfile() async {
    try {
      final profile = await _profileRepository.fetchUser(_list.owner.id);
      if (mounted) setState(() => _ownerProfile = profile);
    } catch (_) {
      if (!mounted) return;
      setState(() => _ownerProfileFailed = true);
      _showFriendSnack(context.l10n.listFollowStatusFailed);
    }
  }

  void _openUser(int userId) {
    if (userId <= 0) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          userId: userId,
          repository: _profileRepository,
          socialRepository: _social,
        ),
      ),
    );
  }

  void _setOwnerFriendship(Friendship friendship, {int? friendRequestId}) {
    final profile = _ownerProfile;
    if (profile == null) return;
    setState(() {
      _ownerProfile = profile.withFriendship(
        friendship,
        friendRequestId: friendRequestId,
      );
    });
  }

  void _showFriendSnack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendFollowRequest() async {
    final profile = _ownerProfile;
    if (profile == null || _friendBusy) return;
    setState(() => _friendBusy = true);
    _setOwnerFriendship(Friendship.outgoing);
    try {
      final requestId = await _social.sendFriendRequest(profile.id);
      if (!mounted) return;
      _setOwnerFriendship(Friendship.outgoing, friendRequestId: requestId);
      _showFriendSnack(context.l10n.friendRequestSent);
    } catch (error) {
      if (!mounted) return;
      if (error is ServerFailure && error.code == 'already_connected') {
        _showFriendSnack(context.l10n.friendAlreadyConnected);
        await _refreshOwnerProfile();
      } else {
        _setOwnerFriendship(Friendship.none);
        _showFriendSnack(context.l10n.friendActionFailed);
      }
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  Future<void> _changeOwnerFriendship({
    required Friendship next,
    required Friendship previous,
    required int requestId,
    required Future<void> Function() call,
  }) async {
    if (_friendBusy) return;
    setState(() => _friendBusy = true);
    _setOwnerFriendship(next);
    try {
      await call();
    } catch (error) {
      if (!mounted) return;
      if (error is ServerFailure && error.code == 'not_found') {
        _showFriendSnack(context.l10n.friendRequestGone);
        await _refreshOwnerProfile();
      } else {
        _setOwnerFriendship(previous, friendRequestId: requestId);
        _showFriendSnack(context.l10n.friendActionFailed);
      }
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  void _cancelFollowRequest() {
    final requestId = _ownerProfile?.friendRequestId;
    if (requestId == null) return;
    unawaited(_changeOwnerFriendship(
      next: Friendship.none,
      previous: Friendship.outgoing,
      requestId: requestId,
      call: () => _social.cancelFriendRequest(requestId),
    ));
  }

  void _acceptFollowRequest() {
    final requestId = _ownerProfile?.friendRequestId;
    if (requestId == null) return;
    unawaited(_changeOwnerFriendship(
      next: Friendship.friends,
      previous: Friendship.incoming,
      requestId: requestId,
      call: () => _social.acceptFriendRequest(requestId),
    ));
  }

  void _declineFollowRequest() {
    final requestId = _ownerProfile?.friendRequestId;
    if (requestId == null) return;
    unawaited(_changeOwnerFriendship(
      next: Friendship.none,
      previous: Friendship.incoming,
      requestId: requestId,
      call: () => _social.declineFriendRequest(requestId),
    ));
  }

  Widget _buildFollowAction(AppLocalizations l10n) {
    if (_list.isMine || _list.owner.id <= 0) return const SizedBox.shrink();
    if (_ownerProfileLoading) {
      return LinearProgressIndicator(
        color: LuxeColors.accent,
        backgroundColor: LuxeColors.surface2,
      );
    }
    if (_ownerProfileFailed) {
      return Row(
        children: [
          Expanded(
            child: Text(
              l10n.listFollowStatusFailed,
              style: TextStyle(color: LuxeColors.muted, fontSize: 13),
            ),
          ),
          TextButton(
            key: const Key('list-follow-retry'),
            onPressed: _retryOwnerProfile,
            child: Text(l10n.homeSectionErrorRetry),
          ),
        ],
      );
    }
    final profile = _ownerProfile;
    if (profile == null) return const SizedBox.shrink();
    return FriendActionRow(
      key: const Key('list-follow-action'),
      state: profile.friendship,
      busy: _friendBusy,
      addLabel: l10n.listFollowAction,
      onAdd: _sendFollowRequest,
      onCancel: _cancelFollowRequest,
      onAccept: _acceptFollowRequest,
      onDecline: _declineFollowRequest,
    );
  }

  void _retryComments() {
    setState(() => _loadingComments = true);
    unawaited(_loadComments());
  }

  /// The comment count up top: slide down to the comments and put the cursor
  /// in the box at the bottom.
  /// Shows the comment box once the comments heading is on screen, and keeps
  /// it while a comment is being written, so a draft is never hidden.
  void _checkCommentsInView() {
    if (!mounted) return;
    final box = _commentsKey.currentContext?.findRenderObject();
    var visible = false;
    if (box is RenderBox && box.attached && _scroll.hasClients) {
      // Where the heading sits in the scroll view, measured from the scroll
      // offset (an off-screen sliver's paint position can be stale).
      final viewport = RenderAbstractViewport.maybeOf(box);
      if (viewport != null) {
        final top =
            viewport.getOffsetToReveal(box, 0).offset - _scroll.position.pixels;
        // A little of the section showing above the bottom of the view.
        visible = top < _scroll.position.viewportDimension - 60;
      }
    }
    final writing = _inputFocus.hasFocus ||
        _replyTo != null ||
        _photo != null ||
        _input.text.trim().isNotEmpty;
    final show = visible || writing;
    if (show != _commentsInView) setState(() => _commentsInView = show);
  }

  /// Expands the comments to fill the screen, or puts the list back as it
  /// was and leaves the comments heading at the top of the view.
  void _toggleCommentsExpanded() {
    setState(() => _commentsExpanded = !_commentsExpanded);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (_commentsExpanded) {
        _scroll.jumpTo(0);
      } else {
        _scrollToComments(Duration.zero);
      }
      _checkCommentsInView();
    });
  }

  /// Scrolls until the comments heading sits just under the pinned posters
  /// (the viewport's reveal offset already leaves room for pinned headers).
  void _scrollToComments(Duration duration) {
    final box = _commentsKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !_scroll.hasClients) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final position = _scroll.position;
    final offset = viewport
        .getOffsetToReveal(box, 0)
        .offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (duration == Duration.zero) {
      _scroll.jumpTo(offset);
    } else {
      unawaited(_scroll.animateTo(offset,
          duration: duration, curve: Curves.easeOutCubic));
    }
  }

  /// The Comments button: slide down to the comments, which turns the bar
  /// into the comment box.
  void _showComments() => _jumpToComments(focus: false);

  void _jumpToComments({bool focus = true}) {
    setState(() => _commentsInView = true);
    _scrollToComments(MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 350));
    if (focus) _inputFocus.requestFocus();
  }

  /// A heart on the list, your own included: fills at once and saves in the
  /// background, going back if the server refuses.
  Future<void> _toggleHeart() async {
    final before = _list;
    final liked = !before.liked;
    unawaited(HapticFeedback.lightImpact());
    setState(() => _list =
        before.copyWith(liked: liked, likes: before.likes + (liked ? 1 : -1)));
    try {
      final saved = await widget.repository.setLike(before.id, active: liked);
      if (!mounted) return;
      setState(
          () => _list = _list.copyWith(likes: saved.likes, liked: saved.liked));
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(context.l10n.reviewVoteFailed)));
    }
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photo = file;
      _photoBytes = bytes;
    });
  }

  void _removePhoto() => setState(() {
        _photo = null;
        _photoBytes = null;
      });

  void _startReply(TakeComment comment) {
    final target = _comments?.where((c) => c.id == comment.id).firstOrNull;
    if (target == null) return;
    setState(() => _replyTo = target);
    _inputFocus.requestFocus();
  }

  void _cancelReply() => setState(() => _replyTo = null);

  Future<void> _send() async {
    final body = _input.text.trim();
    final photo = _photo;
    if (body.isEmpty && photo == null) {
      _inputFocus.requestFocus();
      return;
    }
    if (_sending) return;
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final comment = await widget.repository.postComment(
        _list.id,
        body: body,
        parentId: _replyTo?.id,
        image: photo,
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        _comments = [...?_comments, comment];
        _list = _list.copyWith(comments: _list.comments + 1);
        _replyTo = null;
        _photo = null;
        _photoBytes = null;
        _input.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToComments(Duration.zero);
        _checkCommentsInView();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendFailed = true;
      });
    }
  }

  /// Pick friends to send the list to; it lands in each chat as a card.
  Future<void> _share() => showShareListSheet(
        context,
        list: _list,
        repository: widget.repository,
        social: widget.social,
      );

  /// The ⋮ menu: Share, then Edit and Delete (yours) or Save (someone else's).
  Future<void> _openMenu() async {
    final l10n = context.l10n;
    final list = _list;
    final choice = await showModalBottomSheet<_ListAction>(
      context: context,
      backgroundColor: LuxeColors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MenuTile(
              key: const Key('list-menu-share'),
              icon: BootstrapIcons.send,
              label: l10n.listShare,
              value: _ListAction.share,
            ),
            if (list.isMine) ...[
              _MenuTile(
                key: const Key('list-menu-edit'),
                icon: BootstrapIcons.pencil,
                label: l10n.listEdit,
                value: _ListAction.edit,
              ),
              _MenuTile(
                key: const Key('list-menu-delete'),
                icon: BootstrapIcons.trash3,
                label: l10n.listDelete,
                value: _ListAction.delete,
                destructive: true,
              ),
            ] else
              _MenuTile(
                key: const Key('list-menu-save'),
                icon: list.saved
                    ? BootstrapIcons.bookmark_fill
                    : BootstrapIcons.bookmark,
                label: list.saved ? l10n.listUnsave : l10n.listSave,
                value: _ListAction.save,
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _ListAction.share:
        await _share();
      case _ListAction.edit:
        await _edit();
      case _ListAction.delete:
        await _delete();
      case _ListAction.save:
        await _toggleSave();
    }
  }

  Future<void> _toggleSave() async {
    final before = _list;
    final saved = !before.saved;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _list = before.copyWith(saved: saved));
    messenger?.hideCurrentSnackBar();
    try {
      final result = await widget.repository.setSaved(before.id, active: saved);
      if (!mounted) return;
      setState(() => _list = _list.copyWith(saved: result.saved));
      messenger?.showSnackBar(SnackBar(
          content: Text(saved ? l10n.listSavedToast : l10n.listUnsavedToast)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      messenger?.showSnackBar(SnackBar(content: Text(l10n.listSaveFailed)));
    }
  }

  Future<void> _edit() async {
    final edited = await Navigator.of(context).push<MovieList>(
      MaterialPageRoute(
        builder: (_) => CreateMovieListScreen(
          repository: widget.repository,
          editing: _list,
        ),
      ),
    );
    if (edited == null || !mounted) return;
    setState(() => _list = edited);
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.listDeleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.listCancel)),
          TextButton(
            key: const Key('list-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.listDelete),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final navigator = Navigator.of(context);
    await widget.repository.delete(_list.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _list;
    final count = _comments?.length ?? list.comments;
    final films = list.films;
    return Scaffold(
      backgroundColor: LuxeColors.bg,
      appBar: AppBar(
        backgroundColor: LuxeColors.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(list.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: const Key('list-menu'),
            tooltip: l10n.listMenuTooltip,
            onPressed: _openMenu,
            icon: Icon(BootstrapIcons.three_dots_vertical,
                size: 20, color: LuxeColors.text),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Use the actual page width so the pinned row matches the grid in
          // the centered desktop navigator as well as on phones.
          final gridWidth = constraints.maxWidth - 32;
          final perRow = math.max(
            1,
            (gridWidth / (_tileMaxWidth + _tileSpacing)).ceil(),
          );
          final tileWidth = (gridWidth - _tileSpacing * (perRow - 1)) / perRow;
          final rowExtent = tileWidth / _tileAspect + _tileGap;
          final lastRowCount =
              films.length % perRow == 0 ? perRow : films.length % perRow;
          final firstOfLastRow = math.max(0, films.length - lastRowCount);
          return CustomScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              if (!_commentsExpanded) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.name,
                          style: TextStyle(
                            color: LuxeColors.text,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _CollectionMetaChip(
                          icon: BootstrapIcons.film,
                          label: l10n.listFilmCount(list.filmCount),
                        ),
                        const SizedBox(height: 18),
                        InkWell(
                          key: const Key('list-owner-profile'),
                          onTap: list.owner.id > 0
                              ? () => _openUser(list.owner.id)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                _Avatar(person: list.owner, size: 40),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.listBy(list.owner.username),
                                    style: TextStyle(
                                      color: LuxeColors.text,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!list.isMine && list.owner.id > 0) ...[
                          const SizedBox(height: 12),
                          _buildFollowAction(l10n),
                        ],
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  sliver: SliverToBoxAdapter(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ListActionPill(
                          key: const Key('list-heart'),
                          icon: list.liked
                              ? BootstrapIcons.heart_fill
                              : BootstrapIcons.heart,
                          label: '${list.likes}',
                          tooltip:
                              '${l10n.takeHeartLike}, ${l10n.takeHeartCount(list.likes)}',
                          selected: list.liked,
                          selectedColor: heartColor,
                          onPressed: _toggleHeart,
                        ),
                        _ListActionPill(
                          key: const Key('list-comment-button'),
                          icon: BootstrapIcons.chat,
                          label: '$count',
                          tooltip: l10n.listCommentCount(count),
                          onPressed: _jumpToComments,
                        ),
                        if (!list.isMine)
                          _ListActionPill(
                            key: const Key('list-save'),
                            icon: list.saved
                                ? BootstrapIcons.bookmark_fill
                                : BootstrapIcons.bookmark,
                            label: list.saved ? l10n.listUnsave : l10n.listSave,
                            selected: list.saved,
                            selectedColor: LuxeColors.accent,
                            onPressed: _toggleSave,
                          ),
                        _ListActionPill(
                          key: const Key('list-share'),
                          icon: BootstrapIcons.send,
                          label: l10n.listShare,
                          onPressed: _share,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child:
                      Divider(height: 1, thickness: 1, color: LuxeColors.hair),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.homeTabFilms,
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (firstOfLastRow > 0)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, _tileGap),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: _tileMaxWidth,
                        mainAxisSpacing: _tileGap,
                        crossAxisSpacing: _tileSpacing,
                        childAspectRatio: _tileAspect,
                      ),
                      itemCount: firstOfLastRow,
                      itemBuilder: (context, i) =>
                          _FilmTile(film: films[i], index: i),
                    ),
                  ),
                // The last row scrolls up, then stays pinned under the app bar.
                if (films.isNotEmpty)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedFilmRow(
                      films: films.sublist(firstOfLastRow),
                      firstFilmIndex: firstOfLastRow,
                      perRow: perRow,
                      extent: rowExtent,
                    ),
                  ),
              ],
              SliverToBoxAdapter(
                child: SizedBox(
                  key: _commentsKey,
                  height: _commentsExpanded ? 4 : 20,
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedBox(
                  extent: _commentsHeadingExtent,
                  child: ColoredBox(
                    key: const Key('list-comments-heading'),
                    color: LuxeColors.bg,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: LuxeColors.hair,
                          ),
                          SizedBox(
                            height: 52,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    count == 0
                                        ? l10n.listCommentsTitle
                                        : l10n.topicCommentsHeading(count),
                                    style: TextStyle(
                                      color: LuxeColors.text,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const Key('list-comments-expand'),
                                  tooltip: _commentsExpanded
                                      ? l10n.listCommentsCollapse
                                      : l10n.listCommentsExpand,
                                  onPressed: _toggleCommentsExpanded,
                                  icon: Icon(
                                    _commentsExpanded
                                        ? BootstrapIcons.arrows_angle_contract
                                        : BootstrapIcons.arrows_angle_expand,
                                    size: 18,
                                    color: LuxeColors.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                sliver: SliverToBoxAdapter(child: _buildComments(l10n)),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: themed(const Color(0xF20E0F12), const Color(0xF2F2EEE6)),
          border: Border(top: BorderSide(color: LuxeColors.hair)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    12, 10, 12, 10 + MediaQuery.viewInsetsOf(context).bottom),
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SizeTransition(
                      sizeFactor: animation,
                      alignment: Alignment.bottomCenter,
                      child: child,
                    ),
                  ),
                  child: !_commentsInView
                      ? FilledButton.icon(
                          key: const Key('list-comments-open'),
                          onPressed: _showComments,
                          icon: const Icon(BootstrapIcons.chat, size: 18),
                          label: Text(l10n.listCommentCount(count)),
                          style: FilledButton.styleFrom(
                            backgroundColor: LuxeColors.text,
                            foregroundColor: LuxeColors.bg,
                            minimumSize: const Size.fromHeight(50),
                            textStyle: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                        )
                      : Column(
                          key: const ValueKey('list-comment-box'),
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommentComposer(
                              key: const Key('list-comment-composer'),
                              mentionFriends: _mentionFriends,
                              controller: _input,
                              focusNode: _inputFocus,
                              sending: _sending,
                              onSend: _send,
                              replyingTo: _replyTo?.author.username,
                              onCancelReply: _cancelReply,
                              onPickPhoto: _pickPhoto,
                              photo: _photoBytes,
                              onRemovePhoto: _removePhoto,
                            ),
                            if (_sendFailed)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  l10n.listSendFailed,
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComments(AppLocalizations l10n) {
    if (_loadingComments) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(
          color: LuxeColors.accent,
          backgroundColor: LuxeColors.surface2,
        ),
      );
    }
    final comments = _comments;
    if (comments == null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              l10n.reviewCommentsFailed,
              style: TextStyle(color: LuxeColors.muted, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: _retryComments,
            child: Text(l10n.homeSectionErrorRetry),
          ),
        ],
      );
    }
    if (comments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            l10n.listCommentsEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LuxeColors.muted,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      );
    }
    return CommentThread(
      comments: [for (final comment in comments) listCommentAsThreadComment(comment)],
      onReply: _startReply,
      onOpenProfile: _openUser,
      previewFirstReply: true,
    );
  }
}

const double _tileMaxWidth = 140;
const double _tileSpacing = 12;
const double _tileGap = 14;
const double _tileAspect = .5;

const double _commentsHeadingExtent = 53;

/// A fixed-height box pinned to the top of the page while it scrolls.
class _PinnedBox extends SliverPersistentHeaderDelegate {
  _PinnedBox({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      child;

  @override
  bool shouldRebuild(_PinnedBox old) => true;
}

/// The list's last row of posters, pinned once the page scrolls past it.
class _PinnedFilmRow extends SliverPersistentHeaderDelegate {
  _PinnedFilmRow({
    required this.films,
    required this.firstFilmIndex,
    required this.perRow,
    required this.extent,
  });

  final List<ListFilm> films;
  final int firstFilmIndex;
  final int perRow;
  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return ColoredBox(
      key: const Key('list-pinned-films'),
      color: LuxeColors.bg,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, _tileGap),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < perRow; i++) ...[
              if (i > 0) const SizedBox(width: _tileSpacing),
              Expanded(
                child: i < films.length
                    ? _FilmTile(
                        film: films[i],
                        index: firstFilmIndex + i,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_PinnedFilmRow old) =>
      old.films != films ||
      old.firstFilmIndex != firstFilmIndex ||
      old.perRow != perRow ||
      old.extent != extent;
}

class _FilmTile extends StatelessWidget {
  const _FilmTile({required this.film, required this.index});

  final ListFilm film;
  final int index;

  @override
  Widget build(BuildContext context) {
    final poster = film.posterUrl;
    void open() => openOverview(
          context,
          Film(
              imdbId: film.filmId,
              title: film.title,
              posterUrl: film.posterUrl),
        );
    return Semantics(
      button: true,
      label: film.title,
      // The tap area is excluded below; keep its action for screen readers.
      onTap: open,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      LayoutBuilder(
                        builder: (context, box) => poster == null
                            ? const PosterPlaceholder()
                            : PosterImage(
                                url: poster,
                                width: box.maxWidth,
                                height: box.maxHeight,
                              ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0xB3000000),
                            ],
                            stops: [0.48, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .65),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .55),
                            ),
                          ),
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: Center(
                              child: Text(
                                key: Key('list-film-position-${index + 1}'),
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              film.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  TextStyle(color: LuxeColors.text, fontSize: 12, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionMetaChip extends StatelessWidget {
  const _CollectionMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: LuxeColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: LuxeColors.hair),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: LuxeColors.muted),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: LuxeColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
}

class _ListActionPill extends StatelessWidget {
  const _ListActionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.selected = false,
    this.selectedColor,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback onPressed;
  final bool selected;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? selectedColor ?? LuxeColors.text : LuxeColors.muted;
    final accessibleLabel = tooltip ?? label;
    return Semantics(
      button: true,
      selected: selected,
      label: accessibleLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: accessibleLabel,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 17),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            backgroundColor:
                selected ? color.withValues(alpha: .12) : LuxeColors.surface,
            side: BorderSide(
              color: selected ? color : LuxeColors.hair,
            ),
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.person, required this.size});

  final ListPerson person;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size + 8,
        child: Center(
          child: AvatarFrame(
            size: size,
            frame: person.frame,
            avatarUrl: absoluteApiUrl(person.avatarUrl),
            initial: person.username.isEmpty
                ? '?'
                : person.username[0].toUpperCase(),
            backgroundColor: LuxeColors.surface2,
            ringWidth: 0,
            animate: false,
          ),
        ),
      );
}

enum _ListAction { share, edit, delete, save }

/// One row of the ⋮ menu; closes the menu with [value].
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final _ListAction value;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? const Color(0xFFE5484D) : LuxeColors.text;
    return ListTile(
      leading: Icon(icon, size: 20, color: color),
      title: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      onTap: () => Navigator.of(context).pop(value),
    );
  }
}
