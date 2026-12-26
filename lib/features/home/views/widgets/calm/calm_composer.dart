import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../film_reviews/presentation/reaction_labels.dart';
import '../../../../film_reviews/presentation/widgets/topic_video.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/movie.dart' show FindFailure;
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart';
import '../film_tile.dart';
import 'calm_controls.dart';
import 'calm_posts.dart' show topicIcon;
import 'subject_search.dart';

/// Starting a topic in the page, in one step: its kind, a title, details, and
/// what it is about: a film, a person or a video. A photo is extra. Takes are
/// written on their film's page.
///
/// What is still missing shows right here, next to the Post button, and
/// nothing typed is lost. Escape closes, Ctrl or Cmd with Enter posts.
class CalmComposer extends StatefulWidget {
  const CalmComposer({
    super.key,
    required this.reviews,
    required this.onPosted,
    required this.onClose,
    this.finder,
    this.pickPhoto,
    this.pickVideo,
    this.onNewList,
    this.page = false,
  });

  /// Fills a phone's screen, with Post at the top where the keyboard never
  /// covers it. Otherwise a card in the page.
  final bool page;

  final ReviewRepository reviews;
  final FindRepository? finder;

  /// Overrides the photo picker, for tests.
  final Future<XFile?> Function()? pickPhoto;

  /// Overrides the video picker, for tests.
  final Future<XFile?> Function()? pickVideo;

  /// Gets the saved post.
  final ValueChanged<FeedItem> onPosted;
  final VoidCallback onClose;
  final VoidCallback? onNewList;

  @override
  State<CalmComposer> createState() => _CalmComposerState();
}

class _CalmComposerState extends State<CalmComposer> {
  /// The server's limits.
  static const _titleLimit = 120;
  static const _bodyLimit = 280;
  static const _optionLimit = 80;
  static const _sceneLimit = 120;
  static const _timecodeLimit = 20;
  static const _maxOptions = 4;
  static const _maxVideoBytes = 50 * 1000 * 1000;
  static const _videoEndings = ['.mp4', '.mov', '.m4v', '.webm'];

  static const _kinds = [
    TakeTag.discussion,
    TakeTag.question,
    TakeTag.poll,
    TakeTag.scene,
  ];

