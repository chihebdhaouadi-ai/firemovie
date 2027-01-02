import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/theme/home_look.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../find/views/widgets/film/film_facts.dart'
    show CardGround, FilmHeading;
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show filmPage;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../data/profile_stats.dart' show takeReactions;
import '../../data/watching_summary.dart';
import 'profile_loading.dart';

/// Your own profile's Stats tab: what the films you have watched add up to,
/// and one line for what you post. What you did when is the Activity tab's.
class ProfileStatsPanel extends StatefulWidget {
  const ProfileStatsPanel({
    super.key,
    this.reviews,
    this.movieLists,
    this.watching,
  });

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;
  final WatchingSummaryRepository? watching;

  @override
  State<ProfileStatsPanel> createState() => _ProfileStatsPanelState();
}

class _ProfileStatsPanelState extends State<ProfileStatsPanel> {
  WatchingSummary? _watching;

  /// Null when they could not be read; the films still show.
  List<FeedItem>? _takes;
  List<MovieList>? _lists;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
  }

  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    final takes =
        _optional((widget.reviews ?? ApiReviewRepository()).fetchMyTakes());
    final lists =
        _optional((widget.movieLists ?? ApiMovieListRepository()).fetchMine());
    try {
      final watching = await (widget.watching ?? ApiWatchingSummaryRepository())
          .fetch(_language!);
      final (mine, made) = (await takes, await lists);
      if (!mounted) return;
      setState(() {
        _watching = watching;
        _takes = mine;
        _lists = made;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  static Future<T?> _optional<T>(Future<T> work) async {
    try {
      return await work;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_failed) {
      return CalmEmpty(
        text: l10n.profileStatsLoadFailed,
        action: l10n.findErrorRetry,
        onAction: _load,
      );
    }
    final watching = _watching;
    if (watching == null) return const ProfileLoading();

    Widget? ranking(String key, String title, List<FilmTally> rows) =>
        rows.isEmpty
            ? null
            : _Ranking(key: ValueKey('stats-$key'), title: title, rows: rows);
    final genres = ranking('genres', l10n.statsGenres, watching.genres);
    final subgenres =
        ranking('subgenres', l10n.statsSubgenres, watching.subgenres);
    final countries =
        ranking('countries', l10n.statsCountries, watching.countries);
    final directors =
        ranking('directors', l10n.statsMostDirectors, watching.directors);
    final actors = ranking('actors', l10n.statsActors, watching.actors);
    final feelings = watching.feelings.isEmpty
        ? null
        : _Ranking(
            key: const ValueKey('stats-feelings'),
            title: l10n.statsFeelings,
            note: l10n.statsFelt(watching.felt),
            // Of the films they said anything of.
            total: watching.felt,
            icons: [
              for (final row in watching.feelings.take(6))
                reactionIcon(row.feeling, size: 18),
            ],
            rows: [
              for (final row in watching.feelings.take(6))
                (name: reactionLabel(l10n, row.feeling), films: row.films),
            ],
          );
    final decades = watching.decades.length < 2
        ? null
        : _Columns(
            key: const ValueKey('stats-decades'),
            title: l10n.statsDecades,
            bars: [
              for (final row in watching.decades)
                (label: l10n.statsDecade(row.decade), films: row.films),
            ],
          );
    final edges = [
      if (watching.longest case final film?)
        (l10n.statsLongest, film, _minutes(context, film)),
      if (watching.shortest case final film?)
        (l10n.statsShortest, film, _minutes(context, film)),
      if (watching.oldest case final film?)
        (l10n.statsOldest, film, '${film.year ?? ''}'),
      if (watching.newest case final film?)
        (l10n.statsNewest, film, '${film.year ?? ''}'),
    ];
    final posts = _posts(context);

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      final cards = isGlassLook(context) && wide;
      Widget ground(Widget child) => cards ? CardGround(child: child) : child;
      // Two beside each other where there is room.
      List<Widget> paired(List<Widget?> all) {
        final there = [for (final one in all.nonNulls) ground(one)];
        if (!wide) return there;
        return [
          for (var i = 0; i < there.length; i += 2)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: there[i]),
                SizedBox(width: cards ? 20 : 72),
                Expanded(
                  child: i + 1 < there.length
                      ? there[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
        ];
      }

      final sections = <Widget>[
        _Lead(watching: watching),
        if (watching.watched > 0) ground(_Habits(watching: watching)),
        ...paired([
          genres,
          subgenres,
          directors,
          actors,
          countries,
          feelings,
        ]),
        if (decades != null) ground(decades),
        if (edges.isNotEmpty) ground(_Edges(films: edges)),
        if (posts != null) ground(posts),
      ];
      return Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: cards ? PageWidth.page : 1052),
          child: Column(
            key: const ValueKey('profile-stats'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, section) in sections.indexed) ...[
                if (i > 0)
                  SizedBox(
                      height: cards
                          ? (i == 1 ? 32 : 20)
                          : wide
                              ? 56
                              : 44),
                section,
              ],
            ],
          ),
        ),
      );
    });
  }

  static String _minutes(BuildContext context, EdgeFilm film) =>
      film.runtime == null
          ? ''
          : context.l10n.findDetailsRuntime(film.runtime!);

  /// Everything you posted, in one row.
  Widget? _posts(BuildContext context) {
    final l10n = context.l10n;
    final takes = _takes, lists = _lists;
    int sum<T>(List<T> all, int Function(T) of) =>
        all.fold(0, (total, one) => total + of(one));
    final facts = [
      if (takes != null) ...[
        (takes.length, l10n.profileStatReviews),
        (
          sum(takes, (item) => takeReactions(item.take)),
          l10n.profileStatsReactions
        ),
        (
          sum(takes, (item) => item.take.commentCount),
          l10n.profileStatsComments
        ),
      ],
      if (lists != null) ...[
        (lists.length, l10n.profileStatsCollections),
        (sum(lists, (list) => list.filmCount), l10n.profileStatsFilms),
        (
          sum(lists, (list) => list.likes + list.saves),
          l10n.profileStatsLikesAndSaves
        ),
      ],
    ];
    if (facts.isEmpty) return null;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    return Column(
      key: const ValueKey('stats-posts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.statsPosts),
        LayoutBuilder(builder: (context, constraints) {
          final across = constraints.maxWidth >= 720 ? 6 : 3;
          return Wrap(
            runSpacing: 20,
            children: [
              for (final (value, label) in facts)
                SizedBox(
                  width: (constraints.maxWidth / across).floorToDouble(),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(number.format(value),
                            style: HomeLook.text(20,
                                weight: FontWeight.w600, color: HomeLook.ink)),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: Text(label,
                              style: HomeLook.text(15,
                                  color: HomeLook.muted, height: 1.35)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

/// The whole of it in two sentences.
class _Lead extends StatelessWidget {
  const _Lead({required this.watching});

  final WatchingSummary watching;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = watching;
    if (w.watched == 0) {
      return Text(l10n.profileStatsNoWatching,
          style: HomeLook.text(17, color: HomeLook.body, height: 1.5));
    }
    final notes = [
      if (w.waiting > 0) l10n.statsWaiting(w.waiting),
      if (w.known < w.watched) l10n.statsKnown(w.known, w.watched),
      if (w.read < w.watched) l10n.statsReading,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            l10n.statsSeen(w.watched),
            if (w.minutes > 0)
              l10n.statsHours(math.max(1, (w.minutes / 60).round())),
          ].join(' '),
          key: const ValueKey('profile-stats-headline'),
          style: HomeLook.text(24,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.3,
              tracking: -.02),
        ),
        for (final note in notes) ...[
          const SizedBox(height: 6),
          Text(note,
              style: HomeLook.text(15, color: HomeLook.muted, height: 1.45)),
        ],
      ],
    );
  }
}

/// Names by how many of your films go with them. The bars start on one line,
/// so their lengths compare.
class _Ranking extends StatelessWidget {
  const _Ranking({
    super.key,
    required this.title,
    required this.rows,
    this.note,
    this.total,
    this.icons,
  });

  final String title;
  final List<FilmTally> rows;
  final String? note;

  /// Given, each row says its share of these films.
  final int? total;

  /// One before each name.
  final List<Widget>? icons;

  @override
  Widget build(BuildContext context) {
    final most = rows.fold(1, (most, row) => math.max(most, row.films));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(title),
        if (note case final note?)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(note, style: HomeLook.text(15, color: HomeLook.muted)),
          ),
        for (final (i, row) in rows.indexed)
          Tooltip(
            message:
                '${row.name}: ${context.l10n.profileStatsFilmCount(row.films)}',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  if (icons?.elementAtOrNull(i) case final icon?) ...[
                    icon,
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 5,
                    child: Text(
                      row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15,
                          weight: i == 0 ? FontWeight.w500 : FontWeight.w400,
                          color: i == 0 ? HomeLook.ink : HomeLook.body),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 6,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: row.films / most,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: HomeLook.accent,
                            borderRadius:
                                const BorderRadiusDirectional.horizontal(
                                    end: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: total == null ? 40 : 52,
                    child: Text(
                      switch (total) {
                        final total? when total > 0 =>
                          '${(100 * row.films / total).round()}%',
                        _ => '${row.films}',
                      },
                      textAlign: TextAlign.end,
                      style: HomeLook.text(15, color: HomeLook.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// How many films went with each span of time, a column each.
class _Columns extends StatelessWidget {
  const _Columns({
    super.key,
    required this.title,
    required this.bars,
    this.small = false,
    this.labelWidth = 58,
  });

  final String title;
  final List<({String label, int films})> bars;

  /// Under a larger heading.
  final bool small;

  /// Room a label needs before every other one is left out.
  final double labelWidth;

  static const _tallest = 120.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final most = bars.fold(1, (most, row) => math.max(most, row.films));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (small)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(title,
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.body)),
          )
        else
          FilmHeading(title),
        LayoutBuilder(builder: (context, constraints) {
          final each = constraints.maxWidth / bars.length;
          // A century of films on a phone: only some are named.
          final step = (labelWidth / each).ceil();
          return Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: HomeLook.line))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final row in bars)
                      Expanded(
                        child: Tooltip(
                          message: '${row.label}: '
                              '${l10n.profileStatsFilmCount(row.films)}',
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (row.films > 0)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text('${row.films}',
                                      style: HomeLook.text(13,
                                          weight: row.films == most
                                              ? FontWeight.w500
                                              : FontWeight.w400,
                                          color: row.films == most
                                              ? HomeLook.ink
                                              : HomeLook.muted)),
                                ),
                              Container(
                                width: math.min(28, each * .6),
                                height: _tallest * row.films / most,
                                decoration: BoxDecoration(
                                  color: HomeLook.accent,
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final (i, row) in bars.indexed)
                    Expanded(
                      child: SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(20),
                        // Wider than a narrow column, over its neighbours.
                        child: i % step != 0
                            ? null
                            : OverflowBox(
                                minWidth: 0,
                                maxWidth: 120,
                                child: Text(
                                  row.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style:
                                      HomeLook.text(13, color: HomeLook.muted),
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ],
          );
        }),
      ],
    );
  }
}

/// When films are watched: month by month, year by year, days in a row, and
/// how many are seen again.
class _Habits extends StatelessWidget {
  const _Habits({required this.watching});

  final WatchingSummary watching;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = watching;
    final locale = l10n.localeName;
    final months = w.months.isEmpty
        ? null
        : _Columns(
            key: const ValueKey('stats-months'),
            title: l10n.statsMonths,
            small: true,
            labelWidth: 38,
            bars: [
              for (final row in w.months)
                (
                  label: DateFormat.MMM(locale).format(row.month),
                  films: row.films
                ),
            ],
          );
    final years = w.years.length < 2
        ? null
        : _Columns(
            key: const ValueKey('stats-years'),
            title: l10n.statsYears,
            small: true,
            labelWidth: 44,
            bars: [
              for (final row in w.years)
                (label: '${row.year}', films: row.films),
            ],
          );
    final share = w.watched == 0 ? 0 : (100 * w.rewatched / w.watched).round();
    final facts = [
      _fact(
        'streak',
        l10n.statsStreak,
        l10n.statsDays(w.streak),
        w.streakNow > 0 ? l10n.statsStreakNow(w.streakNow) : null,
      ),
      _fact('rewatch', l10n.statsRewatch, '$share%',
          l10n.statsRewatched(w.rewatched)),
      if (w.favourite case final film?)
        _fact('favourite', l10n.statsFavourite, film.film.displayTitle,
            '×${film.times ?? 2}'),
    ];
    return Column(
      key: const ValueKey('stats-habits'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.statsHabits),
        Text(l10n.statsHabitsNote,
            style: HomeLook.text(15, color: HomeLook.muted, height: 1.4)),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 48,
                runSpacing: 20,
                children: [
                  for (final fact in facts)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          minWidth: 150,
                          maxWidth: math.min(constraints.maxWidth, 280)),
                      child: fact,
                    ),
                ],
              ),
              const SizedBox(height: 32),
              if (wide && months != null && years != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: months),
                    const SizedBox(width: 56),
                    Expanded(child: years),
                  ],
                )
              else ...[
                if (months != null) months,
                if (months != null && years != null) const SizedBox(height: 32),
                if (years != null) years,
              ],
            ],
          );
        }),
      ],
    );
  }

  Widget _fact(String key, String label, String value, String? note) =>
      MergeSemantics(
        key: ValueKey('stats-$key'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: HomeLook.text(15, color: HomeLook.muted)),
            const SizedBox(height: 3),
            Text(value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(20,
                    weight: FontWeight.w600, color: HomeLook.ink, height: 1.2)),
            if (note != null) ...[
              const SizedBox(height: 3),
              Text(note, style: HomeLook.text(15, color: HomeLook.body)),
            ],
          ],
        ),
      );
}

