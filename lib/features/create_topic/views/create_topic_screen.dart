import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/domain/film_reaction.dart';
import '../../film_reviews/domain/poll_option.dart';
import '../../film_reviews/domain/take.dart';
import '../../film_reviews/domain/take_skin.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../film_reviews/presentation/widgets/reaction_button.dart';
import '../../film_reviews/presentation/widgets/spoiler_shield.dart';
import '../../film_reviews/presentation/widgets/take_skin_background.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../home/data/home_models.dart';
import '../../home/views/widgets/explore_take_card.dart';
import '../../home/views/widgets/film_tile.dart';
import '../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../../../core/widgets/game_button.dart';
import '../../../core/theme/app_icons.dart';

/// The post composer, on one page: type chips at the top, then everything
/// that type needs (text, film or photo, feeling, poll choices, scene),
/// and a Post button pinned at the bottom. Wide windows show a live preview
/// of the Explore card beside it. Pops with `true` once the post is saved.
class CreateTopicScreen extends StatefulWidget {
  const CreateTopicScreen({
    super.key,
    this.reviews,
    this.finder,
    this.pickPhoto,
    this.initialTag = TakeTag.review,
    this.startWithPhoto = false,
    this.authorName,
    this.authorAvatarUrl,
  });

  final ReviewRepository? reviews;
  final FindRepository? finder;

  /// Overrides the photo picker, for tests.
  final Future<XFile?> Function()? pickPhoto;

  /// The type selected when the composer opens.
  final TakeTag initialTag;

  /// Opens on a photo subject (questions, discussions, hot takes).
  final bool startWithPhoto;

  /// Who is posting, for the header and the preview.
  final String? authorName;
  final String? authorAvatarUrl;

  static Route<bool> route({
    ReviewRepository? reviews,
    TakeTag initialTag = TakeTag.review,
    bool startWithPhoto = false,
    String? authorName,
    String? authorAvatarUrl,
  }) =>
      MaterialPageRoute<bool>(
        builder: (_) => CreateTopicScreen(
          reviews: reviews,
          initialTag: initialTag,
          startWithPhoto: startWithPhoto,
          authorName: authorName,
          authorAvatarUrl: authorAvatarUrl,
        ),
      );

  @override
  State<CreateTopicScreen> createState() => _CreateTopicScreenState();
}

enum _Step { write, movie, feeling, subject, options, scene }

enum _Subject { movie, photo }

class _CreateTopicScreenState extends State<CreateTopicScreen> {
  static const _searchDebounce = Duration(milliseconds: 350);
  static const _maxBodyLength = 280;

  final _query = TextEditingController();
  final _body = TextEditingController();

  /// Optional headline for questions, discussions and hot takes.
  final _title = TextEditingController();
  final _sceneName = TextEditingController();
  final _timecode = TextEditingController();
  final List<TextEditingController> _options = [
    TextEditingController(),
    TextEditingController(),
  ];
  late final ReviewRepository _reviews =
      widget.reviews ?? ApiReviewRepository();
  late final FindRepository _finder = widget.finder ?? FindRepository();

  Timer? _debounce;
  int _searchRevision = 0;
  List<Movie> _results = const [];
  bool _searching = false;
  bool _searchFailed = false;

  late TakeTag _tag = widget.initialTag;
  Movie? _film;
  FilmReaction? _reaction;
  late _Subject _subject =
      widget.startWithPhoto ? _Subject.photo : _Subject.movie;
  XFile? _photo;

  /// The author's answer to "Does it have spoilers?"; null until picked.
  bool? _spoiler;
  TakeSkin _skin = TakeSkin.normal;
  bool _posting = false;

  static const _maxOptionLength = 80;
  static const _maxOptions = 4;

  /// Poll choices as typed, without blank rows.
  List<String> get _pollOptions => [
        for (final option in _options)
          if (option.text.trim().isNotEmpty) option.text.trim(),
      ];

