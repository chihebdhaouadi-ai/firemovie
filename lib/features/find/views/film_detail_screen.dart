import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/session.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/reactions_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/domain/film_reaction.dart';
import '../../film_reviews/domain/movie_review_summary.dart';
import '../../film_reviews/domain/take.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../film_reviews/presentation/state/movie_reviews_cubit.dart';
import '../../film_reviews/presentation/state/movie_reviews_state.dart';
import '../../film_reviews/presentation/widgets/people_takes.dart';
import '../../film_reviews/presentation/widgets/take_film_cover.dart';
import '../../home/data/home_models.dart' show Film;
import '../../film_reviews/presentation/widgets/spoiler_shield.dart';
import '../../overview/views/widgets/friend_activity.dart';
import '../../social/data/social_repository.dart';
import '../../social/views/movie_suggestion_screen.dart';
import '../data/api_lists_repository.dart';
import '../data/find_repository.dart';
import '../data/lists_repository.dart';
import '../../person/views/person_screen.dart';
import '../data/movie.dart';
import 'widgets/film/film_facts.dart';
import 'widgets/film/film_feelings.dart';
import 'widgets/film/films_like.dart';
import 'widgets/trailer_player_dialog.dart';
import '../../../core/theme/app_icons.dart';

// Same palette as Home (LuxeColors): matte surfaces, hairlines, one blue accent.
Color get _pageBackground => LuxeColors.bg;
Color get _pageCard => LuxeColors.surface;
Color get _pageChip => LuxeColors.surface2;
Color get _pageBlue => LuxeColors.accent;
Color get _pageMuted => LuxeColors.muted;

/// Page text: white in dark mode, near-black ink in light mode.
Color get _pageInk => AppPalette.current.calm
    ? LuxeColors.text
    : themed(Colors.white, LuxeColors.text);

const _cardRadius = 28.0;

/// Longest take the backend accepts (`MAX_TAKE_LENGTH`).
const _maxTakeLength = 1500;

/// The film page: the poster and what the film is, what it did to people,
/// where to watch it, friends, takes and the credits, all on one page.
class FilmDetailScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => movie.id.isEmpty ? null : AppAddress.film(movie.id);

  const FilmDetailScreen({
    super.key,
    required this.movie,
    this.repository,
    this.heroTag,
    this.footer,
    this.listsRepository,
    this.reviewRepository,
    this.reactionsRepository,
    this.socialRepository,
    this.start = FilmPageStart.top,
  });

  final Movie movie;

  /// Where the page opens: at the top, at its takes, or with the take
  /// composer open (from the collection film pop-up).
  final FilmPageStart start;
  final FindRepository? repository;
  final Object? heroTag;
  final Widget? footer;
  final ListsRepository? listsRepository;
  final ReviewRepository? reviewRepository;
  final ReactionsRepository? reactionsRepository;
  final SocialRepository? socialRepository;

  @override
  State<FilmDetailScreen> createState() => _FilmDetailScreenState();
}

class _FilmDetailScreenState extends State<FilmDetailScreen> {
  late final FindRepository _repository;
  late final ListsRepository _lists;
  late final MovieReviewsCubit _reviews;
  Movie? _detail;
  late final Future<void> _detailLoad;
  bool _overviewExpanded = false;

  final _takesKey = GlobalKey();

  /// Whether the title has scrolled away, so the phone's top bar shows it.
  final _title = ValueNotifier(false);
  bool _shareButtonVisible = false;
  bool _shareCheckPending = false;

  /// Feelings tapped but not yet saved; saves run one at a time.
  List<FilmReaction>? _draftFeelings;
  bool _savingFeelings = false;
  Timer? _feelingsWait;
  static const _feelingsPause = Duration(milliseconds: 700);

