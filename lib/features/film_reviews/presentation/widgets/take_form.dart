import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/glass_alert.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/page_art.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/data/home_models.dart' show Film;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/compose_line.dart' show WriterFace;
import '../../../home/views/widgets/calm/composer_parts.dart';
import '../../../home/views/widgets/film_tile.dart';
import '../../domain/film_reaction.dart';
import '../../domain/movie_review_summary.dart';
import '../../domain/take.dart' show maxWords;
import 'feeling_capsules.dart';

/// Longest title of a topic.
const maxTopicTitleLength = 120;

/// Sends what was written. Null once it is saved; otherwise what to tell the
/// writer, whose words stay.
typedef SendTake = Future<String?> Function(String body,
    {required bool spoiler});

/// Of a window over the page.
const _corner = 30.0;

/// Opens a [TakeForm] in a window over the page; on phones it comes up from the
/// bottom, over the keyboard.
Future<T?> showTakeForm<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) =>
    showAppSheet<T>(
      context: context,
      backgroundColor: HomeLook.sheet,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_corner)),
      ),
      builder: builder,
    );

/// Writing a take: the words, how the film felt, and at the foot whether they
/// give something away and the button. Drawn as the form for a post is
/// (`TopicForm`): its parts lie on grounds of their own, a window over the page
/// has the colours of the film, and its button leads to what is still missing.
/// On Android thin lines part it, and the button waits.
///
/// In a page it rests as one line, the field itself, and opens around it where
/// it stands. With a [title] it fills a window over the page instead. Escape
/// closes, Ctrl or Cmd with Enter sends.
class TakeForm extends StatefulWidget {
  const TakeForm({
    super.key,
    required this.label,
    required this.hint,
    required this.submit,
    required this.onSend,
    this.name,
    this.avatarUrl,
    this.title,
    this.film,
    this.body = '',
    this.spoiler = false,
    this.maxLength = maxWords,
    this.feelings = const [],
    this.onFeeling,
    this.note,
    this.onClose,
    this.subject,
    this.canSpoil = true,
    this.wordsNeeded = true,
  });

  /// The field's name for screen readers.
  final String label;
  final String hint;

  /// What the button says: Post, Save.
  final String submit;
  final SendTake onSend;

  /// Who writes.
  final String? name;
  final String? avatarUrl;

  /// Over the form in a window of its own. Without one it is part of a page.
  final String? title;

  /// What it is about; shown where the page under it cannot say so.
  final Film? film;

  /// What is being changed, for a take that is there already.
  final String body;
  final bool spoiler;
  final int maxLength;

  /// The writer's feelings about the film, saved or not.
  final List<FilmReaction> feelings;

  /// Adds or removes one of them. Null where they are not asked for.
  final ValueChanged<FilmReaction>? onFeeling;

  /// Beside the button, such as how long the words can still be changed.
  final String? note;

  /// Closes the window.
  final VoidCallback? onClose;

  /// A topic's title, in a field over the words; whoever opens the window
  /// reads it back. Null where there is none to write.
  final TextEditingController? subject;

  /// Whether the words can be marked as giving something away.
  final bool canSpoil;

  /// Off where a photo says enough without words.
  final bool wordsNeeded;

  @override
  State<TakeForm> createState() => TakeFormState();
}

class TakeFormState extends State<TakeForm> {
  late final _words = TextEditingController(text: widget.body);
  final _focus = FocusNode();

  /// In a page: more than its one line is showing.
  late bool _open = _inWindow;
  late bool _spoiler = widget.spoiler;
  late List<FilmReaction> _feelings = [...widget.feelings];

  /// All the feelings are out to choose from, not only the chosen ones.
  late bool _choosing = widget.feelings.isEmpty;

  /// A fourth was tapped.
  bool _noRoom = false;

  /// The button was pressed before everything was there, so many times.
  int _asked = 0;
  bool _sending = false;
  bool _hovered = false;
  String? _error;

