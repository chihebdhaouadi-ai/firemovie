import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/composer_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../find/data/suggestion.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../data/challenge_repository.dart';
import 'widgets/challenge_card.dart';

/// Makes a challenge, or changes [editing]: its name, what it is about, who
/// can join and its films, on one sheet. Wide windows show its card taking
/// shape beside it. Pops with the saved challenge.
class ChallengeEditorScreen extends StatefulWidget {
  const ChallengeEditorScreen({
    super.key,
    required this.repository,
    this.find,
    this.editing,
  });

  final ChallengeRepository repository;
  final FindRepository? find;
  final WatchChallenge? editing;

  static Route<WatchChallenge> route({
    required ChallengeRepository repository,
    WatchChallenge? editing,
  }) =>
      composerRoute<WatchChallenge>(
        (_) => ChallengeEditorScreen(repository: repository, editing: editing),
      );

  @override
  State<ChallengeEditorScreen> createState() => _ChallengeEditorScreenState();
}

class _ChallengeEditorScreenState extends State<ChallengeEditorScreen> {
  static const _minFilms = 2;
  static const _maxFilms = 30;

  late final FindRepository _find = widget.find ?? FindRepository();
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _about = TextEditingController(text: widget.editing?.description);
  final _query = TextEditingController();
  final _queryFocus = FocusNode();
  late bool _private = widget.editing?.isPrivate ?? false;
  late final List<Movie> _films = [
    for (final film in widget.editing?.films ?? const <ChallengeFilm>[])
      Movie(id: film.filmId, title: film.title, posterUrl: film.posterUrl),
  ];
  late final String _before = _state;

  Timer? _debounce;

  /// Null while searching.
  List<Movie>? _results = const [];
  bool _searchFailed = false;
  bool _saving = false;
  bool _saveFailed = false;

  /// Everything that can change, to know whether something did.
  String get _state => [
        _name.text.trim(),
        _about.text.trim(),
        _private,
        for (final film in _films) film.id,
      ].join('\n');

  bool get _dirty => _state != _before;

  @override
  void initState() {
    super.initState();
    _before;
    _name.addListener(_changed);
    _about.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _about.dispose();
    _query.dispose();
    _queryFocus.dispose();
    super.dispose();
  }