  /// The viewer's lists for this film once changed here; null means "use the
  /// film's own membership flags".
  Set<String>? _inLists;
  final Set<FilmListId> _listBusy = {};

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? FindRepository();
    _lists = widget.listsRepository ?? ApiListsRepository();
    _reviews = MovieReviewsCubit(
      filmId: widget.movie.id,
      repository: widget.reviewRepository ?? ApiReviewRepository(),
      reactions: widget.reactionsRepository,
    )..load();
    _detailLoad = _load();
    Session.signIns.addListener(_onSignedIn);
    switch (widget.start) {
      case FilmPageStart.top:
        break;
      case FilmPageStart.writeTake:
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_openTakeComposer());
        });
      case FilmPageStart.takes:
        unawaited(_scrollToTakes());
    }
  }

  /// Brings the takes section into view once the page has laid it out.
  Future<void> _scrollToTakes() async {
    await _detailLoad.catchError((Object _) {});
    for (var attempt = 0; attempt < 5 && mounted; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final target = _takesKey.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(
          target,
          duration: MediaQuery.disableAnimationsOf(target)
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
        return;
      }
    }
  }

  /// A guest signed in while reading: their lists and feelings load.
  void _onSignedIn() {
    unawaited(_load());
    unawaited(_reviews.load());
  }

  @override
  void dispose() {
    Session.signIns.removeListener(_onSignedIn);
    if (_feelingsWait?.isActive ?? false) {
      // Leaving right after a tap still keeps it.
      _feelingsWait!.cancel();
      unawaited(_reviews.setFeelings(_draftFeelings!));
    }
    _title.dispose();
    _reviews.close();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final detail = await _repository.fetchDetail(widget.movie.id);
      if (mounted) setState(() => _detail = detail);
    } catch (error, stackTrace) {
      debugPrint('Could not load film details: $error\n$stackTrace');
    }
  }

  static const _listKeys = {
    FilmListId.watched: 'watched',
    FilmListId.watchlist: 'watchlist',
  };

  Set<String> _membership(Movie movie) => _inLists ?? movie.inLists.toSet();

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Adds or removes the film from Watched / Watchlist. The button changes at
  /// once and rolls back if the server refuses.
  Future<void> _toggleList(Movie movie, FilmListId list) async {
    if (_listBusy.contains(list)) return;
    final l10n = context.l10n;
    await requireAuth(
      context,
      reason: l10n.authReasonFilm,
      action: () async {
        final key = _listKeys[list]!;
        final before = _membership(movie);
        final adding = !before.contains(key);
        setState(() {
          _listBusy.add(list);
          _inLists = {...before}..toggle(key, adding);
        });
        try {
          if (adding) {
            final entry = await _lists.add(list, movie.id);
            if (entry.removedFromWatchlist && mounted) {
              setState(() => _inLists = {..._inLists!}..remove('watchlist'));
            }
          } else {
            await _lists.remove(list, movie.id);
          }
        } catch (_) {
          if (!mounted) return;
          setState(() => _inLists = before);
          _snack(l10n.filmListFailed);
        } finally {
          if (mounted) setState(() => _listBusy.remove(list));
        }
      },
    );
  }

  Future<void> _openSuggest(Movie movie) async {
    final l10n = context.l10n;
    await requireAuth(
      context,
      reason: l10n.authReasonFilm,
      action: () async {
        final sent = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => MovieSuggestionScreen(
              socialRepository: widget.socialRepository ?? SocialRepository(),
              findRepository: _repository,
              initialMovie: movie,
            ),
          ),
        );
        if (sent == true && mounted) _snack(l10n.suggestionSent);
      },
    );
  }

  /// The viewer's saved feelings, once they are known.
  List<FilmReaction>? get _savedFeelings => switch (_reviews.state.summary) {
        AsyncReady(:final value) => value.feelings,
        _ => null,
      };

  /// Adds or removes one of the viewer's feelings. It shows at once; taps in
  /// a row are saved together a moment later.
  Future<void> _toggleFeeling(FilmReaction feeling) async {
    if (Session.isGuest) {
      if (!await signInFirst(context, context.l10n.authReasonReact)) return;
      // Saving replaces what is there, so start from the member's own
      // feelings, not from a guest's none.
      await _reviews.load();
      if (!mounted) return;
    }
    final saved = _savedFeelings;
    if (saved == null) return;
    final next = List.of(_draftFeelings ?? saved);
    if (!next.remove(feeling)) {
      if (next.length >= MovieReviewSummary.maxFeelings) return;
      next.add(feeling);
    }
    setState(() => _draftFeelings = next);
    _feelingsWait?.cancel();
    _feelingsWait = Timer(_feelingsPause, _saveFeelings);
  }

  /// Saves what was tapped without waiting any longer.
  Future<void> _flushFeelings() async {
    if (!(_feelingsWait?.isActive ?? false)) return;
    _feelingsWait!.cancel();
    await _saveFeelings();
  }

  Future<void> _saveFeelings() async {
    if (_savingFeelings) return;
    _savingFeelings = true;
    try {
      while (mounted && _draftFeelings != null) {
        final sending = _draftFeelings!;
        final saved = await _reviews.setFeelings(sending);
        if (!mounted) return;
        if (!saved) {
          setState(() => _draftFeelings = null);
          _snack(context.l10n.reviewReactionFailed);
          return;
        }
        if (listEquals(_draftFeelings, sending)) {
          setState(() => _draftFeelings = null);
        }
      }
    } finally {
      _savingFeelings = false;
    }
  }

  Future<void> _openTakeComposer() async {
    // A take needs a feeling: one just tapped must be there first.
    await _flushFeelings();
    if (!mounted) return;
    if (Session.isGuest) {
      if (!await signInFirst(context, context.l10n.authReasonPost)) return;
      // They may have shared a take on this film already.
      await _reviews.load();
      if (!mounted || !_canShare(_reviews.state)) return;
    }
    final l10n = context.l10n;
    final outcome = await showAppSheet<ShareTakeOutcome>(
      context: context,
      backgroundColor: _pageCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_cardRadius)),
      ),
      builder: (_) => _TakeComposerSheet(onShare: _reviews.shareTakeOutcome),
    );
    if (outcome == null || !mounted) return;
    _snack(switch (outcome) {
      ShareTakeOutcome.shared => l10n.reviewSharedThanks,
      ShareTakeOutcome.alreadyShared => l10n.reviewAlreadyShared,
      ShareTakeOutcome.needsFeeling => l10n.reviewNeedsFeeling,
      ShareTakeOutcome.failed => l10n.reviewTakeFailed,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final movie = _detail ?? widget.movie;

    return BlocProvider.value(
      value: _reviews,
      child: Scaffold(
        backgroundColor: _pageBackground,
        body: BlocBuilder<MovieReviewsCubit, MovieReviewsState>(
          builder: (context, state) {
            // Wide windows have the button beside the section's title.
            final canShare = !_isWide && _canShare(state);
            _scheduleShareCheck();
            return Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (note) {
                    if (note.metrics.axis == Axis.vertical) {
                      _title.value = note.metrics.pixels > 90;
                    }
                    _scheduleShareCheck();
                    return false;
                  },
                  child: CustomScrollView(
                    slivers: [
                      if (!_isWide) _topBar(movie, l10n),
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1080),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20, _isWide ? 16 : 4,
                                  20, canShare ? 110 : 56),
                              child: LayoutBuilder(
                                builder: (context, constraints) => _content(
                                  movie,
                                  l10n,
                                  state,
                                  constraints.maxWidth,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (canShare)
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: _FloatingShareButton(
                      visible: _shareButtonVisible,
                      label: l10n.filmShareYourTake,
                      onTap: _openTakeComposer,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Phones: back, and the film's title once its own has scrolled away.
  Widget _topBar(Movie movie, AppLocalizations l10n) => SliverAppBar(
        key: const ValueKey('film-detail-header'),
        pinned: true,
        backgroundColor: _pageBackground,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: l10n.overviewBack,
          icon: Icon(AppIcons.backFor(context), color: HomeLook.ink, size: 24),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: ValueListenableBuilder<bool>(
          valueListenable: _title,
          builder: (context, shown, title) => ExcludeSemantics(
            child: AnimatedOpacity(
              duration: calmMotion(HomeLook.hover),
              opacity: shown ? 1 : 0,
              child: title,
            ),
          ),
          child: Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.heading,
          ),
        ),
      );

  static const _sideWidth = 280.0;

  Widget _content(
    Movie movie,
    AppLocalizations l10n,
    MovieReviewsState state,
    double width,
  ) {
    final header = _header(movie, l10n, width);
    final feelings = _feelings(l10n, state.summary);
    final friends = Session.isGuest
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilmHeading(l10n.overviewActivityTitle),
              FriendActivity(
                movieId: movie.id,
                repository: widget.reviewRepository,
                embedded: true,
              ),
            ],
          );
    final takes = _takesSection(l10n, state);
    final footer = widget.footer;
    const gap = SizedBox(height: 48);

    // Wide windows: what people think in the middle, the facts beside it.
    if (width >= 860) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    feelings,
                    if (friends != null) ...[gap, friends],
                    gap,
                    takes,
                    if (footer != null) ...[gap, footer],
                  ],
                ),
              ),
              const SizedBox(width: 56),
              SizedBox(
                width: _sideWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _watch(movie),
                    const SizedBox(height: 40),
                    ..._credits(movie, l10n),
                  ],
                ),
              ),
            ],
          ),
          ..._more(movie),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 40),
        feelings,
        gap,
        // Short here, so the takes are not far away.
        _watch(movie, limit: 3),
        if (friends != null) ...[gap, friends],
        gap,
        takes,
        gap,
        ..._credits(movie, l10n),
        ..._more(movie),
        if (footer != null) ...[gap, footer],
      ],
    );
  }

  /// Once the film is known here; before, the server has nothing to go by.
  List<Widget> _more(Movie movie) => [
        if (_detail != null)
          FilmsLikeRows(filmId: movie.id, repository: _repository),
      ];

  void _openPerson(String id, String name, String subtitle) => unawaited(
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                PersonScreen(personId: id, name: name, subtitle: subtitle),
          ),
        ),
      );

  /// The poster, what the film is, and everything to do with it.
  Widget _header(Movie movie, AppLocalizations l10n, double width) {
    final roomy = width >= 640;
    final overview = movie.overview?.trim() ?? '';
    // Opened from a link there is only an id until the details arrive.
    final known = movie.title.isNotEmpty;
    final facts = [
      if (movie.year != null) '${movie.year}',
      if (movie.runtime case final minutes?) l10n.findDetailsRuntime(minutes),
    ].join(', ');
    final factsLine =
        Text(facts, style: HomeLook.text(15, color: HomeLook.muted));
    final directors = movie.directors;
    final title = !known
        ? null
        : Semantics(
            header: true,
            child: Text(
              movie.title,
              key: const ValueKey('film-title'),
              style: HomeLook.text(
                roomy
                    ? (movie.title.length > 28 ? 28 : 34)
                    : (movie.title.length > 24 ? 20 : 24),
                weight: FontWeight.w700,
                color: HomeLook.ink,
                height: 1.08,
                tracking: -.035,
              ),
            ),
          );

    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          // The director beside the title, or under a long one.
          Wrap(
            spacing: 16,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              title,
              if (directors.isNotEmpty)
                _Directors(
                  people: directors,
                  size: roomy ? 20 : 17,
                  onOpen: _openPerson,
                ),
            ],
          )
        else
          // Holds the title's place.
          Container(
            width: roomy ? 280 : 150,
            height: roomy ? 36 : 26,
            decoration: BoxDecoration(
              color: HomeLook.soft,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        if (!roomy && facts.isNotEmpty) ...[
          const SizedBox(height: 10),
          factsLine,
        ],
        if ((roomy && facts.isNotEmpty) || movie.genres.isNotEmpty) ...[
          SizedBox(height: roomy ? 16 : 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Phones have the facts on a line of their own.
              if (roomy && facts.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: factsLine,
                ),
              for (final genre in movie.genres) _Genre(genre),
            ],
          ),
        ],
      ],
    );
    final story = !known
        ? const <Widget>[]
        : [
            Text(
              overview.isEmpty ? l10n.homeComingSoon : overview,
              maxLines: _overviewExpanded ? null : 4,
              overflow: _overviewExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: HomeLook.text(16, height: 1.55),
            ),
            if (overview.length > (roomy ? 260 : 170))
              CalmTap(
                key: const ValueKey('film-overview-more'),
                radius: 6,
                onTap: () =>
                    setState(() => _overviewExpanded = !_overviewExpanded),
                builder: (context, hovered) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    _overviewExpanded
                        ? l10n.overviewShowLess
                        : l10n.overviewShowMore,
                    style: HomeLook.text(15,
                        weight: FontWeight.w600, color: HomeLook.accent),
                  ),
                ),
              ),
          ];
    final actions = _actions(movie, l10n, twoByTwo: !roomy);

    if (roomy) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isWide) _back(l10n),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _poster(movie, known, const Size(240, 360)),
              const SizedBox(width: 40),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      name,
                      const SizedBox(height: 18),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: story,
                        ),
                      ),
                      const SizedBox(height: 22),
                      actions,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isWide) _back(l10n),
        Row(
          children: [
            _poster(movie, known, const Size(128, 192)),
            const SizedBox(width: 18),
            Expanded(child: name),
          ],
        ),
        const SizedBox(height: 20),
        actions,
        const SizedBox(height: 20),
        ...story,
      ],
    );
  }

  Widget _back(AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: CalmPill(
            key: const ValueKey('film-back'),
            icon: AppIcons.backFor(context),
            label: l10n.overviewBack,
            tooltip: l10n.overviewBack,
            onTap: () => Navigator.maybePop(context),
          ),
        ),
      );

  Widget _poster(Movie movie, bool known, Size size) {
    final radius = BorderRadius.circular(16);
    final url = movie.posterUrl;
    final noPoster = Container(
      color: HomeLook.soft,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Text(
        known ? movie.title : '',
        maxLines: 5,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style:
            HomeLook.text(15, weight: FontWeight.w600, color: HomeLook.muted),
      ),
    );
    // The title is right beside it.
    return ExcludeSemantics(
      child: Hero(
        tag: widget.heroTag ?? 'detail-${movie.id}',
        child: ClipRRect(
          borderRadius: radius,
          child: Container(
            width: size.width,
            height: size.height,
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: HomeLook.line),
            ),
            child: url == null || url.isEmpty
                ? noPoster
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                    errorWidget: (_, __, ___) => noPoster,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _actions(
    Movie movie,
    AppLocalizations l10n, {
    required bool twoByTwo,
  }) {
    final membership = _membership(movie);
    final watched = membership.contains('watched');
    final watchlist = membership.contains('watchlist');
    CalmPill action(
      String key,
      IconData icon,
      String text,
      VoidCallback? onTap, {
      bool on = false,
    }) =>
        CalmPill(
          key: ValueKey('film-$key'),
          icon: icon,
          text: text,
          tone: on ? CalmPillTone.accent : CalmPillTone.soft,
          selected: on,
          expand: twoByTwo,
          onTap: onTap,
        );
    VoidCallback? toggle(FilmListId list) =>
        _listBusy.contains(list) ? null : () => _toggleList(movie, list);

    final buttons = [
      action(
        'watchlist',
        watchlist ? BootstrapIcons.clock_fill : BootstrapIcons.clock,
        l10n.filmToWatch,
        toggle(FilmListId.watchlist),
        on: watchlist,
      ),
      action(
        'watched',
        watched ? BootstrapIcons.eye_fill : BootstrapIcons.eye,
        l10n.homeWatchedTitle,
        toggle(FilmListId.watched),
        on: watched,
      ),
      action('suggest', BootstrapIcons.person_heart, l10n.filmSuggest,
          () => _openSuggest(movie)),
      action('trailer', BootstrapIcons.play, l10n.overviewPlayTrailer,
          () => _openTrailer(movie)),
    ];
    if (!twoByTwo) return Wrap(spacing: 8, runSpacing: 8, children: buttons);
    return Column(
      children: [
        for (var i = 0; i < buttons.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: buttons[i]),
              const SizedBox(width: 8),
              Expanded(child: buttons[i + 1]),
            ],
          ),
        ],
      ],
    );
  }

  Widget _feelings(
    AppLocalizations l10n,
    AsyncView<MovieReviewSummary> summary,
  ) =>
      switch (summary) {
        AsyncLoading() => const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: BeeLoader(size: 64)),
          ),
        AsyncFailed() => _RetryRow(
            message: l10n.reviewSummaryFailed,
            label: l10n.reviewRetry,
            onRetry: _reviews.load,
          ),
        AsyncReady(:final value) => FilmFeelings(
            summary: value,
            mine: _draftFeelings ?? value.feelings,
            onToggle: _toggleFeeling,
          ),
      };

  Widget _watch(Movie movie, {int limit = 5}) => _detail == null
      ? const SizedBox.shrink()
      : FilmWatch(
          providers: movie.watchProviders?.available ?? const [],
          limit: limit,
        );

  List<Widget> _credits(Movie movie, AppLocalizations l10n) {
    void open(FilmCredit person) =>
        _openPerson(person.personId!, person.name, person.role);
    if (movie.cast.isEmpty && movie.crew.isEmpty) {
      return [
        if (_detail != null)
          Text(l10n.overviewNoCastCrew,
              style: HomeLook.text(15, color: HomeLook.muted)),
      ];
    }
    return [
      if (movie.cast.isNotEmpty)
        FilmCredits(
          title: l10n.filmCast,
          onOpen: open,
          people: [
            for (final member in movie.cast)
              FilmCredit(
                name: member.name,
                role: member.role,
                personId: member.personId,
              ),
          ],
        ),
      if (movie.cast.isNotEmpty && movie.crew.isNotEmpty)
        const SizedBox(height: 40),
      if (movie.crew.isNotEmpty)
        FilmCredits(
          title: l10n.filmCrew,
          onOpen: open,
          people: [
            for (final member in movie.crew)
              FilmCredit(
                name: member.name,
                role: member.job,
                personId: member.personId,
              ),
          ],
        ),
    ];
  }

  bool get _isWide => WindowSizeClass.of(context).hasSideNav;

  /// Plays the trailer in the in-app pop-up player. Without a known YouTube
  /// video, falls back to the trailer link or a YouTube search in the browser.
  Future<void> _openTrailer(Movie shown) async {
    // The trailer id arrives with the details; wait if they are still loading.
    await _detailLoad;
    if (!mounted) return;
    final movie = _detail ?? shown;
    final videoId = movie.trailerYoutubeId;
    if (videoId != null) {
      await TrailerPlayerDialog.show(
        context,
        videoId: videoId,
        title: movie.displayTitle,
      );
      return;
    }
    final direct = movie.trailerUrl;
    final query = [
      movie.displayTitle,
      if (movie.year != null) '${movie.year}',
      'official trailer',
    ].join(' ');
    final uri = direct != null
        ? Uri.parse(direct)
        : Uri.https('www.youtube.com', '/results', {'search_query': query});
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.overviewTrailerUnavailable)),
      );
    }
  }

  /// One review per person: once the viewer has shared theirs, sharing goes.
  static bool _canShare(MovieReviewsState state) {
    final takes = state.takes;
    return takes is AsyncReady<List<Take>> &&
        !takes.value.any((take) => take.isMine && take.tag == TakeTag.review);
  }

  /// Shows the floating "Share your take" button while any part of "What
  /// people said" is on screen, and hides it once the section scrolls away.
  /// Checks after the frame: scroll notifications can arrive mid-layout,
  /// when the section's size cannot be read yet.
  void _scheduleShareCheck() {
    if (_shareCheckPending) return;
    _shareCheckPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _shareCheckPending = false;
      if (mounted) _updateShareButton();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _updateShareButton() {
    final box = _takesKey.currentContext?.findRenderObject() as RenderBox?;
    var visible = false;
    if (box != null && box.attached && box.hasSize) {
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      final screen = MediaQuery.sizeOf(context).height;
      // Appears once the section's title is comfortably in view.
      visible = top < screen - 120 && bottom > 80;
    }
    if (visible != _shareButtonVisible) {
      setState(() => _shareButtonVisible = visible);
    }
  }

  Widget _takesSection(AppLocalizations l10n, MovieReviewsState state) {
    final movie = _detail ?? widget.movie;
    return Column(
      key: _takesKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(
          l10n.reviewTakesTitle,
          trailing: _isWide && _canShare(state)
              ? CalmPill(
                  key: const ValueKey('film-add-take'),
                  text: l10n.filmShareYourTake,
                  tone: CalmPillTone.accent,
                  onTap: _openTakeComposer,
                )
              : null,
        ),
        switch (state.takes) {
          AsyncLoading() => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: BeeLoader(size: 64)),
            ),
          AsyncFailed() => _RetryRow(
              message: l10n.reviewTakesFailed,
              label: l10n.reviewRetry,
              onRetry: _reviews.load,
            ),
          AsyncReady(:final value) when value.isEmpty => Text(
              l10n.reviewTakesEmpty,
              style: HomeLook.text(16, color: HomeLook.muted),
            ),
          AsyncReady(:final value) => PeopleTakes(
              takes: value,
              movieId: widget.movie.id,
              repository: widget.reviewRepository,
              cover: TakeCoverInfo(
                film: Film(
                  imdbId: widget.movie.id,
                  title: movie.title,
                  posterUrl: movie.posterUrl,
                ),
                backdropUrl: movie.backdropUrl,
                year: movie.year,
              ),
            ),
        },
      ],
    );
  }
}