  /// The sections the chosen type shows, top to bottom.
  List<_Step> get _sections => switch (_tag) {
        TakeTag.review => const [_Step.write, _Step.movie, _Step.feeling],
        TakeTag.poll => const [_Step.write, _Step.options],
        TakeTag.scene => const [_Step.movie, _Step.scene],
        _ => const [_Step.write, _Step.subject],
      };

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _body.dispose();
    _title.dispose();
    _sceneName.dispose();
    _timecode.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  bool get _bodyFilled => _body.text.trim().isNotEmpty;

  /// Whether every section has what the post needs.
  bool get _ready => _sections.every(_complete);

  /// Whether [step] has what it needs.
  bool _complete(_Step step) => switch (step) {
        _Step.write => _bodyFilled && _spoiler != null,
        _Step.movie => _film != null,
        _Step.feeling => _reaction != null,
        _Step.subject =>
          _subject == _Subject.movie ? _film != null : _photo != null,
        _Step.options => _pollOptions.length >= 2,
        _Step.scene =>
          _sceneName.text.trim().isNotEmpty && _bodyFilled && _spoiler != null,
      };

  void _chooseTag(TakeTag tag) {
    if (tag == _tag) return;
    _debounce?.cancel();
    setState(() {
      _tag = tag;
      _spoiler = null;
    });
  }

  void _addOption() {
    if (_options.length >= _maxOptions) return;
    setState(() => _options.add(TextEditingController()));
  }

