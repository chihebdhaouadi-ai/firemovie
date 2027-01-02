import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/glass_alert.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../film_reviews/presentation/reaction_labels.dart';
import '../../../../film_reviews/presentation/widgets/topic_video.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart';
import '../film_tile.dart';
import 'calm_controls.dart';
import 'calm_posts.dart' show topicIcon;
import 'compose_line.dart' show WriterFace;
import 'composer_parts.dart';
import 'subject_search.dart';
import 'topic_draft.dart';
import 'topic_form.dart';

/// Starting a topic in the page, in one step: its kind, a title, details, and
/// what it is about: a film, a person or a video. A photo is extra. Takes are
/// written on their film's page.
///
/// Nothing in it is boxed: words, small icons and one button, with a thin line
/// between the parts. What is still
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
    this.watched,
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

  /// The films the writer watched, to choose from before anything is typed.
  final List<Film> Function()? watched;

  /// Overrides the photo picker, for tests.
  final Future<XFile?> Function()? pickPhoto;

  /// Overrides the video picker, for tests.
  final Future<XFile?> Function()? pickVideo;

  /// Gets the saved post.
  final ValueChanged<FeedItem> onPosted;
  final VoidCallback onClose;

  @override
  State<CalmComposer> createState() => _CalmComposerState();
}

class _CalmComposerState extends State<CalmComposer> {
  late final _draft = TopicDraft(
    pickPhoto: widget.pickPhoto,
    pickVideo: widget.pickVideo,
  )..addListener(_changed);
  final _titleFocus = FocusNode();
  final _form = GlobalKey<TopicFormState>();
  late final FindRepository _finder = widget.finder ?? FindRepository();

  /// What the kinds are for is showing.
  bool _help = false;

