import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/widgets/app_sheet.dart' show OnSheet;
import '../../../core/widgets/glass_lift.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/composer_sheet.dart' show composerRoute;
import '../../../core/widgets/ios_glass.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/poster_fan.dart';
import '../../popular/data/popular_film.dart';
import '../../popular/data/popular_repository.dart';
import '../data/movie_list.dart';
import '../data/movie_list_repository.dart';

/// Makes a list in two steps: its films, then its name and, if wanted, a few
/// words about it. Drawn like the form for a new post: a quiet card without
/// boxes in it, over the dimmed page; phones get the whole screen. The glass
/// look has films to tap before anything is typed, and shows the list's
/// posters over its name.
///
/// Pops with the posted list. Given [editing], it starts from that list and
/// saves the changes instead. Closing a started list asks first.
class CreateMovieListScreen extends StatefulWidget {
  const CreateMovieListScreen({
    super.key,
    required this.repository,
    this.find,
    this.popular,
    this.editing,
  });

  final MovieListRepository repository;
  final FindRepository? find;

  /// Films to start from.
  final PopularRepository? popular;

  /// The list being edited, or null for a new one.
  final MovieList? editing;

  /// Leaves the page under it drawn. Push it on the root navigator, so it
  /// covers the whole window.
  static Route<MovieList> route({
    required MovieListRepository repository,
    MovieList? editing,
  }) =>
      composerRoute<MovieList>(
        (_) => CreateMovieListScreen(repository: repository, editing: editing),
      );

  @override
  State<CreateMovieListScreen> createState() => _CreateMovieListScreenState();
}

/// The steps, in order.
enum _Step { films, name }

class _CreateMovieListScreenState extends State<CreateMovieListScreen> {
  late final FindRepository _find = widget.find ?? FindRepository();
  final _name = TextEditingController();
  final _about = TextEditingController();
  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  final _nameFocus = FocusNode();
  final List<ListFilm> _picked = [];
  List<Movie> _results = const [];
  bool _searching = false;
  bool _searchFailed = false;
  bool _posting = false;
  bool _postFailed = false;
  Timer? _debounce;
  int _searchId = 0;
  _Step _step = _Step.films;

  /// Films to tap in the glass look, before a search.
  List<PopularFilm> _popular = const [];
  static const _shownPopular = 15;

  /// The server's limits.
  static const _maxName = 80;
  static const _maxAbout = 300;
  static const _maxFilms = 50;

  /// Enough to find the one meant, few enough to keep the picks in sight.
  static const _shownResults = 5;

