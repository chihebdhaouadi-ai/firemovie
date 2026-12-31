import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../film_reviews/presentation/widgets/take_actions.dart'
    show editTake;
import '../../../features/home/views/widgets/calm/compose_line.dart'
    show WriterFace;
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/session.dart';
import '../../../core/viewer.dart';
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
import '../data/rewatch_hint.dart';
import 'widgets/film/film_facts.dart';
import 'widgets/film/film_feelings.dart';
import 'widgets/film/films_like.dart';
import 'widgets/film/watched_button.dart';
import 'widgets/trailer_player_dialog.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../home/views/widgets/calm/page_bar.dart';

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

  /// Feelings tapped but not yet saved; saves run one at a time.
  List<FilmReaction>? _draftFeelings;
  bool _savingFeelings = false;
  Timer? _feelingsWait;
  static const _feelingsPause = Duration(milliseconds: 700);

  /// The viewer's lists for this film once changed here; null means "use the
  /// film's own membership flags".
  Set<String>? _inLists;
  final Set<FilmListId> _listBusy = {};

  /// When the viewer saw it, once changed here.
  WatchLog? _log;
  bool _logBusy = false;

  /// "Tap for a rewatch" under the button, on the first page of a watched film.
  bool _rewatchHint = false;

  /// Runs while a rewatch just logged can be taken back.
  Timer? _loggedWait;
  static const _loggedFor = Duration(seconds: 6);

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
        final box = target.findRenderObject();
        final position = Scrollable.maybeOf(target)?.position;
        if (box == null || position == null) return;
        // Below the shell's bar, which the page runs under.
        final to =
            (RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset -
                    TopBarScope.of(target))
                .clamp(position.minScrollExtent, position.maxScrollExtent);
        if (MediaQuery.disableAnimationsOf(target)) {
          position.jumpTo(to);
        } else {
          await position.animateTo(to,
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic);
        }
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
    _loggedWait?.cancel();
    _title.dispose();
    _reviews.close();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final detail = await _repository.fetchDetail(widget.movie.id);
      if (!mounted) return;
      setState(() => _detail = detail);
      if (detail.isWatched && detail.timesWatched < 2 && _inLists == null) {
        final hint = await RewatchHint.take();
        if (hint && mounted) setState(() => _rewatchHint = true);
      }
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
          _rewatchHint = false;
          _loggedWait?.cancel();
          _loggedWait = null;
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
          // Off the list and on again, it starts afresh.
          if (list == FilmListId.watched) _log = const WatchLog(times: 1);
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

  /// Seen once more, or with [undo] that taken back.
  Future<void> _watchAgain(Movie movie, {bool undo = false}) async {
    if (_logBusy) return;
    final l10n = context.l10n;
    _loggedWait?.cancel();
    setState(() {
      _logBusy = true;
      _loggedWait = null;
    });
    try {
      final log = await (undo
          ? _lists.undoWatchAgain(movie.id)
          : _lists.watchAgain(movie.id));
      if (!mounted) return;
      setState(() {
        _log = log;
        if (!undo) {
          _loggedWait = Timer(_loggedFor, () {
            if (mounted) setState(() => _loggedWait = null);
          });
        }
      });
    } catch (_) {
      if (mounted) _snack(l10n.filmListFailed);
    } finally {
      if (mounted) setState(() => _logBusy = false);
    }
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
            return NotificationListener<ScrollNotification>(
              onNotification: (note) {
                if (note.metrics.axis == Axis.vertical) {
                  _title.value = note.metrics.pixels > 90;
                }
                return false;
              },
              child: UnderTopBar(
                  builder: (context, inset) => CustomScrollView(
                        slivers: [
                          if (inset > 0)
                            SliverToBoxAdapter(child: SizedBox(height: inset)),
                          if (!_isWide) _topBar(movie, l10n),
                          SliverToBoxAdapter(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                    maxWidth: PageWidth.page + 2 * 20),
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                      20, _isWide ? 16 : 4, 20, 56),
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
                      )),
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
          icon: Icon(AppIcons.backFor(context), color: HomeLook.ink, size: 22),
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

  static const _sideWidth = 320.0;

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
              const SizedBox(width: 40),
              SizedBox(
                width: _sideWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._credits(movie, l10n),
                    _watch(movie),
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
        const SizedBox(height: 12),
        ..._credits(movie, l10n),
        _watch(movie),
        if (friends != null) ...[gap, friends],
        gap,
        takes,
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
    final facts = switch (movie.runtime) {
      final minutes? => l10n.findDetailsRuntime(minutes),
      null => '',
    };
    final factsLine =
        Text(facts, style: HomeLook.text(15, color: HomeLook.muted));
    final directors = movie.directors;
    final titleSize = roomy
        ? (movie.title.length > 28 ? 24.0 : 32.0)
        : (movie.title.length > 24 ? 20.0 : 24.0);
    // The year and who directed it are one size.
    const asideSize = 15.0;
    final title = !known
        ? null
        : Semantics(
            header: true,
            // The title is loud; its year goes with it, light and small.
            child: Text.rich(
              TextSpan(
                text: movie.title,
                children: [
                  if (movie.year case final year?)
                    TextSpan(
                      text: '\u2002$year',
                      style: HomeLook.text(asideSize,
                          color: HomeLook.muted, height: 1.1),
                    ),
                ],
              ),
              key: const ValueKey('film-title'),
              style: HomeLook.text(
                titleSize,
                weight: FontWeight.w600,
                color: HomeLook.ink,
                height: 1.1,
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
            spacing: 20,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              title,
              if (directors.isNotEmpty)
                _Directors(
                  people: directors,
                  size: asideSize,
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
        if ((roomy && facts.isNotEmpty) ||
            movie.genres.isNotEmpty ||
            movie.ageRating != null) ...[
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
              if (movie.ageRating case final age?)
                _AgeRating(age, code: movie.rated!),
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
              style: HomeLook.text(17, height: 1.55),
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
                        weight: FontWeight.w500, color: HomeLook.accent),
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
          child: const PageBack(key: ValueKey('film-back')),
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
            HomeLook.text(15, weight: FontWeight.w500, color: HomeLook.muted),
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

    final times = _log?.times ?? movie.timesWatched;
    final last = _log == null ? movie.lastWatched : _log!.dates.firstOrNull;
    final note = !watched
        ? null
        : _loggedWait != null
            ? RewatchLogged(
                onUndo: () => unawaited(_watchAgain(movie, undo: true)))
            : _rewatchHint
                ? WatchedNote(l10n.filmTapRewatch, bright: true)
                : times > 1 && last != null
                    ? WatchedNote(l10n.filmLastWatched(
                        MaterialLocalizations.of(context)
                            .formatShortDate(last)))
                    : null;
    final buttons = [
      WatchedButton(
        watched: watched,
        times: times,
        expand: twoByTwo,
        onAdd: toggle(FilmListId.watched),
        onOpened: () {
          if (_rewatchHint) setState(() => _rewatchHint = false);
        },
        onAgain: () => unawaited(_watchAgain(movie)),
        onHistory: () => unawaited(
            showWatchHistory(context, load: () => _lists.watchLog(movie.id))),
        onRemove: () => unawaited(_toggleList(movie, FilmListId.watched)),
      ),
      action(
        'watchlist',
        watchlist ? BootstrapIcons.clock_fill : BootstrapIcons.clock,
        l10n.filmToWatch,
        toggle(FilmListId.watchlist),
        on: watchlist,
      ),
      action('suggest', BootstrapIcons.person_heart, l10n.filmSuggest,
          () => _openSuggest(movie)),
      action('trailer', BootstrapIcons.play, l10n.overviewPlayTrailer,
          () => _openTrailer(movie)),
    ];
    if (!twoByTwo) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: buttons),
          // Always there: beside the poster everything is centred, and would
          // move from under the mouse with each note.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: note,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < buttons.length; i += 2) ...[
          // Under the button it is about.
          if (i == 2 && note != null) note,
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: buttons[i]),
              const SizedBox(width: 8),
              Expanded(
                child: i + 1 < buttons.length
                    ? buttons[i + 1]
                    : const SizedBox.shrink(),
              ),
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
            padding: EdgeInsets.only(top: 8, bottom: 24),
            child: ShimmerLoading(LoadingShape.feelings),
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

  Widget _watch(Movie movie) => _detail == null
      ? const SizedBox.shrink()
      : FilmWatch(
          providers: movie.watchProviders?.available ?? const [],
        );

  List<Widget> _credits(Movie movie, AppLocalizations l10n) {
    void open(FilmCredit person) =>
        _openPerson(person.personId!, person.name, person.role);
    if (movie.cast.isEmpty && movie.crew.isEmpty) {
      return [
        if (_detail != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.overviewNoCastCrew,
                style: HomeLook.text(15, color: HomeLook.muted)),
          ),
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
      if (movie.cast.isNotEmpty) const SizedBox(height: 12),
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
      if (movie.crew.isNotEmpty) const SizedBox(height: 12),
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

  /// One review per person: once the viewer has shared theirs, it stands
  /// where sharing was.
  static Take? _mine(MovieReviewsState state) => switch (state.takes) {
        AsyncReady(:final value) => value
            .where((take) => take.isMine && take.tag == TakeTag.review)
            .firstOrNull,
        _ => null,
      };

  static bool _canShare(MovieReviewsState state) =>
      state.takes is AsyncReady<List<Take>> && _mine(state) == null;

  Widget _takesSection(AppLocalizations l10n, MovieReviewsState state) {
    final movie = _detail ?? widget.movie;
    final mine = _mine(state);
    Widget people(List<Take> takes) => PeopleTakes(
          takes: takes,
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
        );
    return Column(
      key: _takesKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.reviewTakesTitle),
        if (mine != null)
          _TakePlace(
            key: const ValueKey('film-my-take'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.filmYourTake,
                          style: HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.accent)),
                    ),
                    CalmPill(
                      key: const ValueKey('film-edit-take'),
                      icon: BootstrapIcons.pencil,
                      text: l10n.takeActionEdit,
                      tone: CalmPillTone.soft,
                      height: 38,
                      onTap: () => unawaited(editTake(context,
                          take: mine, onEdited: _reviews.takeEdited)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                people([mine]),
              ],
            ),
          )
        else if (_canShare(state))
          ValueListenableBuilder(
            valueListenable: Viewer.current,
            builder: (context, viewer, _) => _ShareTake(
              key: const ValueKey('film-add-take'),
              title: movie.title,
              name: viewer?.name,
              avatarUrl: viewer?.avatarUrl,
              onTap: _openTakeComposer,
            ),
          ),
        switch (state.takes) {
          AsyncLoading() => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: ShimmerLoading(LoadingShape.posts, count: 2),
            ),
          AsyncFailed() => _RetryRow(
              message: l10n.reviewTakesFailed,
              label: l10n.reviewRetry,
              onRetry: _reviews.load,
            ),
          AsyncReady(:final value) when value.isEmpty => Text(
              l10n.reviewTakesEmpty,
              style: HomeLook.text(17, color: HomeLook.muted),
            ),
          AsyncReady(:final value) => people([
              for (final take in value)
                if (take != mine) take,
            ]),
        },
      ],
    );
  }
}

/// Where the viewer's own take is or will be: the one tinted place among the
/// takes, so it is seen first.
class _TakePlace extends StatelessWidget {
  const _TakePlace({super.key, required this.child, this.hovered = false});

  final Widget child;
  final bool hovered;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        margin: const EdgeInsets.only(bottom: 28),
        padding: EdgeInsets.all(FilmPanel.inset(context)),
        decoration: BoxDecoration(
          color: HomeLook.accent.withValues(alpha: hovered ? .18 : .11),
          borderRadius: BorderRadius.circular(FilmPanel.radius),
          border: Border.all(
              color: HomeLook.accent.withValues(alpha: hovered ? .9 : .5),
              width: 1.5),
        ),
        child: child,
      );
}

