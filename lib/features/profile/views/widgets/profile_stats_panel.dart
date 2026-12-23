import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/brand.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show filmPage;
import '../../../home/views/widgets/film_tile.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../popular/data/popular_film.dart';
import '../../../popular/data/popular_repository.dart';
import '../../data/film_history_repository.dart';
import '../../data/inbox_insights_waitlist.dart';
import '../../data/profile_stats.dart';
import 'own_profile_header.dart';

/// Most collections whose films are fetched to find what's trending in them.
const _maxCollectionsScanned = 12;

/// Your own profile's Stats tab: this week, then one section each for
/// watching, takes, favourites and collections, and (not built yet) the
/// inbox. Everything is computed on the device from data the app already
/// reads; nothing here is stored on the server.
class ProfileStatsPanel extends StatefulWidget {
  const ProfileStatsPanel({
    super.key,
    this.reviews,
    this.movieLists,
    this.popular,
    this.history,
    this.waitlist,
    this.now,
  });

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;
  final PopularRepository? popular;
  final FilmHistoryRepository? history;
  final InboxInsightsWaitlist? waitlist;

  /// Fixed clock for tests.
  final DateTime Function()? now;

  @override
  State<ProfileStatsPanel> createState() => _ProfileStatsPanelState();
}

class _ProfileStatsPanelState extends State<ProfileStatsPanel> {
  late final _reviews = widget.reviews ?? ApiReviewRepository();
  late final _lists = widget.movieLists ?? ApiMovieListRepository();
  late final _popular = widget.popular ?? ApiPopularRepository();
  late final _history = widget.history ?? ApiFilmHistoryRepository();
  late final _waitlist = widget.waitlist ?? LocalInboxInsightsWaitlist();

  ProfileStats? _stats;
  bool _failed = false;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    unawaited(_waitlist.isRequested().then((value) {
      if (mounted) setState(() => _requested = value);
    }));
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final takes = _reviews.fetchMyTakes();
      final lists = _collectionsWithFilms();
      // Popular films only add the trending rows: without them the rest
      // still shows.
      final popular =
          _popular.fetchThisWeek().catchError((_) => <PopularFilm>[]);
      // Same for watching: a failure leaves that section empty.
      final history = _history.fetch().catchError((_) => const FilmHistory());
      final stats = ProfileStats.compute(
        myTakes: await takes,
        myCollections: await lists,
        popular: await popular,
        history: await history,
        now: (widget.now ?? DateTime.now)(),
      );
      if (mounted) setState(() => _stats = stats);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Your collections; the list endpoint only carries cover posters, so the
  /// most recent ones are opened to read their films.
  Future<List<MovieList>> _collectionsWithFilms() async {
    final mine = await _lists.fetchMine();
    return Future.wait([
      for (final (i, list) in mine.indexed)
        if (list.films.isNotEmpty || i >= _maxCollectionsScanned)
          Future.value(list)
        else
          _lists.fetchList(list.id).catchError((_) => list),
    ]);
  }

  Future<void> _requestInbox() async {
    setState(() => _requested = true);
    try {
      await _waitlist.request();
    } catch (_) {
      if (mounted) setState(() => _requested = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final stats = _stats;

    if (_failed) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spaceXl),
        child: Column(children: [
          Text(l10n.profileStatsLoadFailed,
              style: TextStyle(color: ProfileColors.muted(context))),
          const SizedBox(height: 8),
          TextButton(onPressed: _load, child: Text(l10n.findErrorRetry)),
        ]),
      );
    }
    if (stats == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: BeeLoader()),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: tokens.spaceXl, bottom: tokens.spaceXl),
      child: Column(
        key: const ValueKey('profile-stats'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The week stays open on the page; every other part is its own
          // section.
          _WeekSection(week: stats.week),
          const SizedBox(height: 36),
          _WatchingSection(watching: stats.watching),
          const SizedBox(height: 16),
          _TakesSection(takes: stats.takes),
          const SizedBox(height: 16),
          _CollectionsSection(collections: stats.collections, top5: stats.top5),
          const SizedBox(height: 16),
          _InboxSection(requested: _requested, onRequest: _requestInbox),
        ],
      ),
    );
  }
}

