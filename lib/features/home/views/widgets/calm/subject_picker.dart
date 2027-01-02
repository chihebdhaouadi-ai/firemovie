import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/ios_motion.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/shimmer_loading.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/movie.dart' show Movie;
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart' show Film;
import 'calm_controls.dart';
import 'composer_parts.dart';
import 'cover_slot.dart';
import 'subject_search.dart';

/// Asks what a topic is about, over its form: a wall of covers and portraits.
/// Null when it is closed without an answer.
Future<Suggestion?> pickSubject(
  BuildContext context, {
  required FindRepository finder,
  bool filmsOnly = false,
  List<Film> watched = const [],
}) =>
    showAppSheet<Suggestion>(
      context: context,
      backgroundColor: HomeLook.sheet,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 680),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => SubjectPicker(
        finder: finder,
        filmsOnly: filmsOnly,
        watched: watched,
        onPicked: (picked) => Navigator.of(context).pop(picked),
      ),
    );

/// The films someone watched last and what people talk about most; what fits the
/// words typed once there are some. Arrows move through the covers, Enter picks
/// the marked one.
class SubjectPicker extends StatefulWidget {
  const SubjectPicker({
    super.key,
    required this.finder,
    required this.onPicked,
    this.filmsOnly = false,
    this.watched = const [],
  });

  final FindRepository finder;
  final ValueChanged<Suggestion> onPicked;
  final bool filmsOnly;

  /// The viewer's own, the last one first: most topics are about one of them.
  final List<Film> watched;

  @override
  State<SubjectPicker> createState() => _SubjectPickerState();
}

class _SubjectPickerState extends State<SubjectPicker> {
  final _words = TextEditingController();
  late final _search = SuggestionSearch(widget.finder, limit: 24)
    ..addListener(_found);

  /// Null until they are here; empty when they could not be read.
  List<Suggestion>? _talkedAbout;

  /// Without those that stand over them already.
  List<Suggestion>? get _popular {
    final seen = {for (final film in _watched) film.id};
    return _talkedAbout?.where((row) => !seen.contains(row.id)).toList();
  }

  /// What Enter picks; nothing before words are typed or an arrow is used.
  int _marked = -1;
  int _columns = 3;

  static const _arriving = Duration(milliseconds: 400);

  bool get _typed => _search.query.length >= SuggestionSearch.minLength;

  /// Two rows of them, so that the others stay in reach.
  List<Suggestion> get _watched => [
        for (final film in widget.watched.take(2 * _columns))
          FilmSuggestion(Movie(
            id: film.imdbId,
            title: film.displayTitle,
            posterUrl: film.posterUrl,
          )),
      ];

  /// Everything on the wall, in its order: the arrows go through it.
  List<Suggestion>? get _shown {
    if (_typed) return _search.found;
    final (watched, popular) = (_watched, _popular);
    return popular == null && watched.isEmpty
        ? null
        : [...watched, ...?popular];
  }

  @override
  void initState() {
    super.initState();
    unawaited(_readPopular());
  }

  @override
  void dispose() {
    _search.dispose();
    _words.dispose();
    super.dispose();
  }

  Future<void> _readPopular() async {
    List<Suggestion> rows;
    try {
      rows = await widget.finder.fetchPopularNames();
    } catch (_) {
      // Typing finds them all the same.
      rows = const [];
    }
    if (!mounted) return;
    setState(() {
      _changed = DateTime.now();
      _talkedAbout = [
        for (final row in rows)
          if (!widget.filmsOnly || row is FilmSuggestion) row,
      ];
    });
  }

  /// When other covers came in: only then do they rise into place.
  DateTime _changed = DateTime.now();

  void _found() => setState(() {
        _marked = _typed ? 0 : -1;
        _changed = DateTime.now();
      });

  void _onWords() => _search.search(
        _words.text,
        kind: widget.filmsOnly ? SuggestionKind.film : null,
      );

  void _clear() {
    _words.clear();
    _onWords();
  }

