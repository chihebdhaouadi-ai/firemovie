import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_palette.dart';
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
import 'compose_line.dart' show WriterFace;
import 'subject_search.dart';

/// Starting a topic in the page, in one step: its kind, a title, details, and
/// what it is about: a film, a person or a video. A photo is extra. Takes are
/// written on their film's page.
///
/// Nothing in it is boxed: words, small icons and one button. What is still
/// missing shows by the Post button, and nothing typed is lost. Escape closes, Ctrl or Cmd with Enter posts.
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
    this.name,
    this.avatarUrl,
    this.page = false,
  });

  /// Who writes; nobody for guests.
  final String? name;
  final String? avatarUrl;

  /// Fills a phone's screen, with Post in a bar that stays above the
  /// keyboard. Otherwise a card in the page.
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
            Wrap(
              spacing: 20,
              children: [
                for (final kind in _kinds)
                  _KindWord(
                    key: ValueKey('calm-composer-kind-${kind.apiValue}'),
                    text: topicTagLabel(l10n, kind),
                    selected: kind == _kind,
                    onTap: () => _chooseKind(kind),
                  ),
              ],
            ),
            if (_help) const _KindHelp(),
            const SizedBox(height: 10),
            _field(
              key: const ValueKey('calm-composer-title'),
              controller: _title,
              focusNode: _titleFocus,
              label: l10n.composerTitle,
              hint: _isPoll ? l10n.homeComposerPollHint : l10n.composerTitle,
              style: HomeLook.text(22,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.3,
                  tracking: -.02),
              maxLines: 3,
              maxLength: _titleLimit,
              // One headline: Enter does not break it.
              singleParagraph: true,
            ),
            const SizedBox(height: 14),
            _field(
              key: const ValueKey('calm-composer-body'),
              controller: _body,
              label: l10n.composerDetails,
              hint: _kind == TakeTag.discussion || _isScene
                  ? l10n.composerThink
                  : l10n.composerDetails,
              style: HomeLook.text(17, color: HomeLook.ink, height: 1.48),
              maxLines: 8,
            ),
            if (_isPoll) ..._pollFields(),
            const SizedBox(height: 14),
            _icons(),
            const SizedBox(height: 6),
            if (subject == null)
              SubjectSearch(
                bare: true,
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: _subjectRow(subject),
              ),
            if (_isScene) ..._sceneFields(),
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

  /// The form under the writer's name, between the bar and the footer.
  Widget _frame(Widget form) {
    final written = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: WriterFace(name: widget.name, url: widget.avatarUrl, size: 44),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.name case final name?)
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(16,
                      weight: FontWeight.w600, color: HomeLook.ink),
                ),
              form,
            ],
          ),
        ),
      ],
    );
    if (!widget.page) {
      return Container(
        key: const ValueKey('calm-composer'),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(26),
          // White on paper needs its edge; the dark card does not.
          border:
              Border.all(color: themed(const Color(0x00000000), HomeLook.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _bar(),
            const SizedBox(height: 14),
            written,
            const SizedBox(height: 28),
            _footer(),
          ],
        ),
      );
    }
    Widget column(Widget child) => Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: child,
          ),
        );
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: column(_bar()),
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  child: column(written),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: column(_footer()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Cancel, what this is, and what the kinds are for.
  Widget _bar() {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmTap(
              key: const ValueKey('calm-composer-cancel'),
              onTap: _posting ? null : () => unawaited(_close()),
              radius: 8,
              builder: (context, hovered) => ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    l10n.homeComposerCancel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(16, color: HomeLook.ink).copyWith(
                        decoration: hovered ? TextDecoration.underline : null),
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            l10n.composerPageTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                HomeLook.text(17, weight: FontWeight.w600, color: HomeLook.ink),
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            // The circle, not its touch area, ends with the button below.
            child: Transform.translate(
              offset: Offset(
                  Directionality.of(context) == TextDirection.rtl ? -12 : 12,
                  0),
              child: CalmPill(
                key: const ValueKey('calm-composer-help'),
                icon: _help
                    ? BootstrapIcons.question_circle_fill
                    : BootstrapIcons.question_circle,
                iconColor: _help ? HomeLook.accent : HomeLook.ink,
                label: l10n.composerHelp,
                tooltip: l10n.composerHelp,
                selected: _help,
                onTap: () => setState(() => _help = !_help),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// What can be added, as icons. A scene and a poll are kinds of their own,
  /// so theirs choose the kind, and take it back on a second tap.
  Widget _icons() {
    final l10n = context.l10n;
    Widget icon(
      String key,
      IconData icon,
      String label,
      VoidCallback? onTap, {
      bool? selected,
    }) =>
        CalmPill(
          key: ValueKey('calm-composer-$key'),
          icon: icon,
          label: label,
          tooltip: label,
          selected: selected,
          onTap: _posting ? null : onTap,
        );
    void toggle(TakeTag kind) =>
        _chooseKind(_kind == kind ? TakeTag.discussion : kind);
    final onNewList = widget.onNewList;
    return Transform.translate(
      // The first icon stands under the words, not its touch area.
      offset:
          Offset(Directionality.of(context) == TextDirection.rtl ? 12 : -12, 0),
      child: Wrap(
        spacing: 8,
        children: [
          icon('photo', BootstrapIcons.card_image, l10n.createSubjectPhotoShort,
              _isPoll ? null : () => unawaited(_pickPhoto())),
          icon('video', BootstrapIcons.camera_video, l10n.chatVideo,
              _isPoll ? null : () => unawaited(_pickVideo())),
          icon('scene-icon', BootstrapIcons.film,
              topicTagLabel(l10n, TakeTag.scene), () => toggle(TakeTag.scene),
              selected: _isScene),
          icon('poll-icon', BootstrapIcons.text_left,
              topicTagLabel(l10n, TakeTag.poll), () => toggle(TakeTag.poll),
              selected: _isPoll),
          // Leaves the form, so not once something is written.
          if (onNewList != null)
            icon('list', BootstrapIcons.list_ul, l10n.homeComposerNewList,
                _dirty ? null : onNewList),
        ],
      ),
    );
  }

  /// What is still missing, then Spoilers and Post.
  Widget _footer() {
    final l10n = context.l10n;
    final missing = _dirty ? _missing(l10n) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              missing,
              key: const ValueKey('calm-composer-missing'),
              textAlign: TextAlign.end,
              style: HomeLook.text(13, color: HomeLook.muted),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Counts down only near the end, where it helps.
            if (_left <= 60)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text(
                  '$_left',
                  style: HomeLook.text(14,
                      weight: FontWeight.w600,
                      color: _left < 0
                          ? Theme.of(context).colorScheme.error
                          : HomeLook.muted),
                ),
              ),
            Flexible(
              child: _SpoilerSwitch(
                key: const ValueKey('calm-composer-spoiler'),
                on: _spoiler,
                onChanged: _posting
                    ? null
                    : (value) => setState(() => _spoiler = value),
              ),
            ),
            const SizedBox(width: 16),
            _postButton(),
          ],
        ),
      ],
    );
  }

  Widget _postButton() {
    final l10n = context.l10n;
    return CalmPill(
      key: const ValueKey('calm-composer-post'),
      text: _posting ? l10n.homeComposerPosting : l10n.homePost,
      tone: CalmPillTone.ink,
      height: 46,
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
    bool lined = false,
    bool singleParagraph = false,
  }) {
    InputBorder border(Color color, [double width = 1]) => lined
        ? UnderlineInputBorder(
            borderSide: BorderSide(color: color, width: width))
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
          border: border(HomeLook.line),
          enabledBorder: border(HomeLook.line),
          focusedBorder: border(HomeLook.accent, 2),
          contentPadding: lined
              ? const EdgeInsets.symmetric(vertical: 12)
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
            lined: true,
          ),
        ),
      if (_options.length < _maxOptions)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Transform.translate(
            offset: Offset(
                Directionality.of(context) == TextDirection.rtl ? 14 : -14, 0),
            child: CalmPill(
              icon: BootstrapIcons.plus,
              text: l10n.homeComposerAddChoice,
              onTap: () =>
                  setState(() => _options.add(TextEditingController())),
            ),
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
              lined: true,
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
              lined: true,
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
}