/// One section: its own surface, an icon, a title and a line on what it
/// covers, then its content.
class _Section extends StatelessWidget {
  const _Section({
    required this.sectionKey,
    required this.icon,
    required this.title,
    required this.caption,
    required this.children,
  });

  final String sectionKey;
  final IconData icon;
  final String title;
  final String caption;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ink = ProfileColors.ink(context);
    return Container(
      key: ValueKey('profile-stats-$sectionKey'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: BoxDecoration(
        color: ProfileColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ProfileColors.line(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ProfileColors.line(context)),
              ),
              child: Icon(icon, size: 16, color: ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title,
                        style: TextStyle(
                          fontFamily: AppPalette.current.font,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        )),
                  ),
                  const SizedBox(height: 1),
                  Text(caption, style: _caption(context)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

/// A quiet label above a part of a section.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Text(text, style: _caption(context)),
      );
}

String _date(BuildContext context, DateTime? at) => at == null
    ? ''
    : DateFormat.yMMMd(context.l10n.localeName).format(at.toLocal());

/// Watched and watchlist: figures, the balance between them, and the films
/// at either end.
class _WatchingSection extends StatelessWidget {
  const _WatchingSection({required this.watching});

  final WatchingStats watching;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = watching;
    final last = w.lastWatched;
    final longest = w.waitingLongest;
    return _Section(
      sectionKey: 'watching',
      icon: BootstrapIcons.eye,
      title: l10n.profileStatsWatchingTitle,
      caption: l10n.profileStatsWatchingCaption,
      children: [
        if (w.watched == 0 && w.waiting == 0)
          Text(l10n.profileStatsNoWatching, style: _caption(context))
        else ...[
          _Figures([
            (w.watched, l10n.profileStatsWatched),
            (w.watchedThisWeek, l10n.profileStatsThisWeek),
            (w.watchedLast30Days, l10n.profileStatsLast30Days),
          ]),
          const SizedBox(height: 22),
          _Balance(watched: w.watched, waiting: w.waiting),
          const SizedBox(height: 8),
          Text(
              l10n.profileStatsWatchlistAddedThisWeek(
                  w.addedToWatchlistThisWeek),
              style: _caption(context)),
          if (last != null) ...[
            _Label(l10n.profileStatsLastWatched),
            _FilmRow(
              key: const ValueKey('profile-stats-last-watched'),
              film: last.film,
              title: last.film.displayTitle,
              lines: [l10n.profileStatsWatchedOn(_date(context, last.addedAt))],
            ),
          ],
          if (longest != null) ...[
            _Label(l10n.profileStatsWaitingLongest),
            _FilmRow(
              key: const ValueKey('profile-stats-waiting-longest'),
              film: longest.film,
              title: longest.film.displayTitle,
              lines: [
                l10n.profileStatsAddedOn(_date(context, longest.addedAt))
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// Watched against waiting, as one bar: pearl for watched, graphite for
/// what is still on the watchlist.
class _Balance extends StatelessWidget {
  const _Balance({required this.watched, required this.waiting});

  final int watched;
  final int waiting;

  @override
  Widget build(BuildContext context) {
    final ink = ProfileColors.ink(context);
    final label = context.l10n.profileStatsWatchlistBalance(watched, waiting);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (watched > 0)
                      Expanded(
                          flex: watched,
                          child: ColoredBox(color: LuxeColors.accent)),
                    if (watched > 0 && waiting > 0) const SizedBox(width: 2),
                    if (waiting > 0)
                      Expanded(
                          flex: waiting,
                          child: ColoredBox(color: ink.withValues(alpha: .22))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(label,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: ink)),
          ],
        ),
      ),
    );
  }
}

/// Your top 5 as a ranked poster row.
class _Top5 extends StatelessWidget {
  const _Top5({required this.films});

  final List<Film> films;

  @override
  Widget build(BuildContext context) {
    final ink = ProfileColors.ink(context);
    return LayoutBuilder(builder: (context, box) {
      final width = math.min(96.0, (box.maxWidth - 4 * 10) / 5);
      return Row(
        key: const ValueKey('profile-stats-top5'),
        children: [
          for (final (i, film) in films.take(5).indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Semantics(
              button: true,
              label: '${i + 1}. ${film.displayTitle}',
              child: ExcludeSemantics(
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(builder: (_) => filmPage(film)),
                  ),
                  child: SizedBox(
                    width: width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FilmPoster(film: film, width: width, radius: 6),
                        const SizedBox(height: 6),
                        Text('${i + 1}',
                            style: _figureStyle(context, size: 18)
                                .copyWith(color: ink)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    });
  }
}

TextStyle _figureStyle(BuildContext context, {double size = 26}) => TextStyle(
      fontFamily: AppPalette.current.font,
      fontSize: size,
      fontWeight: FontWeight.w600,
      height: 1.1,
      letterSpacing: -.4,
      color: ProfileColors.ink(context),
      fontFeatures: const [FontFeature.tabularFigures()],
    );

TextStyle _caption(BuildContext context) => TextStyle(
      fontSize: 13,
      height: 1.4,
      color: ProfileColors.muted(context),
    );

/// The headline sentence and the seven-day strip.
class _WeekSection extends StatelessWidget {
  const _WeekSection({required this.week});

  final WeekStats week;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final second = week.takes == 0
        ? l10n.profileStatsWeekEmpty
        : l10n.profileStatsWeekReactions(week.reactions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.profileStatsWeekTakes(week.takes)} $second',
          key: const ValueKey('profile-stats-headline'),
          style: TextStyle(
            fontFamily: AppPalette.current.font,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1.25,
            letterSpacing: -.3,
            color: ProfileColors.ink(context),
          ),
        ),
        const SizedBox(height: 6),
        Text(l10n.profileStatsLastWeek(week.lastWeekTakes),
            style: _caption(context)),
        const SizedBox(height: 22),
        _WeekBars(week: week),
      ],
    );
  }
}

/// Seven thin bars, one per day; today is the bright one.
class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.week});

  final WeekStats week;

  static const _maxBar = 72.0;

  @override
  Widget build(BuildContext context) {
    final locale = context.l10n.localeName;
    final dayLabel = DateFormat.E(locale);
    final dayInitial = DateFormat('EEEEE', locale);
    final peak = math.max(1, week.takesPerDay.reduce(math.max));
    // Sized by its content (bar, count and day), so larger text still fits;
    // the tallest day sets the strip's height and the bars share a baseline.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _maxBar + 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Semantics(
                label: '${dayLabel.format(week.days[i])}: '
                    '${week.takesPerDay[i]}',
                child: ExcludeSemantics(
                  child: _DayBar(
                    count: week.takesPerDay[i],
                    height: week.takesPerDay[i] == 0
                        ? 3
                        : math.max(8, _maxBar * week.takesPerDay[i] / peak),
                    today: i == 6,
                    label: dayInitial.format(week.days[i]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.count,
    required this.height,
    required this.today,
    required this.label,
  });

  final int count;
  final double height;
  final bool today;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ink = ProfileColors.ink(context);
    final color = today
        ? LuxeColors.accent
        : count == 0
            ? ProfileColors.line(context)
            : ink.withValues(alpha: .32);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (count > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: today ? ink : ProfileColors.muted(context),
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
          ),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: height),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => Container(
            width: 14,
            height: value,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: today ? FontWeight.w700 : FontWeight.w500,
              color: today ? ink : ProfileColors.muted(context),
            )),
      ],
    );
  }
}