  void _pickMarked() {
    final rows = _shown ?? const <Suggestion>[];
    if (_marked >= 0 && _marked < rows.length) widget.onPicked(rows[_marked]);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final count = _shown?.length ?? 0;
    final at = _words.selection;
    // Sideways only where the cursor has nowhere to go itself.
    final atEnd =
        !at.isValid || (at.isCollapsed && at.baseOffset == _words.text.length);
    int? to;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        to = _marked < 0 ? 0 : _marked + _columns;
      case LogicalKeyboardKey.arrowUp when _marked >= _columns:
        to = _marked - _columns;
      case LogicalKeyboardKey.arrowRight when atEnd:
        to = _marked + 1;
      case LogicalKeyboardKey.arrowLeft when atEnd && _marked > 0:
        to = _marked - 1;
      case LogicalKeyboardKey.escape when _words.text.isNotEmpty:
        _clear();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
    if (count == 0) return KeyEventResult.ignored;
    setState(() => _marked = math.min(to!, count - 1));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final window = MediaQuery.sizeOf(context);
    final side = wide ? 24.0 : 16.0;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: wide
            ? math.min(window.height * .8, 720)
            // Room at the top shows the form it lies over.
            : math.max(
                320,
                window.height * .93 - MediaQuery.viewInsetsOf(context).bottom,
              ),
        child: Column(
          key: const ValueKey('subject-picker'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(side, wide ? 4 : 12, side, 8),
              child: FormBar(
                title: widget.filmsOnly
                    ? l10n.composerSceneFilm
                    : l10n.createSubjectTitle,
                onClose: () => Navigator.of(context).maybePop(),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: _field(context, autofocus: wide),
            ),
            Expanded(child: _wall(context, side)),
          ],
        ),
      ),
    );
  }

  Widget _field(BuildContext context, {required bool autofocus}) {
    final l10n = context.l10n;
    final hint =
        widget.filmsOnly ? l10n.suggestionSearchHint : l10n.composerSubject;
    final style = HomeLook.text(17, color: HomeLook.ink, height: 1.3);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: FormGround(
        radius: 24,
        padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        child: Row(
          children: [
            Icon(CupertinoIcons.search, size: 19, color: HomeLook.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: hint,
                child: TextField(
                  key: const ValueKey('subject-search'),
                  controller: _words,
                  autofocus: autofocus,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.search,
                  cursorColor: HomeLook.accent,
                  style: style,
                  onChanged: (_) => _onWords(),
                  onSubmitted: (_) => _pickMarked(),
                  decoration: bareField(hint, style, hintLines: 1),
                ),
              ),
            ),
            SizedBox(
              width: 44,
              height: 48,
              child: _search.loading
                  ? Center(
                      child: SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: HomeLook.accent),
                      ),
                    )
                  : _words.text.isEmpty
                      ? null
                      : CalmTap(
                          key: const ValueKey('subject-clear'),
                          onTap: _clear,
                          radius: 22,
                          label: l10n.findSearchClear,
                          tooltip: l10n.findSearchClear,
                          builder: (context, hovered) => Icon(
                            CupertinoIcons.xmark_circle_fill,
                            size: 19,
                            color: hovered ? HomeLook.ink : HomeLook.muted,
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  /// The year of a film, what someone does.
  String? _detail(Suggestion row) => switch (row) {
        FilmSuggestion(:final film) => film.year?.toString(),
        PersonSuggestion(:final person) => switch (
              personJob(context.l10n, person)) {
            '' => null,
            final job => job,
          },
      };

  Widget _wall(BuildContext context, double side) {
    final l10n = context.l10n;
    final rows = _shown;
    if (_typed && !_search.loading && (rows?.isEmpty ?? true)) {
      return Padding(
        padding: EdgeInsets.fromLTRB(side, 40, side, 0),
        child: Semantics(
          liveRegion: true,
          child: Text(
            _search.failed
                ? l10n.topicSearchFailed
                : l10n.composerNothingFound(_words.text.trim()),
            key: const ValueKey('subject-none'),
            textAlign: TextAlign.center,
            style: HomeLook.text(17, color: HomeLook.muted, height: 1.45),
          ),
        ),
      );
    }
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 14.0;
      final room = constraints.maxWidth - 2 * side;
      final columns = _columns = (room / 124).floor().clamp(3, 6);
      final width = (room - gap * (columns - 1)) / columns;
      final scaler = MediaQuery.textScalerOf(context);
      Widget heading(String text) => SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 20, side, 12),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(text, style: HomeLook.heading),
              ),
            ),
          );
      // [from]: how many stand before these on the wall.
      Widget covers(List<Suggestion>? rows, {int from = 0}) => SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: side),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: gap,
                mainAxisSpacing: 16,
                // The cover, two lines for its name and, where one is known,
                // one for the year.
                mainAxisExtent: width * 1.5 +
                    12 +
                    scaler.scale(13) * 1.3 * 2 +
                    (rows == null || rows.any((row) => _detail(row) != null)
                        ? scaler.scale(12) * 1.4
                        : 0),
              ),
              itemCount: rows?.length ?? columns,
              itemBuilder: (context, index) => rows == null
                  ? _Waiting(width: width)
                  : IosAppear(
                      key: ValueKey('$_typed-${rows[index].id}'),
                      index: index,
                      rise: 10,
                      play: DateTime.now().difference(_changed) < _arriving,
                      child: _Found(
                        row: rows[index],
                        detail: _detail(rows[index]),
                        width: width,
                        marked: from + index == _marked,
                        onTap: () => widget.onPicked(rows[index]),
                      ),
                    ),
            ),
          );
      final popular = _popular;
      return CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (_typed) ...[
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
            covers(rows),
          ] else ...[
            if (_watched.isNotEmpty) ...[
              heading(l10n.homeWatchedTitle),
              covers(_watched),
            ],
            if (popular == null || popular.isNotEmpty) ...[
              heading(l10n.exploreFilterPopular),
              covers(popular, from: _watched.length),
            ],
          ],
          SliverToBoxAdapter(
            child:
                SizedBox(height: 16 + MediaQuery.viewPaddingOf(context).bottom),
          ),
        ],
      );
    });
  }
}

/// A film or a person to choose: the picture, the name and what it is.
class _Found extends StatelessWidget {
  const _Found({
    required this.row,
    required this.detail,
    required this.width,
    required this.marked,
    required this.onTap,
  });

  final Suggestion row;
  final String? detail;
  final double width;
  final bool marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return CalmTap(
      key: ValueKey('subject-${row.id}'),
      onTap: onTap,
      radius: 14,
      selected: marked,
      label: [row.name, if (detail != null) detail].join(', '),
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalmLift(
            lifted: hovered || marked,
            radius: 14,
            by: 1.04,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: marked ? HomeLook.accent : HomeLook.line,
                  width: marked ? 2 : 1,
                ),
              ),
              child: SubjectCover(subject: row, width: width),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            row.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(13,
                weight: FontWeight.w500, color: HomeLook.ink, height: 1.3),
          ),
          if (detail != null)
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(12, color: HomeLook.muted, height: 1.4),
            ),
        ],
      ),
    );
  }
}

/// The place of a cover that is on its way.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => ShimmerLight(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: width, height: width * 1.5, radius: 14),
            const SizedBox(height: 10),
            ShimmerBox(width: width * .7, height: 12),
          ],
        ),
      );
}
