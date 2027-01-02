import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/motion.dart';
import '../../../../core/ios_motion.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/session.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../browse/data/browse_repository.dart';
import '../../../browse/domain/browse_option.dart';
import '../../../browse/views/browse_films_screen.dart';
import '../../../browse/views/browse_menu.dart' show browseLanguageName;
import '../../../browse/views/browse_takes_screen.dart';
import '../../../browse/views/browse_years_screen.dart';
import '../../../film_reviews/domain/take_tag.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_posts.dart'
    show openTopicPerson, topicIcon;
import '../../../home/views/widgets/calm/subject_search.dart';
import '../../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../../../profile/views/profile_screen.dart';
import '../../../social/data/social_models.dart';
import '../../../social/data/social_repository.dart';
import '../../data/find_repository.dart';
import '../../data/recent_searches_store.dart';
import '../../data/suggestion.dart';
import 'people_search.dart';

enum _Scope { all, films, crew, members }

/// The top bar's search: a field whose panel opens under it, so nobody
/// leaves their page to look something up.
///
/// Before typing it offers recent searches and ways to browse; year, genre,
/// streaming service, country and language open inside the panel. From two
/// letters on it suggests films, the people who make them and members. Down
/// and Up move, Enter opens, Escape steps back and then closes.
class SearchDropdown extends StatefulWidget {
  const SearchDropdown({
    super.key,
    required this.focusNode,
    required this.pageContext,
    required this.onSeeAll,
    this.finder,
    this.social,
    this.browse,
    this.recent,
  });

  /// Focusing it opens the panel.
  final FocusNode focusNode;

  /// Where pages open: the centre column, not the bar.
  final BuildContext Function() pageContext;

  /// Opens the search page with the words typed.
  final ValueChanged<String> onSeeAll;

  final FindRepository? finder;
  final SocialRepository? social;
  final BrowseRepository? browse;
  final RecentSearchesStore? recent;

  @override
  State<SearchDropdown> createState() => _SearchDropdownState();
}

class _SearchDropdownState extends State<SearchDropdown> {
  static const _panelWidth = 680.0;

  /// Of the field while nobody searches; it opens to the panel's width.
  static const _restWidth = 460.0;
  static const _membersInAll = 3;

  final _text = TextEditingController();
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _panelFocus = FocusNode(skipTraversal: true, canRequestFocus: false);
  final _scroll = ScrollController();
  late final BrowseRepository _browse = widget.browse ?? ApiBrowseRepository();
  late final RecentSearchesStore _store =
      widget.recent ?? RecentSearchesStore();
  late final SuggestionSearch _suggestions =
      SuggestionSearch(widget.finder ?? FindRepository(), limit: 8)
        ..addListener(_changed);
  late final PeopleSearch _members =
      PeopleSearch(widget.social ?? SocialRepository())..addListener(_changed);

  List<String> _recent = const [];
  _Scope _scope = _Scope.all;
  _Category? _category;
  int _marked = 0;
  final _markedKey = GlobalKey();

