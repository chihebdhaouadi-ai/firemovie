import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../find/views/widgets/film/film_facts.dart' show FilmHeading;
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
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    final takes =
        _optional((widget.reviews ?? ApiReviewRepository()).fetchMyTakes());
    final lists =
        _optional((widget.movieLists ?? ApiMovieListRepository()).fetchMine());
    try {
      final watching =
          await (widget.watching ?? ApiWatchingSummaryRepository()).fetch();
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

    final genres = watching.genres.isEmpty
        ? null
        : _Ranking(
            key: const ValueKey('stats-genres'),
            title: l10n.statsGenres,
            rows: watching.genres);
    final directors = watching.directors.isEmpty
        ? null
        : _Ranking(
            key: const ValueKey('stats-directors'),
            title: l10n.statsDirectors,
            rows: watching.directors);
    final decades = watching.decades.length < 2
        ? null
        : _Decades(decades: watching.decades);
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
      final sections = <Widget>[
        _Lead(watching: watching),
        if (genres != null && directors != null && wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: genres),
              const SizedBox(width: 72),
              Expanded(child: directors),
            ],
          )
        else ...[
          if (genres != null) genres,
          if (directors != null) directors,
        ],
        if (decades != null) decades,
        if (edges.isNotEmpty) _Edges(films: edges),
        if (posts != null) posts,
      ];
      return Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            key: const ValueKey('profile-stats'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, section) in sections.indexed) ...[
                if (i > 0) SizedBox(height: wide ? 56 : 44),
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
                              style: HomeLook.text(14,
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
  const _Ranking({super.key, required this.title, required this.rows});

  final String title;
  final List<FilmTally> rows;

  @override
  Widget build(BuildContext context) {
    final most = rows.fold(1, (most, row) => math.max(most, row.films));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(title),
        for (final (i, row) in rows.indexed)
          Tooltip(
            message:
                '${row.name}: ${context.l10n.profileStatsFilmCount(row.films)}',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15,
                          weight: i == 0 ? FontWeight.w600 : FontWeight.w400,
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
                    width: 40,
                    child: Text(
                      '${row.films}',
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

/// When your films were made, a column a decade.
class _Decades extends StatelessWidget {
  const _Decades({required this.decades});

  final List<({int decade, int films})> decades;

  static const _tallest = 120.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final most = decades.fold(1, (most, row) => math.max(most, row.films));
    return Column(
      key: const ValueKey('stats-decades'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.statsDecades),
        LayoutBuilder(builder: (context, constraints) {
          final each = constraints.maxWidth / decades.length;
          // A century of films on a phone: every other decade is named.
          final step = (58 / each).ceil();
          return Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: HomeLook.line))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final row in decades)
                      Expanded(
                        child: Tooltip(
                          message: '${l10n.statsDecade(row.decade)}: '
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
                                              ? FontWeight.w600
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
                  for (final (i, row) in decades.indexed)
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
                                  l10n.statsDecade(row.decade),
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
                                  style: HomeLook.text(15,
                                          weight: FontWeight.w600,
                                          color: HomeLook.ink,
                                          height: 1.3)
                                      .copyWith(
                                          decoration: hovered
                                              ? TextDecoration.underline
                                              : null),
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
