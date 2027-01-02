import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../../core/widgets/row_ends.dart';
import '../../../../home/data/home_models.dart' show Film;
import '../../../../home/views/widgets/calm/calm_controls.dart';
import '../../../../home/views/widgets/calm/shelf_poster.dart';
import '../../../data/find_repository.dart';
import '../../../data/movie.dart';
import '../../films_like_screen.dart';
import 'film_facts.dart';

/// Where to go on from a film: the other parts of its story, then films like
/// it. A row without films is left out, and both when they cannot
/// be read.
class FilmsLikeRows extends StatefulWidget {
  const FilmsLikeRows({
    super.key,
    required this.filmId,
    required this.repository,
  });

  final String filmId;
  final FindRepository repository;

  @override
  State<FilmsLikeRows> createState() => _FilmsLikeRowsState();
}

class _FilmsLikeRowsState extends State<FilmsLikeRows> {
  /// The server reads a film's rows on its first visit; it is asked again
  /// after these.
  static const _waits = [4, 6, 10, 20];

  FilmsLike? _films;
  bool _over = false;
  Timer? _again;

  @override
  void initState() {
    super.initState();
    unawaited(_ask(0));
  }

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  Future<void> _ask(int time) async {
    FilmsLike? films;
    try {
      films = await widget.repository.fetchFilmsLike(widget.filmId);
    } catch (_) {
      // An older server, or none: the page goes without.
    }
    if (!mounted) return;
    if (films != null && !films.ready && time < _waits.length) {
      _again = Timer(
          Duration(seconds: _waits[time]), () => unawaited(_ask(time + 1)));
      return;
    }
    setState(() {
      _films = films;
      _over = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final films = _films;
    if (_over &&
        (films == null || (films.similar.isEmpty && films.related.isEmpty))) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Few films have other parts, so their place is not held.
        if (films != null && films.related.isNotEmpty)
          _Row(
            key: const ValueKey('film-related'),
            title: l10n.filmRelated,
            films: films.related,
          ),
        if (films == null || films.similar.isNotEmpty)
          _Row(
            key: const ValueKey('film-similar'),
            title: l10n.filmSimilar,
            films: films?.similar,
          ),
      ],
    );
  }
}

class _Row extends StatefulWidget {
  const _Row({
    super.key,
    required this.title,
    required this.films,
  });

  final String title;

  /// Null while they are on their way.
  final List<Movie>? films;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _page(int direction) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final to = (position.pixels + direction * position.viewportDimension * .8)
        .clamp(0.0, position.maxScrollExtent);
    final duration = calmMotion(HomeLook.open);
    if (duration == Duration.zero) {
      _scroll.jumpTo(to);
    } else {
      unawaited(
          _scroll.animateTo(to, duration: duration, curve: Curves.easeOut));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final films = widget.films;
    Widget slot(int index, Widget child) => Padding(
          padding: EdgeInsetsDirectional.only(
              start: index == 0 ? 0 : shelfGap(context)),
          child: SizedBox(width: shelfPosterWidth(context), child: child),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final length = (films?.length ?? 0) *
                  (shelfPosterWidth(context) + shelfGap(context)) -
              shelfGap(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilmHeading(
                widget.title,
                onTap: films == null
                    ? null
                    : () => unawaited(Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => FilmsLikeScreen(
                                title: widget.title, films: films),
                          ),
                        )),
                // A mouse has no finger to swipe with.
                trailing: wide &&
                        !isGlassLook(context) &&
                        length > constraints.maxWidth
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final direction in const [-1, 1])
                            CalmPill(
                              icon: (direction < 0) == rtl
                                  ? BootstrapIcons.chevron_right
                                  : BootstrapIcons.chevron_left,
                              label: direction < 0
                                  ? l10n.shelfBack
                                  : l10n.shelfNext,
                              tooltip: direction < 0
                                  ? l10n.shelfBack
                                  : l10n.shelfNext,
                              onTap: () => _page(direction),
                            ),
                        ],
                      )
                    : null,
              ),
              RowEnds(
                controller: _scroll,
                artHeight: shelfPosterWidth(context) * 1.5,
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  // On phones the posters run on to the edge of the screen.
                  clipBehavior:
                      wide && !isGlassLook(context) ? Clip.hardEdge : Clip.none,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (films == null)
                        for (var i = 0; i < 6; i++)
                          slot(i, const ShelfWaiting())
                      else
                        for (final (i, film) in films.indexed)
                          slot(
                            i,
                            ShelfPoster(
                              key: ValueKey('films-like-${film.id}'),
                              film: Film(
                                imdbId: film.id,
                                title: film.title,
                                posterUrl: film.posterUrl,
                              ),
                              note: film.year?.toString() ?? '',
                              titleLines: 2,
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
