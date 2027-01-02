import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../find/data/recent_searches_store.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../home/views/widgets/calm/ios_parts.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../social/data/social_models.dart';
import '../../data/challenge_repository.dart';
import 'challenge_card.dart';
import 'challenge_track.dart';
import 'watch_challenge_card.dart' show challengeCopy;

/// Those of [challenges] that [query] finds: every word must be in the name,
/// text, maker or a film. Says which film when only that matched.
/// The server does the same for the challenges of others.
List<WatchChallenge> searchChallenges(
  List<WatchChallenge> challenges, {
  required AppLocalizations l10n,
  required String query,
}) {
  final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
  final found = <WatchChallenge>[];
  for (final c in challenges) {
    final copy = c.name == null ? challengeCopy(l10n, c.key) : null;
    final shown = [
      challengeName(l10n, c),
      copy?.blurb,
      c.description,
      c.owner?.username,
    ].nonNulls.join(' ').toLowerCase();
    final hidden = [
      for (final word in words)
        if (!shown.contains(word)) word,
    ];
    if (hidden.isEmpty) {
      found.add(c);
      continue;
    }
    for (final film in c.films) {
      if (hidden.every(film.title.toLowerCase().contains)) {
        found.add(c.withMatch(film.title));
        break;
      }
    }
  }
  return found;
}

/// A film that is in challenges, or someone who made some.
class ChallengeFilmHit {
  const ChallengeFilmHit(this.film, this.count);

  final ChallengeFilm film;
  final int count;
}

class ChallengePersonHit {
  const ChallengePersonHit(this.user, this.count);

  final SocialUser user;
  final int count;
}

/// What the search offers for the words typed so far.
class ChallengeSuggestions {
  const ChallengeSuggestions({
    this.challenges = const [],
    this.films = const [],
    this.people = const [],
    this.completion,
  });

  /// From [challenges], which may hold one more than once. Best first: those
  /// that start with the words, then the rest, then those found by a film.
  factory ChallengeSuggestions.of(
    List<WatchChallenge> challenges, {
    required AppLocalizations l10n,
    required String query,
  }) {
    final typed = query.trimLeft().toLowerCase();
    final words = typed.trim();
    if (words.isEmpty) return const ChallengeSuggestions();
    final keys = <String>{};
    final all = [
      for (final c in challenges)
        if (keys.add(c.key)) c,
    ];
    final parts = words.split(RegExp(r'\s+'));
    // Starts with it, a word of it does, or it is somewhere inside one. The
    // last says little about one or two letters, so those leave it out.
    int? rank(String text) {
      final lower = text.toLowerCase();
      if (lower.startsWith(words)) return 0;
      if (!parts.every(lower.contains)) return null;
      final starts = ' ${lower.replaceAll(RegExp(r'[\s_\-:.,()]+'), ' ')}';
      if (parts.every((part) => starts.contains(' $part'))) return 1;
      return words.length < 3 ? null : 2;
    }

    final films = <String, ChallengeFilmHit>{};
    final people = <int, ChallengePersonHit>{};
    for (final c in all) {
      for (final film in c.films) {
        if (rank(film.title) == null) continue;
        films[film.filmId] =
            ChallengeFilmHit(film, (films[film.filmId]?.count ?? 0) + 1);
      }
      if (c.owner case final owner? when rank(owner.username) != null) {
        people[owner.id] =
            ChallengePersonHit(owner, (people[owner.id]?.count ?? 0) + 1);
      }
    }
    // Named so, then found by its text or maker, then by a film.
    int? place(WatchChallenge c) {
      final named = rank(challengeName(l10n, c));
      if (named != null) return named;
      if (c.match case final film?) return rank(film) == null ? null : 4;
      return words.length < 3 ? null : 3;
    }

    final found = _sorted(
      searchChallenges(all, l10n: l10n, query: words)
          .where((c) => place(c) != null),
      (a, b) => place(a)!.compareTo(place(b)!),
    ).take(4).toList();
    final filmHits = _sorted(films.values, (a, b) {
      final order = rank(a.film.title)!.compareTo(rank(b.film.title)!);
      return order != 0 ? order : b.count.compareTo(a.count);
    }).take(3).toList();
    final personHits = _sorted(
      people.values,
      (a, b) => rank(a.user.username)!.compareTo(rank(b.user.username)!),
    ).take(3).toList();

    String? completion;
    for (final name in [
      for (final c in found) challengeName(l10n, c),
      for (final hit in filmHits) hit.film.title,
      for (final hit in personHits) hit.user.username,
    ]) {
      if (typed.length > 1 &&
          name.length > typed.length &&
          name.toLowerCase().startsWith(typed)) {
        completion = name;
        break;
      }
    }
    return ChallengeSuggestions(
      challenges: found,
      films: filmHits,
      people: personHits,
      completion: completion,
    );
  }