/// A row of figures split by hairlines.
class _Figures extends StatelessWidget {
  const _Figures(this.figures);

  final List<(int, String)> figures;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.decimalPattern(context.l10n.localeName);
    return IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, (value, label)) in figures.indexed) ...[
            if (i > 0)
              VerticalDivider(
                  width: 28, thickness: 1, color: ProfileColors.line(context)),
            Expanded(
              child: Semantics(
                label: '$label: $value',
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(format.format(value), style: _figureStyle(context)),
                      const SizedBox(height: 4),
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _caption(context)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TakesSection extends StatelessWidget {
  const _TakesSection({required this.takes});

  final TakeStats takes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final best = takes.mostReacted;
    return _Section(
      sectionKey: 'takes',
      icon: BootstrapIcons.chat_square_text,
      title: l10n.profileStatsTakesTitle,
      caption: l10n.profileStatsTakesCaption,
      children: [
        if (takes.count == 0)
          Text(l10n.profileStatsNoTakes, style: _caption(context))
        else ...[
          _Figures([
            (takes.count, l10n.profileStatReviews),
            (takes.reactions, l10n.profileStatsReactions),
            (takes.comments, l10n.profileStatsComments),
          ]),
          if (best != null) ...[
            _Label(l10n.profileStatsMostReacted),
            _FilmRow(
              key: const ValueKey('profile-stats-most-reacted'),
              film: best.film,
              title: best.film.displayTitle,
              lines: [
                best.take.title.isNotEmpty ? best.take.title : best.take.body
              ],
              trailing:
                  l10n.profileStatsReactionCount(takeReactions(best.take)),
            ),
          ],
        ],
      ],
    );
  }
}

/// Poster, title, a line or two, and a figure on the end; opens the film.
class _FilmRow extends StatelessWidget {
  const _FilmRow({
    super.key,
    required this.film,
    required this.title,
    required this.lines,
    this.trailing,
    this.posterWidth = 44,
    this.eyebrow,
  });

  final Film film;
  final String title;
  final List<String> lines;
  final String? trailing;
  final double posterWidth;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final ink = ProfileColors.ink(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => filmPage(film)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            FilmPoster(film: film, width: posterWidth, radius: 6),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null) ...[
                    Text(eyebrow!, style: _caption(context)),
                    const SizedBox(height: 4),
                  ],
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppPalette.current.font,
                        fontSize: eyebrow == null ? 15 : 19,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      )),
                  for (final line in lines)
                    if (line.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(line,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _caption(context)),
                      ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              Text(trailing!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

Film _film(ListFilm film) =>
    Film(imdbId: film.filmId, title: film.title, posterUrl: film.posterUrl);

class _CollectionsSection extends StatelessWidget {
  const _CollectionsSection({required this.collections, required this.top5});

  final CollectionStats collections;
  final List<Film> top5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = collections;
    final top = c.trending.isEmpty ? null : c.trending.first;
    final more = c.trending.skip(1).take(6).toList();
    final liked = c.topCollection;
    final biggest = c.biggestCollection;
    final mostCollected = c.mostCollected;

    return _Section(
      sectionKey: 'favourites',
      icon: BootstrapIcons.collection,
      title: l10n.profileStatsFavouritesTitle,
      caption: l10n.profileStatsFavouritesCaption,
      children: [
        if (top5.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(l10n.profileStatsTop5, style: _caption(context)),
          ),
          _Top5(films: top5),
          const SizedBox(height: 26),
        ],
        if (c.count == 0)
          Text(l10n.profileStatsNoCollections, style: _caption(context))
        else ...[
          _Figures([
            (c.count, l10n.profileStatsCollections),
            (c.films, l10n.profileStatsFilms),
            (c.likes + c.saves, l10n.profileStatsLikesAndSaves),
          ]),
          const SizedBox(height: 24),
          if (top == null)
            Text(l10n.profileStatsTrendingNone, style: _caption(context))
          else
            _FilmRow(
              key: const ValueKey('profile-stats-trending-top'),
              film: _film(top.film),
              title: top.film.title,
              eyebrow: l10n.profileStatsTrendingTop,
              posterWidth: 64,
              lines: [
                l10n.profileStatsAddsThisWeek(top.adds),
                l10n.profileStatsInCollection(top.collection),
              ],
            ),
          if (more.isNotEmpty) ...[
            _Label(l10n.profileStatsTrendingMore),
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: more.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _TrendingPoster(item: more[i]),
              ),
            ),
          ],
          if (mostCollected != null) ...[
            const SizedBox(height: 20),
            _FilmRow(
              film: _film(mostCollected),
              title: mostCollected.title,
              eyebrow: l10n.profileStatsMostCollected,
              lines: [l10n.profileStatsInCollections(c.mostCollectedIn)],
            ),
          ],
          if (liked != null || biggest != null) ...[
            const SizedBox(height: 22),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (liked != null)
                    Expanded(
                      child: _CollectionFact(
                        label: l10n.profileStatsTopCollection,
                        name: liked.name,
                        detail: l10n.profileStatsLikesSaves(
                            liked.likes, liked.saves),
                      ),
                    ),
                  if (liked != null && biggest != null)
                    const SizedBox(width: 12),
                  if (biggest != null)
                    Expanded(
                      child: _CollectionFact(
                        label: l10n.profileStatsBiggestCollection,
                        name: biggest.name,
                        detail: l10n.profileStatsFilmCount(biggest.filmCount),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// A named collection and one fact about it, framed by a hairline.
class _CollectionFact extends StatelessWidget {
  const _CollectionFact({
    required this.label,
    required this.name,
    required this.detail,
  });

  final String label;
  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ProfileColors.line(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: _caption(context)),
            const SizedBox(height: 6),
            Text(name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppPalette.current.font,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ProfileColors.ink(context),
                )),
            const SizedBox(height: 2),
            Text(detail, style: _caption(context)),
          ],
        ),
      );
}

class _TrendingPoster extends StatelessWidget {
  const _TrendingPoster({required this.item});

  final TrendingInCollection item;

  @override
  Widget build(BuildContext context) {
    final film = _film(item.film);
    return Semantics(
      button: true,
      label: '${item.film.title}, '
          '${context.l10n.profileStatsAddsThisWeek(item.adds)}',
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => filmPage(film)),
          ),
          child: SizedBox(
            width: 64,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilmPoster(film: film, width: 64, height: 96, radius: 6),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(BootstrapIcons.graph_up_arrow,
                      size: 11, color: ProfileColors.muted(context)),
                  const SizedBox(width: 4),
                  Text('${item.adds}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ProfileColors.ink(context),
                      )),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inbox insights don't exist yet: a quiet locked row and an early-access
/// request remembered on this device.
class _InboxSection extends StatelessWidget {
  const _InboxSection({required this.requested, required this.onRequest});

  final bool requested;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = ProfileColors.ink(context);
    return _Section(
      sectionKey: 'inbox',
      icon: BootstrapIcons.chat,
      title: l10n.profileStatsInboxTitle,
      caption: l10n.profileStatsInboxCaption,
      children: [
        Row(children: [
          Icon(BootstrapIcons.lock, size: 14, color: ink),
          const SizedBox(width: 8),
          Text(l10n.profileStatsInboxSoon,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: ink)),
        ]),
        const SizedBox(height: 8),
        Text(l10n.profileStatsInboxBody, style: _caption(context)),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: requested
                ? Row(
                    key: const ValueKey('inbox-requested'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(BootstrapIcons.check2_circle, size: 16, color: ink),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(l10n.profileStatsInboxRequested,
                            style: TextStyle(fontSize: 13, color: ink)),
                      ),
                    ],
                  )
                : FilledButton(
                    key: const ValueKey('inbox-request'),
                    onPressed: onRequest,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      foregroundColor: AppColors.onPrimaryButton,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                    ),
                    child: Text(l10n.profileStatsInboxRequest),
                  ),
          ),
        ),
      ],
    );
  }
}
