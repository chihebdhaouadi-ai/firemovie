import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/composer_sheet.dart';
import '../../../core/widgets/game_button.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../home/views/widgets/film_tile.dart';
import '../data/movie_list.dart';
import '../data/movie_list_repository.dart';
import 'widgets/movie_list_card.dart';

/// Makes a list in two steps: the films (search, add, drag to reorder),
/// then its name. A step bar shows where you are; Back and Next sit at the
/// bottom with what is still missing.
///
/// Wide windows open it as a sheet on the right over the blurred page, with
/// the list's card on the left building its poster collage as films are
/// added. Phones get it full screen, with the card on the name step. Pops
/// with the posted list. Given [editing], it starts from that list and saves
/// the changes instead. Closing a started list asks first.
class CreateMovieListScreen extends StatefulWidget {
  const CreateMovieListScreen({
    super.key,
    required this.repository,
    this.find,
    this.editing,
    this.ownerName,
  });

  final MovieListRepository repository;
  final FindRepository? find;

  /// The list being edited, or null for a new one.
  final MovieList? editing;

  /// Your username, for the preview card's byline.
  final String? ownerName;

  /// Opens it the way the composers open: over the page, which wide windows
  /// blur behind the sheet.
  static Route<MovieList> route({
    required MovieListRepository repository,
    MovieList? editing,
    String? ownerName,
  }) =>
      composerRoute<MovieList>(
        (_) => CreateMovieListScreen(
          repository: repository,
          editing: editing,
          ownerName: ownerName,
        ),
      );

  @override
  State<CreateMovieListScreen> createState() => _CreateMovieListScreenState();
}

/// The steps, in order.
enum _Step { films, name }

class _CreateMovieListScreenState extends State<CreateMovieListScreen> {
  late final FindRepository _find = widget.find ?? FindRepository();
  final _name = TextEditingController();
  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  final List<ListFilm> _picked = [];
  List<Movie> _results = const [];
  bool _searching = false;
  bool _searchFailed = false;
  bool _posting = false;
  Timer? _debounce;
  int _searchId = 0;
  _Step _step = _Step.films;

  static const _maxName = 80;

  @override
  void initState() {
    super.initState();
    if (widget.editing case final list?) {
      _name.text = list.name;
      _picked.addAll(list.films);
    }
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _query.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool get _editing => widget.editing != null;

  void _onQuery(String text) {
    _debounce?.cancel();
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(text));
  }

  Future<void> _search(String text) async {
    final query = text.trim();
    final id = ++_searchId;
    if (query.length < 2) {
      setState(() {
        _results = const [];
        _searching = false;
        _searchFailed = false;
      });
      return;
    }
    setState(() {
      _searching = true;
      _searchFailed = false;
    });
    try {
      final page = await _find.search(query);
      if (!mounted || id != _searchId) return;
      setState(() {
        _results = page.results;
        _searching = false;
      });
    } catch (_) {
      if (!mounted || id != _searchId) return;
      setState(() {
        _results = const [];
        _searching = false;
        _searchFailed = true;
      });
    }
  }

  bool _isPicked(String filmId) => _picked.any((f) => f.filmId == filmId);

  void _toggle(Movie movie) {
    setState(() {
      if (_isPicked(movie.id)) {
        _picked.removeWhere((f) => f.filmId == movie.id);
      } else {
        _picked.add(ListFilm(
          filmId: movie.id,
          title: movie.title,
          posterUrl: movie.posterUrl,
        ));
      }
    });
  }

  void _reorder(int from, int to) {
    setState(() {
      // [to] is already the index once the film has left its place.
      _picked.insert(to, _picked.removeAt(from));
    });
  }

  /// What [step] still needs, in words; null once it is done.
  String? _missing(_Step step) {
    final l10n = context.l10n;
    return switch (step) {
      _Step.films => _picked.isEmpty ? l10n.listMissingFilms : null,
      _Step.name => _name.text.trim().isEmpty ? l10n.listMissingName : null,
    };
  }

  bool get _ready => _Step.values.every((step) => _missing(step) == null);

  /// Whether anything changed, so closing should ask first.
  bool get _dirty {
    final editing = widget.editing;
    if (editing == null) {
      return _name.text.trim().isNotEmpty || _picked.isNotEmpty;
    }
    return _name.text.trim() != editing.name ||
        _picked.length != editing.films.length ||
        [
          for (var i = 0; i < _picked.length; i++)
            _picked[i].filmId != editing.films[i].filmId,
        ].any((changed) => changed);
  }

  void _next() {
    if (_missing(_step) != null || _posting) return;
    if (_step == _Step.name) {
      _post();
    } else {
      setState(() => _step = _Step.name);
    }
  }