  void _removeOption(int index) {
    if (_options.length <= 2) return;
    final removed = _options.removeAt(index);
    setState(() {});
    // Dispose once the field that used it has left the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _searchRevision++;
      setState(() {
        _results = const [];
        _searching = false;
        _searchFailed = false;
      });
      return;
    }
    _debounce = Timer(_searchDebounce, () => _runSearch(trimmed));
  }

  Future<void> _runSearch(String query) async {
    final revision = ++_searchRevision;
    setState(() {
      _searching = true;
      _searchFailed = false;
    });
    try {
      final page = await _finder.search(query);
      if (!mounted || revision != _searchRevision) return;
      setState(() {
        _results = page.results;
        _searching = false;
      });
    } catch (_) {
      if (!mounted || revision != _searchRevision) return;
      setState(() {
        _results = const [];
        _searching = false;
        _searchFailed = true;
      });
    }
  }

  void _selectFilm(Movie movie) {
    _debounce?.cancel();
    setState(() {
      _film = movie;
      _results = const [];
      _searching = false;
    });
  }

  void _clearFilm() => setState(() => _film = null);

  void _chooseSubject(_Subject subject) {
    setState(() {
      _subject = subject;
      // Only one subject is posted, so switching clears the other.
      if (subject == _Subject.movie) {
        _photo = null;
      } else {
        _film = null;
        _results = const [];
      }
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await (widget.pickPhoto ?? _defaultPickPhoto)();
      if (!mounted || file == null) return;
      setState(() => _photo = file);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.createPhotoFailed)),
      );
    }
  }

  static Future<XFile?> _defaultPickPhoto() => ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );

  Future<void> _post() async {
    final tag = _tag;
    if (!_ready || _posting) return;
    setState(() => _posting = true);
    try {
      switch (tag) {
        case TakeTag.review:
          final film = _film!;
          // The backend only accepts a review once the film has a reaction.
          await _reviews.setReaction(film.id, _reaction);
          await _reviews.postTake(
            film.id,
            body: _body.text.trim(),
            tag: TakeTag.review,
            skin: _skin,
            spoiler: _spoiler ?? false,
            title: _title.text.trim(),
          );
        case TakeTag.scene:
          final timecode = _timecode.text.trim();
          await _reviews.postTopic(
            filmId: _film!.id,
            body: _body.text.trim(),
            tag: TakeTag.scene,
            scene: _sceneName.text.trim(),
            timecode: timecode.isEmpty ? null : timecode,
            spoiler: _spoiler ?? false,
            skin: _skin,
            title: _title.text.trim(),
          );
        case TakeTag.poll:
          await _reviews.postTopic(
            body: _body.text.trim(),
            tag: TakeTag.poll,
            options: _pollOptions,
            spoiler: _spoiler ?? false,
            skin: _skin,
          );
        case TakeTag.question:
        case TakeTag.discussion:
        case TakeTag.hotTake:
          final usePhoto = _subject == _Subject.photo;
          await _reviews.postTopic(
            filmId: usePhoto ? null : _film?.id,
            body: _body.text.trim(),
            tag: tag,
            image: usePhoto ? _photo : null,
            spoiler: _spoiler ?? false,
            skin: _skin,
            title: _title.text.trim(),
          );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _posting = false);
      final message = error is FindFailure && error.message.isNotEmpty
          ? error.message
          : context.l10n.topicPostFailed;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  String _writeTitle(AppLocalizations l10n) => switch (_tag) {
        TakeTag.question => l10n.createWriteQuestionTitle,
        TakeTag.discussion => l10n.createWriteDiscussionTitle,
        TakeTag.hotTake => l10n.createWriteHotTakeTitle,
        TakeTag.poll => l10n.createWritePollTitle,
        _ => l10n.createWriteReviewTitle,
      };

  /// The draft as the Explore card will show it.
  FeedItem _previewItem(AppLocalizations l10n) {
    final film = _film;
    final usesFilm = _sections.contains(_Step.movie) ||
        (_sections.contains(_Step.subject) && _subject == _Subject.movie);
    return FeedItem(
      film: Film(
        imdbId: usesFilm ? film?.id ?? '' : '',
        title: usesFilm ? film?.title : null,
        posterUrl: usesFilm ? film?.posterUrl : null,
      ),
      take: Take(
        id: -1,
        authorId: 0,
        authorName: widget.authorName ?? l10n.createYou,
        authorAvatarUrl: widget.authorAvatarUrl,
        isMine: true,
        reaction: _tag == TakeTag.review ? _reaction : null,
        body: _body.text.trim(),
        votes: const {},
        myVotes: const {},
        commentCount: 0,
        isMostHelpful: false,
        createdAt: DateTime.now(),
        tag: _tag,
        title: _tag == TakeTag.poll ? '' : _title.text.trim(),
        spoiler: false,
        scene: _sceneName.text.trim(),
        timecode: _timecode.text.trim(),
        pollOptions: [
          for (final (i, label) in _pollOptions.indexed)
            PollOption(id: i, label: label, votes: 0),
        ],
        skin: _skin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(l10n.createPostTitle),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _previewBreakpoint;
            final composer = _composer(l10n, tokens, wide: wide);
            if (!wide) {
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
                  child: composer,
                ),
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: math.min(560, constraints.maxWidth * .5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        end: BorderSide(color: AppColors.outline),
                      ),
                    ),
                    child: composer,
                  ),
                ),
                Expanded(
                  child: _PreviewPane(
                    item: _previewItem(l10n),
                    repository: const _PreviewReviews(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Header, type chips, the chosen type's sections and the Post button.
  Widget _composer(
    AppLocalizations l10n,
    AppTokens tokens, {
    required bool wide,
  }) {
    final sections = _sections;
    return Column(
      children: [
        Expanded(
          child: _ScrollWithMoreHint(
            padding: EdgeInsets.all(tokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ComposerHeader(
                  name: widget.authorName ?? l10n.createYou,
                  avatarUrl: widget.authorAvatarUrl,
                ),
                SizedBox(height: tokens.spaceLg),
                _TypeChips(selected: _tag, onChanged: _chooseTag),
                for (final (i, step) in sections.indexed) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: i == 0 ? tokens.spaceMd : tokens.spaceLg,
                    ),
                    child: i == 0
                        ? const SizedBox.shrink()
                        : Divider(height: 1, color: AppColors.outline),
                  ),
                  KeyedSubtree(
                    key: ValueKey('create-section-${step.name}'),
                    child: _buildStep(step, l10n, tokens, wide: wide),
                  ),
                ],
              ],
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.outline),
        Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: SizedBox(
            width: double.infinity,
            child: GameButton(
              key: const ValueKey('create-post-button'),
              onPressed: !_ready || _posting ? null : _post,
              style: GameButtonStyle.blue,
              label: l10n.topicPostButton,
              child: _posting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep(
    _Step step,
    AppLocalizations l10n,
    AppTokens tokens, {
    required bool wide,
  }) {
    return switch (step) {
      _Step.write => _WriteStep(
          // The side preview shows the skin on wide windows.
          showSkinPreview: !wide,
          title: _writeTitle(l10n),
          // Polls are their own question; the other topics may add a title.
          titleController: _tag == TakeTag.poll ? null : _title,
          controller: _body,
          maxLength: _maxBodyLength,
          hint: _tag == TakeTag.poll
              ? l10n.createPollQuestionHint
              : l10n.topicBodyHint,
          onChanged: () => setState(() {}),
          spoiler: _spoiler,
          onSpoilerChanged: (value) => setState(() => _spoiler = value),
          skin: _skin,
          onSkinChanged: (skin) => setState(() => _skin = skin),
        ),
      _Step.options => _OptionsStep(
          title: l10n.createPollOptionsTitle,
          hint: l10n.createPollOptionsHint,
          options: _options,
          canAdd: _options.length < _maxOptions,
          maxLength: _maxOptionLength,
          onAdd: _addOption,
          onRemove: _removeOption,
          onChanged: () => setState(() {}),
        ),
      _Step.scene => _SceneStep(
          title: l10n.createSceneTitle,
          sceneName: _sceneName,
          timecode: _timecode,
          body: _body,
          maxBodyLength: _maxBodyLength,
          onChanged: () => setState(() {}),
          spoiler: _spoiler,
          onSpoilerChanged: (value) => setState(() => _spoiler = value),
        ),
      _Step.movie => _MovieStep(
          title: l10n.createReviewMovieTitle,
          hint: _tag == TakeTag.scene
              ? l10n.createSceneMovieHint
              : l10n.createReviewMovieHint,
          film: _film,
          query: _query,
          results: _results,
          searching: _searching,
          failed: _searchFailed,
          onQueryChanged: _onQueryChanged,
          onSubmitted: (value) {
            _debounce?.cancel();
            final trimmed = value.trim();
            if (trimmed.isNotEmpty) _runSearch(trimmed);
          },
          onSelect: _selectFilm,
          onClear: _clearFilm,
        ),
      _Step.feeling => _FeelingStep(
          title: l10n.createFeelTitle,
          hint: l10n.createFeelHint,
          reaction: _reaction,
          onChanged: (reaction) => setState(() => _reaction = reaction),
        ),
      _Step.subject => _SubjectStep(
          subject: _subject,
          onChooseSubject: _chooseSubject,
          film: _film,
          query: _query,
          results: _results,
          searching: _searching,
          failed: _searchFailed,
          onQueryChanged: _onQueryChanged,
          onSubmitted: (value) {
            _debounce?.cancel();
            final trimmed = value.trim();
            if (trimmed.isNotEmpty) _runSearch(trimmed);
          },
          onSelect: _selectFilm,
          onClear: _clearFilm,
          photo: _photo,
          onPickPhoto: _pickPhoto,
        ),
    };
  }
}

/// Step 1: what kind of post this is.
/// A scroll view that shows a small down arrow at the bottom end while there
/// is more content below. Tapping the arrow scrolls down a screenful.
class _ScrollWithMoreHint extends StatefulWidget {
  const _ScrollWithMoreHint({required this.padding, required this.child});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  State<_ScrollWithMoreHint> createState() => _ScrollWithMoreHintState();
}

class _ScrollWithMoreHintState extends State<_ScrollWithMoreHint> {
  final _controller = ScrollController();
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_controller.hasClients) return;
    final hasMore = _controller.position.extentAfter > 24;
    if (hasMore != _hasMore) setState(() => _hasMore = hasMore);
  }

  void _scrollDown() {
    final position = _controller.position;
    final target = (position.pixels + position.viewportDimension * 0.8)
        .clamp(0.0, position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) {
            _update();
            return false;
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) {
              _update();
              return false;
            },
            child: SingleChildScrollView(
              controller: _controller,
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
        PositionedDirectional(
          end: 16,
          bottom: 12,
          child: IgnorePointer(
            ignoring: !_hasMore,
            child: AnimatedOpacity(
              opacity: _hasMore ? 1 : 0,
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: Semantics(
                button: true,
                label: l10n.createScrollDown,
                child: ExcludeSemantics(
                  child: Material(
                    key: const Key('create-topic-scroll-hint'),
                    color: AppColors.surfaceRaised,
                    shape: CircleBorder(
                      side: BorderSide(color: AppColors.panelBorder),
                    ),
                    elevation: 3,
                    shadowColor: Colors.black26,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _scrollDown,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          AppIcons.expand,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Step 2: the text of the post.
/// Longest topic title the server accepts.
const maxTopicTitleLength = 120;

class _WriteStep extends StatelessWidget {
  const _WriteStep({
    required this.title,
    this.titleController,
    required this.controller,
    required this.maxLength,
    required this.hint,
    required this.onChanged,
    this.spoiler,
    this.onSpoilerChanged,
    this.skin = TakeSkin.normal,
    this.onSkinChanged,
    this.showSkinPreview = true,
  });

  final String title;

  /// Draws the skin under its picker; off when a side preview shows it.
  final bool showSkinPreview;

  /// The topic's optional title field; null hides it.
  final TextEditingController? titleController;
  final TextEditingController controller;
  final int maxLength;
  final String hint;
  final VoidCallback onChanged;

  /// The author's spoiler answer; null until picked.
  final bool? spoiler;
  final ValueChanged<bool>? onSpoilerChanged;

  /// The card skin picked for the post, shown live on [TakeSkinPreview].
  final TakeSkin skin;
  final ValueChanged<TakeSkin>? onSkinChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spaceMd),
        if (titleController case final titleController?) ...[
          TextField(
            key: const Key('topic-title-field'),
            controller: titleController,
            autofocus: true,
            maxLength: maxTopicTitleLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              hintText: context.l10n.topicTitleHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusMd),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceSm),
        ],
        TextField(
          key: const Key('topic-body-field'),
          controller: controller,
          autofocus: titleController == null,
          minLines: 4,
          maxLines: 8,
          maxLength: maxLength,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusMd),
            ),
          ),
        ),
        if (onSpoilerChanged case final onSpoilerChanged?) ...[
          SizedBox(height: tokens.spaceSm),
          SpoilerChoice(value: spoiler, onChanged: onSpoilerChanged),
        ],
        if (onSkinChanged case final onSkinChanged?) ...[
          SizedBox(height: tokens.spaceLg),
          Text(context.l10n.takeSkinTitle, style: theme.textTheme.titleSmall),
          SizedBox(height: tokens.spaceSm),
          TakeSkinPicker(selected: skin, onChanged: onSkinChanged),
          if (showSkinPreview) ...[
            SizedBox(height: tokens.spaceMd),
            Text(context.l10n.takeSkinPreview,
                style: theme.textTheme.titleSmall),
            SizedBox(height: tokens.spaceSm),
            SpoilerShield(
              key: ValueKey(spoiler),
              hidden: spoiler == true,
              child: TakeSkinPreview(skin: skin, text: controller.text),
            ),
          ],
        ],
      ],
    );
  }
}

/// Poll, step 3: two to four choices. Blank rows are ignored.
class _OptionsStep extends StatelessWidget {
  const _OptionsStep({
    required this.title,
    required this.hint,
    required this.options,
    required this.canAdd,
    required this.maxLength,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final List<TextEditingController> options;
  final bool canAdd;
  final int maxLength;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spaceXs),
        Text(
          hint,
          style:
              theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        SizedBox(height: tokens.spaceMd),
        for (var i = 0; i < options.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spaceSm),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: Key('poll-option-$i'),
                    controller: options[i],
                    maxLength: maxLength,
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      hintText: l10n.createPollOptionLabel(i + 1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(tokens.radiusMd),
                      ),
                    ),
                  ),
                ),
                if (options.length > 2)
                  IconButton(
                    tooltip: l10n.createPollRemoveOption,
                    onPressed: () => onRemove(i),
                    icon: const Icon(BootstrapIcons.dash_circle),
                  ),
              ],
            ),
          ),
        if (canAdd)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(BootstrapIcons.plus_lg, size: 18),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(0, tokens.minTouchTarget),
              ),
              label: Text(l10n.createPollAddOption),
            ),
          ),
      ],
    );
  }
}