/// The way to a take of one's own. All of it is one button.
class _ShareTake extends StatelessWidget {
  const _ShareTake({
    super.key,
    required this.title,
    required this.onTap,
    this.name,
    this.avatarUrl,
  });

  final String title;
  final VoidCallback onTap;
  final String? name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ask =
        title.isEmpty ? l10n.filmShareYourTake : l10n.filmTakeInvite(title);
    return CalmTap(
      onTap: onTap,
      radius: FilmPanel.radius,
      label: '$ask ${l10n.filmShareYourTake}',
      builder: (context, hovered) => _TakePlace(
        hovered: hovered,
        child: LayoutBuilder(builder: (context, constraints) {
          final button = Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
              color: HomeLook.accent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(l10n.filmShareYourTake,
                  textAlign: TextAlign.center,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.onAccent)),
            ),
          );
          final words = Row(
            children: [
              WriterFace(name: name, url: avatarUrl, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Text(ask,
                    style: HomeLook.text(17,
                        weight: FontWeight.w600,
                        color: HomeLook.ink,
                        height: 1.35)),
              ),
            ],
          );
          return constraints.maxWidth >= 480
              ? Row(children: [
                  Expanded(child: words),
                  const SizedBox(width: 16),
                  button,
                ])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [words, const SizedBox(height: 14), button],
                );
        }),
      ),
    );
  }
}