/// Who made the film, as large as a second title; each name opens their page.
class _Directors extends StatelessWidget {
  const _Directors({
    required this.people,
    required this.size,
    required this.onOpen,
  });

  final List<CrewMember> people;
  final double size;
  final void Function(String id, String name, String job) onOpen;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(context.l10n.findDirectedBy,
              style: HomeLook.text(15, color: HomeLook.muted, height: 1.4)),
          for (final (index, person) in people.indexed)
            _name(person, last: index == people.length - 1),
        ],
      );

  Widget _name(CrewMember person, {required bool last}) {
    Widget text(bool hovered) => Text(
          last ? person.name : '${person.name},',
          style: HomeLook.text(size,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.3,
                  tracking: -.015)
              .copyWith(
            decoration: hovered ? TextDecoration.underline : null,
          ),
        );
    final id = person.personId;
    if (id == null) return text(false);
    return CalmTap(
      key: ValueKey('film-director-$id'),
      onTap: () => onOpen(id, person.name, person.job),
      radius: 6,
      builder: (context, hovered) => text(hovered),
    );
  }
}

/// One of the film's genres, a little tinted.
class _Genre extends StatelessWidget {
  const _Genre(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: HomeLook.accent.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(name,
            style: HomeLook.text(14,
                weight: FontWeight.w500, color: HomeLook.accent, height: 1.3)),
      );
}

