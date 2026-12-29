import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../film_reviews/domain/topic_person.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart';
import '../film_tile.dart';
import '../take_summary_card.dart' show absoluteApiUrl;
import 'calm_controls.dart';

/// What someone is known as, in the viewer's language. The server sends
/// English; the rarer jobs are simply "Film crew".
String personJob(AppLocalizations l10n, TopicPerson person) =>
    switch (person.job) {
      '' => '',
      'Director' => l10n.jobDirector,
      'Actor' || 'Actress' => l10n.jobActor,
      'Writer' => l10n.jobWriter,
      'Producer' => l10n.jobProducer,
      'Cinematographer' => l10n.jobCinematographer,
      'Composer' => l10n.jobComposer,
      'Editor' => l10n.jobEditor,
      _ => l10n.jobCrew,
    };

/// A person's photo, or their initial when there is none.
class PersonPhoto extends StatelessWidget {
  const PersonPhoto({
    super.key,
    required this.person,
    required this.width,
    required this.height,
    required this.radius,
  });

  final TopicPerson person;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = Container(
      width: width,
      height: height,
      color: HomeLook.soft,
      alignment: Alignment.center,
      child: Text(
        person.name.characters.first.toUpperCase(),
        style: HomeLook.text(width * .4,
            weight: FontWeight.w600, color: HomeLook.muted),
      ),
    );
    final url = absoluteApiUrl(person.photoUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null || url.isEmpty
          ? initial
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              // Portraits keep the face when the frame is squarer.
              alignment: const Alignment(0, -.5),
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => initial,
            ),
    );
  }
}

/// Something else the field can find, known without asking the server.
class SubjectExtra {
  const SubjectExtra({
    required this.id,
    required this.name,
    required this.detail,
    required this.icon,
    required this.onPicked,
  });

  final String id;
  final String name;
  final String detail;
  final IconData icon;
  final VoidCallback onPicked;
}

/// Finds a film or a person while typing. Down and Up move through the
/// list, Enter picks, Escape empties the field.
class SubjectSearch extends StatefulWidget {
  const SubjectSearch({
    super.key,
    required this.finder,
    required this.hint,
    required this.onPicked,
    this.filmsOnly = false,
    this.extras,
    this.bare = false,
  });

  /// Only the words and the icon, without a box round them.
  final bool bare;

  final FindRepository finder;
  final String hint;
  final ValueChanged<Suggestion> onPicked;
  final bool filmsOnly;

  /// More that goes with the words typed, listed first.
  final List<SubjectExtra> Function(String query)? extras;

  @override
  State<SubjectSearch> createState() => _SubjectSearchState();
}

/// Asks for suggestions while someone types, once they pause.
class SuggestionSearch extends ChangeNotifier {
  SuggestionSearch(this._finder, {this.limit = 6});

  static const _pause = Duration(milliseconds: 250);
  static const minLength = 2;

  final FindRepository _finder;
  final int limit;
  Timer? _timer;
  bool _disposed = false;
  String _query = '';
  SuggestionKind? _kind;

  /// Answers so far, so deleting a letter costs nothing.
  final Map<String, List<Suggestion>> _answers = {};

  /// Null until there is something to say about the current words.
  List<Suggestion>? _found;
  bool _loading = false;
  bool _failed = false;

  String get query => _query;
  List<Suggestion>? get found => _found;
  bool get loading => _loading;
  bool get failed => _failed;