/// Scene, step 3: the moment, where it is, and why it works.
class _SceneStep extends StatelessWidget {
  const _SceneStep({
    required this.title,
    required this.sceneName,
    required this.timecode,
    required this.body,
    required this.maxBodyLength,
    required this.onChanged,
    required this.spoiler,
    required this.onSpoilerChanged,
  });

  final String title;
  final TextEditingController sceneName;
  final TextEditingController timecode;
  final TextEditingController body;
  final int maxBodyLength;
  final VoidCallback onChanged;
  final bool? spoiler;
  final ValueChanged<bool> onSpoilerChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);

    InputDecoration decoration(String label, String hint) => InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(tokens.radiusMd),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spaceMd),
        TextField(
          key: const Key('scene-name-field'),
          controller: sceneName,
          maxLength: 120,
          onChanged: (_) => onChanged(),
          decoration: decoration(
            l10n.createSceneNameLabel,
            l10n.createSceneNameHint,
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        TextField(
          key: const Key('scene-timecode-field'),
          controller: timecode,
          maxLength: 20,
          decoration: decoration(
            l10n.createSceneTimecodeLabel,
            l10n.createSceneTimecodeHint,
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        TextField(
          key: const Key('scene-body-field'),
          controller: body,
          minLines: 4,
          maxLines: 8,
          maxLength: maxBodyLength,
          onChanged: (_) => onChanged(),
          decoration: decoration(
            l10n.createSceneExplainLabel,
            l10n.createSceneExplainHint,
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        SpoilerChoice(value: spoiler, onChanged: onSpoilerChanged),
      ],
    );
  }
}

/// Reviews, step 3: the film the review is about.
class _MovieStep extends StatelessWidget {
  const _MovieStep({
    required this.title,
    required this.hint,
    required this.film,
    required this.query,
    required this.results,
    required this.searching,
    required this.failed,
    required this.onQueryChanged,
    required this.onSubmitted,
    required this.onSelect,
    required this.onClear,
  });

  final String title;
  final String hint;
  final Movie? film;
  final TextEditingController query;
  final List<Movie> results;
  final bool searching;
  final bool failed;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<Movie> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spaceXs),
        Text(
          hint,
          style:
              theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        SizedBox(height: tokens.spaceMd),
        _MovieSelector(
          film: film,
          query: query,
          results: results,
          searching: searching,
          failed: failed,
          onQueryChanged: onQueryChanged,
          onSubmitted: onSubmitted,
          onSelect: onSelect,
          onClear: onClear,
        ),
      ],
    );
  }
}