  final _title = TextEditingController();
  final _body = TextEditingController();
  final _scene = TextEditingController();
  final _timecode = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];
  final _titleFocus = FocusNode();
  late final FindRepository _finder = widget.finder ?? FindRepository();

  TakeTag _kind = TakeTag.discussion;

  /// The film or person it is about.
  Suggestion? _subject;
  XFile? _photo;
  Uint8List? _photoBytes;
  XFile? _video;

  /// This browser or phone can play the video, so others can too.
  bool _videoReady = false;
  bool _spoiler = false;

  /// What the kinds are for is showing.
  bool _help = false;

  bool _posting = false;
  String? _error;

  bool get _isPoll => _kind == TakeTag.poll;
  bool get _isScene => _kind == TakeTag.scene;

  List<String> get _choices => [
        for (final option in _options)
          if (option.text.trim().isNotEmpty) option.text.trim(),
      ];

  int get _left => _bodyLimit - _body.text.trim().length;

  /// The first thing a topic still needs. Polls stand on their own.
  String? _missing(AppLocalizations l10n) {
    if (_title.text.trim().isEmpty) return l10n.composerMissingTitle;
    if (_isScene && _subject is! FilmSuggestion) return l10n.createMissingFilm;
    if (_body.text.trim().isEmpty) return l10n.composerMissingDetails;
    if (!_isPoll && _subject == null && _video == null) {
      return l10n.composerMissingSubject;
    }
    if (_isScene && _scene.text.trim().isEmpty) return l10n.createMissingScene;
    if (_isPoll && _choices.length < 2) return l10n.createMissingOptions;
    if (_video != null && !_videoReady) return l10n.composerVideoChecking;
    return null;
  }

  bool get _ready => _left >= 0 && _missing(context.l10n) == null;

  bool get _dirty =>
      _subject != null ||
      _photo != null ||
      _video != null ||
      _choices.isNotEmpty ||
      [_title, _body, _scene, _timecode]
          .any((field) => field.text.trim().isNotEmpty);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _titleFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    for (final field in [_title, _body, _scene, _timecode, ..._options]) {
      field.dispose();
    }
    _titleFocus.dispose();
    super.dispose();
  }

  void _chooseKind(TakeTag kind) => setState(() {
        _kind = kind;
        _error = null;
        // A scene is from a film, and polls take no photo or video.
        if (kind == TakeTag.scene && _subject is PersonSuggestion) {
          _subject = null;
        }
        if (kind == TakeTag.poll) {
          _removePhoto();
          _removeVideo();
        }
      });

  /// A picked file as an address: browsers give one, phones a plain path.
  static String _playable(String path) =>
      path.contains(':') ? path : Uri.file(path).toString();

  void _removePhoto() {
    _photo = null;
    _photoBytes = null;
  }

  void _removeVideo() {
    _video = null;
    _videoReady = false;
  }

  Future<void> _pickVideo() async {
    final l10n = context.l10n;
    try {
      final file = await (widget.pickVideo ??
          () => ImagePicker().pickVideo(source: ImageSource.gallery))();
      if (file == null) return;
      final name = file.name.toLowerCase();
      final problem = !_videoEndings.any(name.endsWith)
          ? l10n.composerVideoKind
          : await file.length() > _maxVideoBytes
              ? l10n.composerVideoTooLarge
              : null;
      if (!mounted) return;
      setState(() {
        _error = problem;
        if (problem != null) return;
        _removePhoto();
        _video = file;
        _videoReady = false;
      });
    } catch (_) {
      if (mounted) setState(() => _error = l10n.composerVideoOpenFailed);
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await (widget.pickPhoto ??
          () => ImagePicker().pickImage(
                source: ImageSource.gallery,
                maxWidth: 1600,
                imageQuality: 85,
              ))();
      final bytes = await file?.readAsBytes();
      if (!mounted || file == null) return;
      setState(() {
        _removeVideo();
        _photo = file;
        _photoBytes = bytes;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.createPhotoFailed);
    }
  }

  Future<void> _close() async {
    if (_posting) return;
    if (_dirty) {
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
              key: const ValueKey('calm-composer-discard'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.createDiscard),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    widget.onClose();
  }

  Future<void> _post() async {
    if (!_ready || _posting) return;
    final fallback = context.l10n.topicPostFailed;
    final film = switch (_subject) {
      FilmSuggestion(:final film) => film,
      _ => null,
    };
    setState(() {
      _posting = true;
      _error = null;
    });
    try {
      final saved = await widget.reviews.postTopic(
        filmId: film?.id,
        personId: switch (_subject) {
          PersonSuggestion(:final person) => person.id,
          _ => null,
        },
        title: _title.text.trim(),
        body: _body.text.trim(),
        tag: _kind,
        image: _photo,
        video: _video,
        options: _isPoll ? _choices : const [],
        scene: _isScene ? _scene.text.trim() : null,
        timecode: _isScene ? _timecode.text.trim() : null,
        spoiler: _spoiler,
      );
      if (!mounted) return;
      widget.onPosted(FeedItem(
        film: Film(
          imdbId: film?.id ?? '',
          title: film?.title,
          posterUrl: film?.posterUrl,
        ),
        take: saved,
      ));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _posting = false;
        _error = error is FindFailure && error.message.isNotEmpty
            ? error.message
            : fallback;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = _subject;
    final photo = _photoBytes;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(_close()),
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            unawaited(_post()),
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): () =>
            unawaited(_post()),
      },
      child: _frame(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in _kinds)
                    CalmPill(
                      key: ValueKey('calm-composer-kind-${kind.apiValue}'),
                      icon: topicIcon(kind),
                      text: topicTagLabel(l10n, kind),
                      tone: CalmPillTone.outline,
                      height: 38,
                      selected: kind == _kind,
                      onTap: () => _chooseKind(kind),
                    ),
                ],
              )),
              const SizedBox(width: 8),
              CalmPill(
                key: const ValueKey('calm-composer-help'),
                icon: _help
                    ? BootstrapIcons.question_circle_fill
                    : BootstrapIcons.question_circle,
                label: l10n.composerHelp,
                tooltip: l10n.composerHelp,
                height: 38,
                selected: _help,
                onTap: () => setState(() => _help = !_help),
              )
            ]),
            if (_help) const _KindHelp(),
            const SizedBox(height: 22),
            _field(
              key: const ValueKey('calm-composer-title'),
              controller: _title,
              focusNode: _titleFocus,
              label: l10n.composerTitle,
              hint: _isPoll ? l10n.homeComposerPollHint : l10n.composerTitle,
              style: HomeLook.text(20,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.3,
                  tracking: -.02),
              maxLines: 3,
              maxLength: _titleLimit,
              // One headline: Enter does not break it.
              singleParagraph: true,
            ),
            const SizedBox(height: 12),
            _field(
              key: const ValueKey('calm-composer-body'),
              controller: _body,
              label: l10n.composerDetails,
              hint: l10n.composerDetails,
              style: HomeLook.text(17, color: HomeLook.ink, height: 1.48),
              minLines: 2,
              maxLines: 8,
            ),
            const SizedBox(height: 16),
            if (subject == null)
              SubjectSearch(
                finder: _finder,
                filmsOnly: _isScene,
                hint: _isScene
                    ? l10n.composerSceneFilm
                    : _isPoll || _video != null
                        ? l10n.composerSubjectOptional
                        : l10n.composerSubject,
                onPicked: (picked) => setState(() {
                  _subject = picked;
                  _error = null;
                }),
              )
            else
              _subjectRow(subject),
            if (_isScene) ..._sceneFields(),
            if (_isPoll) ..._pollFields(),
            if (_video case final video?) ...[
              const SizedBox(height: 16),
              Stack(
                children: [
                  TopicVideo(
                    key: ValueKey('calm-composer-video-${video.path}'),
                    url: _playable(video.path),
                    maxHeight: 380,
                    onReady: (_) => setState(() => _videoReady = true),
                    onFailed: () => setState(() {
                      _removeVideo();
                      _error = l10n.composerVideoUnplayable;
                    }),
                  ),
                  PositionedDirectional(
                    top: 10,
                    end: 10,
                    child: IconButton(
                      key: const ValueKey('calm-composer-remove-video'),
                      tooltip: l10n.composerRemoveVideo,
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xB3000000),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _posting ? null : () => setState(_removeVideo),
                      icon: const Icon(BootstrapIcons.x_lg, size: 16),
                    ),
                  ),
                ],
              ),
            ],
            if (photo != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(photo,
                        height: 96, fit: BoxFit.cover, gaplessPlayback: true),
                  ),
                  const SizedBox(width: 8),
                  CalmPill(
                    key: const ValueKey('calm-composer-remove-photo'),
                    icon: BootstrapIcons.x_lg,
                    label: l10n.composerRemovePhoto,
                    tooltip: l10n.composerRemovePhoto,
                    onTap: () => setState(_removePhoto),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            _tools(),
            if (_dirty)
              if (_missing(l10n) case final missing?)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    missing,
                    key: const ValueKey('calm-composer-missing'),
                    textAlign: widget.page ? TextAlign.start : TextAlign.end,
                    style: HomeLook.text(13, color: HomeLook.muted),
                  ),
                ),
            if (_posting && _video != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LinearProgressIndicator(
                      minHeight: 3,
                      color: HomeLook.accent,
                      backgroundColor: HomeLook.soft,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.composerVideoUploading,
                        style: HomeLook.text(13, color: HomeLook.muted)),
                  ],
                ),
              ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(BootstrapIcons.exclamation_circle,
                        size: 18, color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        error,
                        key: const ValueKey('calm-composer-error'),
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _frame(Widget form) {
    if (!widget.page) {
      return Container(
        key: const ValueKey('calm-composer'),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: HomeLook.line),
        ),
        child: form,
      );
    }
    final l10n = context.l10n;
    // Going back with a gesture or the browser asks about the draft too.
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close());
      },
      child: Scaffold(
        key: const ValueKey('calm-composer'),
        backgroundColor: HomeLook.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 16, 6),
                child: Row(
                  children: [
                    CalmPill(
                      key: const ValueKey('calm-composer-cancel'),
                      icon: BootstrapIcons.x_lg,
                      iconColor: HomeLook.ink,
                      label: l10n.homeComposerCancel,
                      onTap: _posting ? null : () => unawaited(_close()),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.composerPageTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.heading,
                        ),
                      ),
                    ),
                    _postButton(),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: form,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _postButton() {
    final l10n = context.l10n;
    return CalmPill(
      key: const ValueKey('calm-composer-post'),
      text: _posting ? l10n.homeComposerPosting : l10n.homePost,
      tone: CalmPillTone.ink,
      height: widget.page ? 40 : 44,
      onTap: _ready && !_posting ? () => unawaited(_post()) : null,
    );
  }

  Widget _field({
    Key? key,
    required TextEditingController controller,
    required String label,
    required String hint,
    required TextStyle style,
    FocusNode? focusNode,
    int minLines = 1,
    int maxLines = 1,
    int? maxLength,
    ValueChanged<String>? onChanged,
    bool boxed = false,
    bool singleParagraph = false,
  }) {
    final border = boxed
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: HomeLook.muted),
          )
        : InputBorder.none;
    return Semantics(
      label: label,
      child: TextField(
        key: key,
        controller: controller,
        focusNode: focusNode,
        style: style,
        minLines: minLines,
        maxLines: maxLines,
        maxLength: maxLength,
        inputFormatters: [
          if (singleParagraph) FilteringTextInputFormatter.singleLineFormatter,
        ],
        cursorColor: HomeLook.accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: style.copyWith(color: HomeLook.muted),
          filled: false,
          counterText: '',
          border: border,
          enabledBorder: border,
          focusedBorder: boxed
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: HomeLook.accent, width: 2),
                )
              : InputBorder.none,
          contentPadding: boxed
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
              : EdgeInsets.zero,
          isDense: true,
        ),
        onChanged: (value) {
          onChanged?.call(value);
          setState(() => _error = null);
        },
      ),
    );
  }

  List<Widget> _pollFields() {
    final l10n = context.l10n;
    return [
      const SizedBox(height: 12),
      for (final (i, option) in _options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _field(
            key: ValueKey('calm-composer-option-$i'),
            controller: option,
            label: l10n.homeComposerChoice(i + 1),
            hint: l10n.homeComposerChoice(i + 1),
            style: HomeLook.text(16, color: HomeLook.ink),
            maxLength: _optionLimit,
            boxed: true,
          ),
        ),
      if (_options.length < _maxOptions)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CalmPill(
            icon: BootstrapIcons.plus,
            text: l10n.homeComposerAddChoice,
            onTap: () => setState(() => _options.add(TextEditingController())),
          ),
        ),
    ];
  }

  List<Widget> _sceneFields() {
    final l10n = context.l10n;
    final style = HomeLook.text(16, color: HomeLook.ink);
    return [
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: _field(
              key: const ValueKey('calm-composer-scene'),
              controller: _scene,
              label: l10n.composerSceneName,
              hint: l10n.composerSceneName,
              style: style,
              maxLength: _sceneLimit,
              boxed: true,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _field(
              key: const ValueKey('calm-composer-timecode'),
              controller: _timecode,
              label: l10n.createSceneTimecodeLabel,
              hint: l10n.createSceneTimecodeLabel,
              style: style,
              maxLength: _timecodeLimit,
              boxed: true,
            ),
          ),
        ],
      ),
    ];
  }

  Widget _subjectRow(Suggestion subject) {
    final l10n = context.l10n;
    final (picture, detail) = switch (subject) {
      FilmSuggestion(:final film) => (
          FilmPoster(
            film: Film(
                imdbId: film.id, title: film.title, posterUrl: film.posterUrl),
            width: 44,
            radius: 6,
          ) as Widget,
          film.year?.toString() ?? '',
        ),
      PersonSuggestion(:final person) => (
          PersonPhoto(person: person, width: 52, height: 52, radius: 26),
          personJob(l10n, person),
        ),
    };
    return Row(
      key: const ValueKey('calm-composer-subject'),
      children: [
        picture,
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subject.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(16,
                      weight: FontWeight.w600, color: HomeLook.ink)),
              if (detail.isNotEmpty)
                Text(detail, style: HomeLook.text(14, color: HomeLook.muted)),
            ],
          ),
        ),
        CalmPill(
          key: const ValueKey('calm-composer-remove-subject'),
          icon: BootstrapIcons.x_lg,
          label: l10n.composerRemoveSubject,
          tooltip: l10n.composerRemoveSubject,
          onTap: () => setState(() => _subject = null),
        ),
      ],
    );
  }

  /// Extras on the left, Cancel and Post always at the end.
  Widget _tools() {
    final l10n = context.l10n;
    final add = Wrap(
      spacing: 8,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (!_isPoll && _video == null)
          CalmPill(
            key: const ValueKey('calm-composer-video'),
            icon: BootstrapIcons.camera_video,
            text: l10n.chatVideo,
            tone: CalmPillTone.outline,
            onTap: _posting ? null : () => unawaited(_pickVideo()),
          ),
        if (!_isPoll && _photo == null)
          CalmPill(
            key: const ValueKey('calm-composer-photo'),
            icon: BootstrapIcons.image,
            text: l10n.createSubjectPhotoShort,
            tone: CalmPillTone.outline,
            onTap: () => unawaited(_pickPhoto()),
          ),
        CalmPill(
          key: const ValueKey('calm-composer-spoiler'),
          text: l10n.homeComposerSpoilers,
          tone: CalmPillTone.outline,
          selected: _spoiler,
          onTap: () => setState(() => _spoiler = !_spoiler),
        ),
        if (widget.onNewList case final onNewList? when !_dirty)
          CalmPill(
            key: const ValueKey('calm-composer-list'),
            text: l10n.homeComposerNewList,
            onTap: onNewList,
          ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: add),
        const SizedBox(width: 12),
        // Counts down only near the end, where it helps.
        if (_left <= 60)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6, bottom: 12),
            child: Text(
              '$_left',
              style: HomeLook.text(14,
                  weight: FontWeight.w600,
                  color: _left < 0
                      ? Theme.of(context).colorScheme.error
                      : HomeLook.muted),
            ),
          ),
        if (!widget.page) ...[
          CalmPill(
            key: const ValueKey('calm-composer-cancel'),
            text: l10n.homeComposerCancel,
            onTap: _posting ? null : () => unawaited(_close()),
          ),
          _postButton(),
        ],
      ],
    );
  }
}

/// What each kind of topic is for, one line each.
class _KindHelp extends StatelessWidget {
  const _KindHelp();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CalmReveal(
      child: Container(
        key: const ValueKey('calm-composer-help-text'),
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (kind, text) in [
              (TakeTag.discussion, l10n.composerHelpDiscussion),
              (TakeTag.question, l10n.composerHelpQuestion),
              (TakeTag.poll, l10n.composerHelpPoll),
              (TakeTag.scene, l10n.composerHelpScene),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(topicIcon(kind),
                          size: 16, color: HomeLook.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: '${topicTagLabel(l10n, kind)}  ',
                            style: HomeLook.text(15,
                                weight: FontWeight.w600, color: HomeLook.ink),
                          ),
                          TextSpan(text: text),
                        ]),
                        style: HomeLook.text(15, height: 1.4),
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