  @override
  void initState() {
    super.initState();
    _focusStep();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && isGlassLook(context)) unawaited(_loadPopular());
    });
    if (widget.editing case final list?) {
      _name.text = list.name;
      _about.text = list.description;
      _picked.addAll(list.films);
    }
    for (final field in [_name, _about]) {
      field.addListener(() => setState(() => _postFailed = false));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _about.dispose();
    _query.dispose();
    _searchFocus.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _loadPopular() async {
    try {
      final films =
          await (widget.popular ?? ApiPopularRepository()).fetchThisWeek();
      if (mounted) {
        setState(() => _popular = films.take(_shownPopular).toList());
      }
    } catch (_) {
      // The search is there without them.
    }
  }

  /// Ready to type on the step just opened, without a click first. Phones
  /// show the films to tap there, which their keyboard would cover.
  void _focusStep() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || (_step == _Step.films && isGlassPhone(context))) return;
        (_step == _Step.films ? _searchFocus : _nameFocus).requestFocus();
      });

  void _show(_Step step) {
    setState(() => _step = step);
    _focusStep();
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

  void _toggle(Movie movie) => setState(() {
        if (_isPicked(movie.id)) {
          _picked.removeWhere((f) => f.filmId == movie.id);
        } else if (_picked.length < _maxFilms) {
          _picked.add(ListFilm(
            filmId: movie.id,
            title: movie.title,
            posterUrl: movie.posterUrl,
          ));
        }
      });

  void _move(int from, int to) {
    if (from == to || to < 0 || to >= _picked.length) return;
    setState(() => _picked.insert(to, _picked.removeAt(from)));
  }

  bool get _ready => switch (_step) {
        _Step.films => _picked.isNotEmpty,
        _Step.name => _picked.isNotEmpty && _name.text.trim().isNotEmpty,
      };

  /// Whether anything changed, so closing should ask first.
  bool get _dirty {
    final editing = widget.editing;
    if (editing == null) {
      return _picked.isNotEmpty ||
          _name.text.trim().isNotEmpty ||
          _about.text.trim().isNotEmpty;
    }
    return _name.text.trim() != editing.name ||
        _about.text.trim() != editing.description ||
        _picked.length != editing.films.length ||
        [
          for (var i = 0; i < _picked.length; i++)
            _picked[i].filmId != editing.films[i].filmId,
        ].any((changed) => changed);
  }

  void _next() {
    if (!_ready || _posting) return;
    if (_step == _Step.name) {
      unawaited(_post());
    } else {
      _show(_Step.name);
    }
  }

  void _back() {
    if (_posting) return;
    if (_step == _Step.name) {
      _show(_Step.films);
    } else {
      unawaited(_close());
    }
  }

  Future<void> _post() async {
    setState(() {
      _posting = true;
      _postFailed = false;
    });
    final name = _name.text.trim();
    final about = _about.text.trim();
    try {
      final editing = widget.editing;
      final films = List.of(_picked);
      final saved = editing == null
          ? await widget.repository.create(name, films, description: about)
          : await widget.repository
              .update(editing.id, name, films, description: about);
      if (mounted) Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _posting = false;
        _postFailed = true;
      });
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

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: !_dirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_close());
        },
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                unawaited(_close()),
          },
          child: Focus(
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 700
                  ? Scaffold(
                      backgroundColor: HomeLook.background,
                      body: SafeArea(child: _form(side: 16)),
                    )
                  : _overPage(constraints),
            ),
          ),
        ),
      );

  Widget _overPage(BoxConstraints constraints) => Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('list-scrim'),
                behavior: HitTestBehavior.opaque,
                onTap: () => unawaited(_close()),
                child: const ColoredBox(color: Color(0xB3000000)),
              ),
            ),
            Center(
              child: Container(
                width: isGlassLook(context) ? 640 : 600,
                height: math.min(isGlassLook(context) ? 760 : 680,
                    constraints.maxHeight - 48),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: isGlassLook(context) ? HomeLook.sheet : HomeLook.card,
                  borderRadius: BorderRadius.circular(30),
                  border: isGlassLook(context)
                      ? Border.all(color: HomeLook.line)
                      : null,
                ),
                child: OnSheet(child: _form(side: 24)),
              ),
            ),
          ],
        ),
      );

  /// The bar, the step on screen, and what comes next.
  Widget _form({required double side}) => Column(
        key: const ValueKey('list-sheet'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, 10, side, 0),
            child: _bar(),
          ),
          Expanded(
            child: _fading(
              KeyedSubtree(
                key: ValueKey('list-step-${_step.name}'),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(side, 4, side, 24),
                  child: CalmReveal(
                    child: switch (_step) {
                      _Step.films => _filmsStep(),
                      _Step.name => _nameStep(),
                    },
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(side, 10, side, 16),
            child: _footer(),
          ),
        ],
      );

  /// The glass look: what runs on under the button fades out above it.
  Widget _fading(Widget child) {
    if (!isGlassLook(context)) return child;
    return Builder(builder: (context) {
      final ground = OnSheet.of(context) ? HomeLook.sheet : HomeLook.background;
      return Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 32,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ground.withValues(alpha: 0), ground],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _bar() {
    final l10n = context.l10n;
    final step = _step.index + 1;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmTap(
              key: const ValueKey('list-back'),
              onTap: _posting ? null : _back,
              radius: 8,
              builder: (context, hovered) => ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    _step == _Step.films ? l10n.listCancel : l10n.createBack,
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
            _editing ? l10n.listEditTitle : l10n.listNewTitle,
            style:
                HomeLook.text(17, weight: FontWeight.w600, color: HomeLook.ink),
          ),
        ),
        Expanded(
          child: Text(
            l10n.listStepOf(step, _Step.values.length),
            key: const ValueKey('list-step-count'),
            textAlign: TextAlign.end,
            style: HomeLook.text(15, color: HomeLook.muted),
          ),
        ),
      ],
    );
  }

  Widget _footer() {
    final l10n = context.l10n;
    final last = _step == _Step.name;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Semantics(
            liveRegion: true,
            child: _postFailed
                ? Text(
                    l10n.listPostFailed,
                    key: const ValueKey('list-error'),
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        const SizedBox(width: 16),
        CalmPill(
          key: Key(last ? 'list-post' : 'list-next'),
          text: _posting
              ? l10n.homeComposerPosting
              : !last
                  ? l10n.createNext
                  : _editing
                      ? l10n.listSaveChanges
                      : l10n.listCreateNow,
          tone: CalmPillTone.ink,
          height: 46,
          onTap: _ready && !_posting ? _next : null,
        ),
      ],
    );
  }

  /// A line to write on.
  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String hint,
    required TextStyle style,
    FocusNode? focusNode,
    int maxLines = 1,
    int? maxLength,
    Widget? suffix,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    TextInputAction? action,
  }) {
    UnderlineInputBorder line(Color color, double width) =>
        UnderlineInputBorder(
            borderSide: BorderSide(color: color, width: width));
    return Semantics(
      label: hint,
      child: TextField(
        key: key,
        controller: controller,
        focusNode: focusNode,
        minLines: 1,
        maxLines: maxLines,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: action,
        cursorColor: HomeLook.accent,
        style: style,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: style.copyWith(color: HomeLook.muted),
          filled: false,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: line(HomeLook.line, 1),
          enabledBorder: line(HomeLook.line, 1),
          focusedBorder: line(HomeLook.accent, 1.5),
          suffixIcon: suffix,
        ),
      ),
    );
  }

  /// The same capsule as every search field of the glass look.
  Widget _searchCapsule(ValueChanged<String> onSubmitted, Widget? clear) {
    final hint = context.l10n.listSearchHint;
    return Semantics(
      label: hint,
      child: TextField(
        key: const Key('list-search'),
        controller: _query,
        focusNode: _searchFocus,
        textInputAction: TextInputAction.search,
        cursorColor: HomeLook.accent,
        style: HomeLook.text(17, color: HomeLook.ink),
        onChanged: _onQuery,
        onSubmitted: onSubmitted,
        decoration: iosSearchShape(InputDecoration(
          hintText: hint,
          hintStyle: HomeLook.text(17, color: HomeLook.muted),
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          prefixIcon: Icon(platformIcon(context, BootstrapIcons.search),
              size: 18, color: HomeLook.muted),
          suffixIcon: clear,
        )),
      ),
    );
  }

  Widget _filmsStep() {
    final l10n = context.l10n;
    final glass = isGlassLook(context);
    void submit(String text) {
      _debounce?.cancel();
      unawaited(_search(text));
      _searchFocus.requestFocus();
    }

    final clear = _query.text.isEmpty
        ? null
        : IconButton(
            key: const ValueKey('list-search-clear'),
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            icon: Icon(BootstrapIcons.x_lg, size: 15, color: HomeLook.muted),
            onPressed: () {
              _debounce?.cancel();
              _query.clear();
              unawaited(_search(''));
              _searchFocus.requestFocus();
            },
          );
    final searched = _query.text.trim().length >= 2;
    Widget note(String text) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(text, style: HomeLook.text(15, color: HomeLook.muted)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (glass) ...[
          const SizedBox(height: 6),
          _searchCapsule(submit, clear),
        ] else
          _field(
            key: const Key('list-search'),
            controller: _query,
            focusNode: _searchFocus,
            hint: l10n.listSearchHint,
            style: HomeLook.text(17, color: HomeLook.ink),
            onChanged: _onQuery,
            action: TextInputAction.search,
            onSubmitted: submit,
            suffix: clear,
          ),
        if (searched)
          if (_searchFailed)
            note(l10n.topicSearchFailed)
          else if (_results.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final movie in _results.take(_shownResults))
              _ResultRow(
                movie: movie,
                picked: _isPicked(movie.id),
                onTap: () => _toggle(movie),
              ),
          ] else if (_searching)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: ShimmerLoading(LoadingShape.posters, count: 1),
            )
          else
            note(l10n.listSearchEmpty),
        if (_picked.isEmpty) ...[
          if (!searched) note(l10n.listStart),
        ] else ...[
          const SizedBox(height: 20),
          _Picks(
            films: _picked,
            onRemove: (i) => setState(() => _picked.removeAt(i)),
            onMove: _move,
          ),
          if (_picked.length > 1) note(l10n.listDragToReorder),
        ],
        if (glass && !searched && _popular.isNotEmpty) ...[
          const SizedBox(height: 28),
          Semantics(
            header: true,
            child: Text(
              l10n.shelfPopular,
              style: HomeLook.text(18,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  tracking: -.015),
            ),
          ),
          const SizedBox(height: 14),
          _Popular(
            films: _popular,
            picked: _isPicked,
            onTap: (film) => _toggle(Movie(
              id: film.filmId,
              title: film.title,
              year: film.year,
              posterUrl: film.posterUrl,
            )),
          ),
        ],
      ],
    );
  }

  /// The list as it will look, then its name and its words on one ground.
  Widget _glassNameStep() {
    final l10n = context.l10n;
    Widget line(Key key, TextEditingController controller, String hint,
            TextStyle style,
            {FocusNode? focusNode,
            int lines = 1,
            required int length,
            TextInputAction? action}) =>
        Semantics(
          label: hint,
          child: TextField(
            key: key,
            controller: controller,
            focusNode: focusNode,
            minLines: 1,
            maxLines: lines,
            maxLength: length,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: action,
            cursorColor: HomeLook.accent,
            style: style,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.copyWith(color: HomeLook.muted),
              filled: false,
              counterText: '',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Center(
          child: PosterFan(
            width: 116,
            films: [
              for (final film in _picked.take(3))
                WallFilm(
                    id: film.filmId,
                    title: film.title,
                    posterUrl: film.posterUrl),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.listFilmCount(_picked.length),
          key: const ValueKey('list-picked-count'),
          textAlign: TextAlign.center,
          style: HomeLook.text(15, color: HomeLook.muted),
        ),
        const SizedBox(height: 22),
        IosGroup(
          indent: 20,
          children: [
            line(
              const Key('list-name'),
              _name,
              l10n.listYourName,
              HomeLook.text(19,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.3,
                  tracking: -.015),
              focusNode: _nameFocus,
              length: _maxName,
              action: TextInputAction.next,
            ),
            line(
              const Key('list-about'),
              _about,
              l10n.listDescription,
              HomeLook.text(17, color: HomeLook.ink, height: 1.45),
              lines: 5,
              length: _maxAbout,
            ),
          ],
        ),
      ],
    );
  }

  Widget _nameStep() {
    if (isGlassLook(context)) return _glassNameStep();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          key: const Key('list-name'),
          controller: _name,
          focusNode: _nameFocus,
          hint: l10n.listYourName,
          style: HomeLook.text(20,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.3,
              tracking: -.02),
          maxLength: _maxName,
          action: TextInputAction.next,
        ),
        const SizedBox(height: 4),
        _field(
          key: const Key('list-about'),
          controller: _about,
          hint: l10n.listDescription,
          style: HomeLook.text(17, color: HomeLook.ink, height: 1.45),
          maxLines: 5,
          maxLength: _maxAbout,
        ),
        const SizedBox(height: 18),
        Text(
          l10n.listFilmCount(_picked.length),
          key: const ValueKey('list-picked-count'),
          style: HomeLook.text(15, color: HomeLook.muted),
        ),
      ],
    );
  }
}