/// Topics, step 3: a movie or a photo.
class _SubjectStep extends StatelessWidget {
  const _SubjectStep({
    required this.subject,
    required this.onChooseSubject,
    required this.film,
    required this.query,
    required this.results,
    required this.searching,
    required this.failed,
    required this.onQueryChanged,
    required this.onSubmitted,
    required this.onSelect,
    required this.onClear,
    required this.photo,
    required this.onPickPhoto,
  });

  final _Subject subject;
  final ValueChanged<_Subject> onChooseSubject;
  final Movie? film;
  final TextEditingController query;
  final List<Movie> results;
  final bool searching;
  final bool failed;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<Movie> onSelect;
  final VoidCallback onClear;
  final XFile? photo;
  final VoidCallback onPickPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.createSubjectTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spaceMd),
        SegmentedButton<_Subject>(
          segments: [
            ButtonSegment(
              value: _Subject.movie,
              icon: const Icon(BootstrapIcons.film),
              label: Text(l10n.createSubjectMovie),
            ),
            ButtonSegment(
              value: _Subject.photo,
              icon: const Icon(BootstrapIcons.image),
              label: Text(l10n.createSubjectPhoto),
            ),
          ],
          selected: {subject},
          onSelectionChanged: (selection) => onChooseSubject(selection.first),
        ),
        SizedBox(height: tokens.spaceLg),
        if (subject == _Subject.movie)
          _MovieSelector(
            film: film,
            query: query,
            results: results,
            searching: searching,
            failed: failed,
            onQueryChanged: onQueryChanged,
            onSubmitted: onSubmitted,
            onSelect: onSelect,
            onClear: onClear,
          )
        else
          _PhotoSelector(photo: photo, onPick: onPickPhoto),
      ],
    );
  }
}

