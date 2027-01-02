import 'package:bootstrap_icons/bootstrap_icons.dart';

import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/home_look.dart';
import '../../find/data/movie.dart';
import '../../find/views/film_detail_screen.dart';
import '../../find/views/widgets/empty_error_views.dart';
import '../data/browse_repository.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/calm/titled_page.dart';
import '../../home/views/widgets/ios_poster_flight.dart';

/// A poster grid of films, most popular first, optionally for one release
/// [year] or one streaming service. Loads the next page near the end.
class BrowseFilmsScreen extends StatefulWidget {
  const BrowseFilmsScreen({
    super.key,
    required this.title,
    this.year,
    this.serviceId,
    this.genreId,
    this.language,
    this.country,
    this.repository,
  });

  final String title;
  final int? year;
  final int? serviceId;
  final int? genreId;
  final String? language;
  final String? country;
  final BrowseRepository? repository;

  @override
  State<BrowseFilmsScreen> createState() => _BrowseFilmsScreenState();
}

class _BrowseFilmsScreenState extends State<BrowseFilmsScreen> {
  late final BrowseRepository _repository =
      widget.repository ?? ApiBrowseRepository();
  final _scroll = ScrollController();
  final _films = <Movie>[];
  final _seen = <String>{};
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 600) _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await _repository.fetchFilms(
        page: _page + 1,
        year: widget.year,
        serviceId: widget.serviceId,
        genreId: widget.genreId,
        language: widget.language,
        country: widget.country,
      );
      if (!mounted) return;
      setState(() {
        _page = page.page;
        _hasMore = page.hasMore && page.results.isNotEmpty;
        // Pages can shift while popularity changes; skip repeats.
        _films.addAll(page.results.where((film) => _seen.add(film.id)));
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    return TitledPage(
      title: widget.title,
      controller: _scroll,
      art: _films.firstOrNull?.posterUrl,
      slivers: [
        if (_films.isEmpty && _failed)
          TitledPageNote(child: SearchError(onRetry: _loadMore))
        else if (_films.isEmpty && _loading)
          const SliverToBoxAdapter(child: ShimmerLoading(LoadingShape.posters))
        else if (_films.isEmpty)
          TitledPageNote(
            child: FindMessageView(
              icon: BootstrapIcons.camera_reels,
              title: l10n.browseFilmsEmpty,
            ),
          )
        else ...[
          SliverLayoutBuilder(builder: (context, constraints) {
            final width = constraints.crossAxisExtent;
            final gap = wide ? 22.0 : 14.0;
            final columns = wide
                ? (width / 200).ceil().clamp(3, 8)
                : (width / 150).ceil().clamp(3, 6);
            final poster = (width - gap * (columns - 1)) / columns;
            return SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: wide ? 26 : 16,
                crossAxisSpacing: gap,
                mainAxisExtent: poster * 1.5 +
                    MediaQuery.textScalerOf(context).scale(66) +
                    4,
              ),
              itemCount: _films.length,
              itemBuilder: (context, index) => _PosterTile(
                film: _films[index],
                heroTag: 'browse-${widget.title}-${_films[index].id}',
              ),
            );
          }),
          SliverToBoxAdapter(child: _footer(context)),
        ],
      ],
    );
  }

  Widget _footer(BuildContext context) {
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Center(
          child: CalmPill(
            icon: BootstrapIcons.arrow_clockwise,
            text: context.l10n.findLoadMore,
            tone: CalmPillTone.soft,
            onTap: _loadMore,
          ),
        ),
      );
    }
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 24),
        child: ShimmerLoading(LoadingShape.posters, count: 1),
      );
    }
    return const SizedBox.shrink();
  }
}

class _PosterTile extends StatelessWidget {
  const _PosterTile({required this.film, required this.heroTag});

  final Movie film;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final year = film.year;
    void open() => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => FilmDetailScreen(movie: film, heroTag: heroTag),
          ),
        );
    return CalmTap(
      onTap: open,
      radius: 14,
      label: year == null ? film.title : '${film.title}, $year',
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: CalmLift(
              lifted: hovered,
              radius: 14,
              child: IosPosterHero(
                tag: heroTag,
                url: film.posterUrl,
                // Its title is right under it.
                child: CalmPoster(title: '', url: film.posterUrl, radius: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            film.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.ink, height: 1.25),
          ),
          if (year != null)
            Text('$year',
                style: HomeLook.text(13, color: HomeLook.muted, height: 1.4)),
        ],
      ),
    );
  }
}
