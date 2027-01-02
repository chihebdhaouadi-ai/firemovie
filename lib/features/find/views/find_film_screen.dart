import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/collection_action_snackbar.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../browse/data/browse_repository.dart';
import '../../browse/views/browse_menu.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_posts.dart' show openTopicPerson;
import '../../home/views/widgets/calm/subject_search.dart'
    show SuggestionSearch;
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/films_shelf.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/find_film_bloc.dart';
import '../bloc/find_film_event.dart';
import '../bloc/find_film_state.dart';
import '../data/api_lists_repository.dart';
import '../data/find_repository.dart';
import '../data/lists_repository.dart';
import '../data/movie.dart';
import '../data/recent_searches_store.dart';
import '../data/suggestion.dart';
import 'film_detail_screen.dart';
import 'find_route_args.dart';
import 'widgets/empty_error_views.dart';
import 'widgets/film/film_facts.dart' show CardGround, FilmPanel;
import 'widgets/people_search.dart';
import 'widgets/recent_searches.dart';
import 'widgets/result_actions.dart';
import 'widgets/result_tile.dart';
import 'widgets/skeletons.dart';
import 'widgets/suggestion_results.dart';
import '../../../core/widgets/game_button.dart';
import '../../home/views/widgets/calm/page_bar.dart';

/// The Find a film screen.
///
/// Opens with a [FindFilmRouteArgs] describing the destination context
/// (`target` plus an optional top 5 slot). Pops with a [FindFilmResult]
/// on a successful add when a fixed target is set.
class FindFilmScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.search;

  const FindFilmScreen({
    super.key,
    this.repository,
    this.listsRepository,
    this.recentStore,
    this.browseRepository,
    this.social,
  });

  /// Finds people beside films on wide windows; the API when left out.
  final SocialRepository? social;
  final FindRepository? repository;
  final ListsRepository? listsRepository;
  final RecentSearchesStore? recentStore;
  final BrowseRepository? browseRepository;

  static PageRoute<FindFilmResult> route(FindFilmRouteArgs args) {
    return MaterialPageRoute<FindFilmResult>(
      builder: (_) => FindFilmScreen(),
      settings: RouteSettings(arguments: args),
    );
  }

  @override
  State<FindFilmScreen> createState() => _FindFilmScreenState();
}

class _FindFilmScreenState extends State<FindFilmScreen> {
  late final FindRepository _finder = widget.repository ?? FindRepository();

  /// One store for the films' bloc and the page: it keeps what it has read.
  late final RecentSearchesStore _recent =
      widget.recentStore ?? RecentSearchesStore();

  @override
  Widget build(BuildContext context) {
    final raw = ModalRoute.of(context)?.settings.arguments;
    final args = raw is FindFilmRouteArgs ? raw : const FindFilmRouteArgs();

    return BlocProvider(
      create: (_) => FindFilmBloc(
        find: _finder,
        lists: widget.listsRepository ?? ApiListsRepository(),
        recentStore: _recent,
        target: args.target ?? AddTarget.watchlist,
        circleIndex: args.target == AddTarget.top5 ? args.slot : 0,
      ),
      child: _FindFilmView(
        args: args,
        finder: _finder,
        recentStore: _recent,
        browseRepository: widget.browseRepository,
        social: widget.social,
      ),
    );
  }
}

class _FindFilmView extends StatefulWidget {
  const _FindFilmView({
    required this.args,
    required this.finder,
    required this.recentStore,
    this.browseRepository,
    this.social,
  });

  final FindRepository finder;
  final RecentSearchesStore recentStore;
  final SocialRepository? social;

  final FindFilmRouteArgs args;
  final BrowseRepository? browseRepository;

  @override
  State<_FindFilmView> createState() => _FindFilmViewState();
}

class _FindFilmViewState extends State<_FindFilmView> {
  bool _resultPopped = false;

  late final TextEditingController _controller;

  /// The text field, kept when the layout changes.
  final FocusNode _searchFocus = FocusNode();
  late final PeopleSearch _people =
      PeopleSearch(widget.social ?? SocialRepository());
  _SearchTab _tab = _SearchTab.all;

