import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/session.dart';
import '../../../../core/show_spoilers.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show openProfile;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_posts.dart';
import '../../../home/views/widgets/calm/subject_search.dart';
import '../../../home/views/widgets/take_summary_card.dart'
    show TakeAvatar, relativeTakeTime;
import '../../../profile/views/profile_screen.dart';
import '../../data/review_repository.dart';
import '../../data/take_actions_repository.dart';
import '../../data/translation_repository.dart';
import '../../domain/film_reaction.dart';
import '../../domain/review_stance.dart';
import '../../domain/take.dart';
import '../../domain/take_tag.dart';
import '../../../../core/widgets/glass_segments.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/under_top_bar.dart';
import '../../domain/topic_vote.dart';
import '../../../social/data/social_repository.dart';
import '../page_translation.dart';
import '../reaction_labels.dart';
import 'take_actions.dart';
import 'post_action.dart';
import 'take_history.dart';
import 'take_heart.dart';
import 'take_save_button.dart';
import 'take_photo.dart';
import 'take_text_block.dart';
import 'topic_video.dart';
import 'thread_lines.dart';
import 'translatable_text.dart';
import '../../../home/views/widgets/calm/page_bar.dart';

/// One reply as the page lists it: how deep it answers, and how many
/// answers it has under it.
class ReplyRow {
  const ReplyRow(this.comment, this.depth, this.answers);

  final TakeComment comment;
  final int depth;
  final int answers;
}