/// Movie search, or the chosen movie with a button to change it.
class _MovieSelector extends StatelessWidget {
  const _MovieSelector({
    required this.film,
    required this.query,
    required this.results,
    required this.searching,
    required this.failed,
    required this.onQueryChanged,
    required this.onSubmitted,
    required this.onSelect,
    required this.onClear,
  });

  final Movie? film;
  final TextEditingController query;
  final List<Movie> results;
  final bool searching;
  final bool failed;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<Movie> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = film;
    if (current != null) {
      return _SelectedMovie(
        movie: current,
        changeLabel: l10n.topicChangeMovie,
        onChange: onClear,
      );
    }
    return _MovieSearch(
      controller: query,
      onChanged: onQueryChanged,
      onSubmitted: onSubmitted,
      searching: searching,
      failed: failed,
      results: results,
      emptyLabel: query.text.trim().isEmpty ? null : l10n.topicNoResults,
      onSelect: onSelect,
    );
  }
}

/// Photo picker for a topic that is not about a movie.
class _PhotoSelector extends StatelessWidget {
  const _PhotoSelector({required this.photo, required this.onPick});

  final XFile? photo;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final file = photo;

    if (file == null) {
      return OutlinedButton.icon(
        onPressed: onPick,
        icon: const Icon(BootstrapIcons.image),
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, tokens.minTouchTarget),
        ),
        label: Text(l10n.createAddPhoto),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.file(File(file.path), fit: BoxFit.cover),
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
              onPressed: onPick, child: Text(l10n.createChangePhoto)),
        ),
      ],
    );
  }
}