extension on Set<String> {
  void toggle(String value, bool add) => add ? this.add(value) : remove(value);
}

/// "Share your take", floating over the bottom of the page while "What
/// people said" is on screen. Slides up into view and back down.
class _FloatingShareButton extends StatelessWidget {
  const _FloatingShareButton({
    required this.visible,
    required this.label,
    required this.onTap,
  });

  final bool visible;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 260);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: duration,
        curve: Curves.easeOutCubic,
        offset: visible ? Offset.zero : const Offset(0, 1.2),
        child: AnimatedOpacity(
          duration: duration,
          opacity: visible ? 1 : 0,
          child: DecoratedBox(
            // Fades the page out under the button so it reads as floating.
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _pageBackground.withValues(alpha: 0),
                  _pageBackground.withValues(alpha: .92),
                ],
              ),
            ),
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 12),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.tokens.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: CalmPill(
                      text: label,
                      tone: CalmPillTone.accent,
                      height: 52,
                      expand: true,
                      onTap: onTap,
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
}

/// Bottom sheet to share a take (up to [_maxTakeLength] characters). Pops
/// how sharing ended, or null when dismissed. When the viewer still has to
/// pick a feeling, the sheet stays open with the draft and says so.
class _TakeComposerSheet extends StatefulWidget {
  const _TakeComposerSheet({required this.onShare});

