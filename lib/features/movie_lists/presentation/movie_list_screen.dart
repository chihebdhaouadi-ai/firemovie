import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/session.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/avatar_frame.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/domain/take.dart';
import '../../film_reviews/presentation/widgets/comment_thread.dart';
import '../../film_reviews/presentation/widgets/mention_suggestions.dart';
import '../../film_reviews/presentation/widgets/reply_bar.dart'
    show FloatingFoot;
import '../../film_reviews/presentation/widgets/take_heart.dart'
    show heartColor;
import '../../profile/data/profile_models.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/views/profile_screen.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../home/data/home_models.dart';
import '../../home/views/home_navigation.dart';
import '../../find/views/widgets/film/film_facts.dart'
    show FilmHeading, FilmPanel;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/calm/poster_fan.dart';
import '../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;
import '../data/movie_list.dart';
import '../data/movie_list_repository.dart';
import 'create_movie_list_screen.dart';
import '../../film_reviews/presentation/widgets/take_actions.dart'
    show confirmDeleteComment, showEditCommentSheet, showReportSheet;
import 'widgets/list_menu.dart';
import 'widgets/share_list_sheet.dart';
import 'list_thread_comment.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../home/views/widgets/calm/page_bar.dart';

/// A posted list: its covers in a fan, who made it, every film as a numbered
/// poster, and the comment thread, laid out like a topic's (replies, photos).
/// Wide windows have the comments beside the films; phones below them, with
/// the box at the bottom. Anyone can heart a list, its owner too.
/// The ⋮ menu top right sends the list to friends' chats; it also offers Edit
/// and Delete on your own list, and Save on someone else's.
class MovieListScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.list(list.id);

  const MovieListScreen({
    super.key,
    required this.list,
    required this.repository,
    this.social,
    this.profileRepository,
    this.openAtComments = false,
  });

  /// Opens at the comments rather than the films (from its comment button).
  final bool openAtComments;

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

  /// Whether a comment is being changed in the page.
  bool _editing = false;

  /// Whether the comments are on screen. Until they are, the bottom bar is a
  /// Comments button that slides down to them; then it is the comment box.
  bool _commentsInView = false;

  /// Holding at the comments while the page fills in: its films and its
  /// comments load after it opens. Ends as soon as the reader moves the page.
  late bool _landing = widget.openAtComments;

  void _land() {
    if (!_landing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _landing) _scrollToComments(Duration.zero);
    });
  }

  /// Whether the name has scrolled away, so the phone's top bar shows it.
  final _named = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _social = widget.social ?? SocialRepository();
    _profileRepository = widget.profileRepository ?? ProfileRepository();
    _scroll.addListener(_checkCommentsInView);
    _inputFocus.addListener(_checkCommentsInView);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCommentsInView());
    _land();
    _loadAll();
    // A guest who signs in while reading gets their own hearts and saves.
    Session.signIns.addListener(_loadAll);
  }

  void _loadAll() {
    unawaited(_loadList());
    unawaited(_loadComments());
    if (!_list.isMine) unawaited(_loadOwnerProfile());
    unawaited(MentionFriends.load(_social).then((friends) {
      if (mounted) setState(() => _mentionFriends = friends);
    }));
  }

  @override
  void dispose() {
    Session.signIns.removeListener(_loadAll);
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
    _named.dispose();
    super.dispose();
  }

  Future<void> _loadList() async {
    try {
      final list = await widget.repository.fetchList(_list.id);
      if (!mounted) return;
      final ownerChanged = list.owner.id != _list.owner.id;
      setState(() => _list = list);
      _land();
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
      _land();
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _checkCommentsInView());
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingComments = false);
    }
  }

  Future<void> _loadOwnerProfile() async {
    final ownerId = _list.owner.id;
    // Guests can't see profiles or follow; the owner's name stays.
    if (_list.isMine || ownerId <= 0 || Session.isGuest) {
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

  Future<void> _follow({required bool on}) async {
    final profile = _ownerProfile;
    if (profile == null || _friendBusy) return;
    void show(Friendship state) =>
        setState(() => _ownerProfile = _ownerProfile?.withFriendship(state));
    setState(() => _friendBusy = true);
    try {
      final now = await (on ? _social.follow : _social.unfollow)(profile.id);
      if (mounted) show(now);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.toastFailed(context.l10n.friendActionFailed);
      }
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  /// Follow and its answers, beside the owner's name.
  List<Widget> _followActions(AppLocalizations l10n) {
    if (_list.isMine || _list.owner.id <= 0 || _ownerProfileLoading) {
      return const [];
    }
    if (_ownerProfileFailed) {
      return [
        Text(l10n.listFollowStatusFailed,
            style: HomeLook.text(15, color: HomeLook.muted)),
        CalmPill(
          key: const Key('list-follow-retry'),
          text: l10n.homeSectionErrorRetry,
          onTap: _retryOwnerProfile,
        ),
      ];
    }
    CalmPill pill(String text, VoidCallback onTap,
            {CalmPillTone tone = CalmPillTone.outline}) =>
        CalmPill(
          text: text,
          tone: tone,
          height: 40,
          onTap: _friendBusy ? null : onTap,
        );
    return switch (_ownerProfile?.friendship) {
      Friendship.none => [
          pill(l10n.listFollowAction, () => _follow(on: true),
              tone: CalmPillTone.soft),
        ],
      Friendship.incoming => [
          pill(l10n.friendAccept, () => _follow(on: true),
              tone: CalmPillTone.soft),
        ],
      Friendship.outgoing => [
          pill(l10n.friendCancelRequest, () => _follow(on: false)),
        ],
      // Nothing to do about friends, or about yourself.
      Friendship.friends || Friendship.self || null => const [],
    };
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
    if (_scroll.hasClients) _named.value = _scroll.position.pixels > 90;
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

  /// Scrolls until the comments heading is at the top.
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
    _scrollToComments(!motionEnabled(context)
        ? Duration.zero
        : const Duration(milliseconds: 350));
    if (focus) _inputFocus.requestFocus();
  }

  /// A heart on the list, your own included: fills at once and saves in the
  /// background, going back if the server refuses.
  Future<void> _toggleHeart() async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReact)) {
      return;
    }
    if (!mounted) return;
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
      ScaffoldMessenger.maybeOf(context)
          ?.toastFailed(context.l10n.reviewVoteFailed);
    }
  }

  Future<void> _pickPhoto() async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReply)) {
      return;
    }
    if (!mounted) return;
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

  Future<void> _editComment(TakeComment comment) async {
    ListComment? saved;
    await showEditCommentSheet(
      context,
      comment: comment,
      save: (body) async {
        saved = await widget.repository
            .editComment(_list.id, comment.id, body: body);
        return listCommentAsThreadComment(saved!);
      },
    );
    final edited = saved;
    if (edited == null || !mounted) return;
    setState(() => _comments = [
          for (final old in _comments ?? const <ListComment>[])
            old.id == edited.id ? edited : old,
        ]);
  }

  /// Saves what its author wrote over it in the page.
  Future<String?> _rewriteComment(TakeComment comment, String words) async {
    final l10n = context.l10n;
    try {
      final saved = await widget.repository
          .editComment(_list.id, comment.id, body: words);
      if (mounted) {
        setState(() => _comments = [
              for (final old in _comments ?? const <ListComment>[])
                old.id == saved.id ? saved : old,
            ]);
      }
      return null;
    } catch (_) {
      return l10n.takeEditFailed;
    }
  }

  Future<void> _deleteComment(TakeComment comment) async {
    final deleted = await confirmDeleteComment(
      context,
      comment: comment,
      answers: repliesUnder(
          (_comments ?? const []).map(listCommentAsThreadComment), comment.id),
      delete: () => widget.repository.deleteComment(_list.id, comment.id),
    );
    if (!deleted || !mounted) return;
    final comments = _comments ?? const <ListComment>[];
    final gone = commentAndReplies(
        [for (final one in comments) (one.id, one.parentId)], comment.id);
    setState(() {
      _comments = [
        for (final one in comments)
          if (!gone.contains(one.id)) one,
      ];
      _list = _list.copyWith(comments: _list.comments - gone.length);
      if (gone.contains(_replyTo?.id)) _replyTo = null;
    });
  }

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

  /// The ⋮ menu: Share, then Edit and Delete (yours) or Save and Report
  /// (someone else's).
  Future<void> _openMenu() async {
    final list = _list;
    final choice = await showListMenu(context, list, canSave: true);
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
        await showReportSheet(
          context,
          title: context.l10n.listReportTitle,
          send: (reason, details) => widget.repository
              .report(list.id, reason: reason, details: details),
        );
    }
  }

  Future<void> _toggleSave() async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonSave)) {
      return;
    }
    if (!mounted) return;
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
      messenger?.toastSaved(saved ? l10n.listSavedToast : l10n.listUnsavedToast,
          saved: saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      messenger?.toastFailed(l10n.listSaveFailed);
    }
  }

  Future<void> _edit() async {
    final edited =
        await Navigator.of(context, rootNavigator: true).push<MovieList>(
      CreateMovieListScreen.route(
        repository: widget.repository,
        editing: _list,
      ),
    );
    if (edited == null || !mounted) return;
    setState(() => _list = edited);
  }

  Future<void> _delete() async {
    final sure = await confirmDeleteList(context);
    if (!sure || !mounted) return;
    final navigator = Navigator.of(context);
    await widget.repository.delete(_list.id);
    navigator.pop();
  }

  bool get _wide =>
      WindowSizeClass.of(context).hasSideNav || isGlassRoomy(context);

  int get _commentCount => _comments?.length ?? _list.comments;

  @override
  Widget build(BuildContext context) => _wide ? _widePage() : _phonePage();

  Widget _menuButton(AppLocalizations l10n) => IconButton(
        key: const Key('list-menu'),
        tooltip: l10n.listMenuTooltip,
        onPressed: _openMenu,
        icon: Icon(platformIcon(context, BootstrapIcons.three_dots_vertical),
            size: 22, color: HomeLook.ink),
      );

  Widget _films() => PosterWall(
        films: [
          for (final (index, film) in _list.films.indexed)
            WallFilm(
              id: film.filmId,
              title: film.title,
              posterUrl: film.posterUrl,
              position: index + 1,
            ),
        ],
        onOpen: (film) => openOverview(
          context,
          Film(
            imdbId: film.id,
            title: film.title,
            posterUrl: film.posterUrl,
          ),
        ),
      );

  /// Films first, the conversation beside them.
  Widget _widePage() {
    final l10n = context.l10n;
    final back = PageBar(
      back: const PageBack(key: ValueKey('list-back')),
      actions: [
        PageMenu(
          key: const Key('list-menu'),
          label: l10n.listMenuTooltip,
          onTap: _openMenu,
        ),
      ],
    );
    final glass = isGlassLook(context);
    final talk = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        glass ? _commentsTitle(l10n) : _commentsHeading(l10n),
        _composer(l10n),
        const SizedBox(height: 20),
        _buildComments(l10n),
      ],
    );
    final conversation = glass
        ? Container(
            decoration: FilmPanel.look,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: talk,
          )
        : talk;
    return Scaffold(
      backgroundColor: LuxeColors.bg,
      body: UnderTopBar(
          art: glass ? _list.films.firstOrNull?.posterUrl : null,
          artHeight: 660,
          builder: (context, inset) => SingleChildScrollView(
                controller: _scroll,
                padding:
                    EdgeInsets.fromLTRB(20, 16 + topOf(context, inset), 20, 56),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: PageWidth.page),
                    child: LayoutBuilder(
                      builder: (context, constraints) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          back,
                          const SizedBox(height: PageBar.gap),
                          if (glass && constraints.maxWidth >= 860)
                            _wideHeader(l10n)
                          else
                            _header(l10n, roomy: true),
                          SizedBox(height: glass ? 44 : 36),
                          if (constraints.maxWidth >= 860)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _films()),
                                SizedBox(width: glass ? PageWidth.gap : 56),
                                SizedBox(
                                    width: glass
                                        ? math.min(PageWidth.side,
                                            constraints.maxWidth * .34)
                                        : 320,
                                    child: conversation),
                              ],
                            )
                          else ...[
                            _films(),
                            const SizedBox(height: 40),
                            conversation,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              )),
    );
  }

  Widget _phonePage() {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: LuxeColors.bg,
      appBar: AppBar(
        backgroundColor: LuxeColors.bg,
        surfaceTintColor: Colors.transparent,
        title: ValueListenableBuilder<bool>(
          valueListenable: _named,
          builder: (context, shown, title) => ExcludeSemantics(
            child: AnimatedOpacity(
              duration: calmMotion(HomeLook.hover),
              opacity: shown ? 1 : 0,
              child: title,
            ),
          ),
          child: Text(_list.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.heading),
        ),
        actions: [_menuButton(l10n), const SizedBox(width: 4)],
      ),
      body: NotificationListener<ScrollStartNotification>(
        onNotification: (note) {
          // Only a finger on the page, not our own scrolling.
          if (note.dragDetails != null) _landing = false;
          return false;
        },
        child: CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              sliver: SliverToBoxAdapter(child: _header(l10n, roomy: false)),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(child: _films()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) => SliverToBoxAdapter(
                  child: ConstrainedBox(
                    // Opened at them, a few comments still start at the top.
                    constraints: BoxConstraints(
                      minHeight: widget.openAtComments
                          ? math.max(0, constraints.viewportMainAxisExtent - 24)
                          : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_commentsHeading(l10n), _buildComments(l10n)],
                    ),
                  ),
                ),
              ),
            ),
            if (isGlassLook(context))
              SliverToBoxAdapter(
                child: Builder(
                  builder: (context) =>
                      SizedBox(height: MediaQuery.paddingOf(context).bottom),
                ),
              ),
          ],
        ),
      ),
      // In the glass look the page runs on under the bar and ends above it.
      extendBody: isGlassLook(context),
      bottomNavigationBar:
          isGlassLook(context) ? _floatingBar(l10n) : _bottomBar(l10n),
    );
  }

  /// The same with its first films beside it, held like cards.
  Widget _wideHeader(AppLocalizations l10n) => Row(
        children: [
          Expanded(child: _header(l10n, roomy: true)),
          const SizedBox(width: 40),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: PosterFan(
              films: [
                for (final film in _list.films.take(3))
                  WallFilm(
                    id: film.filmId,
                    title: film.title,
                    posterUrl: film.posterUrl,
                  ),
              ],
            ),
          ),
        ],
      );

  /// Over the comments inside their card.
  Widget _commentsTitle(AppLocalizations l10n) => Padding(
        key: _commentsKey,
        padding: const EdgeInsets.only(bottom: 14),
        child: FilmPanel.heading(_commentCount == 0
            ? l10n.listCommentsTitle
            : l10n.topicCommentsHeading(_commentCount)),
      );

  /// The list's name, who made it and what to do.
  Widget _header(AppLocalizations l10n, {required bool roomy}) {
    final list = _list;
    final count = _commentCount;
    final owner = CalmTap(
      key: const Key('list-owner-profile'),
      onTap: list.owner.id > 0 ? () => _openUser(list.owner.id) : null,
      radius: 10,
      builder: (context, hovered) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Avatar(person: list.owner, size: 32),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              l10n.listBy(list.owner.username),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(15,
                  weight: FontWeight.w500,
                  color: hovered ? HomeLook.accent : HomeLook.ink),
            ),
          ),
        ],
      ),
    );
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            list.name,
            style: roomy && isGlassLook(context)
                ? HomeLook.text(
                    switch (list.name.length) {
                      <= 22 => 54,
                      <= 44 => 42,
                      _ => 32,
                    },
                    weight: FontWeight.w600,
                    color: HomeLook.ink,
                    height: 1.08,
                    tracking: -.045,
                  )
                : HomeLook.title(
                    roomy
                        ? (list.name.length > 28 ? 24 : 32)
                        : (list.name.length > 24 ? 20 : 24),
                    height: 1.12,
                  ),
          ),
        ),
        const SizedBox(height: 10),
        if (list.description.isNotEmpty) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              list.description,
              key: const Key('list-description'),
              style: HomeLook.text(17, height: 1.45),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(l10n.listFilmCount(list.filmCount),
            style: HomeLook.text(15,
                color: roomy ? HomeLook.body : HomeLook.muted)),
        if (roomy) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [owner, ..._followActions(l10n)],
          ),
        ],
      ],
    );
    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        CalmPill(
          key: const Key('list-heart'),
          icon: list.liked ? BootstrapIcons.heart_fill : BootstrapIcons.heart,
          iconColor: list.liked ? heartColor : null,
          text: '${list.likes}',
          label: '${l10n.takeHeartLike}, ${l10n.takeHeartCount(list.likes)}',
          tooltip: l10n.takeHeartLike,
          selected: list.liked,
          tone: CalmPillTone.soft,
          onTap: _toggleHeart,
        ),
        if (!roomy)
          CalmPill(
            key: const Key('list-comment-button'),
            icon: BootstrapIcons.chat,
            text: '$count',
            label: l10n.listCommentCount(count),
            tooltip: l10n.listCommentCount(count),
            tone: CalmPillTone.soft,
            onTap: _jumpToComments,
          ),
        if (list.isMine)
          CalmPill(
            key: const Key('list-edit'),
            text: l10n.collectionsEdit,
            label: l10n.listEdit,
            tone: CalmPillTone.soft,
            onTap: _edit,
          )
        else
          CalmPill(
            key: const Key('list-save'),
            icon: list.saved
                ? BootstrapIcons.bookmark_fill
                : BootstrapIcons.bookmark,
            text: list.saved ? l10n.listSavedNow : l10n.listSave,
            tooltip: list.saved ? l10n.listUnsave : null,
            tone: list.saved ? CalmPillTone.accent : CalmPillTone.soft,
            selected: list.saved,
            onTap: _toggleSave,
          ),
        CalmPill(
          key: const Key('list-share'),
          icon: AppIcons.share,
          // Phones have room for the icon only, in the longer languages.
          text: roomy ? l10n.listShare : null,
          label: l10n.listShare,
          tooltip: roomy ? null : l10n.listShare,
          tone: CalmPillTone.soft,
          onTap: _share,
        ),
      ],
    );
    if (roomy) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [name, const SizedBox(height: 22), actions],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        name,
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [owner, ..._followActions(l10n)],
        ),
        const SizedBox(height: 14),
        actions,
      ],
    );
  }

  Widget _commentsHeading(AppLocalizations l10n) => FilmHeading(
        key: _commentsKey,
        _commentCount == 0
            ? l10n.listCommentsTitle
            : l10n.topicCommentsHeading(_commentCount),
      );

  Widget _composer(AppLocalizations l10n) => Column(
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
            floating: !_wide,
            replyingWords: _replyTo?.body,
            problem: _sendFailed ? l10n.listSendFailed : null,
          ),
          if (_sendFailed && !isGlassLook(context))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l10n.listSendFailed,
                  style: HomeLook.text(13, color: AppColors.error)),
            ),
        ],
      );

  /// The comments of the list, or a way to them until they are on show.
  Widget _floatingBar(AppLocalizations l10n) => FloatingFoot(
        maxWidth: 720,
        away: _editing,
        child: AnimatedSwitcher(
          duration: motionDuration(context, const Duration(milliseconds: 220)),
          child: _commentsInView
              ? _composer(l10n)
              : GlassSurface(
                  radius: 26,
                  child: CalmTap(
                    key: const Key('list-comments-open'),
                    onTap: _showComments,
                    radius: 26,
                    builder: (context, hovered) => SizedBox(
                      height: 52,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(platformIcon(context, BootstrapIcons.chat),
                              size: 20, color: HomeLook.ink),
                          const SizedBox(width: 10),
                          Text(
                            l10n.listCommentCount(_commentCount),
                            style: HomeLook.text(16,
                                weight: FontWeight.w500, color: HomeLook.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      );

  Widget _bottomBar(AppLocalizations l10n) => Container(
        decoration: BoxDecoration(
          color: LuxeColors.bg,
          border: Border(top: BorderSide(color: HomeLook.line)),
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
                  duration: !motionEnabled(context)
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
                      ? CalmPill(
                          key: const Key('list-comments-open'),
                          icon: BootstrapIcons.chat,
                          text: l10n.listCommentCount(_commentCount),
                          tone: CalmPillTone.soft,
                          height: 50,
                          expand: true,
                          onTap: _showComments,
                        )
                      : _composer(l10n),
                ),
              ),
            ),
          ),
        ),
      );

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
      return RetryNote(
        text: l10n.reviewCommentsFailed,
        action: l10n.homeSectionErrorRetry,
        onRetry: _retryComments,
      );
    }
    if (comments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(l10n.listCommentsEmpty,
            style: HomeLook.text(15, color: HomeLook.muted, height: 1.5)),
      );
    }
    return CommentThread(
      comments: [
        for (final comment in comments) listCommentAsThreadComment(comment)
      ],
      onReply: _startReply,
      onEdit: _editComment,
      onRewrite: _rewriteComment,
      onEditing: (editing) => setState(() => _editing = editing),
      onCards: !_wide,
      onDelete: _deleteComment,
      onOpenProfile: _openUser,
      previewFirstReply: true,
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
            size: size + 4,
            avatarUrl: absoluteApiUrl(person.avatarUrl),
            initial: person.username.isEmpty
                ? '?'
                : person.username[0].toUpperCase(),
            backgroundColor: LuxeColors.surface2,
            ringWidth: 0,
          ),
        ),
      );
}
