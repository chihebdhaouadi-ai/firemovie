import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/ios_motion.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/glass_segments.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../../core/widgets/page_art.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../film_reviews/presentation/reaction_labels.dart';
import '../../../../film_reviews/presentation/widgets/topic_video.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart' show Film;
import '../take_summary_card.dart' show absoluteApiUrl;
import 'calm_controls.dart';
import 'calm_posts.dart' show topicIcon;
import 'compose_line.dart' show WriterFace;
import 'composer_parts.dart';
import 'cover_slot.dart';
import 'subject_picker.dart';
import 'subject_search.dart' show personJob;
import 'topic_draft.dart';

/// The form for a topic in the glass look. It has the shape of the post it
/// becomes: the words on one side and the cover on the other, under the colours
/// of the film.
///
/// Post is never dead: pressed too early, it leads to what is still missing.
class TopicForm extends StatefulWidget {
  const TopicForm({
    super.key,
    required this.draft,
    required this.finder,
    required this.titleFocus,
    required this.onPost,
    required this.onClose,
    this.watched,
    this.name,
    this.avatarUrl,
    this.page = false,
  });

  final TopicDraft draft;
  final FindRepository finder;
  final FocusNode titleFocus;
  final VoidCallback onPost;
  final VoidCallback onClose;

  /// The films the writer watched, as they are known when asked.
  final List<Film> Function()? watched;

  /// Who writes; nobody for guests.
  final String? name;
  final String? avatarUrl;

  /// Fills a phone's screen, its foot over the keyboard. Otherwise a card in
  /// the page.
  final bool page;

  @override
  State<TopicForm> createState() => TopicFormState();
}

class TopicFormState extends State<TopicForm> {
  final _bodyFocus = FocusNode();
  final _sceneFocus = FocusNode();
  final _choiceFocus = [
    for (var i = 0; i < TopicDraft.maxChoices; i++) FocusNode(),
  ];

  final _mediaKey = GlobalKey();

  /// What was missing when Post was pressed; said until it is there.
  TopicGap? _asked;
  int _asks = 0;

  TopicDraft get _draft => widget.draft;

  @override
  void dispose() {
    _bodyFocus.dispose();
    _sceneFocus.dispose();
    for (final focus in _choiceFocus) {
      focus.dispose();
    }
    super.dispose();
  }

  Future<void> _choose() async {
    final picked = await pickSubject(
      context,
      finder: widget.finder,
      filmsOnly: _draft.isScene,
      watched: widget.watched?.call() ?? const [],
    );
    if (picked == null || !mounted) return;
    unawaited(HapticFeedback.lightImpact());
    _draft.subject = picked;
    // On with the words.
    (_draft.title.text.trim().isEmpty ? widget.titleFocus : _bodyFocus)
        .requestFocus();
  }

  /// A photo or a video with the words, brought into sight.
  Future<void> _add(Future<void> Function(AppLocalizations l10n) pick) async {
    await pick(context.l10n);
    if (!mounted || (_draft.photoBytes == null && _draft.video == null)) return;
    if (widget.page) {
      // It lands under the words, where the keyboard is.
      FocusManager.instance.primaryFocus?.unfocus();
      await Future<void>.delayed(motionDuration(context, IosMotion.release));
    }
    final added = _mediaKey.currentContext;
    if (!mounted || added == null || !added.mounted) return;
    await Scrollable.ensureVisible(
      added,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      duration: motionDuration(added, IosMotion.release),
      curve: IosMotion.smooth,
    );
  }

  /// Posts, or goes to what is missing.
  void post() {
    if (_draft.posting) return;
    final gap = _draft.gap;
    if (gap == null) return widget.onPost();
    setState(() {
      _asked = gap;
      _asks++;
    });
    switch (gap) {
      case TopicGap.title:
        widget.titleFocus.requestFocus();
      case TopicGap.details:
        _bodyFocus.requestFocus();
      case TopicGap.film || TopicGap.subject:
        unawaited(_choose());
      case TopicGap.scene:
        _sceneFocus.requestFocus();
      case TopicGap.choices:
        final empty =
            _draft.choices.indexWhere((choice) => choice.text.trim().isEmpty);
        _choiceFocus[empty < 0 ? 0 : empty].requestFocus();
      case TopicGap.video:
        break;
    }
  }