  final List<WatchChallenge> challenges;
  final List<ChallengeFilmHit> films;
  final List<ChallengePersonHit> people;

  /// The name being typed, whole.
  final String? completion;

  /// Keeps equals in their order, which [List.sort] does not promise.
  static List<T> _sorted<T>(Iterable<T> items, int Function(T a, T b) by) {
    final rows = items.indexed.toList()
      ..sort((a, b) {
        final order = by(a.$2, b.$2);
        return order != 0 ? order : a.$1.compareTo(b.$1);
      });
    return [for (final (_, item) in rows) item];
  }
}

/// The search of the Challenges page, with a panel under it. Before typing:
/// what was searched for before and the challenges most people are in. While
/// typing: challenges, films in them and people who make them, and the rest
/// of the word in grey, which Tab or the arrow key takes. Down and Up move,
/// Enter picks, Escape clears and then closes.
///
/// Picking a challenge opens it; a film or a person fills the field and
/// searches for it.
class ChallengeSearch extends StatefulWidget {
  const ChallengeSearch({
    super.key,
    required this.controller,
    required this.known,
    required this.found,
    required this.searching,
    required this.onTyped,
    required this.onSearch,
    required this.onOpen,
    this.recent,
  });

  final TextEditingController controller;

  /// Challenges the page already has, searched at once.
  final List<WatchChallenge> known;

  /// What the server found for the words typed.
  final List<WatchChallenge> found;
  final bool searching;
  final ValueChanged<String> onTyped;

  /// Shows all results for the words typed.
  final VoidCallback onSearch;
  final ValueChanged<WatchChallenge> onOpen;
  final RecentSearchesStore? recent;

  @override
  State<ChallengeSearch> createState() => _ChallengeSearchState();
}