  bool get _inWindow => widget.title != null;
  bool get _asks => widget.onFeeling != null;
  String get _text => _words.text.trim();
  int get _left => widget.maxLength - _text.length;

  late final String _subjectWas = _subject;
  String get _subject => widget.subject?.text.trim() ?? '';

  /// Other words than it opened with.
  bool get _rewritten => _text != widget.body.trim() || _subject != _subjectWas;

  bool get _changed => _rewritten || _spoiler != widget.spoiler;

  bool get _wordless => _text.isEmpty && widget.wordsNeeded;
  bool get _feelingless => _asks && _feelings.isEmpty;

  bool get _ready => !_wordless && !_feelingless && _left >= 0 && _changed;

  @override
  void initState() {
    super.initState();
    _subjectWas; // Read before anything is typed.
    _focus.addListener(_onFocus);
    if (_inWindow) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(TakeForm old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.feelings, widget.feelings)) {
      _feelings = [...widget.feelings];
      // Known only now, or chosen elsewhere on the page.
      if (!_open) _choosing = _feelings.isEmpty;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _words.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus && !_open) setState(() => _open = true);
  }

  void _chooseFeelings() {
    setState(() => _choosing = true);
    _revealSoon();
  }

  /// Once the form has the size it is getting.
  void _revealSoon() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());

  /// The bar over the page, and some air under it.
  static const _barAndAir = 110.0;

  /// Moves the page until all of the open form is in sight, its button too. On
  /// a phone held sideways it is higher than the page: then from its first line
  /// down.
  void _reveal() {
    if (!mounted || !_open || _inWindow) return;
    final box = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (box == null || position == null) return;
    final page = RenderAbstractViewport.of(box);
    final to = math.min(
      page.getOffsetToReveal(box, 1).offset + 16,
      page.getOffsetToReveal(box, 0).offset - _barAndAir,
    );
    if (to <= position.pixels) return;
    unawaited(position.moveTo(
      math.min(to, position.maxScrollExtent),
      duration: motionDuration(context, IosMotion.move),
      curve: IosMotion.smooth,
    ));
  }

  /// Opens it with the cursor in the field, from elsewhere on the page.
  void write() => _focus.requestFocus();

  /// Back to one line.
  void _rest() {
    _focus.unfocus();
    setState(() {
      _open = false;
      _words.clear();
      _seen = '';
      _spoiler = widget.spoiler;
      _choosing = _feelings.isEmpty;
      _noRoom = false;
      _error = null;
    });
  }

  void _toggle(FilmReaction feeling) {
    final chosen = _feelings.contains(feeling);
    if (!chosen && _feelings.length >= MovieReviewSummary.maxFeelings) {
      setState(() => _noRoom = true);
      return;
    }
    setState(() {
      _noRoom = false;
      _error = null;
      _feelings = chosen
          ? [..._feelings.where((other) => other != feeling)]
          : [..._feelings, feeling];
      if (_feelings.isEmpty) _choosing = true;
    });
    widget.onFeeling!(feeling);
  }

  /// The words as they were last looked at.
  late String _seen = widget.body;

  /// Going on with the words, the feelings are chosen.
  void _onWords() => setState(() {
        _error = null;
        if (_feelings.isNotEmpty) _choosing = false;
      });

  /// A keyboard also reports that it settled on a word, as when a feeling is
  /// tapped: with the same words, the writer is still choosing.
  void _onChanged(String words) {
    if (words == _seen) return;
    _seen = words;
    _onWords();
  }

  Future<void> _close() async {
    if (_sending) return;
    if (_rewritten && _text.isNotEmpty) {
      final l10n = context.l10n;
      final edits = widget.body.isNotEmpty;
      final discard = await askFirst(
        context,
        title: edits ? l10n.listDiscardEditTitle : l10n.takeDiscardTitle,
        body: edits ? l10n.editDiscardBody : l10n.createDiscardBody,
        yes: l10n.createDiscard,
        no: l10n.createKeepEditing,
        yesKey: const ValueKey('take-discard'),
      );
      if (!discard || !mounted) return;
    }
    _inWindow ? widget.onClose?.call() : _rest();
  }

  Future<void> _send() async {
    if (_sending) return;
    if (!_ready) return _lead();
    setState(() {
      _sending = true;
      _error = null;
    });
    final problem = await widget.onSend(_text, spoiler: _spoiler);
    if (!mounted) return;
    _sending = false;
    if (problem == null && !_inWindow) return _rest();
    setState(() => _error = problem);
  }

  /// Goes to what is missing.
  void _lead() {
    if (!isGlassLook(context) || !_changed) return;
    setState(() => _asked++);
    if (_wordless) {
      _focus.requestFocus();
    } else if (_feelingless) {
      _chooseFeelings();
    }
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              unawaited(_close()),
          const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
              unawaited(_send()),
          const SingleActivator(LogicalKeyboardKey.enter, meta: true): () =>
              unawaited(_send()),
        },
        // Choosing a feeling keeps the cursor in the words.
        child: TextFieldTapRegion(
            child: _inWindow ? _window(context) : _inPage(context)),
      );

  /// One line until the field is used, then a card around it.
  Widget _inPage(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    final side = wide ? 24.0 : 16.0;
    return TapRegion(
      onTapOutside: (_) {
        if (_open && _text.isEmpty && !_sending) _rest();
      },
      child: MouseRegion(
        cursor: _open ? MouseCursor.defer : SystemMouseCursors.text,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _open ? null : write,
          child: AnimatedContainer(
            key: const ValueKey('take-form'),
            duration: motionDuration(context, IosMotion.release),
            curve: IosMotion.smooth,
            constraints: BoxConstraints(minHeight: wide ? 58 : 50),
            padding: _open
                ? EdgeInsetsDirectional.fromSTEB(side, wide ? 20 : 16, side, 16)
                : EdgeInsetsDirectional.fromSTEB(
                    wide ? 9 : 7, 5, wide ? 22 : 16, 5),
            decoration: BoxDecoration(
              color: _open
                  ? HomeLook.card
                  : _hovered
                      ? HomeLook.fillHover
                      : HomeLook.fill,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                  color: _open
                      ? HomeLook.line
                      : HomeLook.line.withValues(alpha: 0)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: _open
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    _face(wide ? 40 : 34),
                    SizedBox(width: wide ? 14 : 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_open && widget.name != null) _who(),
                          // The same field in both, so a tap on the line
                          // already writes.
                          KeyedSubtree(
                              key: const ValueKey('field'), child: _field()),
                        ],
                      ),
                    ),
                    if (!_open) ...[
                      const SizedBox(width: 12),
                      Icon(platformIcon(context, BootstrapIcons.pencil_square),
                          size: 21, color: HomeLook.accent),
                    ],
                  ],
                ),
                IosUnfold(
                  open: _open,
                  duration: motionDuration(context, IosMotion.release),
                  onEnd: _revealSoon,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ..._parts(),
                      if (isGlassLook(context))
                        const SizedBox(height: 14)
                      else
                        const ComposerLine(above: 14, below: 10),
                      _footer(cancel: true),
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

  Widget _window(BuildContext context) =>
      isGlassLook(context) ? _glassWindow(context) : _plainWindow(context);

  Widget _plainWindow(BuildContext context) {
    final film = widget.film;
    final poster = film?.posterUrl;
    return PopScope(
      canPop: _text.isEmpty || !_rewritten,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close());
      },
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Column(
            key: const ValueKey('take-form'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                child: _bar(),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _face(44),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.name != null) _who(),
                                if (film?.title case final title?
                                    when title.isNotEmpty)
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: HomeLook.text(13,
                                        color: HomeLook.muted, height: 1.4),
                                  ),
                                const SizedBox(height: 14),
                                if (widget.subject case final subject?) ...[
                                  _subjectField(subject),
                                  const SizedBox(height: 10),
                                ],
                                _field(),
                              ],
                            ),
                          ),
                          if (film != null &&
                              poster != null &&
                              poster.isNotEmpty) ...[
                            const SizedBox(width: 16),
                            ExcludeSemantics(
                              child:
                                  FilmPoster(film: film, width: 64, radius: 10),
                            ),
                          ],
                        ],
                      ),
                      ..._parts(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ComposerLine(above: 14, below: 10),
                    _footer(cancel: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The window in the colours of the film, its cover beside the words.
  Widget _glassWindow(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    final side = wide ? 24.0 : 16.0;
    final film = widget.film;
    final poster = switch (film?.posterUrl) {
      final url? when url.isNotEmpty => url,
      _ => null,
    };
    // Over the panel's own air at the top, for the colours to start there.
    final over = wide ? 12.0 : 0.0;
    return PopScope(
      canPop: _text.isEmpty || !_rewritten,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close());
      },
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ClipRRect(
          clipper: _TopCorners(over),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -over,
                left: 0,
                right: 0,
                height: 320,
                child: PageArt(url: poster, ground: HomeLook.sheet),
              ),
              SafeArea(
                top: false,
                child: Column(
                  key: const ValueKey('take-form'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.fromLTRB(side, wide ? 4 : 12, side, 0),
                      child: FormBar(
                        title: widget.title!,
                        closeKey: const ValueKey('take-cancel'),
                        onClose: _sending ? null : () => unawaited(_close()),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(side, 18, side, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _writer(film),
                                      const SizedBox(height: 16),
                                      if (widget.subject
                                          case final subject?) ...[
                                        _subjectField(subject),
                                        const SizedBox(height: 10),
                                      ],
                                      _field(),
                                    ],
                                  ),
                                ),
                                if (film != null && poster != null) ...[
                                  const SizedBox(width: 18),
                                  ExcludeSemantics(
                                    child: FilmPoster(
                                        film: film,
                                        width: 84,
                                        height: 126,
                                        radius: 12),
                                  ),
                                ],
                              ],
                            ),
                            ..._parts(),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding:
                          EdgeInsets.fromLTRB(side, 14, side, wide ? 18 : 12),
                      child: _footer(cancel: false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Who writes, and about which film.
  Widget _writer(Film? film) => Row(
        children: [
          _face(36),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.name != null) _who(),
                if (film?.title case final title? when title.isNotEmpty)
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(13, height: 1.35),
                  ),
              ],
            ),
          ),
        ],
      );

  /// Cancel, and what this is in the middle.
  Widget _bar() => Row(
        children: [
          Expanded(
            child: Align(
                alignment: AlignmentDirectional.centerStart, child: _cancel()),
          ),
          Semantics(
            header: true,
            child: Text(
              widget.title!,
              style: HomeLook.text(17,
                  weight: FontWeight.w600, color: HomeLook.ink),
            ),
          ),
          const Spacer(),
        ],
      );

  Widget _cancel() => CalmTap(
        key: const ValueKey('take-cancel'),
        onTap: _sending ? null : () => unawaited(_close()),
        radius: 8,
        builder: (context, hovered) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              context.l10n.homeComposerCancel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(_inWindow ? 17 : 15,
                  color: hovered ? HomeLook.accent : HomeLook.ink),
            ),
          ),
        ),
      );

  Widget _face(double size) => ExcludeSemantics(
      child: WriterFace(name: widget.name, url: widget.avatarUrl, size: size));

  Widget _who() => Text(
        widget.name ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: HomeLook.text(15,
            weight: FontWeight.w500, color: HomeLook.ink, height: 1.3),
      );

  Widget _field() {
    final style = _open
        ? HomeLook.text(18, color: HomeLook.ink, height: 1.5)
        : HomeLook.text(16, color: HomeLook.ink, height: 1.35);
    return Semantics(
      label: widget.label,
      child: TextField(
        key: const ValueKey('take-field'),
        controller: _words,
        focusNode: _focus,
        readOnly: _sending,
        // Over the keyboard with what stands under the words, not without.
        scrollPadding: EdgeInsets.fromLTRB(20, _barAndAir, 20,
            !_open || _inWindow ? 20 : (_choosing ? 300 : 222)),
        minLines: _open ? 3 : 1,
        maxLines: 12,
        maxLength: widget.maxLength,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        cursorColor: HomeLook.accent,
        style: style,
        onTap: _onWords,
        onChanged: _onChanged,
        decoration: bareField(widget.hint, style, hintLines: _open ? 2 : 1)
            .copyWith(
                contentPadding:
                    EdgeInsets.only(top: _open && !_inWindow ? 6 : 0)),
      ),
    );
  }

  Widget _subjectField(TextEditingController subject) {
    // As it was when it was first typed.
    final style = isGlassLook(context)
        ? HomeLook.text(24, color: HomeLook.ink, height: 1.3, tracking: -.02)
        : HomeLook.text(20,
            weight: FontWeight.w600, color: HomeLook.ink, height: 1.35);
    return TextField(
      key: const ValueKey('take-title'),
      controller: subject,
      readOnly: _sending,
      maxLength: maxTopicTitleLength,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      cursorColor: HomeLook.accent,
      style: style,
      onChanged: (_) => setState(() => _error = null),
      decoration: bareField(context.l10n.topicTitleHint, style),
    );
  }

  /// Under the words: how it felt, and what went wrong.
  List<Widget> _parts() => isGlassLook(context)
      ? [
          if (_asks)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: IosShake(
                count: _feelingless && !_wordless ? _asked : 0,
                child: FormGround(
                  radius: 20,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: IosGrow(onEnd: _revealSoon, child: _howItFelt()),
                ),
              ),
            ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: FormProblem(error, key: const ValueKey('take-error')),
            ),
        ]
      : _plainParts();

  List<Widget> _plainParts() => [
        if (_asks) ...[
          const ComposerLine(above: 14, below: 12),
          IosGrow(onEnd: _revealSoon, child: _howItFelt()),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 14),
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
                    key: const ValueKey('take-error'),
                    style: HomeLook.text(15,
                        weight: FontWeight.w500,
                        color: HomeLook.ink,
                        height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ];

  /// The chosen feelings in honey, or all of them to choose from.
  Widget _howItFelt() {
    final l10n = context.l10n;
    final quiet = HomeLook.text(15, color: HomeLook.muted, height: 1.35);
    if (!_choosing) {
      return Row(
        key: const ValueKey('take-feelings-chosen'),
        children: [
          Expanded(child: FeelingCapsules(chosen: _feelings)),
          const SizedBox(width: 12),
          CalmTap(
            key: const ValueKey('take-change-feelings'),
            onTap: _sending ? null : _chooseFeelings,
            radius: 8,
            builder: (context, hovered) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  l10n.reviewReactionChange,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500,
                      color: hovered ? HomeLook.ink : HomeLook.accent),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      key: const ValueKey('take-feelings-all'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: _noRoom,
          child: Text(_noRoom ? l10n.feelingNoRoom : l10n.reviewReactionTitle,
              style: _noRoom ? quiet.copyWith(color: HomeLook.ink) : quiet),
        ),
        const SizedBox(height: 10),
        FeelingCapsules.choose(
          chosen: _feelings,
          onToggle: _sending ? null : _toggle,
        ),
      ],
    );
  }

  /// What the button still waits for, or how much room is left near the end.
  (String, bool)? _aside(AppLocalizations l10n) {
    if (_left <= roomWarning) return ('$_left', _left < 0);
    if (_text.isNotEmpty && _feelingless) {
      return (l10n.takeMissingFeeling, false);
    }
    return widget.note == null ? null : (widget.note!, false);
  }

  Widget _footer({required bool cancel}) => isGlassLook(context)
      ? _glassFooter(cancel: cancel)
      : _plainFooter(cancel: cancel);

  Widget _glassFooter({required bool cancel}) {
    final l10n = context.l10n;
    final aside = _aside(l10n);
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 460;
      final said = aside == null
          ? null
          : Semantics(
              liveRegion: true,
              child: Text(
                aside.$1,
                key: const ValueKey('take-aside'),
                textAlign: TextAlign.end,
                style: HomeLook.text(13,
                    color: aside.$2 ? HomeLook.danger : HomeLook.body,
                    height: 1.35),
              ),
            );
      final row = Row(
        children: [
          if (cancel)
            FormEdge(
              child: FormButton.close(
                key: const ValueKey('take-cancel'),
                label: l10n.homeComposerCancel,
                onTap: _sending ? null : () => unawaited(_close()),
              ),
            ),
          if (widget.canSpoil)
            SpoilersChip(
              key: const ValueKey('take-spoilers'),
              on: _spoiler,
              named: constraints.maxWidth >= 300,
              onChanged:
                  _sending ? null : (on) => setState(() => _spoiler = on),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: wide && said != null ? said : const SizedBox.shrink(),
          ),
          const SizedBox(width: 14),
          AnimatedOpacity(
            duration: calmMotion(HomeLook.hover),
            // Quiet until everything is there, but it always answers.
            opacity: _ready || _sending ? 1 : .45,
            child: CalmPill(
              key: const ValueKey('take-send'),
              text: _sending ? l10n.homeComposerPosting : widget.submit,
              tone: CalmPillTone.ink,
              onTap: _sending || _left < 0 ? null : () => unawaited(_send()),
            ),
          ),
        ],
      );
      if (wide || said == null) return row;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // On a phone it needs a line of its own.
          Padding(padding: const EdgeInsets.only(bottom: 8), child: said),
          row,
        ],
      );
    });
  }

  Widget _plainFooter({required bool cancel}) {
    final l10n = context.l10n;
    final aside = _aside(l10n);
    final said = aside == null
        ? null
        : Text(
            aside.$1,
            key: const ValueKey('take-aside'),
            textAlign: TextAlign.end,
            style: HomeLook.text(13,
                color: aside.$2
                    ? Theme.of(context).colorScheme.error
                    : HomeLook.muted,
                height: 1.35),
          );
    final spoilers = SpoilersSwitch(
      key: const ValueKey('take-spoilers'),
      on: _spoiler,
      onChanged: _sending ? null : (value) => setState(() => _spoiler = value),
    );
    final send = CalmPill(
      key: const ValueKey('take-send'),
      text: _sending ? l10n.homeComposerPosting : widget.submit,
      tone: CalmPillTone.ink,
      height: 44,
      onTap: _ready && !_sending ? () => unawaited(_send()) : null,
    );
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 460) {
        return Row(
          children: [
            if (cancel) ...[_cancel(), const SizedBox(width: 12)],
            Expanded(child: said ?? const SizedBox.shrink()),
            const SizedBox(width: 18),
            if (widget.canSpoil) ...[spoilers, const SizedBox(width: 16)],
            send,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // On a phone it needs a line of its own.
          if (said != null)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: said),
          // In the longer languages the button goes under Cancel.
          Wrap(
            alignment: cancel ? WrapAlignment.spaceBetween : WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              if (cancel) _cancel(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.canSpoil) ...[
                    Flexible(child: spoilers),
                    const SizedBox(width: 16),
                  ],
                  send,
                ],
              ),
            ],
          ),
        ],
      );
    });
  }
}

/// The corners of a window over the page, with what lies over its own air.
class _TopCorners extends CustomClipper<RRect> {
  const _TopCorners(this.over);

  final double over;

  @override
  RRect getClip(Size size) => RRect.fromLTRBAndCorners(
        0,
        -over,
        size.width,
        size.height,
        topLeft: const Radius.circular(_corner),
        topRight: const Radius.circular(_corner),
      );

  @override
  bool shouldReclip(_TopCorners old) => old.over != over;
}