/// One kind of topic, as a word that lights up when chosen.
class _KindWord extends StatelessWidget {
  const _KindWord({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 8,
        selected: selected,
        builder: (context, hovered) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedDefaultTextStyle(
              duration: calmMotion(HomeLook.hover),
              style: HomeLook.text(16,
                  weight: FontWeight.w500,
                  color: selected
                      ? HomeLook.accent
                      : hovered
                          ? HomeLook.ink
                          : HomeLook.muted),
              child: Text(text),
            ),
          ),
        ),
      );
}

/// Whether the post gives something away.
class _SpoilerSwitch extends StatelessWidget {
  const _SpoilerSwitch({super.key, required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          toggled: on,
          child: CalmTap(
            onTap: onChanged == null ? null : () => onChanged!(!on),
            radius: 22,
            builder: (context, hovered) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      context.l10n.composerSpoilers,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15,
                          color: on || hovered ? HomeLook.ink : HomeLook.muted),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: calmMotion(HomeLook.hover),
                    width: 46,
                    height: 27,
                    padding: const EdgeInsets.all(3),
                    alignment: on
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    decoration: BoxDecoration(
                      color: on
                          ? HomeLook.accent
                          : HomeLook.muted.withValues(alpha: .4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Container(
                      width: 21,
                      height: 21,
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// What each kind of topic is for, one line each.
class _KindHelp extends StatelessWidget {
  const _KindHelp();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CalmReveal(
      child: Padding(
        key: const ValueKey('calm-composer-help-text'),
        padding: const EdgeInsets.only(top: 4, bottom: 6),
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