  static String normal(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  String _key() => '${_kind?.name}:$_query';

  void search(String text, {SuggestionKind? kind}) {
    final query = normal(text);
    if (query == _query && kind == _kind && !_failed) return;
    _timer?.cancel();
    final sameKind = kind == _kind;
    _query = query;
    _kind = kind;
    _failed = false;
    final known = _answers[_key()];
    if (query.length < minLength) {
      _found = null;
      _loading = false;
    } else if (known != null) {
      _found = known;
      _loading = false;
    } else {
      // Until the answer comes, what is on screen and still matches stays.
      final still = [
        if (sameKind)
          for (final row in _found ?? const <Suggestion>[])
            if (row.name.toLowerCase().contains(query)) row,
      ];
      _found = still.isEmpty ? null : still;
      _loading = true;
      _timer = Timer(_pause, () => unawaited(_ask()));
    }
    notifyListeners();
  }

  Future<void> _ask() async {
    final key = _key();
    List<Suggestion>? rows;
    try {
      rows = (await _finder.suggest(_query, kind: _kind)).take(limit).toList();
      _answers[key] = rows;
    } catch (_) {
      // Said on the page; typing on tries again.
    }
    if (_disposed || _key() != key) return;
    _loading = false;
    _failed = rows == null;
    _found = rows;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

class _SubjectSearchState extends State<SubjectSearch> {
  final _text = TextEditingController();
  late final SuggestionSearch _search = SuggestionSearch(widget.finder)
    ..addListener(_changed);
  int _marked = 0;

  List<Suggestion>? get _found => _search.found;
  bool get _loading => _search.loading;
  bool get _failed => _search.failed;
  String get _query => _search.query;

  void _changed() => setState(() => _marked = 0);

  void _onChanged() => _search.search(
        _text.text,
        kind: widget.filmsOnly ? SuggestionKind.film : null,
      );

  @override
  void didUpdateWidget(SubjectSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filmsOnly != widget.filmsOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onChanged();
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _text.dispose();
    super.dispose();
  }

  List<SubjectExtra> get _extras => _query.length < SuggestionSearch.minLength
      ? const []
      : widget.extras?.call(_query) ?? const [];

  void _pick(Suggestion row) => widget.onPicked(row);

  void _pickMarked() {
    final extras = _extras;
    final rows = _found ?? const <Suggestion>[];
    if (_marked < extras.length) {
      extras[_marked].onPicked();
    } else if (_marked - extras.length < rows.length) {
      _pick(rows[_marked - extras.length]);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || HardwareKeyboard.instance.isControlPressed) {
      return KeyEventResult.ignored;
    }
    final count = _extras.length + (_found?.length ?? 0);
    final key = event.logicalKey;
    if (count > 0 && key == LogicalKeyboardKey.arrowDown) {
      setState(() => _marked = (_marked + 1) % count);
    } else if (count > 0 && key == LogicalKeyboardKey.arrowUp) {
      setState(() => _marked = (_marked - 1 + count) % count);
    } else if (count > 0 &&
        key == LogicalKeyboardKey.enter &&
        !HardwareKeyboard.instance.isMetaPressed) {
      _pickMarked();
    } else if (key == LogicalKeyboardKey.escape && _text.text.isNotEmpty) {
      _text.clear();
      _onChanged();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = _found;
    final extras = _extras;
    InputBorder border(Color color, [double width = 1]) => widget.bare
        ? InputBorder.none
        : OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: color, width: width),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: Semantics(
            label: widget.hint,
            child: TextField(
              key: const ValueKey('subject-search'),
              controller: _text,
              autocorrect: false,
              enableSuggestions: false,
              cursorColor: HomeLook.accent,
              style: HomeLook.text(17, color: HomeLook.ink),
              onChanged: (_) => _onChanged(),
              onSubmitted: (_) => _pickMarked(),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: HomeLook.text(17, color: HomeLook.muted),
                filled: false,
                isDense: true,
                border: border(HomeLook.muted),
                enabledBorder: border(HomeLook.muted),
                focusedBorder: border(HomeLook.accent, 2),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: widget.bare
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(end: 14),
                        child: Icon(BootstrapIcons.search,
                            size: 18, color: HomeLook.muted),
                      )
                    : Icon(BootstrapIcons.search,
                        size: 17, color: HomeLook.muted),
                prefixIconConstraints:
                    widget.bare ? const BoxConstraints() : null,
                suffixIcon: _loading
                    ? Padding(
                        padding: const EdgeInsets.all(15),
                        child: SizedBox.square(
                          dimension: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: HomeLook.accent),
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
        if (_failed ||
            (rows != null && rows.isEmpty && extras.isEmpty && !_loading))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _failed
                    ? l10n.topicSearchFailed
                    : l10n.composerNothingFound(_text.text.trim()),
                key: const ValueKey('subject-none'),
                style: HomeLook.text(15, color: HomeLook.muted),
              ),
            ),
          ),
        if (extras.isNotEmpty || (rows != null && rows.isNotEmpty)) ...[
          const SizedBox(height: 6),
          for (final (i, extra) in extras.indexed)
            MouseRegion(
              onEnter: (_) => setState(() => _marked = i),
              child: _FoundRow(
                id: extra.id,
                name: extra.name,
                detail: extra.detail,
                picture: Icon(extra.icon, size: 20, color: HomeLook.muted),
                query: _query,
                marked: i == _marked,
                onTap: extra.onPicked,
              ),
            ),
          for (final (i, row) in (rows ?? const <Suggestion>[]).indexed)
            MouseRegion(
              onEnter: (_) => setState(() => _marked = extras.length + i),
              child: SuggestionRow(
                row: row,
                query: _query,
                marked: extras.length + i == _marked,
                onTap: () => _pick(row),
              ),
            ),
        ],
      ],
    );
  }
}

/// One suggestion: its picture, its name with the typed letters in bold,
/// and what it is.
class SuggestionRow extends StatelessWidget {
  const SuggestionRow({
    super.key,
    required this.row,
    required this.query,
    required this.marked,
    required this.onTap,
  });

  final Suggestion row;
  final String query;
  final bool marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (id, picture, detail) = switch (row) {
      FilmSuggestion(:final film) => (
          film.id,
          FilmPoster(
            film: Film(
                imdbId: film.id, title: film.title, posterUrl: film.posterUrl),
            width: 34,
            radius: 4,
          ) as Widget,
          film.year == null
              ? l10n.createStepFilm
              : '${l10n.createStepFilm}, ${film.year}',
        ),
      PersonSuggestion(:final person) => (
          person.id,
          PersonPhoto(person: person, width: 42, height: 42, radius: 21),
          personJob(l10n, person),
        ),
    };
    return _FoundRow(
      id: id,
      name: row.name,
      detail: detail,
      picture: picture,
      query: query,
      marked: marked,
      onTap: onTap,
    );
  }
}

class _FoundRow extends StatelessWidget {
  const _FoundRow({
    required this.id,
    required this.name,
    required this.detail,
    required this.picture,
    required this.query,
    required this.marked,
    required this.onTap,
  });

  final String id;
  final String name;
  final String detail;
  final Widget picture;
  final String query;
  final bool marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CalmTap(
      key: ValueKey('subject-$id'),
      onTap: onTap,
      selected: marked,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: marked ? HomeLook.soft : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(width: 44, height: 51, child: Center(child: picture)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(children: _emphasised(name, query)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(15, color: HomeLook.ink),
                  ),
                  if (detail.isNotEmpty)
                    Text(detail,
                        style: HomeLook.text(13, color: HomeLook.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// [name] with the typed letters in bold.
  static List<TextSpan> _emphasised(String name, String query) {
    final at = query.isEmpty ? -1 : name.toLowerCase().indexOf(query);
    if (at < 0 || at + query.length > name.length) {
      return [TextSpan(text: name)];
    }
    final end = at + query.length;
    return [
      TextSpan(text: name.substring(0, at)),
      TextSpan(
        text: name.substring(at, end),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      TextSpan(text: name.substring(end)),
    ];
  }
}