  /// Films and the people who make them, for [_panel].
  late final SuggestionSearch _suggestions =
      SuggestionSearch(widget.finder, limit: 8);

  /// The iPhone's open search works as the web's panel does: its tabs are
  /// there from the start and suggest while someone types. Choosing a film
  /// for a list, and other layouts, search films straight away.
  bool _panel = false;
  List<String> _recent = const [];

  bool get _typed =>
      SuggestionSearch.normal(_controller.text).length >=
      SuggestionSearch.minLength;

  /// How many films were showing when more were last asked for without a
  /// click, so a failed try waits for one.
  int _askedAt = 0;

  /// People are found on the open search page, not when picking a film for
  /// a list. The server only answers people with an account.
  bool get _findsPeople => widget.args.target == null && Session.isLoggedIn;

  @override
  void initState() {
    super.initState();
    final query = widget.args.query;
    _controller = TextEditingController(text: query);
    if (query.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onQuery(query, submitted: true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final panel = isGlassPhone(context) && widget.args.target == null;
    if (panel == _panel) return;
    _panel = panel;
    if (panel) {
      unawaited(_loadRecent());
    } else if (_tab == _SearchTab.crew) {
      _tab = _SearchTab.all;
    }
    // Turned on its side, the page asks in its other way.
    if (_typed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onQuery(_controller.text);
      });
    }
  }

  Future<void> _loadRecent() async {
    final recent = await widget.recentStore.load();
    if (mounted) setState(() => _recent = recent);
  }

  Future<void> _remember(String words) async {
    final recent = await widget.recentStore.add(words);
    if (mounted) setState(() => _recent = recent);
  }

  /// Asks only for what the open tab shows.
  void _askPanel(String query, {required bool submitted}) {
    _toTop();
    _suggestions.search(
      _tab == _SearchTab.all || _tab == _SearchTab.crew ? query : '',
      kind: _tab == _SearchTab.crew ? SuggestionKind.person : null,
    );
    final members =
        _findsPeople && (_tab == _SearchTab.all || _tab == _SearchTab.people);
    _people.search(members ? query : '', now: submitted);
    final bloc = context.read<FindFilmBloc>();
    if (_tab == _SearchTab.films) {
      bloc.add(
          submitted && _typed ? SearchSubmitted(query) : QueryChanged(query));
    } else if (submitted && _typed) {
      unawaited(_remember(query.trim()));
    }
    if (query.trim().isEmpty) unawaited(_loadRecent());
    // For the tabs' content, which follows the words.
    setState(() {});
  }

  void _chooseTab(_SearchTab tab) {
    setState(() => _tab = tab);
    if (!_panel) return;
    _askPanel(_controller.text, submitted: false);
  }

  void _pick(Suggestion row) {
    _searchFocus.unfocus();
    unawaited(_remember(row.name));
    switch (row) {
      case FilmSuggestion(:final film):
        unawaited(_openDetails(context, film));
      case PersonSuggestion(:final person):
        openTopicPerson(context, person);
    }
  }

  /// Every film with these words, with the way to add them to a list.
  void _seeAll() {
    _searchFocus.unfocus();
    setState(() => _tab = _SearchTab.films);
    _askPanel(_controller.text, submitted: true);
  }

  /// Other words, or another tab, start with their best match, however far
  /// the last ones were read.
  void _toTop() {
    final scroll = PrimaryScrollController.maybeOf(context);
    if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
  }

  void _onQuery(String query, {bool submitted = false}) {
    if (_panel) {
      _askedAt = 0;
      _askPanel(query, submitted: submitted);
      return;
    }
    final bloc = context.read<FindFilmBloc>();
    bloc.add(submitted ? SearchSubmitted(query) : QueryChanged(query));
    _askedAt = 0;
    if (_findsPeople) {
      _people.search(query, now: submitted);
    }
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _people.dispose();
    _suggestions.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FindFilmBloc, FindFilmState>(
      listenWhen: (previous, current) =>
          _noticeId(previous) != _noticeId(current) ||
          _confirmId(previous) != _confirmId(current),
      listener: (context, state) {
        if (state is FindFilmResults && state.confirmReplace != null) {
          _showReplaceDialog(context, state.confirmReplace!);
        } else if (state is FindFilmResults && state.notice != null) {
          _showNotice(context, state.notice!);
        }
      },
      child: _page(context),
    );
  }