/// Who made the film, quieter than the title; each name opens their page.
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
              style: HomeLook.text(size, color: HomeLook.muted, height: 1.4)),
          for (final (index, person) in people.indexed)
            _name(person, last: index == people.length - 1),
        ],
      );

  Widget _name(CrewMember person, {required bool last}) {
    Widget text(bool hovered) => Text(
          last ? person.name : '${person.name},',
          style: HomeLook.text(size,
                  weight: FontWeight.w500, color: HomeLook.body, height: 1.4)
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
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.accent, height: 1.3)),
      );
}

/// Who the film is for, set apart from the genres by its outline.
class _AgeRating extends StatelessWidget {
  const _AgeRating(this.age, {required this.code});

  final String age;

  /// As the film's own rating is called.
  final String code;

  @override
  Widget build(BuildContext context) {
    final note = context.l10n.ageRatingNote(code);
    return Tooltip(
      message: note,
      child: Semantics(
        label: note,
        excludeSemantics: true,
        child: Container(
          key: const ValueKey('film-age-rating'),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: HomeLook.muted),
          ),
          child: Text(age,
              style: HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.ink, height: 1.3)),
        ),
      ),
    );
  }
}

extension on Set<String> {
  void toggle(String value, bool add) => add ? this.add(value) : remove(value);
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
                            fontSize: 15,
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
                style: TextStyle(color: _pageInk, fontSize: 17),
                decoration: InputDecoration(
                  hintText: l10n.reviewWhyHint,
                  hintStyle: TextStyle(color: _pageMuted, fontSize: 15),
                  counterStyle: TextStyle(color: _pageMuted, fontSize: 12),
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
