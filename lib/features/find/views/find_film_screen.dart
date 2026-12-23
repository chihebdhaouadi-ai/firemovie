import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/collection_action_snackbar.dart';
import '../../browse/data/browse_repository.dart';
import '../../browse/views/browse_menu.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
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
import 'film_detail_screen.dart';
import 'find_route_args.dart';
import 'widgets/empty_error_views.dart';
import 'widgets/people_search.dart';
import 'widgets/recent_searches.dart';
import 'widgets/result_actions.dart';
import 'widgets/result_tile.dart';
import 'widgets/search_field.dart';
import 'widgets/skeletons.dart';
import '../../../core/widgets/game_button.dart';
import '../../../core/theme/app_icons.dart';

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
  @override
  Widget build(BuildContext context) {
    final raw = ModalRoute.of(context)?.settings.arguments;
    final args = raw is FindFilmRouteArgs ? raw : const FindFilmRouteArgs();

    return BlocProvider(
      create: (_) => FindFilmBloc(
        find: widget.repository ?? FindRepository(),
        lists: widget.listsRepository ?? ApiListsRepository(),
        recentStore: widget.recentStore ?? RecentSearchesStore(),
        target: args.target ?? AddTarget.watchlist,
        circleIndex: args.target == AddTarget.top5 ? args.slot : 0,
      ),
      child: _FindFilmView(
        args: args,
        browseRepository: widget.browseRepository,
        social: widget.social,
      ),
    );
  }
}

class _FindFilmView extends StatefulWidget {
  const _FindFilmView({
    required this.args,
    this.browseRepository,
    this.social,
  });

  final SocialRepository? social;

  final FindFilmRouteArgs args;
  final BrowseRepository? browseRepository;

  @override
  State<_FindFilmView> createState() => _FindFilmViewState();
}

class _FindFilmViewState extends State<_FindFilmView> {
  bool _resultPopped = false;

  late final TextEditingController _controller;

  /// Wide windows: the text field, kept when the layout changes.
  final FocusNode _searchFocus = FocusNode();
  late final PeopleSearch _people =
      PeopleSearch(widget.social ?? SocialRepository());
  _SearchTab _tab = _SearchTab.all;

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

