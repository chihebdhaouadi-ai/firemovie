import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../film_reviews/presentation/widgets/my_takes.dart';
import '../../film_reviews/presentation/widgets/take_form.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/collection_action_snackbar.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../features/home/views/widgets/calm/ios_parts.dart';
import '../../../features/home/views/widgets/calm/compose_line.dart'
    show ComposeLine;
import '../../../core/ios_motion.dart';
import '../../../core/motion.dart';
import '../../../core/poster_url.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/widgets/glass_lift.dart';
import '../../../core/widgets/ios_glass.dart';
import 'widgets/film_ios_hero.dart';
import '../../../core/session.dart';
import '../../../core/viewer.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/l10n_context.dart';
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
import '../../home/views/widgets/ios_poster_flight.dart';
import '../../home/data/home_models.dart' show Film;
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

Color get _pageBackground => LuxeColors.bg;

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
  bool _detailFailed = false;
  late final Future<void> _detailLoad;
  bool _overviewExpanded = false;

  final _takesKey = GlobalKey();

  /// The line in the takes section that one writes in.
  final _writeKey = GlobalKey<TakeFormState>();

  /// Whether the title has scrolled away, so the phone's top bar shows it.
  final _title = ValueNotifier(false);

  /// Feelings tapped but not yet saved; saves run one at a time.
  List<FilmReaction>? _draftFeelings;
  Future<void>? _savingFeelings;
  Timer? _feelingsWait;
  static const _feelingsPause = Duration(milliseconds: 700);

  /// The viewer's lists for this film once changed here; null means "use the
  /// film's own membership flags".
  Set<String>? _inLists;
  final Set<FilmListId> _listBusy = {};

  /// When the viewer saw it, once changed here.
  WatchLog? _log;
  bool _logBusy = false;

  /// Rewatch lights up, on the first page of a watched film.
  bool _rewatchHint = false;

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
          if (mounted) unawaited(_openTakeForm());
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
        if (!motionEnabled(target)) {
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
    _title.dispose();
    _reviews.close();
    super.dispose();
  }

  Future<void> _load() async {
    if (_detailFailed) setState(() => _detailFailed = false);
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
      if (mounted) setState(() => _detailFailed = true);
    }
  }

  static const _listKeys = {
    FilmListId.watched: 'watched',
    FilmListId.watchlist: 'watchlist',
  };

  Set<String> _membership(Movie movie) => _inLists ?? movie.inLists.toSet();

  void _snack(String message, {ToastKind kind = ToastKind.failed}) {
    ScaffoldMessenger.of(context).toast(message, kind: kind);
  }

  /// Says what happened to the film, with the way back. [moved]: marking it
  /// watched took it off To Watch.
  void _sayListed(Movie movie, FilmListId list,
      {required bool added, required bool moved}) {
    final l10n = context.l10n;
    final name = list == FilmListId.watched
        ? l10n.homeWatchedTitle
        : l10n.homeWatchlistTitle;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(collectionActionSnackBar(
        title: movie.displayTitle,
        year: movie.year?.toString(),
        posterUrl: movie.posterUrl,
        removed: !added,
        said: !added
            ? l10n.findRemovedSnackbar(name)
            : moved
                ? l10n.findMovedToWatched
                : l10n.findAddedSnackbar(name),
        undoLabel: l10n.findUndo,
        onUndo: () async {
          if (!mounted) return;
          // On To Watch again, it is off Watched only after that is done.
          await _toggleList(movie, list, say: false);
          if (moved && mounted) {
            await _toggleList(movie, FilmListId.watchlist, say: false);
          }
        },
      ));
  }

  /// Adds or removes the film from Watched / Watchlist. The button changes at
  /// once and rolls back if the server refuses.
  Future<void> _toggleList(Movie movie, FilmListId list,
      {bool say = true}) async {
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
        });
        var moved = false;
        try {
          if (adding) {
            final entry = await _lists.add(list, movie.id);
            moved = entry.removedFromWatchlist;
            if (moved && mounted) {
              setState(() => _inLists = {..._inLists!}..remove('watchlist'));
            }
          } else {
            await _lists.remove(list, movie.id);
          }
          // Off the list and on again, it starts afresh.
          if (list == FilmListId.watched) _log = const WatchLog(times: 1);
          if (say && mounted) {
            _sayListed(movie, list, added: adding, moved: moved);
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

  /// Seen once more, or with [undo] that taken back.
  Future<void> _watchAgain(Movie movie, {bool undo = false}) async {
    if (_logBusy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _logBusy = true;
      _rewatchHint = false;
    });
    try {
      final log = await (undo
          ? _lists.undoWatchAgain(movie.id)
          : _lists.watchAgain(movie.id));
      if (!mounted) return;
      setState(() => _log = log);
      if (undo) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(collectionActionSnackBar(
          title: movie.displayTitle,
          year: movie.year?.toString(),
          posterUrl: movie.posterUrl,
          said: l10n.filmRewatchLogged,
          undoLabel: l10n.findUndo,
          onUndo: () {
            if (mounted) unawaited(_watchAgain(movie, undo: true));
          },
        ));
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
        if (sent == true && mounted) {
          _snack(l10n.suggestionSent, kind: ToastKind.done);
        }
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

  /// Saves what was tapped without waiting any longer. Done when the server
  /// has it.
  Future<void> _flushFeelings() async {
    if (_feelingsWait?.isActive ?? false) {
      _feelingsWait!.cancel();
      await _saveFeelings();
    } else {
      await _savingFeelings;
    }
  }

  Future<void> _saveFeelings() => _savingFeelings ??= _sendFeelings();

  Future<void> _sendFeelings() async {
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
      _savingFeelings = null;
    }
  }

  /// Sends a take; null once it is there, otherwise what to tell its writer.
  Future<String?> _shareTake(String body, {required bool spoiler}) async {
    final l10n = context.l10n;
    // A take needs a feeling: one just tapped must be there first.
    await _flushFeelings();
    final outcome = await _reviews.shareTakeOutcome(body, spoiler: spoiler);
    if (outcome == ShareTakeOutcome.shared && mounted) {
      _snack(l10n.reviewSharedThanks, kind: ToastKind.done);
    }
    return switch (outcome) {
      ShareTakeOutcome.shared => null,
      ShareTakeOutcome.alreadyShared => l10n.reviewAlreadyShared,
      ShareTakeOutcome.needsFeeling => l10n.reviewNeedsFeeling,
      ShareTakeOutcome.failed => l10n.reviewTakeFailed,
    };
  }

  /// A guest wants to write: signs in first. Whether they may go on.
  Future<bool> _signInToWrite() async {
    if (!await signInFirst(context, context.l10n.authReasonPost)) return false;
    // They may have shared a take on this film already.
    await _reviews.load();
    return mounted && _canWrite(_reviews.state);
  }

  /// A take in a window of its own, from beside the feelings or from a page
  /// that led here to write one.
  Future<void> _openTakeForm() async {
    if (Session.isGuest && !await _signInToWrite()) return;
    if (!mounted) return;
    final viewer = Viewer.current.value;
    final shared = await showTakeForm<bool>(
      context,
      builder: (window) => TakeForm(
        title: context.l10n.filmYourTakeTitle,
        label: context.l10n.filmYourTakeTitle,
        hint: context.l10n.reviewWhyHint,
        submit: context.l10n.homePost,
        film: _film,
        name: viewer?.name,
        avatarUrl: viewer?.avatarUrl,
        feelings: _draftFeelings ?? _savedFeelings ?? const [],
        onFeeling: _savedFeelings == null
            ? null
            : (feeling) => unawaited(_toggleFeeling(feeling)),
        onClose: () => Navigator.of(window).pop(),
        onSend: (body, {required spoiler}) async {
          final problem = await _shareTake(body, spoiler: spoiler);
          if (problem == null && window.mounted) {
            Navigator.of(window).pop(true);
          }
          return problem;
        },
      ),
    );
    // To where the words went.
    if ((shared ?? false) && mounted) await _scrollToTakes();
  }

  /// The film as posts about it name it.
  Film get _film {
    final movie = _detail ?? widget.movie;
    return Film(
      imdbId: widget.movie.id,
      title: movie.title,
      posterUrl: movie.posterUrl,
    );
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
                  art: _glassWide ? movie.backdropUrl ?? movie.posterUrl : null,
                  builder: (context, inset) {
                    final hero = _heroLayout(context);
                    final page = CustomScrollView(
                      slivers: [
                        if (inset > 0 || _glassWide)
                          SliverToBoxAdapter(
                              child: SizedBox(
                                  height: _glassWide
                                      ? topOf(context, inset)
                                      : inset)),
                        if (!_isWide && !hero && !_glassWide)
                          _topBar(movie, l10n),
                        if (hero)
                          SliverToBoxAdapter(
                            child: _iosHero(movie, l10n),
                          ),
                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxWidth: PageWidth.page + 2 * 20),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                    20,
                                    hero
                                        ? 20
                                        : (_isWide || _glassWide ? 16 : 4),
                                    20,
                                    56),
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
                    );
                    if (!hero) return page;
                    return Stack(children: [page, _iosTopBar(movie, l10n)]);
                  }),
            );
          },
        ),
      ),
    );
  }

  /// Windows with a side panel, in the glass look: the film stands over the
  /// colours of its own poster.
  bool get _glassWide => isGlassRoomy(context);

  /// The iPhone app leads with the poster.
  bool _heroLayout(BuildContext context) =>
      !_isWide &&
      isGlassLook(context) &&
      MediaQuery.sizeOf(context).width < 640;

  /// Over the poster: a glass back button, and a bar with the film's title
  /// once its own has scrolled away.
  Widget _iosTopBar(Movie movie, AppLocalizations l10n) => IosPageBar(
        title: movie.title,
        shown: _title,
        leading: GlassButton(
          key: const ValueKey('film-back'),
          icon: AppIcons.backFor(context),
          label: l10n.overviewBack,
          onTap: () => Navigator.maybePop(context),
        ),
      );

  Widget _iosHero(Movie movie, AppLocalizations l10n) {
    final known = movie.title.isNotEmpty;
    final membership = _membership(movie);
    final watched = membership.contains('watched');
    final watchlist = membership.contains('watchlist');
    VoidCallback? toggle(FilmListId list) =>
        _listBusy.contains(list) ? null : () => _toggleList(movie, list);
    final muted = HomeLook.text(15, color: HomeLook.muted);
    final facts = [
      if (movie.year case final year?) '$year',
      if (movie.runtime case final minutes?) l10n.findDetailsRuntime(minutes),
      if (movie.genres.isNotEmpty) movie.genres.take(2).join(', '),
    ].join('  ·  ');
    final url = movie.posterUrl;
    final blank = ColoredBox(color: HomeLook.soft);
    return FilmIosHero(
      afterPoster: widget.heroTag != null,
      poster: ExcludeSemantics(
        child: Hero(
          tag: widget.heroTag ?? 'detail-${movie.id}',
          flightShuttleBuilder: iosPosterFlight(url),
          child: url == null || url.isEmpty
              ? blank
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  placeholder: (_, __) => blank,
                  errorWidget: (_, __, ___) => blank,
                ),
        ),
      ),
      title: known
          ? Semantics(
              header: true,
              child: Text(
                movie.title,
                key: const ValueKey('film-title'),
                textAlign: TextAlign.center,
                style: HomeLook.text(
                  movie.title.length > 28 ? 22 : 28,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.12,
                  tracking: -.035,
                ),
              ),
            )
          // Holds the title's place.
          : const ShimmerLight(
              child: ShimmerBox(width: 200, height: 30, radius: 10)),
      details: [
        // Phones have no room for them beside the title.
        if (movie.directors.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: Center(
              child: _Directors(
                  people: movie.directors, size: 15, onOpen: _openPerson),
            ),
          ),
        if (facts.isNotEmpty)
          Text(facts, textAlign: TextAlign.center, style: muted),
        if (movie.ageRating case final age?)
          _AgeRating(age, code: movie.rated!),
        if (_detailLoading && movie.genres.isEmpty) const _FactsLoading(),
      ],
      primary: CalmPill(
        key: const ValueKey('film-trailer'),
        icon: CupertinoIcons.play_fill,
        text: l10n.overviewPlayTrailer,
        tone: CalmPillTone.ink,
        height: 46,
        expand: true,
        onTap: () => _openTrailer(movie),
      ),
      actions: [
        _watchedButton(
          movie,
          watched: watched,
          onAdd: toggle(FilmListId.watched),
          builder: (context, onTap) => FilmIosAction(
            key: const ValueKey('film-watched'),
            icon: watched ? CupertinoIcons.eye_fill : CupertinoIcons.eye,
            text: switch (_timesWatched(movie)) {
              final times when watched && times > 1 =>
                '${l10n.homeWatchedTitle} · $times×',
              _ => l10n.homeWatchedTitle,
            },
            on: watched,
            onTap: onTap,
          ),
        ),
        FilmIosAction(
          key: const ValueKey('film-watchlist'),
          icon: watchlist ? CupertinoIcons.clock_fill : CupertinoIcons.clock,
          text: l10n.filmToWatch,
          on: watchlist,
          onTap: toggle(FilmListId.watchlist),
        ),
        FilmIosAction(
          key: const ValueKey('film-suggest'),
          icon: CupertinoIcons.person_badge_plus,
          text: l10n.filmSuggest,
          onTap: () => _openSuggest(movie),
        ),
      ],
      // Rewatch under Watched, in the same third, and what it is about beside.
      note: !watched
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _rewatch(movie, height: 34),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child:
                          _watchedNote(movie, l10n) ?? const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  int _timesWatched(Movie movie) => _log?.times ?? movie.timesWatched;

  /// Watched, with what can be done about it on a watched film.
  Widget _watchedButton(
    Movie movie, {
    required bool watched,
    required VoidCallback? onAdd,
    bool expand = false,
    Widget Function(BuildContext context, VoidCallback? onTap)? builder,
  }) =>
      WatchedButton(
        watched: watched,
        times: _timesWatched(movie),
        height: _glassWide ? 48 : 44,
        expand: expand,
        onAdd: onAdd,
        onHistory: () => unawaited(
            showWatchHistory(context, load: () => _lists.watchLog(movie.id))),
        onRemove: () => unawaited(_toggleList(movie, FilmListId.watched)),
        builder: builder,
      );

  /// Right under Watched, as wide as it and a little lower.
  Widget _rewatch(Movie movie, {double height = 38}) => CalmReveal(
        child: RewatchButton(
          key: const ValueKey('film-watched-again'),
          times: _timesWatched(movie),
          height: height,
          fresh: _rewatchHint,
          onTap: _logBusy ? null : () => unawaited(_watchAgain(movie)),
        ),
      );

  /// When a film seen more than once was seen last.
  Widget? _watchedNote(Movie movie, AppLocalizations l10n) {
    final last = _log == null ? movie.lastWatched : _log!.dates.firstOrNull;
    if (_timesWatched(movie) <= 1 || last == null) return null;
    return WatchedNote(l10n.filmLastWatched(
        MaterialLocalizations.of(context).formatShortDate(last)));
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

  /// On wide windows everything under the film lies on a ground of its own.
  Widget _onCard(Widget child) => _glassWide
      ? DecoratedBox(
          decoration: FilmPanel.look,
          child: Padding(
            padding: EdgeInsets.all(FilmPanel.inset(context)),
            child: child,
          ),
        )
      : child;

  Widget _content(
    Movie movie,
    AppLocalizations l10n,
    MovieReviewsState state,
    double width,
  ) {
    final header = _header(movie, l10n, width);
    final feelings = _feelings(l10n, state);
    final friends = Session.isGuest
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilmHeading(l10n.overviewActivityTitle),
              _onCard(
                FriendActivity(
                  movieId: movie.id,
                  repository: widget.reviewRepository,
                  embedded: true,
                ),
              ),
            ],
          );
    final takes = _takesSection(l10n, state);
    final footer = widget.footer;
    final gap = SizedBox(height: _glassWide ? 56 : 48);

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
              SizedBox(width: _glassWide ? PageWidth.gap : 40),
              SizedBox(
                width: _glassWide
                    ? math.min(PageWidth.side, width * .32)
                    : _sideWidth,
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

  /// The details are on their way.
  bool get _detailLoading => _detail == null && !_detailFailed;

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
            _detailLoading ||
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
              if (_detailLoading && movie.genres.isEmpty) const _FactsLoading(),
            ],
          ),
        ],
      ],
    );
    final story = [
      if (overview.isNotEmpty) ...[
        Text(
          overview,
          maxLines: _overviewExpanded ? null : 4,
          overflow:
              _overviewExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: HomeLook.text(17, height: 1.55),
        ),
        if (overview.length > (roomy ? 260 : 170))
          CalmTap(
            key: const ValueKey('film-overview-more'),
            radius: 6,
            onTap: () => setState(() => _overviewExpanded = !_overviewExpanded),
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
      ] else if (_detailLoading)
        // The lines it will have, with a light running over them.
        const ShimmerLoading(LoadingShape.lines,
            key: ValueKey('film-story-loading'), count: 4)
      else if (_detailFailed)
        _RetryRow(
          message: l10n.findDetailsErrorTitle,
          label: l10n.findDetailsRetry,
          onRetry: _load,
        )
      else
        Text(
          (movie.year ?? 0) > DateTime.now().year
              ? l10n.homeComingSoon
              : l10n.filmNoStory,
          style: HomeLook.text(17, color: HomeLook.muted, height: 1.55),
        ),
    ];
    if (_heroLayout(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: story,
      );
    }
    if (_glassWide) return _wideHero(movie, l10n, width, story);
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

  /// Wide windows in the glass look: the whole poster, and beside it the film's
  /// name as large as on a television, with what it is and what to do with it.
  Widget _wideHero(
    Movie movie,
    AppLocalizations l10n,
    double width,
    List<Widget> story,
  ) {
    final known = movie.title.isNotEmpty;
    final roomy = width >= 1000;
    final poster = roomy ? const Size(312, 468) : const Size(260, 390);
    final facts = [
      if (movie.year case final year?) '$year',
      if (movie.runtime case final minutes?) l10n.findDetailsRuntime(minutes),
    ].join('  ·  ');
    final size = switch (movie.title.length) {
      <= 24 => roomy ? 60.0 : 46.0,
      <= 44 => roomy ? 46.0 : 38.0,
      _ => 34.0,
    };
    final title = !known
        ? Container(
            width: 360,
            height: 52,
            decoration: BoxDecoration(
              color: HomeLook.fill,
              borderRadius: BorderRadius.circular(14),
            ),
          )
        : Semantics(
            header: true,
            child: Text(
              movie.title,
              key: const ValueKey('film-title'),
              style: HomeLook.text(
                size,
                weight: FontWeight.w600,
                color: HomeLook.ink,
                height: 1.06,
                tracking: -.05,
              ),
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _back(l10n),
        Row(
          children: [
            HoverLift(
              radius: 20,
              child: _poster(movie, known, poster, corner: 20),
            ),
            SizedBox(width: roomy ? 60 : 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IosAppear(
                    afterPage: widget.heroTag != null,
                    // Who directed it beside the title, or under a long one.
                    child: Wrap(
                      spacing: 24,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        title,
                        if (movie.directors.isNotEmpty)
                          Padding(
                            // Both stand on one line, whatever their size.
                            padding: EdgeInsets.only(
                                bottom: math.max(0, size * .224 - 5)),
                            child: _Directors(
                              people: movie.directors,
                              size: 17,
                              onOpen: _openPerson,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (facts.isNotEmpty)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: Text(facts,
                              style: HomeLook.text(17,
                                  weight: FontWeight.w500,
                                  color: HomeLook.body)),
                        ),
                      for (final genre in movie.genres) _Genre(genre),
                      if (movie.ageRating case final age?)
                        _AgeRating(age, code: movie.rated!),
                      if (_detailLoading && movie.genres.isEmpty)
                        const _FactsLoading(),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: story,
                    ),
                  ),
                  const SizedBox(height: 28),
                  IosAppear(
                    index: 2,
                    afterPage: widget.heroTag != null,
                    child: _actions(movie, l10n, twoByTwo: false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _back(AppLocalizations l10n) => Padding(
        padding: EdgeInsets.only(bottom: _glassWide ? 28 : 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: const PageBack(key: ValueKey('film-back')),
        ),
      );

  Widget _poster(Movie movie, bool known, Size size, {double corner = 16}) {
    final radius = BorderRadius.circular(corner);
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
        flightShuttleBuilder:
            _glassWide ? iosPosterFlight(url, corner: corner) : null,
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
                    imageUrl: _glassWide
                        ? posterUrlForWidth(url,
                            size.width * MediaQuery.devicePixelRatioOf(context))
                        : url,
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
          tone: key == 'trailer' && _glassWide
              ? CalmPillTone.ink
              : on
                  ? CalmPillTone.accent
                  : CalmPillTone.soft,
          height: _glassWide ? 48 : 44,
          selected: on,
          expand: twoByTwo,
          onTap: onTap,
        );
    VoidCallback? toggle(FilmListId list) =>
        _listBusy.contains(list) ? null : () => _toggleList(movie, list);

    final note = watched ? _watchedNote(movie, l10n) : null;
    Widget watchedOver = _watchedButton(movie,
        watched: watched,
        onAdd: toggle(FilmListId.watched),
        expand: twoByTwo || watched);
    if (watched) {
      watchedOver = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [watchedOver, const SizedBox(height: 8), _rewatch(movie)],
      );
      if (!twoByTwo) watchedOver = IntrinsicWidth(child: watchedOver);
    }
    final toWatch = action(
      'watchlist',
      watchlist ? BootstrapIcons.clock_fill : BootstrapIcons.clock,
      l10n.filmToWatch,
      toggle(FilmListId.watchlist),
      on: watchlist,
    );
    final suggest = action('suggest', BootstrapIcons.person_heart,
        l10n.filmSuggest, () => _openSuggest(movie));
    final trailer = action(
        'trailer',
        _glassWide ? BootstrapIcons.play_fill : BootstrapIcons.play,
        l10n.overviewPlayTrailer,
        () => _openTrailer(movie));
    // On the line of Rewatch, and no wider than its words.
    Widget beside(Widget note) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 6, top: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: note,
            ),
          ),
        );
    if (!twoByTwo) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // What the page leads with.
              if (_glassWide) trailer,
              watchedOver,
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [toWatch, suggest, if (!_glassWide) trailer],
                  ),
                  if (note != null) beside(note),
                ],
              ),
            ],
          ),
          // Where Rewatch will be: beside the poster everything is centred, and
          // would move from under the mouse when it comes.
          SizedBox(height: watched ? 8 : 54),
        ],
      );
    }
    Widget row(Widget one, Widget other) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: one),
            const SizedBox(width: 8),
            Expanded(child: other),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(
          watchedOver,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              toWatch,
              if (note != null) beside(note),
            ],
          ),
        ),
        const SizedBox(height: 8),
        row(suggest, trailer),
      ],
    );
  }

  Widget _feelings(AppLocalizations l10n, MovieReviewsState state) =>
      switch (state.summary) {
        AsyncLoading() => const FilmFeelingsLoading(),
        AsyncFailed() => _RetryRow(
            message: l10n.reviewSummaryFailed,
            label: l10n.reviewRetry,
            onRetry: _reviews.load,
          ),
        AsyncReady(:final value) => FilmFeelings(
            summary: value,
            mine: _draftFeelings ?? value.feelings,
            onToggle: _toggleFeeling,
            onSayWhy: _canWrite(state) ? _openTakeForm : null,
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
          if (isGlassLook(context)) ...[
            FilmPanel(title: l10n.filmCast, children: [
              Text(l10n.overviewNoCastCrew,
                  style: HomeLook.text(15, color: HomeLook.muted)),
            ]),
            const SizedBox(height: 12),
          ] else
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
      ScaffoldMessenger.of(context)
          .toastFailed(context.l10n.overviewTrailerUnavailable);
    }
  }

  /// What the viewer wrote about the film, put away or not.
  static List<Take> _mine(MovieReviewsState state) => switch (state.takes) {
        AsyncReady(:final value) => [
            for (final take in value)
              if (take.isMine && take.tag == TakeTag.review) take,
          ],
        _ => const [],
      };

  /// Whether the server takes another one. An older one takes a single take
  /// from each person, and says nothing about an archive.
  static bool _canWrite(MovieReviewsState state) =>
      state.takes is AsyncReady<List<Take>> &&
      _mine(state).every((take) => take.archived != null);

  Widget _takesSection(AppLocalizations l10n, MovieReviewsState state) {
    final movie = _detail ?? widget.movie;
    final mine = _mine(state);
    final shown = mine.where((take) => !take.isArchived).length;
    final gap = SizedBox(height: isGlassLook(context) ? 28 : 32);
    final title = movie.title;
    return Column(
      key: _takesKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(title.isEmpty
            ? l10n.filmShareYourTake
            : l10n.filmTakeInvite(title)),
        if (_canWrite(state)) ...[
          _writeLine(l10n, again: shown > 0),
          gap,
        ],
        if (mine.isNotEmpty) ...[
          _TakesPart(l10n.filmYourTakes(shown == 1 ? 1 : 2)),
          DecoratedBox(
            // The one tinted place among the takes, so it is seen first.
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                  HomeLook.accent.withValues(alpha: .07), HomeLook.card),
              borderRadius: BorderRadius.circular(FilmPanel.radius),
              border: Border.all(color: HomeLook.accent.withValues(alpha: .28)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  FilmPanel.inset(context), 14, FilmPanel.inset(context), 14),
              child: MyTakes(
                takes: mine,
                film: _film,
                reviews: widget.reviewRepository,
                onChanged: _reviews.takeChanged,
                onReload: () => unawaited(_reviews.takeDeleted()),
              ),
            ),
          ),
          gap,
        ],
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
          AsyncReady(:final value) when value.isEmpty => _onCard(
              Text(
                l10n.reviewTakesEmpty,
                style: HomeLook.text(17, color: HomeLook.muted),
              ),
            ),
          AsyncReady(:final value) => _others(
              l10n,
              movie,
              [
                for (final take in value)
                  if (!mine.contains(take)) take,
              ],
              apart: mine.isNotEmpty),
        },
      ],
    );
  }

  /// What everyone else wrote; named where it stands under one's own.
  Widget _others(AppLocalizations l10n, Movie movie, List<Take> takes,
          {required bool apart}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (apart && takes.isNotEmpty) _TakesPart(l10n.filmOtherTakes),
          PeopleTakes(
            takes: takes,
            movieId: widget.movie.id,
            repository: widget.reviewRepository,
            cover: TakeCoverInfo(
              film: _film,
              backdropUrl: movie.backdropUrl,
              year: movie.year,
            ),
          ),
        ],
      );

  /// Where one writes: the line is the field. Guests are asked to sign in.
  Widget _writeLine(AppLocalizations l10n, {required bool again}) {
    final hint = again ? l10n.takeWriteAgain : l10n.reviewWhyHint;
    if (Session.isGuest) {
      return ComposeLine(
        text: hint,
        onTap: () async {
          if (!await _signInToWrite()) return;
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _writeKey.currentState?.write());
        },
      );
    }
    return ValueListenableBuilder(
      valueListenable: Viewer.current,
      builder: (context, viewer, _) => TakeForm(
        key: _writeKey,
        label: l10n.filmTakeInvite((_detail ?? widget.movie).title),
        hint: hint,
        submit: l10n.homePost,
        name: viewer?.name,
        avatarUrl: viewer?.avatarUrl,
        feelings: _draftFeelings ?? _savedFeelings ?? const [],
        onFeeling: _savedFeelings == null
            ? null
            : (feeling) => unawaited(_toggleFeeling(feeling)),
        onSend: _shareTake,
      ),
    );
  }
}