  Future<void> _post() async {
    if (!_ready || _posting) return;
    setState(() => _posting = true);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.listPostFailed;
    try {
      final editing = widget.editing;
      final created = editing == null
          ? await widget.repository.create(_name.text.trim(), _picked)
          : await widget.repository
              .update(editing.id, _name.text.trim(), List.of(_picked));
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } catch (_) {
      if (!mounted) return;
      setState(() => _posting = false);
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _close() async {
    final navigator = Navigator.of(context);
    if (!_dirty || await _confirmDiscard()) {
      if (mounted) navigator.pop();
    }
  }

  Future<bool> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title:
            Text(_editing ? l10n.listDiscardEditTitle : l10n.listDiscardTitle),
        content: Text(l10n.createDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.createKeepEditing),
          ),
          TextButton(
            key: const ValueKey('list-discard'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.createDiscard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  /// The list as its card will show it.
  MovieList _previewList() {
    final name = _name.text.trim();
    return MovieList(
      id: -1,
      name: name.isEmpty ? context.l10n.listPreviewUntitled : name,
      owner: ListPerson(
        id: 0,
        username: widget.ownerName ?? widget.editing?.owner.username ?? '',
      ),
      isMine: true,
      filmCount: _picked.length,
      posters: [
        for (final film in _picked)
          if (film.posterUrl case final url?) url,
      ],
      films: List.of(_picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope<Object?>(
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
                          maxWidth: context.tokens.maxContentWidth,
                        ),
                        child: _sheet(wide: false),
                      ),
                    ),
                  ),
                );
              }
              return ComposerOverlay(
                width: constraints.maxWidth,
                previewLabel: l10n.createLivePreview,
                preview: _ListPreview(list: _previewList()),
                sheet: _sheet(wide: true),
                onDismiss: _close,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Title, steps, the step on screen and the Back / Next bar.
  Widget _sheet({required bool wide}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final missing = _missing(_step);
    final last = _step == _Step.name;
    final canGo = !_posting && (last ? _ready : missing == null);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Column(
      key: const ValueKey('list-sheet'),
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
                        _editing ? l10n.listEditTitle : l10n.listCreateTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('list-close'),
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
                  keyPrefix: 'list-stepbar',
                  labels: [l10n.listStepFilms, l10n.listStepName],
                  current: _step.index,
                  done: {
                    if (_step == _Step.name && _missing(_Step.films) == null)
                      _Step.films.index,
                  },
                  onTap: (i) => setState(() => _step = _Step.values[i]),
                  semanticLabel: l10n.createStepOf,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: AppColors.outline),
        Expanded(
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
            child: KeyedSubtree(
              key: ValueKey('list-step-${_step.name}'),
              child: switch (_step) {
                _Step.films => _filmsStep(),
                _Step.name => _nameStep(wide: wide),
              },
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.outline),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: Row(
            children: [
              if (_step != _Step.films) ...[
                OutlinedButton(
                  key: const ValueKey('list-back'),
                  onPressed: _posting
                      ? null
                      : () => setState(() => _step = _Step.films),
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
                  missing ?? '',
                  key: const ValueKey('list-missing'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 140,
                child: GameButton(
                  key: Key(last ? 'list-post' : 'list-next'),
                  onPressed: canGo ? _next : null,
                  style: GameButtonStyle.blue,
                  label: last
                      ? (_editing ? l10n.listSaveChanges : l10n.listPost)
                      : l10n.createNext,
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

  /// Step 1: the search stays put at the top, your picks under it, results
  /// scroll below.
  Widget _filmsStep() {
    final l10n = context.l10n;
    final query = _query.text.trim();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          sliver: SliverToBoxAdapter(
            child: ComposerPane(
              lead: l10n.listFilmsLead,
              sub: l10n.listFilmsSub,
              children: [
                TextField(
                  key: const Key('list-search'),
                  controller: _query,
                  focusNode: _searchFocus,
                  autofocus: true,
                  onChanged: _onQuery,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (text) {
                    _debounce?.cancel();
                    _search(text);
                    _searchFocus.requestFocus();
                  },
                  decoration: InputDecoration(
                    hintText: l10n.listSearchHint,
                    prefixIcon: const Icon(BootstrapIcons.search, size: 18),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .deleteButtonTooltip,
                            icon: const Icon(BootstrapIcons.x_circle_fill,
                                size: 16),
                            onPressed: () {
                              _query.clear();
                              _search('');
                              _searchFocus.requestFocus();
                            },
                          ),
                    filled: true,
                    fillColor: AppColors.surfaceRaised,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColors.outline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColors.outline),
                    ),
                  ),
                ),
                if (_picked.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _PickedTray(
                    films: _picked,
                    onRemove: (i) => setState(() => _picked.removeAt(i)),
                    onReorder: _reorder,
                  ),
                ],
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
        if (_searching)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: BeeLoader()),
            ),
          )
        else if (query.length < 2)
          SliverToBoxAdapter(
            child: _Hint(
              icon: BootstrapIcons.film,
              text:
                  _picked.isEmpty ? l10n.listSearchPrompt : l10n.listSearchMore,
            ),
          )
        else if (_searchFailed)
          SliverToBoxAdapter(
            child: _Hint(
              icon: BootstrapIcons.wifi_off,
              text: l10n.topicSearchFailed,
            ),
          )
        else if (_results.isEmpty)
          SliverToBoxAdapter(
            child: _Hint(
              icon: BootstrapIcons.search,
              text: l10n.listSearchEmpty,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList.builder(
              itemCount: _results.length,
              itemBuilder: (context, i) => _ResultRow(
                movie: _results[i],
                picked: _isPicked(_results[i].id),
                onTap: () => _toggle(_results[i]),
              ),
            ),
          ),
      ],
    );
  }

  /// Step 2: the name, then (on phones) the card, then a short summary.
  Widget _nameStep({required bool wide}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: ComposerPane(
        lead: l10n.listNameLead,
        sub: l10n.listNameSub,
        children: [
          TextField(
            key: const Key('list-name'),
            controller: _name,
            autofocus: true,
            maxLength: _maxName,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _next(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: l10n.listNameHint,
              filled: true,
              fillColor: AppColors.surfaceRaised,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.outline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.outline),
              ),
            ),
          ),
          if (!wide) ...[
            const SizedBox(height: 16),
            Text(
              l10n.createLivePreview,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Center(child: _ListPreview(list: _previewList())),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(BootstrapIcons.collection,
                  size: 15, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.listPicked(_picked.length),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('list-edit-films'),
                onPressed: () => setState(() => _step = _Step.films),
                child: Text(l10n.listEditFilms),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The list's card, drawn as it will appear, not interactive.
class _ListPreview extends StatelessWidget {
  const _ListPreview({required this.list});

  final MovieList list;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: MovieListCard(
        key: const ValueKey('list-preview'),
        list: list,
        onTap: () {},
      ),
    );
  }
}

/// A muted line with an icon: what to do, or why there is nothing to show.
class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        children: [
          Icon(icon, size: 28, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

/// Your picks as numbered posters in order: drag one to move it, tap its ×
/// to take it out.
class _PickedTray extends StatelessWidget {
  const _PickedTray({
    required this.films,
    required this.onRemove,
    required this.onReorder,
  });

  final List<ListFilm> films;
  final ValueChanged<int> onRemove;
  final void Function(int from, int to) onReorder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.listPicked(films.length),
              key: const ValueKey('list-picked-count'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            if (films.length > 1)
              Expanded(
                child: Text(
                  l10n.listDragToReorder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 112,
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            buildDefaultDragHandles: false,
            itemCount: films.length,
            onReorderItem: onReorder,
            proxyDecorator: (child, _, __) =>
                Material(type: MaterialType.transparency, child: child),
            itemBuilder: (context, i) => Padding(
              key: ValueKey('list-picked-${films[i].filmId}'),
              padding: const EdgeInsetsDirectional.only(end: 10, top: 8),
              child: ReorderableDragStartListener(
                index: i,
                child: _PickedPoster(
                  number: i + 1,
                  film: films[i],
                  onRemove: () => onRemove(i),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PickedPoster extends StatelessWidget {
  const _PickedPoster({
    required this.number,
    required this.film,
    required this.onRemove,
  });

  final int number;
  final ListFilm film;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final poster = film.posterUrl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Tooltip(
          message: film.title,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 64,
              height: 96,
              child: poster == null
                  ? const PosterPlaceholder()
                  : PosterImage(url: poster, width: 64, height: 96),
            ),
          ),
        ),
        // Where it sits in the list.
        PositionedDirectional(
          start: 4,
          bottom: 4,
          child: Container(
            constraints: const BoxConstraints(minWidth: 20),
            height: 20,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          end: -6,
          top: -6,
          child: Semantics(
            button: true,
            label: context.l10n.listRemoveFilm(film.title),
            // The tap area is excluded below; keep its action for screen readers.
            onTap: onRemove,
            excludeSemantics: true,
            child: GestureDetector(
              key: Key('list-picked-remove-${film.filmId}'),
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(BootstrapIcons.x_lg,
                    size: 12, color: AppColors.background),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.movie,
    required this.picked,
    required this.onTap,
  });

  final Movie movie;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final poster = movie.posterUrl;
    final year = movie.year;
    return Semantics(
      button: true,
      selected: picked,
      label: picked
          ? l10n.listRemoveFilm(movie.title)
          : l10n.listAddFilm(movie.title),
      excludeSemantics: true,
      child: InkWell(
        key: Key('list-result-${movie.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            color: picked
                ? AppColors.accentGlow.withValues(alpha: .08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 40,
                  height: 60,
                  child: poster == null
                      ? const PosterPlaceholder()
                      : PosterImage(url: poster, width: 40, height: 60),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (year != null)
                      Text(
                        '$year',
                        style:
                            TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: picked ? AppColors.accentGlow : Colors.transparent,
                  border: Border.all(
                    color: picked ? AppColors.accentGlow : AppColors.outline,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  picked ? BootstrapIcons.check_lg : BootstrapIcons.plus_lg,
                  size: 16,
                  color: picked ? AppColors.background : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