  final Future<ShareTakeOutcome> Function(
    String body, {
    bool spoiler,
  }) onShare;

  @override
  State<_TakeComposerSheet> createState() => _TakeComposerSheetState();
}

class _TakeComposerSheetState extends State<_TakeComposerSheet> {
  final _controller = TextEditingController();

  /// The author's answer to "Does it have spoilers?"; null until picked.
  bool? _spoiler;
  bool _spoilerMissing = false;
  bool _sending = false;
  bool _needsFeeling = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    final spoiler = _spoiler;
    if (spoiler == null) {
      setState(() => _spoilerMissing = true);
      return;
    }
    setState(() {
      _sending = true;
      _needsFeeling = false;
    });
    final outcome = await widget.onShare(body, spoiler: spoiler);
    if (!mounted) return;
    if (outcome == ShareTakeOutcome.needsFeeling) {
      // Keep the draft: the feeling is picked on the page, then share again.
      setState(() {
        _sending = false;
        _needsFeeling = true;
      });
      return;
    }
    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final insets = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.filmYourTakeTitle,
                style: TextStyle(
                  color: _pageInk,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SpoilerChoice(
                value: _spoiler,
                enabled: !_sending,
                showError: _spoilerMissing,
                onChanged: (value) => setState(() {
                  _spoiler = value;
                  _spoilerMissing = false;
                }),
              ),
              if (_needsFeeling) ...[
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        BootstrapIcons.info_circle,
                        color: LuxeColors.accentHi,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.reviewNeedsFeeling,
                          style: TextStyle(
                            color: LuxeColors.text,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                enabled: !_sending,
                autofocus: true,
                minLines: 3,
                maxLines: 10,
                maxLength: _maxTakeLength,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _share(),
                style: TextStyle(color: _pageInk, fontSize: 16),
                decoration: InputDecoration(
                  hintText: l10n.reviewWhyHint,
                  hintStyle: TextStyle(color: _pageMuted, fontSize: 15),
                  counterStyle: TextStyle(color: _pageMuted, fontSize: 11),
                  filled: true,
                  fillColor: _pageChip,
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _sending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: l10n.reviewShare,
                          onPressed: _share,
                          icon: Icon(
                            BootstrapIcons.send_fill,
                            color: _pageBlue,
                            size: 22,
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

class _RetryRow extends StatelessWidget {
  const _RetryRow({
    required this.message,
    required this.label,
    required this.onRetry,
  });

  final String message;
  final String label;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: TextStyle(color: _pageMuted, fontSize: 13),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(label)),
      ],
    );
  }
}

/// Where a film page opens.
enum FilmPageStart { top, takes, writeTake }
