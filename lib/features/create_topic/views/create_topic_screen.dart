import 'dart:async';
import 'dart:io';

import 'package:bootstrap_icons/bootstrap_icons.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/layout/window_size.dart';
import '../../home/views/widgets/calm/calm_posts.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/domain/film_reaction.dart';
import '../../film_reviews/domain/poll_option.dart';
import '../../film_reviews/domain/take.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../film_reviews/presentation/widgets/reaction_button.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../home/data/home_models.dart';
import '../../home/views/widgets/explore_take_card.dart';
import '../../home/views/widgets/film_tile.dart';
import '../../../core/widgets/composer_sheet.dart';
import '../../../core/widgets/game_button.dart';
import '../../../core/theme/app_icons.dart';

/// The post composer, in three steps: the film (or a photo, or a poll with
/// no film), then the words in the chosen format, then spoilers and a
/// last look. A step bar at the top shows where you are; Back and Next sit at the
/// bottom with what is still missing.
///
/// Wide windows open it as a sheet on the right over the blurred feed, with
/// the post's Explore card drawn live on the left. Phones get it full screen,
/// with the card shown on the last step. Pops with `true` once the post is
/// saved; closing a started draft asks first.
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

  /// Opens on a photo subject (questions, discussions).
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
      composerRoute<bool>(
        (_) => CreateTopicScreen(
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

/// The composer's steps, in order.
enum _Step { film, write, style }

enum _Subject { movie, photo }

class _CreateTopicScreenState extends State<CreateTopicScreen> {
  static const _searchDebounce = Duration(milliseconds: 350);
  static const _maxBodyLength = 280;

  final _query = TextEditingController();
  final _body = TextEditingController();

  /// Optional headline for questions and discussions.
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
  bool _posting = false;

  static const _maxOptionLength = 80;
  static const _maxOptions = 4;

  /// Poll choices as typed, without blank rows.
  List<String> get _pollOptions => [
        for (final option in _options)
          if (option.text.trim().isNotEmpty) option.text.trim(),
      ];

  /// The step on screen. The poll shortcut starts on Write: polls are not
  /// attached to a film.
  late _Step _step =
      widget.initialTag == TakeTag.poll ? _Step.write : _Step.film;

  /// The types the chosen subject allows: a photo can't carry a take or a
  /// scene (they live on a film's page), and polls stand on their own.
  List<TakeTag> get _allowedTags => _tag == TakeTag.poll
      ? const [TakeTag.poll]
      : _subject == _Subject.photo
          ? const [TakeTag.question, TakeTag.discussion]
          : const [
              TakeTag.review,
              TakeTag.question,
              TakeTag.discussion,
              TakeTag.scene,
            ];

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

  /// What [step] still needs before Next, in words; null once it is done.
  String? _missing(_Step step, AppLocalizations l10n) => switch (step) {
        _Step.film => _tag == TakeTag.poll
            ? null
            : _subject == _Subject.photo
                ? (_photo == null ? l10n.createMissingPhoto : null)
                : (_film == null ? l10n.createMissingFilm : null),
        _Step.write => switch (_tag) {
            TakeTag.scene when _sceneName.text.trim().isEmpty =>
              l10n.createMissingScene,
            _ when !_bodyFilled => l10n.createMissingText,
            TakeTag.review when _reaction == null => l10n.createMissingFeeling,
            TakeTag.poll when _pollOptions.length < 2 =>
              l10n.createMissingOptions,
            _ => null,
          },
        _Step.style => null,
      };

  /// Whether the post has everything it needs.
  bool _ready(AppLocalizations l10n) =>
      _Step.values.every((step) => _missing(step, l10n) == null);

  /// Whether anything was entered, so closing should ask first.
  bool get _dirty =>
      _bodyFilled ||
      _title.text.trim().isNotEmpty ||
      _sceneName.text.trim().isNotEmpty ||
      _film != null ||
      _photo != null ||
      _pollOptions.isNotEmpty;

  void _goTo(_Step step) {
    if (step == _Step.write && !_allowedTags.contains(_tag)) {
      // A photo can't carry a take: start it as a question.
      _tag = _allowedTags.first;
    }
    setState(() => _step = step);
  }

  void _next() {
    final l10n = context.l10n;
    if (_missing(_step, l10n) != null) return;
    if (_step == _Step.style) {
      _post();
    } else {
      _goTo(_Step.values[_step.index + 1]);
    }
  }

  void _back() {
    if (_step == _Step.film) return;
    // Polls skip the film step; going back from Write offers a film again.
    if (_step == _Step.write && _tag == TakeTag.poll) {
      setState(() {
        _tag = TakeTag.review;
        _step = _Step.film;
      });
      return;
    }
    _goTo(_Step.values[_step.index - 1]);
  }

  /// From the film step: a poll, which has no film.
  void _startPoll() {
    setState(() {
      _tag = TakeTag.poll;
      _film = null;
      _photo = null;
      _step = _Step.write;
    });
  }

  Future<void> _close() async {
    final navigator = Navigator.of(context);
    if (!_dirty || await _confirmDiscard()) {
      if (mounted) navigator.pop(false);
    }
  }

  Future<bool> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.createDiscardTitle),
        content: Text(l10n.createDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.createKeepEditing),
          ),
          TextButton(
            key: const ValueKey('create-discard'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.createDiscard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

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
    if (!_ready(context.l10n) || _posting) return;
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
            title: _title.text.trim(),
          );
        case TakeTag.poll:
          await _reviews.postTopic(
            body: _body.text.trim(),
            tag: TakeTag.poll,
            options: _pollOptions,
            spoiler: _spoiler ?? false,
          );
        case TakeTag.question:
        case TakeTag.discussion:
          final usePhoto = _subject == _Subject.photo;
          await _reviews.postTopic(
            filmId: usePhoto ? null : _film?.id,
            body: _body.text.trim(),
            tag: tag,
            image: usePhoto ? _photo : null,
            spoiler: _spoiler ?? false,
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
        TakeTag.poll => l10n.createWritePollTitle,
        _ => l10n.createWriteReviewTitle,
      };

  /// The draft as the Explore card will show it.
  FeedItem _previewItem(AppLocalizations l10n) {
    final film = _film;
    final usesFilm = _tag != TakeTag.poll && _subject == _Subject.movie;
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
        spoiler: _spoiler ?? false,
        scene: _sceneName.text.trim(),
        timecode: _timecode.text.trim(),
        pollOptions: [
          for (final (i, label) in _pollOptions.indexed)
            PollOption(id: i, label: label, votes: 0),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return PopScope<bool>(
      // Back on a started draft asks before throwing it away.
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => _close(),
        },
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < composerWideBreakpoint) {
                return Scaffold(
                  backgroundColor: AppColors.background,
                  body: SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: tokens.maxContentWidth,
                        ),
                        child: _sheet(l10n, tokens, wide: false),
                      ),
                    ),
                  ),
                );
              }
              return ComposerOverlay(
                width: constraints.maxWidth,
                previewLabel: l10n.createLivePreview,
                preview: _PreviewCard(item: _previewItem(l10n)),
                sheet: _sheet(l10n, tokens, wide: true),
                onDismiss: _close,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Title, steps, the step on screen and the Back / Next bar.
  Widget _sheet(AppLocalizations l10n, AppTokens tokens, {required bool wide}) {
    final theme = Theme.of(context);
    final missing = _missing(_step, l10n);
    final last = _step == _Step.style;
    final canGo = !_posting && (last ? _ready(l10n) : missing == null);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Column(
      key: const ValueKey('create-sheet'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.createPostTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('create-close'),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: _close,
                    icon: Icon(BootstrapIcons.x_lg,
                        size: 18, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: ComposerStepBar(
                  keyPrefix: 'create-stepbar',
                  labels: [
                    l10n.createStepFilm,
                    l10n.createStepWrite,
                    l10n.createStepStyle,
                  ],
                  current: _step.index,
                  done: {
                    for (final step in _Step.values)
                      if (step.index < _step.index &&
                          _missing(step, l10n) == null)
                        step.index,
                  },
                  onTap: (i) => _goTo(_Step.values[i]),
                  semanticLabel: l10n.createStepOf,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: AppColors.outline),
        Expanded(
          child: _ScrollWithMoreHint(
            key: ValueKey('create-scroll-${_step.name}'),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.topStart,
                children: [...previous, if (current != null) current],
              ),
              child: KeyedSubtree(
                key: ValueKey('create-step-${_step.name}'),
                child: _pane(l10n, tokens, wide: wide),
              ),
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.outline),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: Row(
            children: [
              if (_step != _Step.film) ...[
                OutlinedButton(
                  key: const ValueKey('create-back'),
                  onPressed: _posting ? null : _back,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: const StadiumBorder(),
                    side: BorderSide(color: AppColors.outline),
                    foregroundColor: AppColors.textPrimary,
                  ),
                  child: Text(l10n.createBack),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  last ? '' : missing ?? '',
                  key: const ValueKey('create-missing'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 128,
                child: GameButton(
                  key: ValueKey(
                      last ? 'create-post-button' : 'create-next-button'),
                  onPressed: canGo ? _next : null,
                  style: GameButtonStyle.blue,
                  label: last ? l10n.topicPostButton : l10n.createNext,
                  child: _posting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pane(AppLocalizations l10n, AppTokens tokens, {required bool wide}) {
    void onSubmitted(String value) {
      _debounce?.cancel();
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) _runSearch(trimmed);
    }

    return switch (_step) {
      _Step.film => ComposerPane(
          lead: l10n.createFilmLead,
          sub: l10n.createFilmSub,
          children: [
            _SubjectStep(
              showTitle: false,
              subject: _subject,
              onChooseSubject: _chooseSubject,
              film: _film,
              query: _query,
              results: _results,
              searching: _searching,
              failed: _searchFailed,
              onQueryChanged: _onQueryChanged,
              onSubmitted: onSubmitted,
              onSelect: _selectFilm,
              onClear: _clearFilm,
              photo: _photo,
              onPickPhoto: _pickPhoto,
            ),
            SizedBox(height: tokens.spaceMd),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('create-start-poll'),
                onPressed: _startPoll,
                icon: const Icon(BootstrapIcons.bar_chart, size: 16),
                label: Text(l10n.createStartPoll),
              ),
            ),
          ],
        ),
      _Step.write => ComposerPane(
          lead:
              _tag == TakeTag.scene ? l10n.createSceneTitle : _writeTitle(l10n),
          sub: _tag == TakeTag.poll
              ? l10n.createWritePollSub
              : l10n.createWriteSub,
          children: [
            if (_allowedTags.length > 1) ...[
              _TypeChips(
                tags: _allowedTags,
                selected: _tag,
                onChanged: _chooseTag,
              ),
              SizedBox(height: tokens.spaceLg),
            ],
            if (_tag == TakeTag.scene)
              _SceneStep(
                sceneName: _sceneName,
                timecode: _timecode,
                body: _body,
                maxBodyLength: _maxBodyLength,
                onChanged: () => setState(() {}),
              )
            else
              _WriteStep(
                // Polls are their own question; the rest may add a title.
                titleController: _tag == TakeTag.poll ? null : _title,
                controller: _body,
                maxLength: _maxBodyLength,
                hint: _tag == TakeTag.poll
                    ? l10n.createPollQuestionHint
                    : l10n.topicBodyHint,
                onChanged: () => setState(() {}),
              ),
            if (_tag == TakeTag.review) ...[
              SizedBox(height: tokens.spaceLg),
              _FeelingStep(
                title: l10n.createFeelTitle,
                hint: l10n.createFeelHint,
                reaction: _reaction,
                onChanged: (reaction) => setState(() => _reaction = reaction),
              ),
            ],
            if (_tag == TakeTag.poll) ...[
              SizedBox(height: tokens.spaceLg),
              _OptionsStep(
                title: l10n.createPollOptionsTitle,
                hint: l10n.createPollOptionsHint,
                options: _options,
                canAdd: _options.length < _maxOptions,
                maxLength: _maxOptionLength,
                onAdd: _addOption,
                onRemove: _removeOption,
                onChanged: () => setState(() {}),
              ),
            ],
          ],
        ),
      _Step.style => ComposerPane(
          lead: l10n.createStyleLead,
          sub: l10n.createStyleSub,
          children: [
            _SpoilerSwitch(
              value: _spoiler ?? false,
              onChanged: (value) => setState(() => _spoiler = value),
            ),
            // Phones have no side stage: the card shows here.
            if (!wide) ...[
              SizedBox(height: tokens.spaceLg),
              Text(
                l10n.createLivePreview,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: tokens.spaceSm),
              _PreviewCard(item: _previewItem(l10n)),
            ],
            SizedBox(height: tokens.spaceLg),
            _Summary(
              subject: _tag == TakeTag.poll
                  ? l10n.createSummaryNoFilm
                  : _subject == _Subject.photo
                      ? l10n.createSubjectPhoto
                      : _film?.title ?? '',
              subjectIcon: _tag == TakeTag.poll
                  ? BootstrapIcons.bar_chart
                  : _subject == _Subject.photo
                      ? BootstrapIcons.image
                      : BootstrapIcons.film,
              type: _TypeChips.labelFor(_tag, l10n),
              typeIcon: _TypeChips.iconFor(_tag),
              visibility: (_spoiler ?? false)
                  ? l10n.createSummarySpoiler
                  : l10n.createSummaryVisible,
            ),
          ],
        ),
    };
  }
}

/// Spoilers as one switch: off by default, with what it does under it.
class _SpoilerSwitch extends StatelessWidget {
  const _SpoilerSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: value ? AppColors.star : AppColors.outline,
        ),
      ),
      child: MergeSemantics(
        child: InkWell(
          key: const ValueKey('create-spoiler-switch'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 12),
            child: Row(
              children: [
                Icon(BootstrapIcons.eye_slash,
                    size: 18,
                    color: value ? AppColors.star : AppColors.textMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.topicSpoilerLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value
                            ? l10n.createSpoilerOnHint
                            : l10n.createSpoilerOffHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeTrackColor: AppColors.star,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What will be posted, in three short rows, before Post.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.subject,
    required this.subjectIcon,
    required this.type,
    required this.typeIcon,
    required this.visibility,
  });

  final String subject;
  final IconData subjectIcon;
  final String type;
  final IconData typeIcon;
  final String visibility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(IconData icon, String text, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 15, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: strong
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        );
    return Column(
      key: const ValueKey('create-summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(subjectIcon, subject, strong: true),
        row(typeIcon, type),
        row(BootstrapIcons.eye, visibility),
      ],
    );
  }
}

/// Step 1: what kind of post this is.
/// A scroll view that shows a small down arrow at the bottom end while there
/// is more content below. Tapping the arrow scrolls down a screenful.
class _ScrollWithMoreHint extends StatefulWidget {
  const _ScrollWithMoreHint({
    super.key,
    required this.padding,
    required this.child,
  });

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

/// The words: an optional title, then the text with its counter.
class _WriteStep extends StatelessWidget {
  const _WriteStep({
    this.titleController,
    required this.controller,
    required this.maxLength,
    required this.hint,
    required this.onChanged,
  });

  /// The topic's optional title field; null hides it.
  final TextEditingController? titleController;
  final TextEditingController controller;
  final int maxLength;
  final String hint;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titleController case final titleController?) ...[
          TextField(
            key: const Key('topic-title-field'),
            controller: titleController,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontSize: 20, height: 1.3),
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
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          maxLength: maxLength,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusMd),
            ),
          ),
        ),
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
    required this.sceneName,
    required this.timecode,
    required this.body,
    required this.maxBodyLength,
    required this.onChanged,
  });

  final TextEditingController sceneName;
  final TextEditingController timecode;
  final TextEditingController body;
  final int maxBodyLength;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;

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
      ],
    );
  }
}