  /// Moves the mark and keeps it in sight.
  void _mark(int index) {
    setState(() => _marked = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _markedKey.currentContext;
      if (row == null || !row.mounted) return;
      final position = Scrollable.of(row).position;
      final box = row.findRenderObject()!;
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        unawaited(position.ensureVisible(box, alignmentPolicy: policy));
      }
    });
  }

  bool get _typed =>
      SuggestionSearch.normal(_text.text).length >= SuggestionSearch.minLength;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
    _panelFocus.addListener(_onFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    _suggestions.dispose();
    _members.dispose();
    _panelFocus.dispose();
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() => _marked = 0);
  }

  void _onFocus() {
    if (widget.focusNode.hasFocus) {
      if (!_portal.isShowing) _open();
    } else {
      // Tab may be moving into the panel: decide once it has landed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.focusNode.hasFocus && !_panelFocus.hasFocus) {
          _close();
        }
      });
    }
    setState(() {});
  }

  Future<void> _open() async {
    setState(_portal.show);
    final recent = await _store.load();
    if (mounted) setState(() => _recent = recent);
  }

  void _close() {
    widget.focusNode.unfocus();
    if (_portal.isShowing) _portal.hide();
    setState(() => _category = null);
  }

  void _onText() {
    _category = null;
    final kind = switch (_scope) {
      _Scope.films => SuggestionKind.film,
      _Scope.crew => SuggestionKind.person,
      _ => null,
    };
    // Members come from another place; no need to ask for films too.
    _suggestions.search(_scope == _Scope.members ? '' : _text.text, kind: kind);
    final members = Session.isLoggedIn &&
        (_scope == _Scope.all || _scope == _Scope.members);
    _members.search(members ? _text.text : '');
    setState(() => _marked = 0);
  }

  void _setText(String text) {
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.focusNode.requestFocus();
    _onText();
  }

  void _choose(_Scope scope) {
    setState(() => _scope = scope);
    widget.focusNode.requestFocus();
    _onText();
  }

  // --- What can be picked -------------------------------------------------

  List<Suggestion> get _found => _suggestions.found ?? const [];

  List<SocialUser> get _people => (_members.people ?? const <SocialUser>[])
      .take(_scope == _Scope.members ? 10 : _membersInAll)
      .toList();

  /// Every row in order, "See all" last.
  List<VoidCallback> get _picks => [
        for (final row in _found) () => _pick(row),
        for (final person in _people) () => _pickMember(person),
        if (_scope != _Scope.members) _seeAll,
      ];

  void _leave(String? remember) {
    if (remember != null) unawaited(_store.add(remember));
    _text.clear();
    _onText();
    _close();
  }

  void _pick(Suggestion row) {
    _leave(row.name);
    final page = widget.pageContext();
    switch (row) {
      case FilmSuggestion(:final film):
        openOverview(
          page,
          Film(imdbId: film.id, title: film.title, posterUrl: film.posterUrl),
        );
      case PersonSuggestion(:final person):
        openTopicPerson(page, person);
    }
  }

  void _pickMember(SocialUser person) {
    _leave(person.username);
    _push(ProfileScreen(userId: person.id));
  }

  void _seeAll() {
    final words = _text.text.trim();
    if (words.isEmpty) return;
    _leave(words);
    widget.onSeeAll(words);
  }

  void _push(Widget page) =>
      unawaited(Navigator.of(widget.pageContext()).push<void>(
        MaterialPageRoute<void>(builder: (_) => page),
      ));

  /// Lists behind the browse choices are for members, as on the search page.
  void _openList(String reason, Widget page) {
    _leave(null);
    unawaited(requireAuth(
      widget.pageContext(),
      reason: reason,
      action: () async {
        if (mounted) _push(page);
      },
    ));
  }

  // --- Keyboard -----------------------------------------------------------

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final picks = _typed ? _picks : const <VoidCallback>[];
    if (picks.isNotEmpty && key == LogicalKeyboardKey.arrowDown) {
      _mark((_marked + 1) % picks.length);
    } else if (picks.isNotEmpty && key == LogicalKeyboardKey.arrowUp) {
      _mark((_marked - 1 + picks.length) % picks.length);
    } else if (key == LogicalKeyboardKey.enter) {
      _submit();
    } else if (key == LogicalKeyboardKey.escape) {
      if (_category != null) {
        _show(null);
      } else if (_text.text.isNotEmpty) {
        _setText('');
      } else {
        _close();
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _submit() {
    if (!_typed) return;
    final picks = _picks;
    if (_marked < picks.length) picks[_marked]();
  }

  void _show(_Category? category) {
    setState(() => _category = category);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    widget.focusNode.requestFocus();
  }

  // --- Looks --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _panel,
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) {
            if (_portal.isShowing) _close();
          },
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: _field(),
          ),
        ),
      ),
    );
  }

  Widget _field() {
    final l10n = context.l10n;
    final active = _portal.isShowing;
    final style = HomeLook.text(16, color: HomeLook.ink);
    const clear = OutlineInputBorder(borderSide: BorderSide.none);
    return AnimatedContainer(
      duration: motionDuration(context, IosMotion.move),
      curve: IosMotion.smooth,
      width: active ? _panelWidth : _restWidth,
      height: 48,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: active
            ? Border.all(
                color: HomeLook.accent.withValues(alpha: .7), width: 1.5)
            : null,
      ),
      child: GlassSurface(
        radius: 24,
        child: Semantics(
          label: l10n.searchAllHint,
          child: TextField(
            key: const ValueKey('calm-search'),
            groupId: this,
            controller: _text,
            focusNode: widget.focusNode,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            cursorColor: HomeLook.accent,
            style: style,
            onTap: () {
              if (!_portal.isShowing) unawaited(_open());
            },
            onChanged: (_) => _onText(),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: l10n.searchAllHint,
              hintStyle: style.copyWith(color: HomeLook.muted),
              isDense: true,
              filled: false,
              hoverColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: clear,
              enabledBorder: clear,
              focusedBorder: clear,
              prefixIcon: Icon(platformIcon(context, BootstrapIcons.search),
                  size: 18, color: active ? HomeLook.ink : HomeLook.muted),
              suffixIcon: _suffix(active),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _suffix(bool active) {
    if (_suggestions.loading || _members.loading) {
      return Padding(
        padding: const EdgeInsets.all(15),
        child: SizedBox.square(
          dimension: 14,
          child:
              CircularProgressIndicator(strokeWidth: 2, color: HomeLook.accent),
        ),
      );
    }
    if (_text.text.isNotEmpty) {
      return IconButton(
        key: const ValueKey('search-clear'),
        tooltip: context.l10n.findSearchClear,
        onPressed: () => _setText(''),
        icon: Icon(platformIcon(context, BootstrapIcons.x_lg),
            size: 15, color: HomeLook.muted),
      );
    }
    if (active) return null;
    // The key that opens search from anywhere on the page.
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 14),
      child: Align(
        widthFactor: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: BoxDecoration(
            color: HomeLook.fill,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text('/',
              style: HomeLook.text(12,
                  weight: FontWeight.w500, color: HomeLook.muted)),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final width = math.min(_panelWidth, window.width - 32);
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
              child: GlassSurface(
                key: const ValueKey('search-panel'),
                radius: 26,
                dense: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(
                        220,
                        window.height - HomeLook.barHeight - 40,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _scopes(),
                          ),
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(10, 4, 10, 14),
                            child: _typed
                                ? _results()
                                : _category == null
                                    ? _start()
                                    : _CategoryView(
                                        key: ValueKey(_category),
                                        category: _category!,
                                        onBack: () => _show(null),
                                        onPick: (choice) => _openList(
                                          context.l10n.authReasonSearch,
                                          choice.page(),
                                        ),
                                      ),
                          ),
                        ),
                        if (_typed && _scope != _Scope.members) _footer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scopes() {
    final l10n = context.l10n;
    return CalmTabs<_Scope>(
      values: [
        _Scope.all,
        _Scope.films,
        _Scope.crew,
        // The server only finds members for members.
        if (Session.isLoggedIn) _Scope.members,
      ],
      selected: _scope,
      label: (scope) => switch (scope) {
        _Scope.all => l10n.exploreFilterAll,
        _Scope.films => l10n.searchTabFilms,
        _Scope.crew => l10n.searchTabCrew,
        _Scope.members => l10n.searchTabMembers,
      },
      keyOf: (scope) => 'search-scope-${scope.name}',
      onSelected: _choose,
    );
  }

  /// Always in sight under the results.
  Widget _footer() {
    final l10n = context.l10n;
    final index = _found.length + _people.length;
    final on = _marked == index;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, thickness: 1, color: HomeLook.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          child: MouseRegion(
            onEnter: (_) => setState(() => _marked = index),
            child: CalmTap(
              key: const ValueKey('search-see-all'),
              onTap: _seeAll,
              selected: on,
              builder: (context, _) => Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: on ? HomeLook.fill : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(platformIcon(context, BootstrapIcons.search),
                        size: 17, color: HomeLook.accent),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.searchSeeAll(_text.text.trim()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.accent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- Before typing ------------------------------------------------------

  Widget _start() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_recent.isNotEmpty) ...[
          _Heading(
            l10n.searchRecent,
            action: l10n.searchClearRecent,
            onAction: () async {
              final left = await _store.clear();
              if (mounted) setState(() => _recent = left);
              widget.focusNode.requestFocus();
            },
          ),
          _pills([
            for (final words in _recent.take(6))
              CalmPill(
                key: ValueKey('search-recent-$words'),
                icon: BootstrapIcons.clock_history,
                text: words,
                tone: CalmPillTone.soft,
                height: 38,
                onTap: () => _setText(words),
              ),
          ]),
          const SizedBox(height: 14),
        ],
        _Heading(l10n.searchBrowseFilms),
        LayoutBuilder(builder: (context, box) {
          final width = box.maxWidth >= 480 ? box.maxWidth / 2 : box.maxWidth;
          return Wrap(
            children: [
              for (final entry in _films(l10n))
                SizedBox(width: width, child: entry),
            ],
          );
        }),
        const SizedBox(height: 14),
        _Heading(l10n.browseSectionTopics),
        _pills([
          for (final (tag, label) in [
            (null, l10n.browseTopTakes),
            (TakeTag.discussion, l10n.exploreFilterDiscussions),
            (TakeTag.question, l10n.browseQuestions),
            (TakeTag.poll, l10n.browsePolls),
            (TakeTag.scene, l10n.browseScenes),
          ])
            CalmPill(
              key: ValueKey('search-topic-${tag?.name ?? 'top'}'),
              icon: tag == null ? BootstrapIcons.trophy : topicIcon(tag),
              text: label,
              tone: CalmPillTone.soft,
              height: 38,
              onTap: () => _openList(
                l10n.authReasonExplore,
                BrowseTakesScreen(
                    title: label, tag: tag, repository: widget.browse),
              ),
            ),
        ]),
      ],
    );
  }

  Widget _pills(List<Widget> pills) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Wrap(spacing: 8, runSpacing: 8, children: pills),
      );

  List<Widget> _films(AppLocalizations l10n) {
    Widget films({
      required String title,
      int? year,
      int? genre,
      int? service,
      String? country,
      String? language,
    }) =>
        BrowseFilmsScreen(
          title: title,
          year: year,
          genreId: genre,
          serviceId: service,
          country: country,
          language: language,
          repository: widget.browse,
        );
    final categories = [
      (
        'year',
        BootstrapIcons.calendar3,
        _Category(l10n.searchByYear, () async => _years(films)),
      ),
      (
        'genre',
        BootstrapIcons.tags,
        _Category(
          l10n.searchByGenre,
          () async => [
            for (final genre in await _browse.fetchGenres())
              _Choice(
                  genre.name, () => films(title: genre.name, genre: genre.id)),
          ],
        ),
      ),
      (
        'streaming',
        BootstrapIcons.tv,
        _Category(
          l10n.searchByStreaming,
          () async => [
            for (final service in await _browse.fetchStreamingServices())
              _Choice(
                service.name,
                () => films(title: service.name, service: service.id),
                imageUrl: service.logoUrl,
              ),
          ],
        ),
      ),
      (
        'country',
        BootstrapIcons.globe2,
        _Category(
          l10n.searchByCountry,
          () async => [
            for (final country in await _browse.fetchCountries())
              _Choice(
                country.name,
                () => films(
                  title: l10n.browseStreamingIn(country.name),
                  country: country.code,
                ),
                imageUrl: country.flagUrl,
              ),
          ],
        ),
      ),
      (
        'language',
        BootstrapIcons.translate,
        _Category(
          l10n.searchByLanguage,
          () async => [
            for (final code in browseLanguageCodes)
              _Choice(
                browseLanguageName(l10n, code),
                () => films(
                  title: browseLanguageName(l10n, code),
                  language: code,
                ),
              ),
          ]..sort((a, b) => a.label.compareTo(b.label)),
        ),
      ),
    ];
    return [
      _BrowseRow(
        key: const ValueKey('search-browse-popular'),
        icon: BootstrapIcons.graph_up_arrow,
        label: l10n.searchPopular,
        onTap: () => _openList(
            l10n.authReasonSearch, films(title: l10n.browsePopularFilms)),
      ),
      for (final (name, icon, category) in categories)
        _BrowseRow(
          key: ValueKey('search-browse-$name'),
          icon: icon,
          label: category.title,
          opens: true,
          onTap: () => _show(category),
        ),
    ];
  }

  /// Newest first; next year too, as many of its films are known.
  static List<_Choice> _years(
    Widget Function({required String title, int? year}) films,
  ) =>
      [
        for (var year = DateTime.now().year + 1;
            year >= BrowseYearsScreen.firstYear;
            year--)
          _Choice('$year', () => films(title: '$year', year: year)),
      ];

  // --- While typing -------------------------------------------------------

  Widget _results() {
    final l10n = context.l10n;
    final found = _found;
    final people = _people;
    final asking = _suggestions.loading || _members.loading;
    final failed =
        _scope == _Scope.members ? _members.failed : _suggestions.failed;
    final nothing = found.isEmpty && people.isEmpty;
    Widget marked(int index, Widget Function(bool on) child) => MouseRegion(
          onEnter: (_) => setState(() => _marked = index),
          child: KeyedSubtree(
            key: index == _marked ? _markedKey : null,
            child: child(index == _marked),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in found.indexed)
          marked(
            i,
            (on) => SuggestionRow(
              row: row,
              query: _suggestions.query,
              marked: on,
              onTap: () => _pick(row),
            ),
          ),
        if (people.isNotEmpty) ...[
          if (_scope == _Scope.all) ...[
            const SizedBox(height: 10),
            _Heading(l10n.searchTabMembers),
          ],
          for (final (i, person) in people.indexed)
            marked(
              found.length + i,
              (on) => _MemberRow(
                person: person,
                marked: on,
                onTap: () => _pickMember(person),
              ),
            ),
        ],
        if (nothing)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
            child: Semantics(
              liveRegion: true,
              child: asking
                  ? const SizedBox(height: 20)
                  : Text(
                      failed
                          ? l10n.topicSearchFailed
                          : l10n.composerNothingFound(_text.text.trim()),
                      key: const ValueKey('search-nothing'),
                      style: HomeLook.text(15, color: HomeLook.muted),
                    ),
            ),
          ),
      ],
    );
  }
}

/// A way to browse whose choices open inside the panel.
class _Category {
  const _Category(this.title, this.load);

  final String title;
  final Future<List<_Choice>> Function() load;
}

class _Choice {
  const _Choice(this.label, this.page, {this.imageUrl});

  final String label;

  /// A flag or a logo.
  final String? imageUrl;
  final Widget Function() page;
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(text,
                      style: HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.muted)),
                ),
              ),
            ),
            if (action case final action?)
              CalmPill(
                key: const ValueKey('search-heading-action'),
                text: action,
                height: 36,
                onTap: onAction,
              ),
          ],
        ),
      );
}

