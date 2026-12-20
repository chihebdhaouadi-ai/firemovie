import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../film_reviews/presentation/topic_detail_screen.dart';
import '../../../find/data/find_repository.dart';
import '../../../find/data/movie.dart';
import '../../../find/views/film_detail_screen.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../data/home_models.dart';
import 'film_tile.dart' show PosterImage, PosterPlaceholder;
import 'take_summary_card.dart' show TakeAvatar, relativeTakeTime;

/// How many takes the pop-up previews.
const _previewTakes = 2;

const _backdropHeight = 170.0;
const _posterWidth = 104.0;
const _posterHeight = 156.0;

/// Opens the film behind cover [index] of [list]'s collage: the page dims
/// and a card shows the film (backdrop, poster, name, details, a short
/// description) and its takes here: the latest ones and "See all", or an
/// invitation to write the first. Pages open on the navigator around
/// [context] (the centre column on wide windows).
Future<void> showListFilmPopup(
  BuildContext context, {
  required MovieList list,
  required int index,
  required MovieListRepository lists,
  ReviewRepository? reviews,
  FindRepository? films,
}) {
  final navigator = Navigator.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, animation, _) => ListFilmPopup(
      list: list,
      index: index,
      lists: lists,
      reviews: reviews ?? ApiReviewRepository(),
      films: films ?? FindRepository(),
      onOpenPage: (page) {
        Navigator.of(dialogContext).pop();
        unawaited(
            navigator.push<void>(MaterialPageRoute(builder: (_) => page)));
      },
    ),
    transitionBuilder: (context, animation, _, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return Stack(
        children: [
          // Dim and soften the page behind, like the comment sheet.
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: curved,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: .6),
                  ),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

/// The card [showListFilmPopup] shows. Public for tests.
class ListFilmPopup extends StatefulWidget {
  const ListFilmPopup({
    super.key,
    required this.list,
    required this.index,
    required this.lists,
    required this.reviews,
    required this.films,
    required this.onOpenPage,
  });

  final MovieList list;
  final int index;
  final MovieListRepository lists;
  final ReviewRepository reviews;

  /// Film details (description, year, genres) load from here.
  final FindRepository films;

  /// Closes the pop-up and opens [page] (a take or the film).
  final ValueChanged<Widget> onOpenPage;

  @override
  State<ListFilmPopup> createState() => _ListFilmPopupState();
}

class _ListFilmPopupState extends State<ListFilmPopup> {
  ListFilm? _film;
  Movie? _detail;
  List<Take>? _takes;
  bool _failed = false;

  String? get _posterUrl => widget.index < widget.list.posters.length
      ? widget.list.posters[widget.index]
      : _film?.posterUrl;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// Cards only carry poster URLs, so the film comes from the list's
  /// details: the n-th film with a poster is the n-th cover. Details and
  /// takes then load side by side; details are optional.
  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      var films = widget.list.films;
      if (films.isEmpty) {
        films = (await widget.lists.fetchList(widget.list.id)).films;
      }
      final covered = [
        for (final film in films)
          if ((film.posterUrl ?? '').isNotEmpty) film,
      ];
      final film = widget.index < covered.length ? covered[widget.index] : null;
      if (film == null) throw StateError('No film behind this cover.');
      if (mounted) setState(() => _film = film);
      unawaited(widget.films.fetchDetail(film.filmId).then((detail) {
        if (mounted) setState(() => _detail = detail);
      }).catchError((Object _) {}));
      final takes = await widget.reviews.fetchTakes(film.filmId);
      if (mounted) setState(() => _takes = takes);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Movie get _movie {
    final film = _film!;
    return _detail ??
        Movie(
          id: film.filmId,
          title: film.title,
          posterUrl: film.posterUrl ?? _posterUrl,
        );
  }

  void _openFilm(FilmPageStart start) => widget.onOpenPage(
        FilmDetailScreen(
          movie: _movie,
          reviewRepository: widget.reviews,
          start: start,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final detail = _detail;
    final title = detail?.title ?? _film?.title ?? '';
    final overview = detail?.overview?.trim() ?? '';
    final facts = [
      if (detail?.year case final year?) '$year',
      if (detail != null && detail.genres.isNotEmpty)
        detail.genres.take(2).join(', '),
      if (detail?.runtime case final minutes?) l10n.findDetailsRuntime(minutes),
    ];
    final rating = detail?.voteAverage;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Material(
              key: const ValueKey('list-film-popup'),
              color: LuxeColors.surface,
              borderRadius: BorderRadius.circular(26),
              clipBehavior: Clip.antiAlias,
              elevation: 24,
              shadowColor: Colors.black,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _Backdrop(
                          url: detail?.backdropUrl,
                          posterUrl: _posterUrl,
                        ),
                        PositionedDirectional(
                          top: 12,
                          end: 12,
                          child: _CloseButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        // The poster rises out of the backdrop; the title
                        // sits beside it on the card.
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            22,
                            _backdropHeight - _posterHeight * .55,
                            22,
                            0,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _Poster(url: _posterUrl),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      title,
                                      key: const ValueKey(
                                          'list-film-popup-title'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                        color: LuxeColors.text,
                                        fontWeight: FontWeight.w700,
                                        height: 1.15,
                                      ),
                                    ),
                                    if (facts.isNotEmpty || rating != null) ...[
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          if (facts.isNotEmpty)
                                            Text(
                                              facts.join('  ·  '),
                                              style: TextStyle(
                                                color: LuxeColors.muted,
                                                fontSize: 13,
                                              ),
                                            ),
                                          if (rating != null && rating > 0)
                                            _Rating(value: rating),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (overview.isNotEmpty) ...[
                            Text(
                              overview,
                              key: const ValueKey('list-film-popup-overview'),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: LuxeColors.text.withValues(alpha: .82),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                          ..._takesSection(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _takesSection(BuildContext context) {
    final l10n = context.l10n;
    if (_failed) {
      return [
        Text(l10n.reviewTakesFailed, style: TextStyle(color: LuxeColors.muted)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _load,
            child: Text(l10n.homeSectionErrorRetry),
          ),
        ),
      ];
    }
    final takes = _takes;
    if (takes == null) {
      return [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: LuxeColors.accent,
              ),
            ),
          ),
        ),
      ];
    }
    if (takes.isEmpty) {
      return [
        Row(
          children: [
            Icon(BootstrapIcons.chat_square_quote,
                size: 20, color: LuxeColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.listFilmFirstTake,
                key: const ValueKey('list-film-popup-first'),
                style: TextStyle(
                  color: LuxeColors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _PrimaryButton(
          key: const ValueKey('list-film-popup-write'),
          icon: BootstrapIcons.pencil,
          label: l10n.listFilmWriteTake,
          onPressed: () => _openFilm(FilmPageStart.writeTake),
        ),
      ];
    }
    return [
      Text(
        l10n.filmTakeCount(takes.length),
        key: const ValueKey('list-film-popup-count'),
        style: TextStyle(
          color: LuxeColors.text,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      const SizedBox(height: 4),
      for (final take in takes.take(_previewTakes))
        _TakeRow(
          take: take,
          onTap: () => widget.onOpenPage(TopicDetailScreen(
            item: FeedItem(
              film: Film(
                imdbId: _movie.id,
                title: _movie.title,
                posterUrl: _movie.posterUrl,
              ),
              take: take,
            ),
            repository: widget.reviews,
          )),
        ),
      const SizedBox(height: 12),
      _PrimaryButton(
        key: const ValueKey('list-film-popup-all'),
        icon: BootstrapIcons.chat_square_text,
        label: l10n.listFilmSeeAllTakes(takes.length),
        onPressed: () => _openFilm(FilmPageStart.takes),
      ),
    ];
  }
}

/// The film's backdrop (or its poster, blurred) fading into the card.
class _Backdrop extends StatelessWidget {
  const _Backdrop({this.url, this.posterUrl});

  final String? url;
  final String? posterUrl;

  @override
  Widget build(BuildContext context) {
    final backdrop = url;
    final poster = posterUrl;
    Widget image;
    if (backdrop != null && backdrop.startsWith('http')) {
      image = CachedNetworkImage(
        imageUrl: backdrop,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -.3),
        fadeInDuration: const Duration(milliseconds: 250),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
        placeholder: (_, __) => const SizedBox.shrink(),
      );
    } else if (poster != null && poster.isNotEmpty) {
      image = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: PosterImage(url: poster, width: 560, height: _backdropHeight),
      );
    } else {
      image = const SizedBox.shrink();
    }
    return SizedBox(
      height: _backdropHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: LuxeColors.surface2),
          image,
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, .55, 1],
                colors: [
                  Colors.black.withValues(alpha: .25),
                  LuxeColors.surface.withValues(alpha: .35),
                  LuxeColors.surface,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final poster = url;
    return Container(
      width: _posterWidth,
      height: _posterHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x99000000), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: poster == null || poster.isEmpty
            ? const PosterPlaceholder()
            : PosterImage(
                url: poster,
                width: _posterWidth,
                height: _posterHeight,
              ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(BootstrapIcons.star_fill,
              size: 12, color: Color(0xFFF5C518)),
          const SizedBox(width: 4),
          Text(
            value.toStringAsFixed(1),
            style: TextStyle(
              color: LuxeColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.black.withValues(alpha: .45),
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: onPressed,
          color: Colors.white,
          icon: const Icon(BootstrapIcons.x_lg, size: 15),
        ),
      );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: LuxeColors.accent,
          foregroundColor: LuxeColors.onAccent,
          minimumSize: const Size.fromHeight(46),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
        icon: Icon(icon, size: 16),
        label: Text(label),
      );
}

/// One take: avatar, name and time, then its text. No box around it.
class _TakeRow extends StatelessWidget {
  const _TakeRow({required this.take, required this.onTap});

  final Take take;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final created = take.createdAt;
    final body = take.body.isNotEmpty ? take.body : take.title;
    return InkWell(
      key: ValueKey('list-film-popup-take-${take.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TakeAvatar(
              name: take.authorName,
              url: take.authorAvatarUrl,
              frame: take.authorFrame,
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: take.authorName,
                        style: TextStyle(
                          color: LuxeColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (created != null)
                        TextSpan(
                          text: '  ·  ${relativeTakeTime(context, created)}',
                          style: TextStyle(color: LuxeColors.muted),
                        ),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: LuxeColors.text, height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