  void _changed() => setState(() {});

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _titleFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _draft.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_draft.posting) return;
    if (_draft.dirty) {
      final l10n = context.l10n;
      final discard = await askFirst(
        context,
        title: l10n.createDiscardTitle,
        body: l10n.createDiscardBody,
        yes: l10n.createDiscard,
        no: l10n.createKeepEditing,
        yesKey: const ValueKey('calm-composer-discard'),
      );
      if (!discard || !mounted) return;
    }
    widget.onClose();
  }

  Future<void> _post() async {
    final posted = await _draft.post(widget.reviews, context.l10n);
    if (posted != null && mounted) widget.onPosted(posted);
  }

  @override
  Widget build(BuildContext context) {
    void send() {
      // The glass form goes to what is missing; the older one waits for it.
      if (_form.currentState case final form?) return form.post();
      unawaited(_post());
    }

    final form = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(_close()),
        const SingleActivator(LogicalKeyboardKey.enter, control: true): send,
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): send,
      },
      child: isGlassLook(context)
          ? TopicForm(
              key: _form,
              draft: _draft,
              finder: _finder,
              titleFocus: _titleFocus,
              watched: widget.watched,
              name: widget.name,
              avatarUrl: widget.avatarUrl,
              page: widget.page,
              onPost: () => unawaited(_post()),
              onClose: () => unawaited(_close()),
            )
          : _older(context),
    );
    if (!widget.page) return form;
    // Going back with a gesture or the browser asks about the draft too.
    return PopScope(
      canPop: !_draft.dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close());
      },
      child: form,
    );
  }

  // --- The older look, on Android ------------------------------------------

  Widget _older(BuildContext context) {
    final l10n = context.l10n;
    final subject = _draft.subject;
    final photo = _draft.photoBytes;
    return _frame(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 20,
            children: [
              for (final kind in TopicDraft.kinds)
                _KindWord(
                  key: ValueKey('calm-composer-kind-${kind.apiValue}'),
                  text: topicTagLabel(l10n, kind),
                  selected: kind == _draft.kind,
                  onTap: () => _draft.kind = kind,
                ),
            ],
          ),
          if (_help) const _KindHelp(),
          const ComposerLine(above: 0),
          _field(
            key: const ValueKey('calm-composer-title'),
            controller: _draft.title,
            focusNode: _titleFocus,
            label: l10n.composerTitle,
            hint:
                _draft.isPoll ? l10n.homeComposerPollHint : l10n.composerTitle,
            // Told apart from the text by its size alone, not by weight.
            style: HomeLook.text(24,
                color: HomeLook.ink, height: 1.3, tracking: -.02),
            maxLines: 3,
            maxLength: TopicDraft.titleLimit,
            // One headline: Enter does not break it.
            singleParagraph: true,
          ),
          const ComposerLine(),
          _field(
            key: const ValueKey('calm-composer-body'),
            controller: _draft.body,
            label: l10n.composerDetails,
            hint: _draft.kind == TakeTag.discussion || _draft.isScene
                ? l10n.composerThink
                : l10n.composerDetails,
            style: HomeLook.text(17, color: HomeLook.ink, height: 1.48),
            maxLines: 8,
          ),
          if (_draft.isPoll) ..._pollFields(),
          const ComposerLine(below: 2),
          _icons(),
          const ComposerLine(above: 0, below: 2),
          if (subject == null)
            SubjectSearch(
              bare: true,
              finder: _finder,
              filmsOnly: _draft.isScene,
              hint: _draft.isScene
                  ? l10n.composerSceneFilm
                  : _draft.isPoll || _draft.video != null
                      ? l10n.composerSubjectOptional
                      : l10n.composerSubject,
              onPicked: (picked) => _draft.subject = picked,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _subjectRow(subject),
            ),
          if (_draft.isScene) ..._sceneFields(),
          if (_draft.video case final video?) ...[
            const SizedBox(height: 16),
            Stack(
              children: [
                TopicVideo(
                  key: ValueKey('calm-composer-video-${video.path}'),
                  url: TopicDraft.playable(video.path),
                  maxHeight: 380,
                  onReady: (_) => _draft.videoPlays(),
                  onFailed: () => _draft.videoFails(l10n),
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
                    onPressed: _draft.posting ? null : _draft.removeVideo,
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
                  onTap: _draft.removePhoto,
                ),
              ],
            ),
          ],
          if (_draft.posting && _draft.video != null)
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
          if (_draft.error case final error?) ...[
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
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink),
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
          borderRadius: BorderRadius.circular(28),
          // White on paper needs its edge; the dark card has one like the
          // posts under it.
          border:
              Border.all(color: themed(const Color(0x00000000), HomeLook.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _bar(),
            const SizedBox(height: 14),
            written,
            const ComposerLine(above: 0, below: 12),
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
    return Scaffold(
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
              onTap: _draft.posting ? null : () => unawaited(_close()),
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
                    style: HomeLook.text(17,
                        color: hovered ? HomeLook.accent : HomeLook.ink),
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

  /// What can be added, as icons.
  Widget _icons() {
    final l10n = context.l10n;
    Widget icon(
      String key,
      IconData icon,
      String label,
      VoidCallback? onTap,
    ) =>
        CalmPill(
          key: ValueKey('calm-composer-$key'),
          icon: icon,
          label: label,
          tooltip: label,
          onTap: _draft.posting ? null : onTap,
        );
    return Transform.translate(
      // The first icon stands under the words, not its touch area.
      offset:
          Offset(Directionality.of(context) == TextDirection.rtl ? 12 : -12, 0),
      child: Wrap(
        spacing: 8,
        children: [
          icon('photo', BootstrapIcons.card_image, l10n.createSubjectPhotoShort,
              _draft.isPoll ? null : () => unawaited(_draft.addPhoto(l10n))),
          icon('video', BootstrapIcons.camera_video, l10n.chatVideo,
              _draft.isPoll ? null : () => unawaited(_draft.addVideo(l10n))),
        ],
      ),
    );
  }

  /// What is still missing, then Spoilers and Post.
  Widget _footer() {
    final l10n = context.l10n;
    final missing = _draft.dirty ? _draft.gap?.say(l10n) : null;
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
            if (_draft.left <= 60)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text(
                  '$_draft.left',
                  style: HomeLook.text(15,
                      weight: FontWeight.w500,
                      color: _draft.left < 0
                          ? Theme.of(context).colorScheme.error
                          : HomeLook.muted),
                ),
              ),
            Flexible(
              child: SpoilersSwitch(
                key: const ValueKey('calm-composer-spoiler'),
                on: _draft.spoiler,
                onChanged:
                    _draft.posting ? null : (value) => _draft.spoiler = value,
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
      text: _draft.posting ? l10n.homeComposerPosting : l10n.homePost,
      tone: CalmPillTone.ink,
      height: 46,
      onTap: _draft.ready && !_draft.posting ? () => unawaited(_post()) : null,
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
          _draft.touched();
        },
      ),
    );
  }

  List<Widget> _pollFields() {
    final l10n = context.l10n;
    return [
      const SizedBox(height: 12),
      for (final (i, option) in _draft.choices.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _field(
            key: ValueKey('calm-composer-option-$i'),
            controller: option,
            label: l10n.homeComposerChoice(i + 1),
            hint: l10n.homeComposerChoice(i + 1),
            style: HomeLook.text(17, color: HomeLook.ink),
            maxLength: TopicDraft.choiceLimit,
            lined: true,
          ),
        ),
      if (_draft.choices.length < TopicDraft.maxChoices)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Transform.translate(
            offset: Offset(
                Directionality.of(context) == TextDirection.rtl ? 14 : -14, 0),
            child: CalmPill(
              icon: BootstrapIcons.plus,
              text: l10n.homeComposerAddChoice,
              onTap: _draft.addChoice,
            ),
          ),
        ),
    ];
  }

  List<Widget> _sceneFields() {
    final l10n = context.l10n;
    final style = HomeLook.text(17, color: HomeLook.ink);
    return [
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: _field(
              key: const ValueKey('calm-composer-scene'),
              controller: _draft.scene,
              label: l10n.composerSceneName,
              hint: l10n.composerSceneName,
              style: style,
              maxLength: TopicDraft.sceneLimit,
              lined: true,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _field(
              key: const ValueKey('calm-composer-timecode'),
              controller: _draft.timecode,
              label: l10n.createSceneTimecodeLabel,
              hint: l10n.createSceneTimecodeLabel,
              style: style,
              maxLength: TopicDraft.timecodeLimit,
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
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink)),
              if (detail.isNotEmpty)
                Text(detail, style: HomeLook.text(15, color: HomeLook.muted)),
            ],
          ),
        ),
        CalmPill(
          key: const ValueKey('calm-composer-remove-subject'),
          icon: BootstrapIcons.x_lg,
          label: l10n.composerRemoveSubject,
          tooltip: l10n.composerRemoveSubject,
          onTap: () => _draft.subject = null,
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
              style: HomeLook.text(15,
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
                                weight: FontWeight.w500, color: HomeLook.ink),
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