/// Topics, step 3: a movie or a photo.
class _SubjectStep extends StatelessWidget {
  const _SubjectStep({
    this.showTitle = true,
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

  /// Its own heading; off when the step already has one.
  final bool showTitle;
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
        if (showTitle) ...[
          Text(l10n.createSubjectTitle, style: theme.textTheme.titleMedium),
          SizedBox(height: tokens.spaceMd),
        ],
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
            child: const ShimmerLoading(LoadingShape.rows),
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

/// The post types as outlined pills; the chosen one is filled.
class _TypeChips extends StatelessWidget {
  const _TypeChips({
    required this.tags,
    required this.selected,
    required this.onChanged,
  });

  /// The types on offer, in order.
  final List<TakeTag> tags;
  final TakeTag selected;
  final ValueChanged<TakeTag> onChanged;

  static String labelFor(TakeTag tag, AppLocalizations l10n) => switch (tag) {
        TakeTag.question => l10n.topicTagQuestion,
        TakeTag.discussion => l10n.topicTagDiscussion,
        TakeTag.poll => l10n.topicTagPoll,
        TakeTag.scene => l10n.topicTagScene,
        _ => l10n.topicTagReview,
      };

  static IconData iconFor(TakeTag tag) => switch (tag) {
        TakeTag.question => BootstrapIcons.question_circle,
        TakeTag.discussion => BootstrapIcons.chat_square_text,
        TakeTag.poll => BootstrapIcons.bar_chart,
        TakeTag.scene => BootstrapIcons.film,
        _ => BootstrapIcons.pencil_square,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topics = [
      for (final tag in tags)
        if (tag != TakeTag.review) tag,
    ];
    final isTopic = selected != TakeTag.review;
    // A take or a topic first; only topics come in kinds.
    final canTake = tags.contains(TakeTag.review);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (canTake)
          _row([
            (
              'review',
              iconFor(TakeTag.review),
              labelFor(TakeTag.review, l10n),
              !isTopic,
              () => onChanged(TakeTag.review),
            ),
            (
              'topic',
              BootstrapIcons.chat_square_text,
              l10n.postKindTopic,
              isTopic,
              () {
                if (!isTopic) onChanged(topics.first);
              },
            ),
          ]),
        if (canTake && isTopic) const SizedBox(height: 12),
        if (isTopic)
          _row([
            for (final tag in topics)
              (
                tag.name,
                iconFor(tag),
                labelFor(tag, l10n),
                tag == selected,
                () => onChanged(tag),
              ),
          ]),
      ],
    );
  }

  Widget _row(List<(String, IconData, String, bool, VoidCallback)> choices) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (name, icon, label, chosen, choose) in choices)
          Semantics(
            selected: chosen,
            button: true,
            child: Material(
              color: chosen
                  ? AppColors.accentGlow.withValues(alpha: .18)
                  : Colors.transparent,
              shape: StadiumBorder(
                side: BorderSide(
                  color: chosen ? AppColors.accentGlow : AppColors.outline,
                ),
              ),
              child: InkWell(
                key: ValueKey('create-type-$name'),
                customBorder: const StadiumBorder(),
                onTap: choose,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 15,
                        color: chosen
                            ? AppColors.accentGlow
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        label,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight:
                              chosen ? FontWeight.w600 : FontWeight.w500,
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

/// The draft drawn as its Explore card, updating as you type,
/// spoiler cover included. Not interactive: it only shows the result.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.item});

  final FeedItem item;

  @override
  Widget build(BuildContext context) {
    // The card it will be in the feed; a take there has a box of its own.
    final wide = WindowSizeClass.of(context).hasSideNav;
    final card = IgnorePointer(
      child: wide
          ? CalmPost(
              key: const ValueKey('create-preview'),
              item: item,
              reviews: const _PreviewReviews(),
            )
          : ExploreTakeCard(
              key: const ValueKey('create-preview'),
              item: item,
              repository: const _PreviewReviews(),
              onOpenThread: () {},
              showReplyPreview: false,
            ),
    );
    if (wide && item.take.tag == TakeTag.review) return card;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Padding(
        padding: wide
            ? const EdgeInsets.symmetric(horizontal: 20)
            : const EdgeInsets.fromLTRB(4, 14, 14, 10),
        child: card,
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