  void _onQuery(String query, {bool submitted = false}) {
    final bloc = context.read<FindFilmBloc>();
    bloc.add(submitted ? SearchSubmitted(query) : QueryChanged(query));
    _askedAt = 0;
    if (_findsPeople && WindowSizeClass.of(context).hasSideNav) {
      _people.search(query, now: submitted);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A phone-width window made wide brings its words along.
    if (!_findsPeople || !WindowSizeClass.of(context).hasSideNav) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _people.search(_controller.text);
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _people.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;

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
      child: WindowSizeClass.of(context).hasSideNav
          ? _wide(context)
          : Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      backgroundColor: AppColors.background,
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      title: _titleFor(context, args),
                      leading: IconButton(
                        tooltip: context.l10n.overviewBack,
                        onPressed: () => Navigator.of(context).pop(
                          const FindFilmResult(),
                        ),
                        icon: Icon(AppIcons.backFor(context),
                            size: 22, color: AppColors.textPrimary),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _Centered(
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            context.tokens.spaceLg,
                            context.tokens.spaceSm,
                            context.tokens.spaceLg,
                            context.tokens.spaceMd,
                          ),
                          child: SearchField(
                            controller: _controller,
                            hint: context.l10n.findSearchHint,
                            onChanged: (query) => context
                                .read<FindFilmBloc>()
                                .add(QueryChanged(query)),
                            onSubmitted: (query) => context
                                .read<FindFilmBloc>()
                                .add(SearchSubmitted(query)),
                            clearLabel: context.l10n.findSearchClear,
                          ),
                        ),
                      ),
                    ),
                    BlocBuilder<FindFilmBloc, FindFilmState>(
                      builder: (context, state) => switch (state) {
                        FindFilmInitial(:final recent) =>
                          _recentSliver(context, recent),
                        FindFilmMinChars(:final recent) =>
                          _recentWithPromptSliver(context, recent),
                        FindFilmLoading() => SliverPadding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: context.tokens.spaceMd,
                            ),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                SizedBox(
                                  height: 500,
                                  child: ResultListSkeleton(),
                                ),
                              ]),
                            ),
                          ),
                        FindFilmEmpty(:final query) => SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyResults(query: query),
                          ),
                        FindFilmError(:final isOffline) => SliverFillRemaining(
                            hasScrollBody: false,
                            child: isOffline
                                ? OfflineMessage()
                                : SearchError(
                                    onRetry: () => context
                                        .read<FindFilmBloc>()
                                        .add(const RetryRequested()),
                                  ),
                          ),
                        FindFilmResults(
                          :final results,
                          :final hasMore,
                          :final loadingMore,
                          :final processingIds,
                        ) =>
                          _resultsSliver(context, args, results, hasMore,
                              loadingMore, processingIds),
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// Wide windows: one large field for films and people in Home's look, and
  /// a page that scrolls wherever the mouse is.
  Widget _wide(BuildContext context) {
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
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: HomeLook.font),
      ),
      child: Scaffold(
        backgroundColor: HomeLook.background,
        body: ListenableBuilder(
          listenable: _people,
          builder: (context, _) => BlocBuilder<FindFilmBloc, FindFilmState>(
            builder: (context, state) => CustomScrollView(
              key: const ValueKey('search-scroll'),
              slivers: [
                if (target != null)
                  column(
                    top: 28,
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _chipLabel(l10n, target),
                        style: HomeLook.text(28,
                            weight: FontWeight.w600,
                            color: HomeLook.ink,
                            tracking: -.02),
                      ),
                    ),
                  ),
                column(
                  top: target == null ? 24 : 14,
                  Row(
                    children: [
                      CalmPill(
                        key: const ValueKey('search-back'),
                        icon: AppIcons.backFor(context),
                        label: l10n.overviewBack,
                        tooltip: l10n.overviewBack,
                        onTap: () =>
                            Navigator.of(context).pop(const FindFilmResult()),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _WideSearchField(
                          controller: _controller,
                          focusNode: _searchFocus,
                          hint: _findsPeople
                              ? l10n.searchAllHint
                              : l10n.findSearchHint,
                          clearLabel: l10n.findSearchClear,
                          onChanged: _onQuery,
                          onSubmitted: (query) =>
                              _onQuery(query, submitted: true),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_findsPeople)
                  column(
                    top: 8,
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 50),
                        child: CalmTabs<_SearchTab>(
                          values: _SearchTab.values,
                          selected: _tab,
                          label: (tab) => switch (tab) {
                            _SearchTab.all => l10n.exploreFilterAll,
                            _SearchTab.films => l10n.searchTabFilms,
                            _SearchTab.people => l10n.searchTabPeople,
                          },
                          keyOf: (tab) => 'search-tab-${tab.name}',
                          onSelected: (tab) => setState(() => _tab = tab),
                        ),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ..._wideResults(context, state, column),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        ),
      ),
    );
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
              child: Text(text, style: HomeLook.heading),
            ),
          ),
        );
    // Rows light up under the mouse a little wider than their text.
    const rows = 4.0;
    if (_tab == _SearchTab.people) {
      return [column(side: rows, PeopleBlock(search: _people))];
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
            const SizedBox(height: 500, child: ResultListSkeleton()),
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

  Widget _titleFor(BuildContext context, FindFilmRouteArgs args) {
    final l10n = context.l10n;
    final target = args.target;
    final label =
        target == null ? l10n.findBodySearch : _chipLabel(l10n, target);
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
    );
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
        _controller.text = term;
        _onQuery(term, submitted: true);
      },
      onClear: () => bloc.add(const ClearRecent()),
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

    return SliverPadding(
      padding: EdgeInsetsDirectional.only(bottom: context.tokens.spaceLg),
      sliver: SliverList(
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
                onLongPressMenu: () =>
                    _chooseTargetThenAdd(context, movie, bloc),
                heroTag: 'find-poster-${movie.id}',
              ),
            );
          },
          childCount: results.length + 1,
        ),
      ),
    );
  }

  Widget _footer(
    BuildContext context,
    bool hasMore,
    bool loadingMore,
    FindFilmBloc bloc,
  ) {
    final tokens = context.tokens;
    if (!hasMore) {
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
        child: Center(
          child: BeeLoader(size: 48),
        ),
      );
    }
    if (WindowSizeClass.of(context).hasSideNav) {
      // Built once it is near the screen: more films come without a click.
      final state = bloc.state;
      if (state is FindFilmResults && state.results.length > _askedAt) {
        _askedAt = state.results.length;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) bloc.add(const LoadMore());
        });
      }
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
      AlreadyWatchedNotice() => SnackBar(
          content: Text(l10n.findAlreadyWatchedTitle),
        ),
      Top5FullNotice() => SnackBar(
          content: Text(l10n.findTop5FullTitle),
        ),
      AddFailedNotice() || ActionFailedNotice() => SnackBar(
          content: Text(l10n.findGenericErrorTitle),
        ),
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
      context: context,
      statusLabel: message,
      title: film.displayTitle,
      subtitle: film.year?.toString(),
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
      context: context,
      statusLabel: l10n.findRemovedSnackbar(_collectionName(context, target)),
      title: film.displayTitle,
      subtitle: film.year?.toString(),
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

enum _SearchTab { all, films, people }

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
        style: HomeLook.text(18, color: HomeLook.ink),
        cursorColor: HomeLook.accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: HomeLook.text(18, color: HomeLook.muted),
          filled: true,
          fillColor: HomeLook.soft,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 20, end: 12),
            child: Icon(BootstrapIcons.search, size: 18, color: HomeLook.muted),
          ),
          prefixIconConstraints: const BoxConstraints(minHeight: 48),
          suffixIcon: value.text.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: CalmPill(
                    key: const ValueKey('search-clear'),
                    icon: BootstrapIcons.x_lg,
                    label: clearLabel,
                    tooltip: clearLabel,
                    onTap: () {
                      controller.clear();
                      onChanged('');
                      focusNode.requestFocus();
                    },
                  ),
                ),
          border: border(HomeLook.soft),
          enabledBorder: border(HomeLook.soft),
          focusedBorder: border(HomeLook.accent),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.tokens.maxContentWidth,
        ),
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
        constraints: BoxConstraints(
          maxWidth: context.tokens.maxContentWidth,
        ),
        child: Padding(
          padding: padding ?? EdgeInsetsDirectional.zero,
          child: child,
        ),
      ),
    );
  }
}

int? _noticeId(FindFilmState state) => switch (state) {
      FindFilmResults(:final notice) => notice?.id,
      _ => null,
    };

int? _confirmId(FindFilmState state) => switch (state) {
      FindFilmResults(:final confirmReplace) => confirmReplace?.id,
      _ => null,
    };