/// Reviews, step 4: how the film made the writer feel.
class _FeelingStep extends StatelessWidget {
  const _FeelingStep({
    required this.title,
    required this.hint,
    required this.reaction,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final FilmReaction? reaction;
  final ValueChanged<FilmReaction> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spaceXs),
        Text(
          hint,
          style:
              theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        SizedBox(height: tokens.spaceMd),
        ReactionButton(selected: reaction, onChanged: onChanged),
      ],
    );
  }
}

/// Movie search field and results, shared by the review and topic steps.
class _MovieSearch extends StatelessWidget {
  const _MovieSearch({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.searching,
    required this.failed,
    required this.results,
    required this.onSelect,
    this.emptyLabel,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final bool searching;
  final bool failed;
  final List<Movie> results;
  final String? emptyLabel;
  final ValueChanged<Movie> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('film-search-field'),
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            hintText: l10n.topicSearchHint,
            prefixIcon: Icon(BootstrapIcons.search, size: tokens.iconSmall),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusMd),
            ),
          ),
        ),
        if (searching)
          Padding(
            padding: EdgeInsets.only(top: tokens.spaceLg),
            child: const Center(child: CircularProgressIndicator()),
          )
        else if (failed)
          Padding(
            padding: EdgeInsets.only(top: tokens.spaceMd),
            child: Text(
              l10n.topicSearchFailed,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.error,
              ),
            ),
          )
        else if (results.isEmpty && emptyLabel != null)
          Padding(
            padding: EdgeInsets.only(top: tokens.spaceMd),
            child: Text(
              emptyLabel!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          )
        else
          for (final movie in results)
            _MovieRow(movie: movie, onTap: () => onSelect(movie)),
      ],
    );
  }
}