  /// One large field for films and people in Home's look, and a page that
  /// scrolls wherever the mouse is.
  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final target = widget.args.target;
    Widget column(Widget child, {double top = 0, double side = 16}) =>
        SliverToBoxAdapter(
          child: _Centered(
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, top, side, 0),
              child: child,
            ),
          ),
        );
    final ios = isGlassPhone(context);
    final field = Row(
      children: [
        PageBack(
          key: const ValueKey('search-back'),
          onTap: () => Navigator.of(context).pop(const FindFilmResult()),
        ),
        SizedBox(width: isGlassLook(context) && !ios ? 12 : 6),
        Expanded(
          child: _WideSearchField(
            controller: _controller,
            focusNode: _searchFocus,
            hint: _findsPeople ? l10n.searchAllHint : l10n.findSearchHint,
            clearLabel: l10n.findSearchClear,
            onChanged: _onQuery,
            onSubmitted: (query) => _onQuery(query, submitted: true),
          ),
        ),
      ],
    );
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: HomeLook.font),
      ),
      child: Scaffold(
        backgroundColor: HomeLook.background,
        body: SafeArea(
          bottom: false,
          child: _under(
            ios ? field : null,
            title: target == null ? null : _chipLabel(l10n, target),
            tabs: _panel ? _tabs(l10n) : null,
            ListenableBuilder(
              listenable: Listenable.merge([_people, _suggestions]),
              builder: (context, _) => BlocBuilder<FindFilmBloc, FindFilmState>(
                builder: (context, state) => CustomScrollView(
                  key: const ValueKey('search-scroll'),
                  // Moving the page on the iPhone puts the keyboard away.
                  keyboardDismissBehavior: ios
                      ? ScrollViewKeyboardDismissBehavior.onDrag
                      : ScrollViewKeyboardDismissBehavior.manual,
                  slivers: [
                    if (target != null && !ios)
                      column(
                        top: 28,
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _chipLabel(l10n, target),
                            style: HomeLook.text(20,
                                weight: FontWeight.w600,
                                color: HomeLook.ink,
                                tracking: -.02),
                          ),
                        ),
                      ),
                    if (!ios)
                      column(
                        top: target == null ? 24 : 14,
                        field,
                      ),
                    // Nothing to narrow down before there are words.
                    if (!_panel &&
                        _findsPeople &&
                        _controller.text.trim().isNotEmpty)
                      column(
                        top: 8,
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                                // Under the field, where there is room for it.
                                start: ios
                                    ? 0
                                    : WindowSizeClass.of(context).hasSideNav
                                        ? (isGlassLook(context) ? 56 : 50)
                                        : 4),
                            child: _tabs(l10n),
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(
                        child: SizedBox(height: _panel ? 8 : 20)),
                    ..._panel
                        ? _panelResults(context, state, column)
                        : _wideResults(context, state, column),
                    const SliverToBoxAdapter(child: SizedBox(height: 40)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// On iPhone the field stays in reach over the results, with what is being
  /// chosen above it and the tabs under it.
  Widget _under(Widget? field, Widget page, {String? title, Widget? tabs}) =>
      field == null
          ? page
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: IosTitle(title),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: field,
                ),
                if (tabs != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: tabs,
                  ),
                Expanded(child: page),
              ],
            );

  Widget _tabs(AppLocalizations l10n) => PageTabs<_SearchTab>(
        values: [
          _SearchTab.all,
          _SearchTab.films,
          if (_panel) _SearchTab.crew,
          // The server only finds members for members.
          if (_findsPeople) _SearchTab.people,
        ],
        selected: _tab,
        label: (tab) => switch (tab) {
          _SearchTab.all => l10n.exploreFilterAll,
          _SearchTab.films => l10n.searchTabFilms,
          _SearchTab.crew => l10n.searchTabCrew,
          _SearchTab.people =>
            _panel ? l10n.searchTabMembers : l10n.searchTabPeople,
        },
        keyOf: (tab) => 'search-tab-${tab.name}',
        onSelected: _chooseTab,
      );

  /// As the web's panel: ways to browse until there are words, then what the
  /// open tab finds.
  List<Widget> _panelResults(
    BuildContext context,
    FindFilmState state,
    Widget Function(Widget child, {double top, double side}) column,
  ) {
    if (!_typed) return [_recentSliver(context, _recent)];
    const side = 4.0;
    final words = _controller.text.trim();
    void remember(SocialUser person) => unawaited(_remember(person.username));
    return switch (_tab) {
      _SearchTab.all || _SearchTab.crew => [
          column(
            side: side,
            SuggestionResults(
              search: _suggestions,
              words: words,
              members: _tab == _SearchTab.all && _findsPeople ? _people : null,
              onMember: remember,
              onPick: _pick,
              onRetry: () => _onQuery(_controller.text),
              onSeeAll: _tab == _SearchTab.all ? _seeAll : null,
            ),
          ),
        ],
      _SearchTab.people => [
          column(
            side: side,
            PeopleBlock(search: _people, onOpened: remember, page: true),
          ),
        ],
      // What an earlier word found is not shown for this one.
      _SearchTab.films when _queryOf(state) != words => [
          column(const SizedBox(height: 500, child: ResultListSkeleton())),
        ],
      _SearchTab.films => _wideResults(context, state, column),
    };
  }

  List<Widget> _wideResults(
    BuildContext context,
    FindFilmState state,
    Widget Function(Widget child, {double top, double side}) column,
  ) {
    final l10n = context.l10n;
    Widget title(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: isGlassLook(context)
                    ? HomeLook.text(isGlassPhone(context) ? 19 : 23,
                        weight: FontWeight.w600, color: HomeLook.ink)
                    : HomeLook.heading,
              ),
            ),
          ),
        );
    // Rows light up under the mouse a little wider than their text.
    // On a card they do so inside it.
    final card = isGlassRoomy(context);
    final rows = card ? 16.0 : 4.0;
    if (_tab == _SearchTab.people) {
      return [column(side: rows, PeopleBlock(search: _people, page: true))];
    }
    final people = _people.people;
    final both = _findsPeople && _tab == _SearchTab.all;
    // Says something about people: found some, or could not look.
    final showPeople = both &&
        _people.query.isNotEmpty &&
        (_people.failed || (people?.isNotEmpty ?? false));
    const first = 3;
    return [
      if (showPeople) ...[
        column(title(l10n.searchTabPeople)),
        column(side: rows, PeopleBlock(search: _people, limit: first)),
        if ((people?.length ?? 0) > first)
          column(
            side: rows,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CalmPill(
                key: const ValueKey('search-all-people'),
                text: l10n.searchSeeAllPeople,
                onTap: () => setState(() => _tab = _SearchTab.people),
              ),
            ),
          ),
        column(top: 20, title(l10n.searchTabFilms)),
      ],
      switch (state) {
        FindFilmInitial(:final recent) => _recentSliver(context, recent),
        FindFilmMinChars(:final recent) =>
          _recentWithPromptSliver(context, recent),
        FindFilmLoading() => column(
            card
                ? const CardGround(
                    padding: EdgeInsets.all(18),
                    child: SizedBox(height: 470, child: ResultListSkeleton()),
                  )
                : const SizedBox(height: 500, child: ResultListSkeleton()),
          ),
        // With people above, the films' part is one quiet line.
        FindFilmEmpty(:final query) when showPeople => column(Text(
            l10n.searchNoFilms(query),
            style: HomeLook.text(15, color: HomeLook.muted))),
        FindFilmEmpty(:final query) => SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyResults(query: query),
          ),
        FindFilmError(:final isOffline) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: isOffline
                  ? OfflineMessage()
                  : SearchError(
                      onRetry: () => context
                          .read<FindFilmBloc>()
                          .add(const RetryRequested()),
                    ),
            ),
          ),
        FindFilmResults(
          :final results,
          :final hasMore,
          :final loadingMore,
          :final processingIds,
        ) =>
          _resultsSliver(context, widget.args, results, hasMore, loadingMore,
              processingIds),
      },
    ];
  }

  String _chipLabel(AppLocalizations l10n, AddTarget target) =>
      switch (target) {
        AddTarget.top5 => l10n.findTitleTop5,
        AddTarget.watched => l10n.findTitleWatched,
        AddTarget.watchlist => l10n.findTitleWatchlist,
      };

  Widget _recentSliver(BuildContext context, List<String> recent) {
    return SliverToBoxAdapter(
      child: _CenterContent(
        padding: EdgeInsetsDirectional.fromSTEB(
          context.tokens.spaceLg,
          context.tokens.spaceMd,
          context.tokens.spaceLg,
          context.tokens.spaceXl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (recent.isNotEmpty) ...[
              _recentWidget(context, recent),
              SizedBox(height: context.tokens.spaceLg),
            ],
            // Not while choosing a film for a list.
            if (widget.args.target == null) ...[
              const FilmsShelf(),
              SizedBox(
                  height: isGlassLook(context) &&
                          WindowSizeClass.of(context).hasSideNav
                      ? 48
                      : 32),
            ],
            // Browse options until the user starts typing.
            BrowseMenu(repository: widget.browseRepository),
          ],
        ),
      ),
    );
  }

  Widget _recentWidget(BuildContext context, List<String> recent) {
    final bloc = context.read<FindFilmBloc>();
    return RecentSearches(
      terms: recent,
      onSelected: (term) {
        _controller.value = TextEditingValue(
          text: term,
          selection: TextSelection.collapsed(offset: term.length),
        );
        _onQuery(term, submitted: true);
      },
      onClear: () {
        bloc.add(const ClearRecent());
        setState(() => _recent = const []);
      },
    );
  }

  Widget _recentWithPromptSliver(BuildContext context, List<String> recent) {
    return SliverToBoxAdapter(
      child: _CenterContent(
        padding: EdgeInsetsDirectional.fromSTEB(
          context.tokens.spaceLg,
          context.tokens.spaceMd,
          context.tokens.spaceLg,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _recentWidget(context, recent),
            const SizedBox(height: 40),
            const MinCharsPrompt(),
          ],
        ),
      ),
    );
  }

  Widget _resultsSliver(
    BuildContext context,
    FindFilmRouteArgs args,
    List<Movie> results,
    bool hasMore,
    bool loadingMore,
    Set<String> processingIds,
  ) {
    final bloc = context.read<FindFilmBloc>();
    final target = args.target;

    final list = SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index >= results.length) {
            return _footer(context, hasMore, loadingMore, bloc);
          }
          final movie = results[index];
          final added = bloc.alreadyAdded(movie);
          void addNow(AddTarget chosen) {
            bloc.add(
              AddRequested(
                movie,
                target: chosen,
                circleIndex: args.target == AddTarget.top5 ? args.slot : 0,
                slot: args.target == AddTarget.top5 ? args.slot : 0,
              ),
            );
          }

          return _Centered(
            child: ResultTile(
              movie: movie,
              added: added,
              processing: processingIds.contains(movie.id),
              onAdd: target == null
                  ? () => _chooseTargetThenAdd(context, movie, bloc)
                  : () => addNow(target),
              onOpen: () => _openDetails(context, movie),
              onLongPressMenu: () => _chooseTargetThenAdd(context, movie, bloc),
              heroTag: 'find-poster-${movie.id}',
            ),
          );
        },
        childCount: results.length + 1,
      ),
    );
    final below = EdgeInsets.only(bottom: context.tokens.spaceLg);
    if (!isGlassRoomy(context)) {
      return SliverPadding(padding: below, sliver: list);
    }
    return SliverLayoutBuilder(builder: (context, box) {
      final side =
          math.max(0.0, (box.crossAxisExtent - _columnOf(context)) / 2) + 16;
      return SliverPadding(
        padding: below + EdgeInsets.symmetric(horizontal: side),
        sliver: DecoratedSliver(
          decoration: FilmPanel.look,
          sliver:
              SliverPadding(padding: const EdgeInsets.all(10), sliver: list),
        ),
      );
    });
  }

  Widget _footer(
    BuildContext context,
    bool hasMore,
    bool loadingMore,
    FindFilmBloc bloc,
  ) {
    final tokens = context.tokens;
    if (!hasMore) {
      // The end of a card says it is the end.
      if (isGlassLook(context)) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: tokens.spaceLg),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.spaceXs,
          children: [
            Icon(BootstrapIcons.check_all,
                size: 16, color: AppColors.textMuted),
            Text(
              context.l10n.findNoMoreResults,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      );
    }
    if (loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: ShimmerLoading(LoadingShape.rows, count: 2),
      );
    }
    // Built once it is near the screen: more films come without a click.
    final state = bloc.state;
    if (state is FindFilmResults && state.results.length > _askedAt) {
      _askedAt = state.results.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) bloc.add(const LoadMore());
      });
    }
    return Center(
      child: TextButton(
        onPressed: () => bloc.add(const LoadMore()),
        child: Text(context.l10n.findLoadMore),
      ),
    );
  }

  /// Adding a film needs an account. A guest is sent to login first, and the
  /// target picker opens only after sign-in.
  Future<void> _chooseTargetThenAdd(
    BuildContext context,
    Movie movie,
    FindFilmBloc bloc,
  ) {
    return requireAuth(
      context,
      reason: context.l10n.authReasonSearch,
      action: () async {
        if (!context.mounted) return;
        final chosen = await ResultActions.showChooseTarget(
          context,
          movie: movie,
        );
        if (!context.mounted || chosen == null) return;
        bloc.add(AddRequested(movie, target: chosen));
      },
    );
  }

  Future<void> _openDetails(BuildContext context, Movie movie) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FilmDetailScreen(
          movie: movie,
          heroTag: 'find-poster-${movie.id}',
        ),
      ),
    );
  }

  Future<void> _showReplaceDialog(
    BuildContext context,
    ReplaceConfirmNotice notice,
  ) async {
    final l10n = context.l10n;
    final bloc = context.read<FindFilmBloc>();
    final current = notice.slotTitle ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.findReplaceSlotTitle(current)),
        content: Text(
          l10n.findReplaceSlotBody(current, notice.film.title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.findCancel),
          ),
          GameButton(
            label: l10n.findReplace,
            style: GameButtonStyle.blue,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    bloc.add(const AcknowledgeNotice(-1));
    if (confirmed == true) {
      bloc.add(
        ConfirmReplaceRequested(
          notice.film,
          notice.slot,
          notice.slotFilmId,
        ),
      );
    }
  }

  void _showNotice(BuildContext context, FindFilmNotice notice) {
    final l10n = context.l10n;
    final bloc = context.read<FindFilmBloc>();

    final snackbar = switch (notice) {
      AddedNotice(:final film, :final target, :final movedFromWatchlist) =>
        _addedSnackbar(context, film, target, movedFromWatchlist),
      RemovedNotice(:final film, :final target) =>
        _removedSnackbar(context, film, target),
      AlreadyWatchedNotice() =>
        appToast(l10n.findAlreadyWatchedTitle, kind: ToastKind.info),
      Top5FullNotice() =>
        appToast(l10n.homeTop5FullSnackbar, kind: ToastKind.info),
      AddFailedNotice() ||
      ActionFailedNotice() =>
        appToast(l10n.homeGenericErrorSnackbar, kind: ToastKind.failed),
      ReplaceConfirmNotice() => null,
    };

    if (snackbar != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(snackbar);
    }
    bloc.add(AcknowledgeNotice(notice.id));
  }

  SnackBar _addedSnackbar(
    BuildContext context,
    Movie film,
    AddTarget target,
    bool movedFromWatchlist,
  ) {
    final l10n = context.l10n;
    final bloc = context.read<FindFilmBloc>();
    final message = movedFromWatchlist
        ? l10n.findMovedToWatched
        : l10n.findAddedSnackbar(_collectionName(context, target));

    // For a fixed target, after a successful add we pop with the result.
    final raw = ModalRoute.of(context)?.settings.arguments;
    final FindFilmRouteArgs? fixedArgs = raw is FindFilmRouteArgs ? raw : null;

    return collectionActionSnackBar(
      said: message,
      title: film.displayTitle,
      year: film.year?.toString(),
      posterUrl: film.posterUrl,
      undoLabel: l10n.findUndo,
      onUndo: () => bloc.add(const UndoRequested()),
      onVisible: () {
        if (fixedArgs == null || fixedArgs.target == null || _resultPopped) {
          return;
        }
        _resultPopped = true;
        final navigator = Navigator.of(context);
        Future.delayed(const Duration(milliseconds: 450), () {
          if (mounted) {
            navigator.pop(
              FindFilmResult(film: film, target: fixedArgs.target),
            );
          }
        });
      },
    );
  }

  SnackBar _removedSnackbar(
      BuildContext context, Movie film, AddTarget target) {
    final l10n = context.l10n;
    final bloc = context.read<FindFilmBloc>();
    return collectionActionSnackBar(
      removed: true,
      said: l10n.findRemovedSnackbar(_collectionName(context, target)),
      title: film.displayTitle,
      year: film.year?.toString(),
      posterUrl: film.posterUrl,
      undoLabel: l10n.findUndo,
      onUndo: () => bloc.add(const UndoRequested()),
    );
  }

  String _collectionName(BuildContext context, AddTarget target) {
    final l10n = context.l10n;
    return switch (target) {
      AddTarget.top5 => l10n.homeTop5Title,
      AddTarget.watched => l10n.homeWatchedTitle,
      AddTarget.watchlist => l10n.homeWatchlistTitle,
    };
  }
}