/// Over a part of the takes: one's own, everyone else's.
class _TakesPart extends StatelessWidget {
  const _TakesPart(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: HomeLook.text(17,
                weight: FontWeight.w600,
                color: HomeLook.ink,
                height: 1.3,
                tracking: -.015),
          ),
        ),
      );
}

/// Where the genres will be.
class _FactsLoading extends StatelessWidget {
  const _FactsLoading();

  @override
  Widget build(BuildContext context) => const ShimmerLight(
        child: Wrap(
          key: ValueKey('film-facts-loading'),
          spacing: 8,
          runSpacing: 8,
          children: [
            ShimmerBox(width: 78, height: 28),
            ShimmerBox(width: 64, height: 28),
            ShimmerBox(width: 92, height: 28),
          ],
        ),
      );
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
              style: HomeLook.text(size,
                  // On wide pages it lies on the poster's colours.
                  color: isGlassRoomy(context) ? HomeLook.body : HomeLook.muted,
                  height: 1.4)),
          for (final (index, person) in people.indexed)
            _name(context, person, last: index == people.length - 1),
        ],
      );

  Widget _name(BuildContext context, CrewMember person, {required bool last}) {
    Widget text(bool hovered) => Text(
          last ? person.name : '${person.name},',
          style: hoverStyle(
              context,
              HomeLook.text(size,
                  weight: FontWeight.w500,
                  color: isGlassRoomy(context) ? HomeLook.ink : HomeLook.body,
                  height: 1.4),
              hovered: hovered),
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
  Widget build(BuildContext context) => RetryNote(
        text: message,
        action: label,
        onRetry: () => unawaited(onRetry()),
      );
}

/// Where a film page opens.
enum FilmPageStart { top, takes, writeTake }