class _ChallengeSearchState extends State<ChallengeSearch> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _focus = FocusNode();
  final _panelFocus = FocusNode(skipTraversal: true, canRequestFocus: false);
  final _markedKey = GlobalKey();
  late final RecentSearchesStore _store =
      widget.recent ?? RecentSearchesStore(key: 'recent_challenge_searches');
  List<String> _recent = const [];

  /// The row the arrow keys are on; -1 for the words themselves.
  int _marked = -1;

  String get _text => widget.controller.text;
  bool get _typed => _text.trim().isNotEmpty;

  ChallengeSuggestions get _suggestions => ChallengeSuggestions.of(
        [...widget.known, ...widget.found],
        l10n: context.l10n,
        query: _text,
      );

  List<WatchChallenge> get _popular {
    final keys = <String>{};
    return ([
      for (final c in widget.known)
        if (keys.add(c.key)) c,
    ]..sort((a, b) => b.participants.compareTo(a.participants)))
        .take(4)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    _panelFocus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.dispose();
    _panelFocus.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      if (!_portal.isShowing) unawaited(_open());
      return;
    }
    // Tab may be moving into the panel: decide once it has landed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_focus.hasFocus && !_panelFocus.hasFocus) _close();
    });
  }

  Future<void> _open() async {
    setState(() {
      _marked = -1;
      _portal.show();
    });
    final recent = await _store.load();
    if (mounted) setState(() => _recent = recent);
  }

  /// Leaves the field; words left in it are searched for.
  void _close() {
    if (!_portal.isShowing) return;
    setState(_portal.hide);
    _focus.unfocus();
    widget.onSearch();
  }

  void _setText(String text) {
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _marked = -1;
    widget.onTyped(text);
  }

  void _clear() {
    _setText('');
    _focus.requestFocus();
  }

  void _searchFor(String words) {
    _setText(words);
    if (words.trim().isNotEmpty) unawaited(_store.add(words));
    _close();
  }

  void _openChallenge(WatchChallenge challenge) {
    if (_typed) {
      unawaited(_store.add(challengeName(context.l10n, challenge)));
      _setText('');
    }
    _close();
    widget.onOpen(challenge);
  }

  /// Every row in order.
  List<VoidCallback> get _picks {
    if (!_typed) {
      return [for (final c in _popular) () => _openChallenge(c)];
    }
    final offered = _suggestions;
    return [
      for (final c in offered.challenges) () => _openChallenge(c),
      for (final hit in offered.films) () => _searchFor(hit.film.title),
      for (final hit in offered.people) () => _searchFor(hit.user.username),
      () => _searchFor(_text.trim()),
    ];
  }

  void _submit() {
    final picks = _picks;
    if (_marked >= 0 && _marked < picks.length) {
      picks[_marked]();
    } else {
      _searchFor(_text.trim());
    }
  }

  void _mark(int index) {
    setState(() => _marked = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _markedKey.currentContext;
      if (row == null || !row.mounted) return;
      unawaited(Scrollable.ensureVisible(row,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd));
      unawaited(Scrollable.ensureVisible(row,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart));
    });
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || !_portal.isShowing) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      final count = _picks.length;
      if (count == 0) return KeyEventResult.ignored;
      final down = key == LogicalKeyboardKey.arrowDown;
      // Through the rows and back to the words themselves.
      _mark((_marked + 1 + (down ? 1 : -1) + count + 1) % (count + 1) - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter && _focus.hasFocus) {
      _submit();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _text.isEmpty ? _close() : _clear();
      return KeyEventResult.handled;
    }
    final forward = Directionality.of(context) == TextDirection.rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final modified = HardwareKeyboard.instance.isShiftPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isControlPressed;
    final rest = _rest;
    if (rest != null &&
        !modified &&
        (key == LogicalKeyboardKey.tab || key == forward)) {
      // With the name's own capitals.
      setState(() => _setText(_suggestions.completion ?? _text + rest));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// What is missing from the name being typed, with the cursor at the end.
  String? get _rest {
    final value = widget.controller.value;
    if (!_focus.hasFocus ||
        !value.selection.isCollapsed ||
        value.selection.extentOffset != value.text.length ||
        // Longer text may have scrolled in a narrow field.
        value.text.length > 28 ||
        value.text.startsWith(' ')) {
      return null;
    }
    final name = _suggestions.completion;
    // A name that runs against the page's direction would push the words
    // typed aside.
    if (name == null ||
        intl.Bidi.detectRtlDirectionality(name) !=
            (Directionality.of(context) == TextDirection.rtl)) {
      return null;
    }
    return name.substring(value.text.length);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => CompositedTransformTarget(
          link: _link,
          child: OverlayPortal(
            controller: _portal,
            overlayChildBuilder: (_) => _panel(constraints.maxWidth),
            child: TapRegion(
              groupId: this,
              onTapOutside: (_) => _close(),
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: _onKey,
                child: _field(),
              ),
            ),
          ),
        ),
      );

  Widget _field() {
    final l10n = context.l10n;
    final style = HomeLook.text(17, color: HomeLook.ink);
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        TextField(
          key: const Key('challenges-search'),
          groupId: this,
          controller: widget.controller,
          focusNode: _focus,
          autocorrect: false,
          enableSuggestions: false,
          onTap: () {
            if (!_portal.isShowing) unawaited(_open());
          },
          onChanged: (text) {
            setState(() => _marked = -1);
            widget.onTyped(text);
          },
          onSubmitted: (_) => _submit(),
          textInputAction: TextInputAction.search,
          style: style,
          decoration: _shape(authFieldDecoration(
            context,
            hint: l10n.challengesFind,
            icon:
                iosIcon(context, CupertinoIcons.search, BootstrapIcons.search),
            suffix: _text.isEmpty
                ? null
                : IconButton(
                    key: const Key('challenges-search-clear'),
                    tooltip: l10n.challengesClearSearch,
                    icon: Icon(BootstrapIcons.x_lg,
                        size: 16, color: HomeLook.muted),
                    onPressed: _clear,
                  ),
          ).copyWith(
            // The same room on every device, so the completion can line up.
            prefixIconConstraints:
                const BoxConstraints.tightFor(width: 48, height: 48),
          )),
        ),
        // Follows the cursor as it moves without the text changing.
        ListenableBuilder(
          listenable: Listenable.merge([widget.controller, _focus]),
          builder: (context, _) {
            final rest = _rest;
            if (rest == null) return const SizedBox.shrink();
            return IgnorePointer(
              child: ExcludeSemantics(
                child: Padding(
                  // Over the field's own text, after its icon.
                  padding: const EdgeInsetsDirectional.only(start: 52, end: 48),
                  child: Text.rich(
                    key: const Key('challenges-completion'),
                    TextSpan(children: [
                      TextSpan(
                        text: _text,
                        style: const TextStyle(color: Colors.transparent),
                      ),
                      TextSpan(
                          text: rest, style: TextStyle(color: HomeLook.muted)),
                    ]),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: style,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  InputDecoration _shape(InputDecoration field) => isGlassLook(context)
      ? iosSearchShape(field).copyWith(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12))
      : field;

  Widget _panel(double width) {
    final window = MediaQuery.sizeOf(context);
    final box = context.findRenderObject();
    final bottom = box is RenderBox && box.hasSize && box.attached
        ? box.localToGlobal(Offset(0, box.size.height)).dy
        : 0.0;
    final room = window.height -
        MediaQueryData.fromView(View.of(context)).viewInsets.bottom -
        bottom -
        24;
    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomCenter,
        followerAnchor: Alignment.topCenter,
        offset: const Offset(0, 8),
        child: TextFieldTapRegion(
          groupId: this,
          child: Focus(
            focusNode: _panelFocus,
            onKeyEvent: _onKey,
            child: CalmReveal(
              child: Material(
                key: const Key('challenge-suggestions'),
                color: isGlassLook(context) ? HomeLook.raised : HomeLook.card,
                elevation: 12,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(isGlassLook(context) ? 24 : 16),
                  side: BorderSide(color: HomeLook.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(maxHeight: room.clamp(160.0, 560.0)),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(8),
                    child: _typed ? _offers() : _start(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _start() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_recent.isNotEmpty) ...[
          _heading(
            l10n.searchRecent,
            trailing: CalmPill(
              key: const Key('challenge-recent-clear'),
              text: l10n.searchClearRecent,
              height: 36,
              onTap: () async {
                final left = await _store.clear();
                if (mounted) setState(() => _recent = left);
                _focus.requestFocus();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final words in _recent.take(6))
                  CalmPill(
                    key: ValueKey('challenge-recent-$words'),
                    icon: BootstrapIcons.clock_history,
                    text: words,
                    tone: CalmPillTone.outline,
                    height: 38,
                    onTap: () => _searchFor(words),
                  ),
              ],
            ),
          ),
        ],
        if (_popular.isNotEmpty) ...[
          _heading(l10n.challengeSuggestPopular),
          for (final (i, c) in _popular.indexed) _challengeRow(i, c),
        ],
      ],
    );
  }

  Widget _offers() {
    final l10n = context.l10n;
    final offered = _suggestions;
    final ChallengeSuggestions(:challenges, :films, :people) = offered;
    final nothing = challenges.isEmpty && films.isEmpty && people.isEmpty;
    if (nothing) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Semantics(
          liveRegion: true,
          child: widget.searching
              ? const LinearProgressIndicator(minHeight: 2)
              : Text(
                  l10n.challengesNothingFound(_text.trim()),
                  key: const Key('challenge-suggest-nothing'),
                  style: HomeLook.text(15, color: HomeLook.muted),
                ),
        ),
      );
    }
    final filmsFrom = challenges.length;
    final peopleFrom = filmsFrom + films.length;
    final last = peopleFrom + people.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in challenges.indexed) _challengeRow(i, c),
        if (films.isNotEmpty) ...[
          _heading(l10n.challengeFilms),
          for (final (i, hit) in films.indexed)
            _row(
              key: 'challenge-suggest-film-${hit.film.filmId}',
              index: filmsFrom + i,
              picture: _poster(hit.film.posterUrl),
              title: hit.film.title,
              detail: l10n.challengeSuggestIn(hit.count),
            ),
        ],
        if (people.isNotEmpty) ...[
          _heading(l10n.challengePeople),
          for (final (i, hit) in people.indexed)
            _row(
              key: 'challenge-suggest-person-${hit.user.id}',
              index: peopleFrom + i,
              picture: ChallengeFace(user: hit.user, size: 40),
              title: hit.user.username,
              detail: l10n.challengeSuggestMade(hit.count),
            ),
        ],
        const SizedBox(height: 4),
        Divider(height: 1, color: HomeLook.line),
        const SizedBox(height: 4),
        _row(
          key: 'challenge-suggest-all',
          index: last,
          picture:
              Icon(BootstrapIcons.search, size: 16, color: HomeLook.accent),
          title: l10n.searchSeeAll(_text.trim()),
          highlight: false,
        ),
      ],
    );
  }

  Widget _heading(String text, {Widget? trailing}) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(text,
                      style: HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.muted)),
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      );

  Widget _poster(String? url) => SizedBox(
        width: 34,
        height: 51,
        child: CalmPoster(title: '', url: url, radius: 4),
      );

  Widget _challengeRow(int index, WatchChallenge c) {
    final l10n = context.l10n;
    return _row(
      key: 'challenge-suggest-${c.key}',
      index: index,
      picture: _poster(c.films.firstOrNull?.posterUrl),
      title: challengeName(l10n, c),
      detail: switch (c) {
        WatchChallenge(:final match?) => l10n.challengeIncludes(match),
        WatchChallenge(:final owner?) => '${l10n.listBy(owner.username)}, '
            '${l10n.listFilmCount(c.total)}',
        _ => l10n.listFilmCount(c.total),
      },
      trailing: c.isPrivate
          ? Icon(BootstrapIcons.lock_fill,
              size: 14,
              color: HomeLook.muted,
              semanticLabel: l10n.challengePrivate)
          : c.faces.isEmpty
              ? null
              : ChallengeFaces(users: c.faces.take(3).toList(), size: 26),
    );
  }

  Widget _row({
    required String key,
    required int index,
    required Widget picture,
    required String title,
    String? detail,
    Widget? trailing,
    bool highlight = true,
  }) {
    final on = index == _marked;
    final style =
        HomeLook.text(15, weight: FontWeight.w500, color: HomeLook.ink);
    return MouseRegion(
      // Only a mouse that moves: one that rests here must not change what
      // Enter does.
      onHover: (_) {
        if (!on) setState(() => _marked = index);
      },
      child: KeyedSubtree(
        key: on ? _markedKey : null,
        child: CalmTap(
          key: ValueKey(key),
          onTap: () => _picks[index](),
          radius: 10,
          selected: on,
          builder: (context, _) => Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: on ? HomeLook.soft : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(width: 40, child: Center(child: picture)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        highlight && _typed
                            ? markWords(title, _text)
                            : TextSpan(text: title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(13, color: HomeLook.muted),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 12),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [text] with every word of [query] in bold.
TextSpan markWords(String text, String query) {
  final words = [
    for (final word in query.trim().split(RegExp(r'\s+')))
      if (word.isNotEmpty) RegExp.escape(word),
  ]..sort((a, b) => b.length.compareTo(a.length));
  if (words.isEmpty) return TextSpan(text: text);
  final spans = <TextSpan>[];
  var from = 0;
  for (final match
      in RegExp(words.join('|'), caseSensitive: false).allMatches(text)) {
    if (match.start > from) {
      spans.add(TextSpan(text: text.substring(from, match.start)));
    }
    spans.add(TextSpan(
      text: match[0],
      style: const TextStyle(fontWeight: FontWeight.w600),
    ));
    from = match.end;
  }
  spans.add(TextSpan(text: text.substring(from)));
  return TextSpan(children: spans);
}