/// [crew] is only on the iPhone's search.
enum _SearchTab { all, films, crew, people }

/// The large rounded field of the wide search page, ready to type in.
class _WideSearchField extends StatelessWidget {
  const _WideSearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final ios = isGlassPhone(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: color),
        );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const ValueKey('search-field'),
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: HomeLook.text(17, color: HomeLook.ink),
        cursorColor: HomeLook.accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: HomeLook.text(17, color: HomeLook.muted),
          filled: true,
          fillColor: isGlassLook(context) ? HomeLook.fill : HomeLook.soft,
          contentPadding: EdgeInsets.symmetric(vertical: ios ? 10 : 18),
          prefixIcon: Padding(
            padding: EdgeInsetsDirectional.only(
                start: ios ? 15 : 20, end: ios ? 8 : 12),
            child: Icon(
                iosIcon(context, CupertinoIcons.search, BootstrapIcons.search),
                size: 18,
                color: HomeLook.muted),
          ),
          prefixIconConstraints: const BoxConstraints(minHeight: 48),
          suffixIcon: value.text.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: CalmPill(
                    key: const ValueKey('search-clear'),
                    icon: iosIcon(context, CupertinoIcons.xmark_circle_fill,
                        BootstrapIcons.x_lg),
                    label: clearLabel,
                    tooltip: clearLabel,
                    onTap: () {
                      controller.clear();
                      onChanged('');
                      focusNode.requestFocus();
                    },
                  ),
                ),
          border: border(Colors.transparent),
          enabledBorder: border(Colors.transparent),
          // The cursor and the keyboard say it on the iPhone.
          focusedBorder:
              border(isGlassLook(context) ? HomeLook.line : HomeLook.accent),
        ),
      ),
    );
  }
}

/// The page's one column: as wide as a page's main one beside a side bar.
double _columnOf(BuildContext context) =>
    isGlassLook(context) && WindowSizeClass.of(context).hasSideNav
        ? PageWidth.main + 32
        : context.tokens.maxContentWidth;

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _columnOf(context)),
        child: child,
      ),
    );
  }
}

/// A padded, horizontally-centered content block.
class _CenterContent extends StatelessWidget {
  const _CenterContent({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _columnOf(context)),
        child: Padding(
          padding: padding ?? EdgeInsetsDirectional.zero,
          child: child,
        ),
      ),
    );
  }
}

/// The words [state] is about; null before there were any.
String? _queryOf(FindFilmState state) => switch (state) {
      FindFilmLoading(:final query) ||
      FindFilmEmpty(:final query) ||
      FindFilmError(:final query) ||
      FindFilmResults(:final query) =>
        query,
      _ => null,
    };

int? _noticeId(FindFilmState state) => switch (state) {
      FindFilmResults(:final notice) => notice?.id,
      _ => null,
    };

int? _confirmId(FindFilmState state) => switch (state) {
      FindFilmResults(:final confirmReplace) => confirmReplace?.id,
      _ => null,
    };