/// The longest, the shortest, the oldest and the newest film you watched.
class _Edges extends StatelessWidget {
  const _Edges({required this.films});

  final List<(String, EdgeFilm, String)> films;

  @override
  Widget build(BuildContext context) => Column(
        key: const ValueKey('stats-records'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilmHeading(context.l10n.statsRecords),
          LayoutBuilder(builder: (context, constraints) {
            final across = constraints.maxWidth >= 720 ? 4 : 2;
            const gap = 20.0;
            final width = ((constraints.maxWidth - gap * (across - 1)) / across)
                .floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: 20,
              children: [
                for (final (label, edge, value) in films)
                  SizedBox(
                    width: width,
                    child: CalmTap(
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                            builder: (_) => filmPage(edge.film)),
                      ),
                      radius: 10,
                      builder: (context, hovered) => Row(
                        children: [
                          SizedBox(
                            width: 56,
                            height: 84,
                            child: CalmPoster(
                                title: '', url: edge.film.posterUrl, radius: 8),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label,
                                    style: HomeLook.text(13,
                                        color: HomeLook.muted, height: 1.35)),
                                const SizedBox(height: 2),
                                Text(
                                  edge.film.displayTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: hoverStyle(
                                      context,
                                      HomeLook.text(15,
                                          weight: FontWeight.w500,
                                          color: HomeLook.ink,
                                          height: 1.3),
                                      hovered: hovered),
                                ),
                                const SizedBox(height: 2),
                                Text(value,
                                    style: HomeLook.text(13,
                                        color: HomeLook.body, height: 1.35)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      );
}