  void _onQuery(String text) {
    _debounce?.cancel();
    final query = text.trim();
    setState(() {
      _searchFailed = false;
      _results = query.length < 2 ? const [] : null;
    });
    if (query.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  Future<void> _search(String query) async {
    try {
      final found = await _find.suggest(query, kind: SuggestionKind.film);
      if (!mounted || query != _query.text.trim()) return;
      setState(() => _results = [
            for (final suggestion in found)
              if (suggestion is FilmSuggestion) suggestion.film,
          ]);
    } catch (_) {
      if (!mounted || query != _query.text.trim()) return;
      setState(() {
        _results = const [];
        _searchFailed = true;
      });
    }
  }

  void _toggle(Movie film) {
    setState(() {
      if (_films.any((f) => f.id == film.id)) {
        _films.removeWhere((f) => f.id == film.id);
      } else if (_films.length < _maxFilms) {
        _films.add(film);
        // Ready for the next one.
        _query.clear();
        _results = const [];
      }
    });
    _queryFocus.requestFocus();
  }

  /// What is still needed, in words; null when it can be saved.
  String? _missing(AppLocalizations l10n) => _name.text.trim().isEmpty
      ? l10n.challengeFormNeedsName
      : _films.length < _minFilms
          ? l10n.challengeFormNeedsFilms
          : null;

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_saving || _missing(l10n) != null) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final draft = ChallengeDraft(
      name: _name.text.trim(),
      description: _about.text.trim(),
      isPrivate: _private,
      films: List.of(_films),
    );
    try {
      final editing = widget.editing;
      final saved = editing == null
          ? await widget.repository.create(draft)
          : await widget.repository.update(editing.key, draft);
      if (mounted) Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  Future<void> _close() async {
    if (_saving) return;
    final navigator = Navigator.of(context);
    if (_dirty) {
      final l10n = context.l10n;
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.challengeFormDiscard),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.createKeepEditing),
            ),
            TextButton(
              key: const Key('challenge-discard'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.createDiscard),
            ),
          ],
        ),
      );
      if (leave != true) return;
    }
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => _close(),
        },
        child: Focus(
          // A new one starts in its name field.
          autofocus: widget.editing != null,
          child: LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth < composerWideBreakpoint) {
              return Scaffold(
                backgroundColor: HomeLook.background,
                body: SafeArea(child: _sheet(l10n)),
              );
            }
            return ComposerOverlay(
              width: constraints.maxWidth,
              previewLabel: l10n.createLivePreview,
              preview: _preview(l10n),
              sheet: _sheet(l10n),
              onDismiss: _close,
            );
          }),
        ),
      ),
    );
  }

  Widget _preview(AppLocalizations l10n) {
    final name = _name.text.trim();
    return Container(
      width: 380,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: HomeLook.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ChallengeCard(
        challenge: WatchChallenge(
          key: '',
          name: name.isEmpty ? l10n.challengeNew : name,
          description: _about.text.trim(),
          isPrivate: _private,
          total: _films.length,
          watched: 0,
          joined: false,
          completed: false,
          films: [
            for (final film in _films)
              ChallengeFilm(
                filmId: film.id,
                title: film.title,
                posterUrl: film.posterUrl,
              ),
          ],
        ),
      ),
    );
  }

  Widget _sheet(AppLocalizations l10n) {
    final missing = _missing(l10n);
    final editing = widget.editing != null;
    return Material(
      color: HomeLook.background,
      child: Column(
        key: const Key('challenge-form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 14, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      editing ? l10n.challengeEdit : l10n.challengeNew,
                      style: HomeLook.text(isGlassLook(context) ? 22 : 20,
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          tracking: -.02),
                    ),
                  ),
                ),
                CalmPill(
                  key: const Key('challenge-close'),
                  icon: BootstrapIcons.x_lg,
                  label: MaterialLocalizations.of(context).closeButtonTooltip,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  tone: isGlassLook(context)
                      ? CalmPillTone.soft
                      : CalmPillTone.plain,
                  onTap: _close,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _label(l10n.challengeFormName),
                  TextField(
                    key: const Key('challenge-name'),
                    controller: _name,
                    autofocus: !editing,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    style: HomeLook.text(17,
                        weight: FontWeight.w600, color: HomeLook.ink),
                    decoration: authFieldDecoration(
                      context,
                      hint: l10n.challengeFormNameHint,
                      icon: BootstrapIcons.trophy,
                    ).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 20),
                  _label(l10n.challengeFormAbout),
                  TextField(
                    key: const Key('challenge-about'),
                    controller: _about,
                    maxLength: 280,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    style: HomeLook.text(17, color: HomeLook.ink),
                    decoration: authFieldDecoration(
                      context,
                      hint: l10n.challengeFormAboutHint,
                      icon: BootstrapIcons.chat_left_text,
                    ).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 20),
                  _label(l10n.challengeFormWho),
                  if (isGlassLook(context))
                    IosGroup(
                      indent: IosRow.afterIcon,
                      children: [
                        _who(l10n, private: false),
                        _who(l10n, private: true),
                      ],
                    )
                  else ...[
                    _who(l10n, private: false),
                    const SizedBox(height: 8),
                    _who(l10n, private: true),
                  ],
                  const SizedBox(height: 20),
                  _label(l10n.challengeFilms),
                  ..._searchParts(l10n),
                  if (_films.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _picked(l10n),
                  ],
                ],
              ),
            ),
          ),
          Divider(height: 1, color: HomeLook.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _saveFailed
                        ? l10n.challengeFailed
                        : missing ?? l10n.listFilmCount(_films.length),
                    key: const Key('challenge-missing'),
                    style: HomeLook.text(15,
                        color: _saveFailed ? AppColors.error : HomeLook.muted),
                  ),
                ),
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: CalmPill(
                    key: const Key('challenge-save'),
                    text: editing
                        ? l10n.listSaveChanges
                        : l10n.challengeFormCreate,
                    tone: isGlassLook(context)
                        ? CalmPillTone.ink
                        : CalmPillTone.accent,
                    onTap: missing != null || _saving ? null : _save,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.ink)),
      );

  Widget _who(AppLocalizations l10n, {required bool private}) {
    final chosen = _private == private;
    final ios = isGlassLook(context);
    return CalmTap(
      key: Key(private ? 'challenge-private' : 'challenge-public'),
      onTap: () => setState(() => _private = private),
      radius: 12,
      selected: chosen,
      builder: (context, hovered) => Container(
        padding: EdgeInsets.symmetric(horizontal: ios ? 16 : 14, vertical: 12),
        // In a group on iPhone, where a tick says which.
        decoration: ios
            ? null
            : BoxDecoration(
                color: chosen || hovered ? HomeLook.soft : null,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: chosen ? HomeLook.accent : HomeLook.line,
                  width: 1.5,
                ),
              ),
        child: Row(
          children: [
            Icon(
              platformIcon(context,
                  private ? BootstrapIcons.lock_fill : BootstrapIcons.globe2),
              size: ios ? 20 : 18,
              color: chosen || ios ? HomeLook.accent : HomeLook.muted,
            ),
            SizedBox(width: ios ? 14 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    private ? l10n.challengePrivate : l10n.challengePublic,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink),
                  ),
                  Text(
                    private
                        ? l10n.challengeFormPrivate
                        : l10n.challengeFormPublic,
                    style:
                        HomeLook.text(15, color: HomeLook.muted, height: 1.35),
                  ),
                ],
              ),
            ),
            if (ios)
              IosTick(on: chosen)
            else if (chosen)
              Icon(platformIcon(context, BootstrapIcons.check_circle_fill),
                  size: 18, color: HomeLook.accent),
          ],
        ),
      ),
    );
  }

  List<Widget> _searchParts(AppLocalizations l10n) {
    final results = _results;
    final typed = _query.text.trim().length >= 2;
    InputDecoration shape(InputDecoration field) =>
        isGlassLook(context) ? iosSearchShape(field) : field;
    Widget note(String text) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(text, style: HomeLook.text(15, color: HomeLook.muted)),
        );
    return [
      TextField(
        key: const Key('challenge-film-search'),
        controller: _query,
        focusNode: _queryFocus,
        enabled: _films.length < _maxFilms,
        onChanged: _onQuery,
        textInputAction: TextInputAction.search,
        style: HomeLook.text(17, color: HomeLook.ink),
        decoration: shape(authFieldDecoration(
          context,
          hint: _films.length < _maxFilms
              ? l10n.challengeFormSearch
              : l10n.challengeFormFull,
          icon: BootstrapIcons.search,
        )),
      ),
      if (results == null)
        const Padding(
          padding: EdgeInsets.all(20),
          child: ShimmerLoading(LoadingShape.rows, count: 3),
        )
      else if (_searchFailed)
        note(l10n.topicSearchFailed)
      else if (typed && results.isEmpty)
        note(l10n.listSearchEmpty)
      else
        for (final film in results.take(6)) _result(film),
    ];
  }

  Widget _result(Movie film) {
    final picked = _films.any((f) => f.id == film.id);
    return CalmTap(
      key: ValueKey('challenge-result-${film.id}'),
      onTap: () => _toggle(film),
      radius: 10,
      selected: picked,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: hovered ? HomeLook.soft : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              height: 54,
              child: CalmPoster(title: '', url: film.posterUrl, radius: 5),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                [film.title, if (film.year case final year?) '($year)']
                    .join(' '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.ink),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              platformIcon(
                  context,
                  picked
                      ? BootstrapIcons.check_circle_fill
                      : BootstrapIcons.plus_lg),
              size: 18,
              color: picked ? HomeLook.accent : HomeLook.muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _picked(AppLocalizations l10n) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final film in _films)
            CalmTap(
              key: ValueKey('challenge-picked-${film.id}'),
              onTap: () => setState(() => _films.remove(film)),
              radius: 8,
              label: l10n.challengeFormRemove(film.title),
              tooltip: l10n.challengeFormRemove(film.title),
              builder: (context, hovered) => SizedBox(
                width: 64,
                height: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CalmPoster(
                        title: film.title, url: film.posterUrl, radius: 8),
                    PositionedDirectional(
                      top: 4,
                      end: 4,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hovered
                              ? AppColors.error
                              : const Color(0xB3000000),
                        ),
                        child: Icon(platformIcon(context, BootstrapIcons.x),
                            size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
}