  /// The picture whose colours lie behind the form.
  String? get _art => switch (_draft.subject) {
        FilmSuggestion(:final film) => film.posterUrl,
        PersonSuggestion(:final person) => absoluteApiUrl(person.photoUrl),
        null => null,
      };

  @override
  Widget build(BuildContext context) => widget.page ? _page() : _card();

  // --- The two frames ------------------------------------------------------

  Widget _card() {
    final corners = BorderRadius.circular(28);
    return Container(
      key: const ValueKey('calm-composer'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: HomeLook.card, borderRadius: corners),
      foregroundDecoration: BoxDecoration(
        borderRadius: corners,
        border: Border.all(color: HomeLook.line),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 360,
            child: PageArt(url: _art, ground: HomeLook.card),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth >= 560;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _bar(),
                  // The line that was pressed grows into the form.
                  IosOpening(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 14),
                        _kinds(wide: wide),
                        const SizedBox(height: 22),
                        _written(wide: wide),
                        const SizedBox(height: 18),
                        _foot(wide: wide),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _page() {
    Widget column(Widget child) => Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: child,
          ),
        );
    return Scaffold(
      key: const ValueKey('calm-composer'),
      backgroundColor: HomeLook.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 460,
            child: PageArt(url: _art),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                  child: column(_bar()),
                ),
                Expanded(
                  child: EdgeFade(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        // A tap on the empty page under the words goes on
                        // with them.
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          excludeFromSemantics: true,
                          onTap: _bodyFocus.requestFocus,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 36),
                            child: column(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _kinds(wide: false),
                                  const SizedBox(height: 20),
                                  _written(wide: false),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                  child: column(_foot(wide: false)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar() => FormBar(
        title: context.l10n.composerPageTitle,
        closeKey: const ValueKey('calm-composer-cancel'),
        onClose: _draft.posting ? null : widget.onClose,
      );

  // --- What it is ----------------------------------------------------------

  String _aboutKind(AppLocalizations l10n) => switch (_draft.kind) {
        TakeTag.question => l10n.composerHelpQuestion,
        TakeTag.poll => l10n.composerHelpPoll,
        TakeTag.scene => l10n.composerHelpScene,
        _ => l10n.composerHelpDiscussion,
      };

  Widget _kinds({required bool wide}) {
    final l10n = context.l10n;
    // Another kind leaves the cursor in the words.
    final kinds = TextFieldTapRegion(
        child: GlassSegments<TakeTag>(
      fitted: true,
      fill: !wide,
      onArt: _art != null,
      values: TopicDraft.kinds,
      selected: _draft.kind,
      label: (kind) => topicTagLabel(l10n, kind),
      iconOf: wide ? topicIcon : null,
      keyOf: (kind) => 'calm-composer-kind-${kind.apiValue}',
      onSelected: (kind) {
        HapticFeedback.selectionClick();
        _draft.kind = kind;
      },
    ));
    final about = AnimatedSwitcher(
      duration: motionDuration(context, HomeLook.open),
      layoutBuilder: (now, before) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...before, if (now != null) now],
      ),
      child: Text(
        _aboutKind(l10n),
        key: ValueKey(_draft.kind),
        style: HomeLook.text(13,
            // Small grey words are lost on the colours of a film.
            color: _art == null ? HomeLook.muted : HomeLook.body,
            height: 1.35),
      ),
    );
    if (wide) {
      return Row(
        children: [
          kinds,
          const SizedBox(width: 16),
          Expanded(child: about),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kinds,
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 9, 6, 0),
          child: about,
        ),
      ],
    );
  }

  // --- The post itself -----------------------------------------------------

  Widget _written({required bool wide}) {
    final face = ExcludeSemantics(
      child: WriterFace(
          name: widget.name, url: widget.avatarUrl, size: wide ? 40 : 32),
    );
    final cover = IosShake(
      count: _asked == TopicGap.subject || _asked == TopicGap.film ? _asks : 0,
      child: CoverSlot(
        subject: _draft.subject,
        width: wide ? 132 : 96,
        filmsOnly: _draft.isScene,
        optional: _draft.isPoll || _draft.video != null,
        onChoose: _draft.posting ? null : () => unawaited(_choose()),
        onRemove: _draft.posting ? null : () => _draft.subject = null,
      ),
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          face,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _about(),
                _title(),
                const SizedBox(height: 10),
                _body(minLines: 4, maxLines: 16),
                ..._parts(),
              ],
            ),
          ),
          const SizedBox(width: 24),
          cover,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      face,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.ink),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _about(),
                  _title(),
                ],
              ),
            ),
            const SizedBox(width: 18),
            cover,
          ],
        ),
        const SizedBox(height: 16),
        // The whole page scrolls, so the words never do so inside it.
        _body(minLines: 3),
        ..._parts(),
      ],
    );
  }

  /// The film or person by name, over the title as in the feed.
  Widget _about() {
    final subject = _draft.subject;
    final detail = switch (subject) {
      FilmSuggestion(:final film) => film.year?.toString() ?? '',
      PersonSuggestion(:final person) => personJob(context.l10n, person),
      null => '',
    };
    return IosGrow(
      child: subject == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              key: const ValueKey('calm-composer-subject'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Text.rich(
                TextSpan(
                  text: subject.name,
                  children: [
                    if (detail.isNotEmpty)
                      TextSpan(
                        text: '  $detail',
                        style: const TextStyle(fontWeight: FontWeight.w400),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(13, weight: FontWeight.w500),
              ),
            ),
    );
  }

  Widget _shaken(TopicGap gap, Widget child) =>
      IosShake(count: _asked == gap ? _asks : 0, child: child);

  Widget _title() {
    final l10n = context.l10n;
    // Told apart from the text by its size alone, not by weight.
    final style =
        HomeLook.text(24, color: HomeLook.ink, height: 1.3, tracking: -.02);
    final asks = _draft.isPoll || _draft.kind == TakeTag.question;
    return _shaken(
      TopicGap.title,
      Semantics(
        label: l10n.composerTitle,
        child: TextField(
          key: const ValueKey('calm-composer-title'),
          controller: _draft.title,
          focusNode: widget.titleFocus,
          readOnly: _draft.posting,
          style: style,
          minLines: 1,
          maxLines: 4,
          maxLength: TopicDraft.titleLimit,
          // One headline: Enter goes on to the words under it.
          inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          cursorColor: HomeLook.accent,
          decoration: bareField(
              asks ? l10n.homeComposerPollHint : l10n.composerTitle, style),
          onChanged: (_) => _draft.touched(),
          // Straight there: by way of the cover, the keyboard would close for a
          // moment and lose what is typed meanwhile.
          onEditingComplete: _bodyFocus.requestFocus,
        ),
      ),
    );
  }

  Widget _body({required int minLines, int? maxLines}) {
    final l10n = context.l10n;
    final style = HomeLook.text(17, color: HomeLook.ink, height: 1.5);
    final thinks = _draft.kind == TakeTag.discussion || _draft.isScene;
    return _shaken(
      TopicGap.details,
      Semantics(
        label: l10n.composerDetails,
        child: TextField(
          key: const ValueKey('calm-composer-body'),
          controller: _draft.body,
          focusNode: _bodyFocus,
          readOnly: _draft.posting,
          style: style,
          minLines: minLines,
          maxLines: maxLines,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          cursorColor: HomeLook.accent,
          decoration: bareField(
              thinks ? l10n.composerThink : l10n.composerDetails, style),
          onChanged: (_) => _draft.touched(),
        ),
      ),
    );
  }

  // --- What comes with it --------------------------------------------------

  List<Widget> _parts() {
    final l10n = context.l10n;
    final photo = _draft.photoBytes;
    final video = _draft.video;
    final error = _draft.error;
    return [
      IosGrow(
        child: switch (_draft.kind) {
          TakeTag.poll => _choices(),
          TakeTag.scene => _scene(),
          _ => const SizedBox(width: double.infinity),
        },
      ),
      if (video != null)
        KeyedSubtree(
            key: _mediaKey,
            child: _Attached(
              key: ValueKey('calm-composer-video-${video.path}'),
              removeKey: const ValueKey('calm-composer-remove-video'),
              label: l10n.composerRemoveVideo,
              onRemove: _draft.posting ? null : _draft.removeVideo,
              child: TopicVideo(
                url: TopicDraft.playable(video.path),
                maxHeight: 380,
                onReady: (_) => _draft.videoPlays(),
                onFailed: () => _draft.videoFails(l10n),
              ),
            )),
      if (photo != null)
        KeyedSubtree(
            key: _mediaKey,
            child: _Attached(
              removeKey: const ValueKey('calm-composer-remove-photo'),
              label: l10n.composerRemovePhoto,
              onRemove: _draft.posting ? null : _draft.removePhoto,
              // As the post will show it.
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.memory(photo,
                    fit: BoxFit.cover, gaplessPlayback: true),
              ),
            )),
      if (_draft.posting && video != null)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: FormGround(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    color: HomeLook.accent,
                    backgroundColor: HomeLook.fill,
                  ),
                ),
                const SizedBox(height: 10),
                Text(l10n.composerVideoUploading,
                    style: HomeLook.text(13, height: 1.35)),
              ],
            ),
          ),
        ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: FormProblem(
            error,
            key: const ValueKey('calm-composer-error'),
          ),
        ),
    ];
  }

  /// The answers as the post will show them, each a field.
  Widget _choices() {
    final l10n = context.l10n;
    final style = HomeLook.text(17, color: HomeLook.ink, height: 1.35);
    final count = _draft.choices.length;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: _shaken(
        TopicGap.choices,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, choice) in _draft.choices.indexed)
              Padding(
                key: ObjectKey(choice),
                padding: const EdgeInsets.only(bottom: 8),
                child: FormGround(
                  radius: 14,
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          label: l10n.homeComposerChoice(index + 1),
                          child: TextField(
                            key: ValueKey('calm-composer-option-$index'),
                            controller: choice,
                            focusNode: _choiceFocus[index],
                            readOnly: _draft.posting,
                            style: style,
                            maxLength: TopicDraft.choiceLimit,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            cursorColor: HomeLook.accent,
                            decoration: bareField(
                                l10n.homeComposerChoice(index + 1), style),
                            onChanged: (_) => _draft.touched(),
                            onEditingComplete: () => _nextChoice(index),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        height: 48,
                        child: count <= TopicDraft.minChoices || _draft.posting
                            ? null
                            : CalmTap(
                                key: ValueKey(
                                    'calm-composer-remove-option-$index'),
                                onTap: () => _draft.removeChoice(index),
                                radius: 22,
                                label: l10n.composerRemoveChoice(index + 1),
                                tooltip: l10n.composerRemoveChoice(index + 1),
                                builder: (context, hovered) => Icon(
                                  CupertinoIcons.minus_circle,
                                  size: 20,
                                  color:
                                      hovered ? HomeLook.ink : HomeLook.muted,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            if (count < TopicDraft.maxChoices)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CalmTap(
                  key: const ValueKey('calm-composer-add-option'),
                  onTap: _draft.posting ? null : _addChoice,
                  radius: 14,
                  builder: (context, hovered) => SizedBox(
                    height: 44,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CupertinoIcons.plus,
                              size: 17, color: HomeLook.accent),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              l10n.homeComposerAddChoice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeLook.text(15,
                                  weight: FontWeight.w500,
                                  color:
                                      hovered ? HomeLook.ink : HomeLook.accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _addChoice() {
    final next = _draft.choices.length;
    _draft.addChoice();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _choiceFocus[next].requestFocus();
    });
  }

  /// Enter goes from one answer to the next, and makes room for one more.
  void _nextChoice(int index) {
    if (index + 1 < _draft.choices.length) {
      _choiceFocus[index + 1].requestFocus();
    } else if (_draft.choices.length < TopicDraft.maxChoices &&
        _draft.choices[index].text.trim().isNotEmpty) {
      _addChoice();
    }
  }

  Widget _scene() {
    final l10n = context.l10n;
    final style = HomeLook.text(17, color: HomeLook.ink, height: 1.35);
    Widget field({
      required String key,
      required IconData icon,
      required TextEditingController controller,
      required String hint,
      required int limit,
      FocusNode? focus,
    }) =>
        FormGround(
          radius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, size: 18, color: HomeLook.accent),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Semantics(
                    label: hint,
                    child: TextField(
                      key: ValueKey(key),
                      controller: controller,
                      focusNode: focus,
                      readOnly: _draft.posting,
                      style: style,
                      maxLength: limit,
                      cursorColor: HomeLook.accent,
                      decoration: bareField(hint, style, hintLines: 1),
                      onChanged: (_) => _draft.touched(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    final name = _shaken(
      TopicGap.scene,
      field(
        key: 'calm-composer-scene',
        icon: CupertinoIcons.film,
        controller: _draft.scene,
        hint: l10n.composerSceneName,
        limit: TopicDraft.sceneLimit,
        focus: _sceneFocus,
      ),
    );
    final when = field(
      key: 'calm-composer-timecode',
      icon: CupertinoIcons.clock,
      controller: _draft.timecode,
      hint: l10n.createSceneTimecodeLabel,
      limit: TopicDraft.timecodeLimit,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 440
            ? Row(
                children: [
                  Expanded(flex: 3, child: name),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: when),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [name, const SizedBox(height: 8), when],
              ),
      ),
    );
  }

  // --- The foot ------------------------------------------------------------

  /// What is said beside Post: what it waits for, or how much room is left.
  (String, bool)? _aside(AppLocalizations l10n) {
    if (_draft.left <= roomWarning) {
      return ('${_draft.left}', _draft.left < 0);
    }
    final gap = _draft.gap;
    return gap != null && gap == _asked ? (gap.say(l10n), false) : null;
  }

  Widget _foot({required bool wide}) {
    final l10n = context.l10n;
    final busy = _draft.posting;
    final aside = _aside(l10n);
    final said = aside == null
        ? null
        : Semantics(
            liveRegion: true,
            child: IosAppear(
              key: ValueKey('$_asks ${aside.$2}'),
              rise: 6,
              child: Text(
                aside.$1,
                key: const ValueKey('calm-composer-missing'),
                textAlign: TextAlign.end,
                style: HomeLook.text(wide ? 15 : 13,
                    color: aside.$2 ? HomeLook.danger : HomeLook.ink,
                    height: 1.3),
              ),
            ),
          );
    // It belongs to the words: the keyboard stays where it is.
    return TextFieldTapRegion(
        child: LayoutBuilder(builder: (context, constraints) {
      final tools = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FormButton(
            key: const ValueKey('calm-composer-photo'),
            icon: BootstrapIcons.image,
            label: l10n.createSubjectPhotoShort,
            onTap: busy || _draft.isPoll
                ? null
                : () => unawaited(_add(_draft.addPhoto)),
          ),
          FormButton(
            key: const ValueKey('calm-composer-video'),
            icon: BootstrapIcons.camera_video,
            label: l10n.chatVideo,
            onTap: busy || _draft.isPoll
                ? null
                : () => unawaited(_add(_draft.addVideo)),
          ),
          // As far apart as the circles are.
          const SizedBox(width: 3),
          SpoilersChip(
            key: const ValueKey('calm-composer-spoiler'),
            on: _draft.spoiler,
            named: constraints.maxWidth >= 340,
            onChanged: busy ? null : (on) => _draft.spoiler = on,
          ),
        ],
      );
      final send = AnimatedOpacity(
        duration: calmMotion(HomeLook.hover),
        // Quiet until everything is there, but it always answers.
        opacity: _draft.ready || busy ? 1 : .45,
        child: CalmPill(
          key: const ValueKey('calm-composer-post'),
          text: busy ? l10n.homeComposerPosting : l10n.homePost,
          tone: CalmPillTone.ink,
          onTap: busy || _draft.left < 0 ? null : post,
        ),
      );
      if (wide) {
        return Row(
          children: [
            FormEdge(child: tools),
            const SizedBox(width: 16),
            Expanded(child: said ?? const SizedBox.shrink()),
            const SizedBox(width: 16),
            send,
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (said != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: said,
            ),
          Row(
            children: [
              // As the app's own bar: the tools in one glass capsule, what
              // they are for beside it.
              GlassSurface(
                radius: 26,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 7, 4),
                  child: tools,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  // A long word on a narrow phone: smaller, not cut off.
                  child: FittedBox(fit: BoxFit.scaleDown, child: send),
                ),
              ),
            ],
          ),
        ],
      );
    }));
  }
}

/// A photo or a video that comes with the words, with a way to take it out.
class _Attached extends StatelessWidget {
  const _Attached({
    super.key,
    required this.child,
    required this.removeKey,
    required this.label,
    required this.onRemove,
  });

  final Widget child;
  final Key removeKey;
  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: IosAppear(
          rise: 10,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Stack(
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(18), child: child),
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: CalmTap(
                      key: removeKey,
                      onTap: onRemove,
                      radius: 22,
                      label: label,
                      tooltip: label,
                      builder: (context, hovered) => SizedBox.square(
                        dimension: 44,
                        child: Center(
                            child: CloseMark(hovered: hovered, size: 30)),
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