class _MovieRow extends StatelessWidget {
  const _MovieRow({required this.movie, required this.onTap});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final subtitle = movie.year?.toString();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radiusMd),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
        child: Row(
          children: [
            _Poster(movie: movie),
            SizedBox(width: tokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedMovie extends StatelessWidget {
  const _SelectedMovie({
    required this.movie,
    required this.changeLabel,
    required this.onChange,
  });

  final Movie movie;
  final String changeLabel;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(tokens.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(tokens.radiusLg),
      ),
      child: Row(
        children: [
          _Poster(movie: movie),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (movie.year != null)
                  Text(
                    '${movie.year}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onChange, child: Text(changeLabel)),
        ],
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radiusSm),
      child: FilmPoster(
        film: Film(
          imdbId: movie.id,
          title: movie.title,
          posterUrl: movie.posterUrl,
        ),
        width: 48,
        height: 72,
        radius: 0,
      ),
    );
  }
}

/// From this width the composer shows its live preview beside the form.
const double _previewBreakpoint = 980;

/// Who is posting and where it goes.
class _ComposerHeader extends StatelessWidget {
  const _ComposerHeader({required this.name, this.avatarUrl});

  final String name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        TakeAvatar(name: name, url: avatarUrl, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(BootstrapIcons.globe2,
                      size: 12, color: AppColors.textMuted),
                  const SizedBox(width: 5),
                  Text(
                    context.l10n.createAudience,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The post types as outlined pills; the chosen one is filled.
class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.selected, required this.onChanged});

  final TakeTag selected;
  final ValueChanged<TakeTag> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final types = [
      (TakeTag.review, BootstrapIcons.pencil_square, l10n.topicTagReview),
      (TakeTag.question, BootstrapIcons.question_circle, l10n.topicTagQuestion),
      (
        TakeTag.discussion,
        BootstrapIcons.chat_square_text,
        l10n.topicTagDiscussion
      ),
      (TakeTag.hotTake, BootstrapIcons.fire, l10n.topicTagHotTake),
      (TakeTag.poll, BootstrapIcons.bar_chart, l10n.topicTagPoll),
      (TakeTag.scene, BootstrapIcons.film, l10n.topicTagScene),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (tag, icon, label) in types)
          Semantics(
            selected: tag == selected,
            button: true,
            child: Material(
              color: tag == selected
                  ? AppColors.accentGlow.withValues(alpha: .18)
                  : Colors.transparent,
              shape: StadiumBorder(
                side: BorderSide(
                  color: tag == selected
                      ? AppColors.accentGlow
                      : AppColors.outline,
                ),
              ),
              child: InkWell(
                key: ValueKey('create-type-${tag.name}'),
                customBorder: const StadiumBorder(),
                onTap: () => onChanged(tag),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 15,
                        color: tag == selected
                            ? AppColors.accentGlow
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        label,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: tag == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The draft drawn as its Explore card, updating as you type. Not
/// interactive: it only shows the result.
class _PreviewPane extends StatelessWidget {
  const _PreviewPane({required this.item, required this.repository});

  final FeedItem item;
  final ReviewRepository repository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.createPreviewTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 14, 14, 10),
                    child: IgnorePointer(
                      child: ExploreTakeCard(
                        key: const ValueKey('create-preview'),
                        item: item,
                        repository: repository,
                        onOpenThread: () {},
                        showReplyPreview: false,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The preview card's data source: a draft has no comments and the card is
/// not interactive, so nothing reaches the server.
class _PreviewReviews implements ReviewRepository {
  const _PreviewReviews();

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('The post preview is read-only.');
}