/// The replies in reading order. Conversations are ordered by [byTop] (best
/// liked first) or newest first; inside one, answers stay in the order they
/// were given so it reads as it happened. Answers under a [folded] reply are
/// left out.
List<ReplyRow> replyRows(
  List<TakeComment> comments, {
  required bool byTop,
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

  roots.sort((a, b) {
    if (byTop) {
      final order = b.likes.compareTo(a.likes);
      if (order != 0) return order;
    }
    return byAge(b, a);
  });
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

/// A take's page on wide windows: the post in large type beside its whole
/// poster, then the conversation, with the reply box always at hand below.
///
/// J and K step through the replies, R answers the current one (or the post),
/// and Escape leaves the reply box.
class WideDiscussion extends StatefulWidget {
  const WideDiscussion({
    super.key,
    required this.item,
    required this.reviews,
    required this.comments,
    required this.loading,
    required this.composer,
    required this.composerFocus,
    required this.onReply,
    this.onEdit,
    this.onDelete,
    required this.onVote,
    required this.onRetry,
    required this.onTakeChanged,
    required this.onDeleted,
    this.replyingTo,
    this.onCancelReply,
    this.focusCommentId,
    this.openAtReplies = false,
    this.actions,
    this.social,
    this.translations,
  });

  final TranslationRepository? translations;

  final FeedItem item;
  final ReviewRepository reviews;

  /// Null when they could not be loaded.
  final List<TakeComment>? comments;
  final bool loading;

  /// The reply box, and the focus node of its field.
  final Widget composer;
  final FocusNode composerFocus;

  /// Answers a reply; null answers the post itself.
  final ValueChanged<TakeComment?> onReply;

  /// Offers Edit on the viewer's own replies when set.
  final ValueChanged<TakeComment>? onEdit;

  /// Offers Delete on them when set.
  final ValueChanged<TakeComment>? onDelete;
  final void Function(TakeComment comment, TopicVote kind) onVote;
  final VoidCallback onRetry;
  final ValueChanged<Take> onTakeChanged;
  final VoidCallback onDeleted;
  final TakeComment? replyingTo;
  final VoidCallback? onCancelReply;

  /// A reply to open at (from a mention).
  final int? focusCommentId;

  /// Starts at the replies' heading instead of the post.
  final bool openAtReplies;
  final TakeActionsRepository? actions;
  final SocialRepository? social;

  @override
  State<WideDiscussion> createState() => _WideDiscussionState();
}

class _WideDiscussionState extends State<WideDiscussion>
    with FollowsShowSpoilers {
  final _scroll = ScrollController();
  final Map<int, GlobalKey> _keys = {};
  final _repliesKey = GlobalKey();

  /// Holding at the replies while the page fills in: they load after it
  /// opens, and a photo in the post can push them down. Ends as soon as the
  /// reader moves the page.
  late bool _landing = widget.openAtReplies && widget.focusCommentId == null;

  void _land() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final heading = _repliesKey.currentContext;
      if (!mounted || !_landing || heading == null) return;
      unawaited(Scrollable.ensureVisible(heading));
    });
  }

  bool _onScroll(ScrollStartNotification note) {
    // Only a finger on the page, not our own scrolling.
    if (note.dragDetails != null) _landing = false;
    return false;
  }

  /// First replies whose answers were asked for: those start closed. Inside an
  /// open conversation answers are there, unless [_folded].
  final Set<int> _opened = {};
  final Set<int> _folded = {};

  /// Whether all of a long post is shown.
  bool _wholeText = false;
  bool _byTop = true;
  bool _spoilerShown = false;

  /// The reply J and K are on.
  int? _current;

  Take get _take => widget.item.take;

  late final PageTranslation _translation = PageTranslation(
    takeId: _take.id,
    repository: widget.translations ?? ApiTranslationRepository(),
  )..addListener(_translated);
  String? _language;

  void _translated() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    // Another language in the menu: back to what they wrote.
    if (_language != null && language != _language && _translation.on) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _translation.hide();
      });
    }
    _language = language;
  }

  /// Everything there is to read here, in reading order.
  List<String> get _translationKeys => [
        if (_take.title.trim().isNotEmpty) 'title',
        if (_take.body.trim().isNotEmpty) 'body',
        if (_take.scene.trim().isNotEmpty) 'scene',
        for (final option in _take.pollOptions) 'option:${option.id}',
        for (final row in replyRows(widget.comments ?? const [], byTop: _byTop))
          if (row.comment.body.trim().isNotEmpty) 'comment:${row.comment.id}',
      ];

  Future<void> _translateAll() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final result = await _translation.show(_translationKeys, _language!);
    if (!mounted) return;
    final said = switch (result) {
      PageTranslationResult.nothing => l10n.translateNothing,
      PageTranslationResult.partly => l10n.translatePartly,
      PageTranslationResult.failed => l10n.reviewTranslateFailed,
      _ => null,
    };
    if (said == null) return;
    final nothing = result == PageTranslationResult.nothing;
    messenger?.toast(
      said,
      kind: nothing ? ToastKind.info : ToastKind.failed,
      action: nothing
          ? null
          : ToastAction(
              label: l10n.homeSectionErrorRetry,
              onPressed: () {
                if (mounted) unawaited(_translateAll());
              },
            ),
    );
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _openAtFocus();
    if (_landing) _land();
  }

  @override
  void didUpdateWidget(WideDiscussion old) {
    super.didUpdateWidget(old);
    final before = old.comments;
    final now = widget.comments;
    _forgetEdited(old);
    if (_landing && (old.loading != widget.loading || before != now)) _land();
    if (identical(before, now) || now == null) return;
    if (before == null) {
      _openAtFocus();
      // Asked for while the replies were still on their way.
      if (_translation.on) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _translation.on) unawaited(_translateAll());
        });
      }
      return;
    }
    final known = {for (final comment in before) comment.id};
    final added = now.where((comment) => !known.contains(comment.id));
    // Something just sent: show it where it landed.
    if (added.length == 1) _goTo(added.single.id);
  }

  /// A translation of words that were changed since says the old ones.
  void _forgetEdited(WideDiscussion old) {
    final (was, take) = (old.item.take, _take);
    if (was.title != take.title) _translation.forget('title');
    if (was.body != take.body) _translation.forget('body');
    if (identical(old.comments, widget.comments)) return;
    final said = {for (final c in old.comments ?? const []) c.id: c.body};
    for (final comment in widget.comments ?? const <TakeComment>[]) {
      if (said.containsKey(comment.id) && said[comment.id] != comment.body) {
        _translation.forget('comment:${comment.id}');
      }
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _scroll.dispose();
    _translation.dispose();
    super.dispose();
  }

  void _openAtFocus() {
    final id = widget.focusCommentId;
    if (id != null && (widget.comments?.any((c) => c.id == id) ?? false)) {
      _goTo(id);
    }
  }

  List<ReplyRow> get _rows => replyRows(
        widget.comments ?? const [],
        byTop: _byTop,
        folded: {
          ..._folded,
          for (final row
              in replyRows(widget.comments ?? const [], byTop: _byTop))
            if (row.depth == 0 && !_opened.contains(row.comment.id))
              row.comment.id,
        },
      );

  /// Makes [id] the current reply, unfolding what hides it, and brings it
  /// into view.
  void _goTo(int id) {
    _landing = false;
    final byId = {
      for (final comment in widget.comments ?? const <TakeComment>[])
        comment.id: comment,
    };
    var parent = byId[id]?.parentId;
    final seen = <int>{};
    while (parent != null && seen.add(parent)) {
      _folded.remove(parent);
      _opened.add(parent);
      parent = byId[parent]?.parentId;
    }
    setState(() => _current = id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[id]?.currentContext;
      if (!mounted || target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        alignment: .25,
        duration: calmMotion(HomeLook.open),
        curve: Curves.easeOut,
      );
    });
  }

  void _step(int by) {
    final rows = _rows;
    if (rows.isEmpty) return;
    final at = rows.indexWhere((row) => row.comment.id == _current);
    final next = at < 0 ? (by > 0 ? 0 : rows.length - 1) : at + by;
    if (next < 0 || next >= rows.length) return;
    _goTo(rows[next].comment.id);
  }

  void _answerCurrent() {
    final current = _current;
    final comments = widget.comments ?? const <TakeComment>[];
    widget.onReply(
      comments.where((comment) => comment.id == current).firstOrNull,
    );
  }

  /// Whether nothing covers this page: no dialog, sheet or other page, in
  /// this navigator or one around it.
  bool get _onTop {
    for (BuildContext? at = context;
        at != null;
        at = at.findAncestorStateOfType<NavigatorState>()?.context) {
      if (!(ModalRoute.of(at)?.isCurrent ?? true)) return false;
    }
    return true;
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    final keys = HardwareKeyboard.instance;
    // Leave the browser's own shortcuts alone (Cmd + R).
    if (keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed) {
      return false;
    }
    final action = switch (event.logicalKey) {
      LogicalKeyboardKey.keyJ => () => _step(1),
      LogicalKeyboardKey.keyK => () => _step(-1),
      LogicalKeyboardKey.keyR => _answerCurrent,
      _ => null,
    };
    if (action == null || !mounted || !_onTop) return false;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null &&
        (focused.widget is EditableText ||
            focused.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return false;
    }
    action();
    return true;
  }

  void _leaveComposer() {
    widget.composerFocus.unfocus();
    widget.onCancelReply?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (!_glassWide) return _page(context, 0);
    return UnderTopBar(
      art: _take.person == null
          ? (hasFilm(widget.item) ? widget.item.film.posterUrl : null)
          : _take.person?.photoUrl,
      artHeight: 640,
      builder: _page,
    );
  }

  /// Windows with a side panel in the glass look: the post stands over the
  /// colours of the film it is about, and the replies are cards.
  bool get _glassWide => isGlassRoomy(context);

  /// [inset] is the height of the shell's bar, which the page runs on under.
  Widget _page(BuildContext context, double inset) {
    final ios = isGlassPhone(context);
    final glass = _glassWide;
    return Material(
      color: glass ? Colors.transparent : HomeLook.background,
      child: Column(
        children: [
          // The way back stays, wherever the page is opened or read to.
          if (ios)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: _topRow(),
            ),
          Expanded(
            child: Focus(
              autofocus: true,
              child: NotificationListener<ScrollStartNotification>(
                onNotification: _onScroll,
                child: Scrollbar(
                  controller: _scroll,
                  child: LayoutBuilder(
                      builder: (context, view) => SingleChildScrollView(
                            key: const ValueKey('discussion-scroll'),
                            controller: _scroll,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                    maxWidth: PageWidth.post),
                                child: Padding(
                                  padding: MediaQuery.sizeOf(context).width <
                                          600
                                      ? const EdgeInsets.fromLTRB(16, 4, 16, 40)
                                      : EdgeInsets.fromLTRB(
                                          32,
                                          topOf(context, inset) + PageBar.top,
                                          32,
                                          56),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (!ios) ...[
                                        _topRow(),
                                        const SizedBox(height: PageBar.gap),
                                      ],
                                      NotificationListener<
                                          SizeChangedLayoutNotification>(
                                        onNotification: (_) {
                                          if (_landing) _land();
                                          return false;
                                        },
                                        child: SizeChangedLayoutNotifier(
                                            child: _post()),
                                      ),
                                      SizedBox(height: glass ? 52 : 40),
                                      ConstrainedBox(
                                        // Opened at them, a few replies still start at
                                        // the top of the page.
                                        constraints: BoxConstraints(
                                          minHeight: widget.openAtReplies
                                              ? math.max(0, view.maxHeight - 40)
                                              : 0,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            KeyedSubtree(
                                                key: _repliesKey,
                                                child: _repliesHeader()),
                                            const SizedBox(height: 12),
                                            _replies(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )),
                ),
              ),
            ),
          ),
          _composer(),
        ],
      ),
    );
  }

  Widget _topRow() {
    return Row(
      children: [
        const PageBack(key: ValueKey('discussion-back')),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            // The translation service is for members.
            child: Session.isGuest ? null : _translateButton(),
          ),
        ),
        const SizedBox(width: 4),
        BarEdge(
          child: SizedBox.square(
            dimension: 44,
            child: TakeTopActions(
              take: _take,
              vertical: true,
              actions: widget.actions,
              social: widget.social,
              reviews: widget.reviews,
              iconColor: HomeLook.ink,
              onSaved: widget.onTakeChanged,
              onEdited: widget.onTakeChanged,
              onDeleted: widget.onDeleted,
            ),
          ),
        ),
      ],
    );
  }

  /// Turns the whole page, so it sits with what belongs to the page.
  Widget _translateButton() {
    final l10n = context.l10n;
    final on = _translation.on;
    return CalmPill(
      key: const ValueKey('discussion-translate'),
      icon: BootstrapIcons.translate,
      text: _translation.busy
          ? l10n.translateAllBusy
          : on
              ? l10n.reviewShowOriginal
              : l10n.translateAll,
      tooltip: on || _translation.busy ? null : l10n.translateAllHint,
      selected: on,
      onTap: _translation.busy
          ? null
          : on
              ? _translation.hide
              : _translateAll,
    );
  }

  // --- The post ----------------------------------------------------------

  /// Under the buttons, at full width: what comes with the words.
  Widget? _media() {
    if (_take.spoiler && !_take.isMine && !_spoilerShown && !showSpoilers) {
      return null;
    }
    final photo = switch (_take.imageUrl) {
      final url? when url.isNotEmpty => TakePhoto(url: url),
      _ => null,
    };
    final video = switch (_take.videoUrl) {
      final url? => TopicVideo(url: url, maxHeight: 620),
      null => null,
    };
    if (photo == null && video == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final part in [photo, video].nonNulls)
          Padding(padding: const EdgeInsets.only(top: 24), child: part),
      ],
    );
  }

  static const _authorHeight = 44.0;
  static const _buttons = 44.0;

  Widget _post() {
    final item = widget.item;
    final film = item.film;
    final media = _media();
    return LayoutBuilder(builder: (context, constraints) {
      final narrow = constraints.maxWidth < 560;
      final person = _take.person;
      final about = person != null || hasFilm(item);
      // Phones: the words take the whole width, what they are about sits in a
      // row of its own under them.
      final beside = about && constraints.maxWidth >= 460;
      if (!beside) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _author(),
            const SizedBox(height: 20),
            _words(narrow, width: constraints.maxWidth, height: 300),
            if (about) ...[const SizedBox(height: 20), _about()],
            const SizedBox(height: 18),
            _postActions(),
            if (media != null) media,
          ],
        );
      }
      final posterWidth = narrow
          ? 120.0
          : _glassWide
              ? 212.0
              : 172.0;
      final gap = narrow
          ? 20.0
          : _glassWide
              ? 48.0
              : 36.0;
      // As high as the poster with its button, so that the post's own buttons
      // stand on that button's line. All of a long text pushes them down.
      final height = posterWidth * 1.5 + 12 + _buttons;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _author(),
                          const SizedBox(height: 18),
                          _words(
                            narrow,
                            width: constraints.maxWidth - posterWidth - gap,
                            height: height - _authorHeight - 18 - 14 - _buttons,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: _postActions(),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: gap),
              SizedBox(
                width: posterWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (person != null) ...[
                      CalmPortrait(person: person, width: posterWidth),
                      const SizedBox(height: 12),
                      Text(person.name,
                          style: HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.ink)),
                      Text(personJob(context.l10n, person),
                          style: HomeLook.text(15, color: HomeLook.muted)),
                    ] else ...[
                      CalmPoster(film: film, width: posterWidth),
                      const SizedBox(height: 12),
                      SizedBox(
                        key: const ValueKey('discussion-poster-side'),
                        height: _buttons,
                        child: CalmWatchlistButton(film: film, prominent: true),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (media != null) media,
        ],
      );
    });
  }

  /// The film or person the post is about, with the watchlist for a film.
  Widget _about() {
    final film = widget.item.film;
    final person = _take.person;
    return Row(
      key: const ValueKey('discussion-about'),
      children: [
        if (person != null)
          CalmPortrait(person: person, width: 56)
        else
          CalmPoster(film: film, width: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                person?.name ?? film.displayTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.ink),
              ),
              if (person != null)
                Text(personJob(context.l10n, person),
                    style: HomeLook.text(15, color: HomeLook.muted)),
            ],
          ),
        ),
        if (person == null) CalmWatchlistButton(film: film),
      ],
    );
  }

  Widget _author() {
    final take = _take;
    return Row(
      children: [
        Flexible(
          child: _Person(
            name: take.authorName,
            avatarUrl: take.authorAvatarUrl,
            size: 44,
            onTap: () => _openPerson(take.authorId, isMe: take.isMine),
            detail: postDetails(context, widget.item),
            onArt: _glassWide,
          ),
        ),
        if (take.edited) ...[
          const SizedBox(width: 14),
          TakeEditedMark(take: take, actions: widget.actions),
        ],
      ],
    );
  }

  void _openPerson(int id, {required bool isMe}) {
    if (isMe) {
      openProfile(context);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ProfileScreen(userId: id)),
    );
  }

  /// How many lines of [text] fit in [height], or null when all of them do.
  int? _linesIn(String text, TextStyle style, double width, double height) {
    final painter = TextPainter(
      text: TextSpan(
          text: text, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final (all, line) = (painter.height, painter.preferredLineHeight);
    painter.dispose();
    if (all <= height + 1) return null;
    // Room for the word that opens the rest.
    return math.max(2, ((height - _moreHeight) / line).floor());
  }

  static const _moreHeight = 34.0;

  /// The post's words, [width] wide. Text that would be higher than [height]
  /// is folded until the reader asks for all of it.
  Widget _words(bool narrow, {required double width, required double height}) {
    final l10n = context.l10n;
    final take = _take;
    if (take.spoiler && !take.isMine && !_spoilerShown && !showSpoilers) {
      final body = take.body.trim();
      return CalmSpoilerCover(
        take: take,
        titleStyle: HomeLook.headline(take.title.trim().length,
            narrow: narrow, large: _glassWide),
        bodyStyle: take.title.trim().isEmpty && body.length <= 160
            ? HomeLook.headline(body.length, narrow: narrow, large: _glassWide)
            : HomeLook.text(17, color: HomeLook.body, height: 1.6),
        onShow: () => setState(() => _spoilerShown = true),
      );
    }
    final title = (_translation.text('title') ?? take.title).trim();
    final body = (_translation.text('body') ?? take.body).trim();
    // The whole text is here, so long ones step down to reading size.
    final headline = title.isEmpty && body.length <= 160;
    final scene = [
      if (take.scene.isNotEmpty) _translation.text('scene') ?? take.scene,
      if (take.timecode.isNotEmpty) take.timecode,
    ].join(', ');
    final feelings = take.tag == TakeTag.review
        ? take.authorFeelings
        : const <FilmReaction>[];
    final titleStyle =
        HomeLook.headline(title.length, narrow: narrow, large: _glassWide);
    final bodyStyle = headline
        ? HomeLook.headline(body.length, narrow: narrow, large: _glassWide)
        : HomeLook.text(17, color: HomeLook.body, height: 1.6);
    var left = height;
    if (scene.isNotEmpty) left -= 28;
    if (feelings.length > 1) left -= 34;
    if (title.isNotEmpty) {
      final painter = TextPainter(
        text: TextSpan(text: title, style: titleStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: width);
      left -= painter.height + 14;
      painter.dispose();
    }
    final lines = body.isEmpty ? null : _linesIn(body, bodyStyle, width, left);
    final folded = lines != null && !_wholeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scene.isNotEmpty) ...[
          Text(scene,
              style: HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.muted)),
          const SizedBox(height: 8),
        ],
        Semantics(
          header: true,
          child: TakeTextBlock(
            take: take,
            title: title,
            gap: 14,
            titleStyle: titleStyle,
            body: body.isEmpty
                ? null
                : folded
                    ? Text(
                        body,
                        key: const ValueKey('discussion-body-folded'),
                        maxLines: lines,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle,
                      )
                    : SelectableText(
                        body,
                        key: const ValueKey('discussion-body'),
                        style: bodyStyle,
                      ),
          ),
        ),
        if (lines != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmTap(
              key: const ValueKey('discussion-more'),
              onTap: () => setState(() => _wholeText = !_wholeText),
              radius: 6,
              builder: (context, hovered) => Container(
                height: _moreHeight,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  folded ? l10n.overviewShowMore : l10n.overviewShowLess,
                  style: hoverStyle(
                      context,
                      HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.accent),
                      hovered: hovered),
                ),
              ),
            ),
          ),
        // More than one feeling: the line under the name shows only one.
        if (feelings.length > 1) ...[
          const SizedBox(height: 14),
          Text(
            [
              for (final feeling in feelings) reactionLabel(l10n, feeling),
            ].join(', '),
            style: HomeLook.text(15, color: HomeLook.muted),
          ),
        ],
        if (take.tag == TakeTag.poll) ...[
          const SizedBox(height: 22),
          CalmPoll(
            take: take,
            reviews: widget.reviews,
            onChanged: widget.onTakeChanged,
            labelOf: (option) => _translation.text('option:${option.id}'),
          ),
        ],
      ],
    );
  }

  Widget _postActions() {
    final l10n = context.l10n;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CalmPill(
          key: const ValueKey('discussion-write'),
          text: l10n.discussionWrite,
          tone: _glassWide ? CalmPillTone.ink : CalmPillTone.accent,
          onTap: () => widget.onReply(null),
        ),
        TakeHeart(
          take: _take,
          reviews: widget.reviews,
          pill: true,
          onChanged: widget.onTakeChanged,
        ),
        PostAction(
          key: const ValueKey('discussion-send'),
          icon: AppIcons.share,
          label: l10n.takeActionShare,
          onTap: () => showShareTakeSheet(
            context,
            take: _take,
            actions: widget.actions ?? ApiTakeActionsRepository(),
            social: widget.social ?? SocialRepository(),
          ),
        ),
        PostAction(
          key: const ValueKey('discussion-copy-link'),
          icon: BootstrapIcons.link_45deg,
          label: l10n.takeActionCopyLink,
          onTap: _copyLink,
        ),
        TakeSaveButton(
          take: _take,
          reviews: widget.reviews,
          onChanged: widget.onTakeChanged,
        ),
      ],
    );
  }

  Future<void> _copyLink() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final copied = context.l10n.takeLinkCopied;
    await Clipboard.setData(ClipboardData(text: takeShareLink(_take)));
    messenger?.toast(copied, icon: BootstrapIcons.link_45deg);
  }

  // --- The replies -------------------------------------------------------

  Widget _repliesHeader() {
    final l10n = context.l10n;
    final count = widget.comments?.length ?? _take.commentCount;
    Widget order(String text, {required bool byTop}) => CalmTap(
          key: ValueKey('discussion-sort-${byTop ? 'top' : 'newest'}'),
          onTap: () => setState(() => _byTop = byTop),
          radius: 8,
          selected: _byTop == byTop,
          builder: (context, hovered) => SizedBox(
            height: 44,
            child: Align(
              widthFactor: 1,
              child: Text(
                text,
                style: HomeLook.text(15,
                    weight: FontWeight.w500,
                    color: _byTop == byTop || hovered
                        ? HomeLook.ink
                        : HomeLook.muted),
              ),
            ),
          ),
        );
    return Container(
      padding: EdgeInsets.only(top: _glassWide ? 0 : 20),
      decoration: BoxDecoration(
        border:
            _glassWide ? null : Border(top: BorderSide(color: HomeLook.line)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.exploreReplyCount(count),
              style: HomeLook.text(_glassWide ? 23 : 17,
                  weight: FontWeight.w600, color: HomeLook.ink, tracking: -.02),
            ),
          ),
          if (count > 1 && isGlassLook(context))
            GlassSegments<bool>(
              values: const [true, false],
              selected: _byTop,
              label: (byTop) =>
                  byTop ? l10n.exploreSortTop : l10n.exploreSortNewest,
              keyOf: (byTop) => 'discussion-sort-${byTop ? 'top' : 'newest'}',
              onSelected: (byTop) => setState(() => _byTop = byTop),
            )
          else if (count > 1)
            Wrap(
              spacing: 20,
              children: [
                order(l10n.exploreSortTop, byTop: true),
                order(l10n.exploreSortNewest, byTop: false),
              ],
            ),
        ],
      ),
    );
  }

  Widget _replies() {
    final l10n = context.l10n;
    if (widget.loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: LinearProgressIndicator(
          minHeight: 2,
          color: HomeLook.accent,
          backgroundColor: HomeLook.soft,
        ),
      );
    }
    if (widget.comments == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          children: [
            Expanded(
              child: Text(l10n.reviewCommentsFailed,
                  style: HomeLook.text(17, color: HomeLook.ink)),
            ),
            CalmPill(
              text: l10n.homeSectionErrorRetry,
              tone: CalmPillTone.soft,
              onTap: widget.onRetry,
            ),
          ],
        ),
      );
    }
    final rows = _rows;
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: isGlassLook(context)
            ? CalmEmpty(text: l10n.topicBeFirst)
            : Text(l10n.topicBeFirst,
                style: HomeLook.text(15, color: HomeLook.muted)),
      );
    }
    Widget reply(int index, ReplyRow row) => _Reply(
          key: _keys.putIfAbsent(row.comment.id, GlobalKey.new),
          row: row,
          next: [for (final later in rows.skip(index + 1)) later.depth],
          translation: _translation.part('comment:${row.comment.id}'),
          showStance: _take.tag == TakeTag.review,
          current: row.comment.id == _current,
          folded: row.depth == 0
              ? !_opened.contains(row.comment.id)
              : _folded.contains(row.comment.id),
          onFold: () => setState(() {
            final turned = row.depth == 0 ? _opened : _folded;
            if (!turned.remove(row.comment.id)) turned.add(row.comment.id);
          }),
          onReply: () {
            setState(() => _current = row.comment.id);
            widget.onReply(row.comment);
          },
          onEdit: row.comment.isMine && widget.onEdit != null
              ? () => widget.onEdit!(row.comment)
              : null,
          onDelete: row.comment.isMine && widget.onDelete != null
              ? () => widget.onDelete!(row.comment)
              : null,
          onVote: (kind) => widget.onVote(row.comment, kind),
          onOpenAuthor: () =>
              _openPerson(row.comment.authorId, isMe: row.comment.isMine),
        );
    // A reply with all its answers.
    final threads = <List<Widget>>[];
    for (final (index, row) in rows.indexed) {
      if (row.depth == 0 || threads.isEmpty) threads.add([]);
      threads.last.add(reply(index, row));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, thread) in threads.indexed)
          if (_glassWide)
            Container(
              margin: EdgeInsets.only(top: index == 0 ? 4 : 12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: HomeLook.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: HomeLook.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: thread,
              ),
            )
          else
            ...thread,
        // Keys are no use without a keyboard.
        if (rows.length > 1 && WindowSizeClass.of(context).hasSideNav)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.discussionKeys,
              key: const ValueKey('discussion-keys'),
              style: HomeLook.text(13, color: HomeLook.muted),
            ),
          ),
      ],
    );
  }

  Widget _composer() => ToastFloor(
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _leaveComposer,
          },
          child: Container(
            decoration: BoxDecoration(
              color: HomeLook.background,
              // In the glass look the replies fade out over it instead.
              border: _glassWide
                  ? null
                  : Border(top: BorderSide(color: HomeLook.line)),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: PageWidth.post),
                  child: Padding(
                    padding: MediaQuery.sizeOf(context).width < 600
                        ? const EdgeInsets.fromLTRB(12, 10, 12, 10)
                        : EdgeInsets.fromLTRB(32, _glassWide ? 4 : 14, 32, 16),
                    child: widget.composer,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// A name with a photo beside it, opening that person's profile.
class _Person extends StatelessWidget {
  const _Person({
    required this.name,
    required this.size,
    required this.onTap,
    this.avatarUrl,
    this.detail,
    this.photoOnTop = false,
    this.onArt = false,
  });

  /// Over the colours of the film, where small grey words would be lost.
  final bool onArt;

  final String name;
  final double size;
  final VoidCallback onTap;
  final String? avatarUrl;
  final String? detail;

  /// Keeps the photo at the top beside taller words.
  final bool photoOnTop;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: CalmTap(
          onTap: onTap,
          builder: (context, hovered) => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: photoOnTop && detail != null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              TakeAvatar(name: name, url: avatarUrl, size: size),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: hoverStyle(
                          context,
                          HomeLook.text(15,
                              weight: FontWeight.w500,
                              color: HomeLook.ink,
                              height: 1.35),
                          hovered: hovered),
                    ),
                    if (detail case final detail?)
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(13,
                            color: onArt ? HomeLook.body : HomeLook.muted,
                            height: 1.35),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// One reply: who, what they said and what to do with it. Answers are set in
/// under the reply they answer, joined to its photo by a curved line.
class _Reply extends StatelessWidget {
  const _Reply({
    super.key,
    required this.row,
    required this.next,
    required this.showStance,
    required this.current,
    required this.folded,
    required this.onFold,
    required this.onReply,
    this.onEdit,
    this.onDelete,
    required this.onVote,
    required this.onOpenAuthor,
    this.translation,
  });

  /// Its words in the reader's language, while the page is translated.
  final TranslatedText? translation;

  final ReplyRow row;

  /// How deep the replies under this one are, for the lines between them.
  final List<int> next;
  final bool showStance;
  final bool current;
  final bool folded;
  final VoidCallback onFold;
  final VoidCallback onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<TopicVote> onVote;
  final VoidCallback onOpenAuthor;

  static const _indent = 34.0;

  /// Deeper answers stay at this level, so lines never get too short.
  static const _maxDepth = 4;

  static const _photo = 36.0;
  static const _pad = 12.0;
  static const _margin = 4.0;

  static double _photoAt(int level) => level * _indent + _pad;
  static double _lineAt(int level) => _photoAt(level) + _photo / 2;

  /// Whether another answer hangs on the line at [level] further down.
  bool _goesOn(int level) {
    for (final depth in next) {
      final shown = depth.clamp(0, _maxDepth);
      if (shown <= level) return false;
      if (shown == level + 1) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final comment = row.comment;
    final depth = row.depth.clamp(0, _maxDepth);
    final createdAt = comment.createdAt;
    final notes = [
      if (comment.isWriter) l10n.reviewWriterBadge,
      if (createdAt != null) relativeTakeTime(context, createdAt),
      if (comment.edited) l10n.takeEditedMark,
    ].join(', ');
    const middle = _margin + _pad + _photo / 2;
    return CustomPaint(
      foregroundPainter: ThreadLines(
        direction: Directionality.of(context),
        passing: [
          for (var level = 0; level < depth - 1; level++)
            if (_goesOn(level)) _lineAt(level),
        ],
        into: depth == 0 ? null : _lineAt(depth - 1),
        goesOn: depth > 0 && _goesOn(depth - 1),
        photoStart: _photoAt(depth),
        photoMiddle: middle,
        stem: _goesOn(depth) ? _lineAt(depth) : null,
        stemTop: middle + _photo / 2 + ThreadLines.gap,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: depth * _indent),
        child: AnimatedContainer(
          key: ValueKey('discussion-reply-${comment.id}'),
          duration: calmMotion(HomeLook.hover),
          margin: const EdgeInsets.symmetric(vertical: _margin),
          padding: const EdgeInsets.fromLTRB(_pad, _pad, _pad, 6),
          decoration: BoxDecoration(
            color: current ? HomeLook.soft : HomeLook.soft.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Semantics(
            container: true,
            selected: current,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: _Person(
                        name: comment.authorName,
                        avatarUrl: comment.authorAvatarUrl,
                        size: _photo,
                        photoOnTop: true,
                        detail: notes.isEmpty ? null : notes,
                        onTap: onOpenAuthor,
                      ),
                    ),
                    if (showStance && comment.stance != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 12),
                        child: Text(
                          _stance(l10n, comment.stance!),
                          style: HomeLook.text(13,
                              weight: FontWeight.w500, color: HomeLook.accent),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (comment.body.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        TranslatableText(
                          text: comment.body,
                          page: translation,
                          collapsedMaxLines: 12,
                          style: HomeLook.text(17,
                              color: HomeLook.body, height: 1.6),
                          linkStyle: HomeLook.text(13, color: HomeLook.muted),
                        ),
                      ],
                      if (comment.imageUrl case final url?) ...[
                        const SizedBox(height: 8),
                        _Photo(url: url),
                      ],
                      _actions(l10n),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _stance(AppLocalizations l10n, ReviewStance stance) =>
      switch (stance) {
        ReviewStance.changedMyMind => l10n.reviewVoteChangedMyMind,
        ReviewStance.disagreeButFair => l10n.reviewVoteDisagreeFair,
      };

  Widget _actions(AppLocalizations l10n) {
    final comment = row.comment;
    final liked = comment.myVote == TopicVote.like;

    return Transform.translate(
      // Lines the first icon up with the text.
      offset: const Offset(-10, 0),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // One reaction, as on the post itself.
          CalmPill(
            key: ValueKey('discussion-like-${comment.id}'),
            icon: liked ? BootstrapIcons.heart_fill : BootstrapIcons.heart,
            iconColor: liked ? heartColor : null,
            text: comment.likes == 0 ? null : '${comment.likes}',
            label: '${l10n.discussionLike}, ${comment.likes}',
            tooltip: l10n.discussionLike,
            // Nobody likes their own reply.
            onTap: comment.isMine ? null : () => onVote(TopicVote.like),
          ),
          CalmPill(
            key: ValueKey('discussion-answer-${comment.id}'),
            text: l10n.reviewReply,
            onTap: onReply,
          ),
          if (onEdit case final onEdit?)
            CalmPill(
              key: ValueKey('discussion-edit-${comment.id}'),
              text: l10n.takeActionEdit,
              onTap: onEdit,
            ),
          if (onDelete case final onDelete?)
            CalmPill(
              key: ValueKey('discussion-delete-${comment.id}'),
              text: l10n.takeActionDelete,
              onTap: onDelete,
            ),
          if (row.answers > 0)
            CalmPill(
              key: ValueKey('discussion-fold-${comment.id}'),
              icon: folded
                  ? BootstrapIcons.chevron_down
                  : BootstrapIcons.chevron_up,
              text: folded
                  ? l10n.reviewShowReplies(row.answers)
                  : l10n.reviewHideReplies,
              onTap: onFold,
            ),
        ],
      ),
    );
  }
}

/// A reply's photo, opening large.
class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: CalmTap(
            label: context.l10n.discussionPhoto,
            radius: 14,
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: InteractiveViewer(
                  child: Center(child: TakePhoto(url: url)),
                ),
              ),
            ),
            builder: (context, _) => TakePhoto(url: url),
          ),
        ),
      );
}