class _BrowseRow extends StatelessWidget {
  const _BrowseRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.opens = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Shows its choices here rather than opening a page.
  final bool opens;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        builder: (context, hovered) => Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: hovered ? HomeLook.fill : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(platformIcon(context, icon),
                  size: 19, color: HomeLook.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink)),
              ),
              if (opens)
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? BootstrapIcons.chevron_left
                      : BootstrapIcons.chevron_right,
                  size: 13,
                  color: HomeLook.muted,
                ),
            ],
          ),
        ),
      );
}

/// Every choice of a category, with the way back to the others.
class _CategoryView extends StatefulWidget {
  const _CategoryView({
    super.key,
    required this.category,
    required this.onBack,
    required this.onPick,
  });

  final _Category category;
  final VoidCallback onBack;
  final ValueChanged<_Choice> onPick;

  @override
  State<_CategoryView> createState() => _CategoryViewState();
}

class _CategoryViewState extends State<_CategoryView> {
  late Future<List<_Choice>> _choices = widget.category.load();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CalmPill(
              key: const ValueKey('search-category-back'),
              icon: AppIcons.backFor(context),
              label: l10n.overviewBack,
              tooltip: l10n.overviewBack,
              onTap: widget.onBack,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(widget.category.title,
                    style: HomeLook.text(17,
                        weight: FontWeight.w600, color: HomeLook.ink)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<_Choice>>(
          future: _choices,
          builder: (context, answer) {
            if (answer.hasError) {
              return Row(
                children: [
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.topicSearchFailed,
                        style: HomeLook.text(15, color: HomeLook.muted)),
                  ),
                  CalmPill(
                    key: const ValueKey('search-category-retry'),
                    text: l10n.homeSectionErrorRetry,
                    onTap: () {
                      final again = widget.category.load();
                      setState(() {
                        _choices = again;
                      });
                    },
                  ),
                ],
              );
            }
            final choices = answer.data;
            if (choices == null) {
              return const SizedBox(
                height: 120,
                child: ShimmerLoading(LoadingShape.rows, count: 2),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final choice in choices)
                    _ChoicePill(
                      choice: choice,
                      onTap: () => widget.onPick(choice),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({required this.choice, required this.onTap});

  final _Choice choice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: ValueKey('search-choice-${choice.label}'),
        onTap: onTap,
        radius: 19,
        builder: (context, hovered) => Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: hovered ? HomeLook.fill : null,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: HomeLook.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (choice.imageUrl case final url?) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    url,
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(choice.label,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink)),
            ],
          ),
        ),
      );
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.person,
    required this.marked,
    required this.onTap,
  });

  final SocialUser person;
  final bool marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: ValueKey('search-member-${person.id}'),
        onTap: onTap,
        selected: marked,
        builder: (context, _) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: marked ? HomeLook.soft : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Center(
                  child: TakeAvatar(
                      name: person.username, url: person.avatarUrl, size: 40),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  person.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink),
                ),
              ),
            ],
          ),
        ),
      );
}