/// A film the search found, and the word that puts it in the list.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.movie,
    required this.picked,
    required this.onTap,
  });

  final Movie movie;
  final bool picked;
  final VoidCallback onTap;

  /// A row that lights up as a whole, its word in a capsule.
  Widget _glass(BuildContext context, bool hovered) {
    final l10n = context.l10n;
    final year = movie.year;
    return AnimatedContainer(
      duration: motionDuration(context, HomeLook.hover),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: HomeLook.soft.withValues(alpha: hovered ? 1 : 0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            height: 69,
            child: CalmPoster(title: '', url: movie.posterUrl, radius: 8),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(17,
                        weight: FontWeight.w500,
                        color: HomeLook.ink,
                        height: 1.3)),
                if (year != null) ...[
                  const SizedBox(height: 3),
                  Text('$year',
                      style: HomeLook.text(15, color: HomeLook.muted)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          AnimatedContainer(
            duration: motionDuration(context, HomeLook.hover),
            constraints: const BoxConstraints(minHeight: 34, minWidth: 64),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: picked ? HomeLook.accent : HomeLook.fill,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Text(
              picked ? l10n.listAdded : l10n.listAdd,
              style: HomeLook.text(15,
                  weight: FontWeight.w600,
                  color: picked ? HomeLook.onAccent : HomeLook.ink),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = isGlassLook(context);
    return CalmTap(
      key: Key('list-result-${movie.id}'),
      onTap: onTap,
      radius: glass ? 16 : 10,
      sinks: !glass,
      selected: picked,
      label: picked
          ? l10n.listRemoveFilm(movie.title)
          : l10n.listAddFilm(movie.title),
      builder: (context, hovered) => glass
          ? _glass(context, hovered)
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    height: 48,
                    child:
                        CalmPoster(title: '', url: movie.posterUrl, radius: 5),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: movie.title,
                          style: TextStyle(
                              color: HomeLook.ink,
                              decoration:
                                  hovered ? TextDecoration.underline : null),
                        ),
                        if (movie.year case final year?)
                          TextSpan(text: '  $year'),
                      ]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          HomeLook.text(17, color: HomeLook.muted, height: 1.3),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    picked ? l10n.listAdded : l10n.listAdd,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500,
                        color: picked ? HomeLook.muted : HomeLook.accent),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Popular films as posters. A tap puts one in the list and marks it here, so
/// the ones beside it stay where they are.
class _Popular extends StatelessWidget {
  const _Popular({
    required this.films,
    required this.picked,
    required this.onTap,
  });

  final List<PopularFilm> films;
  final bool Function(String filmId) picked;
  final ValueChanged<PopularFilm> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = _Picks._gap;
        final columns = _Picks.columnsFor(constraints.maxWidth);
        // Whole rows only.
        final shown = films.length - films.length % columns;
        final width =
            (constraints.maxWidth - gap * (columns - 1)) / columns - .01;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final film in films.take(shown == 0 ? films.length : shown))
              SizedBox(
                width: width,
                height: width * 1.5,
                child: _poster(context, l10n, film),
              ),
          ],
        );
      },
    );
  }

  Widget _poster(
      BuildContext context, AppLocalizations l10n, PopularFilm film) {
    final on = picked(film.filmId);
    return Tooltip(
      message: film.title,
      child: CalmTap(
        key: ValueKey('list-popular-${film.filmId}'),
        onTap: () => onTap(film),
        radius: 12,
        selected: on,
        label:
            on ? l10n.listRemoveFilm(film.title) : l10n.listAddFilm(film.title),
        builder: (context, hovered) => GlassLift(
          lifted: hovered,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CalmPoster(title: film.title, url: film.posterUrl),
              AnimatedOpacity(
                duration: motionDuration(context, HomeLook.hover),
                opacity: on ? 1 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x8C000000),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          color: HomeLook.accent, shape: BoxShape.circle),
                      child: Icon(BootstrapIcons.check_lg,
                          size: 16, color: HomeLook.onAccent),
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
}

/// The films picked, in the order people get them. Hold one and drag it over
/// another to give it that place.
class _Picks extends StatelessWidget {
  const _Picks({
    required this.films,
    required this.onRemove,
    required this.onMove,
  });

  final List<ListFilm> films;
  final ValueChanged<int> onRemove;
  final void Function(int from, int to) onMove;

  static const _gap = 14.0;

  static int columnsFor(double width) =>
      ((width + _gap) / (112 + _gap)).floor().clamp(3, 8);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = columnsFor(constraints.maxWidth);
          final width =
              (constraints.maxWidth - _gap * (columns - 1)) / columns - .01;
          return Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final (i, film) in films.indexed)
                SizedBox(
                  key: ValueKey('list-picked-${film.filmId}'),
                  width: width,
                  height: width * 1.5,
                  child: _pick(context, i, film, width),
                ),
            ],
          );
        },
      );

  Widget _pick(BuildContext context, int i, ListFilm film, double width) {
    final words = WidgetsLocalizations.of(context);
    final poster = CalmPoster(title: film.title, url: film.posterUrl);
    return Semantics(
      label: '${i + 1}. ${film.title}',
      customSemanticsActions: {
        if (i > 0)
          CustomSemanticsAction(label: words.reorderItemUp): () =>
              onMove(i, i - 1),
        if (i < films.length - 1)
          CustomSemanticsAction(label: words.reorderItemDown): () =>
              onMove(i, i + 1),
      },
      child: DragTarget<String>(
        // It makes room as soon as another one is over it.
        onWillAcceptWithDetails: (details) {
          final from = films.indexWhere((f) => f.filmId == details.data);
          if (from >= 0 && from != i) onMove(from, i);
          return true;
        },
        builder: (context, _, __) => Stack(
          fit: StackFit.expand,
          children: [
            LongPressDraggable<String>(
              data: film.filmId,
              delay: const Duration(milliseconds: 160),
              feedback: SizedBox(
                width: width,
                height: width * 1.5,
                child: Material(
                  type: MaterialType.transparency,
                  child: poster,
                ),
              ),
              childWhenDragging: AnimatedOpacity(
                duration: calmMotion(HomeLook.hover),
                opacity: .25,
                child: poster,
              ),
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Tooltip(
                  message: film.title,
                  // Holding it down moves it.
                  triggerMode: TooltipTriggerMode.manual,
                  child: poster,
                ),
              ),
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: CalmTap(
                key: Key('list-picked-remove-${film.filmId}'),
                onTap: () => onRemove(i),
                radius: 22,
                label: context.l10n.listRemoveFilm(film.title),
                builder: (context, hovered) => SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(hovered ? 0xFF000000 : 0xCC000000),
                      ),
                      child: const Icon(BootstrapIcons.x_lg,
                          size: 12, color: Colors.white),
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
}
