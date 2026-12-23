import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/home_look.dart';
import 'calm_controls.dart';

/// A film's poster filling the space it gets, or its title without one.
class CalmPoster extends StatelessWidget {
  const CalmPoster({
    super.key,
    required this.title,
    required this.url,
    this.radius = 12,
  });

  final String title;
  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final named = Container(
      color: HomeLook.soft,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Text(
        title,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style:
            HomeLook.text(13, weight: FontWeight.w600, color: HomeLook.muted),
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: HomeLook.line),
      ),
      child: SizedBox.expand(
        child: url == null || url.isEmpty
            ? named
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                errorWidget: (_, __, ___) => named,
              ),
      ),
    );
  }
}

/// One film on a [PosterWall].
class WallFilm {
  const WallFilm({
    required this.id,
    required this.title,
    required this.posterUrl,
    this.position,
  });

  final String id;
  final String title;
  final String? posterUrl;

  /// Its place, when the order means something.
  final int? position;
}

/// Posters in even columns with their titles under them. Part of a page that
/// scrolls, so it takes its full height.
class PosterWall extends StatelessWidget {
  const PosterWall({
    super.key,
    required this.films,
    required this.onOpen,
    this.cornerOf,
  });

  final List<WallFilm> films;
  final ValueChanged<WallFilm> onOpen;

  /// A control in a poster's top end corner.
  final Widget Function(WallFilm film)? cornerOf;

  static const _gap = 14.0;
  static const _caption = 44.0;

  /// At least three beside each other, on phones too.
  static int columnsFor(double width) =>
      (width / (width < 520 ? 124 : 158)).ceil().clamp(3, 8);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = columnsFor(constraints.maxWidth);
          final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
          return GridView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: _gap,
              mainAxisSpacing: _gap,
              mainAxisExtent: width * 1.5 +
                  MediaQuery.textScalerOf(context).scale(_caption),
            ),
            itemCount: films.length,
            itemBuilder: (context, index) {
              final film = films[index];
              final corner = cornerOf?.call(film);
              if (corner == null) return _tile(film);
              return Stack(
                fit: StackFit.expand,
                children: [
                  _tile(film),
                  PositionedDirectional(top: 4, end: 4, child: corner),
                ],
              );
            },
          );
        },
      );

  Widget _tile(WallFilm film) => CalmTap(
        key: ValueKey('wall-${film.id}'),
        onTap: () => onOpen(film),
        radius: 12,
        label: film.position == null
            ? film.title
            : '${film.position}. ${film.title}',
        builder: (context, hovered) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: CalmLift(
                lifted: hovered,
                child: CalmPoster(title: film.title, url: film.posterUrl),
              ),
            ),
            const SizedBox(height: 7),
            Text.rich(
              TextSpan(
                children: [
                  if (film.position case final position?)
                    TextSpan(
                      text: '$position  ',
                      style: TextStyle(
                        color: HomeLook.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  TextSpan(text: film.title),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(13,
                  weight: FontWeight.w500, color: HomeLook.ink, height: 1.25),
            ),
          ],
        ),
      );
}

/// The first [posters] of a set, held like cards in a hand.
class PosterFan extends StatelessWidget {
  const PosterFan(
      {super.key, required this.posters, required this.posterWidth});

  final List<String> posters;
  final double posterWidth;

  @override
  Widget build(BuildContext context) {
    final shown = posters.take(3).toList();
    final spread = posterWidth * .22;
    Widget card(int index) {
      // The first cover is in front, in the middle.
      final side = switch (index) { 0 => 0.0, 1 => -1.0, _ => 1.0 };
      return Transform.translate(
        offset: Offset(side * spread, side.abs() * posterWidth * .05),
        child: Transform.rotate(
          angle: side * .12,
          child: SizedBox(
            width: posterWidth,
            height: posterWidth * 1.5,
            child: DecoratedBox(
              // An edge of the page's colour keeps the cards apart.
              decoration: BoxDecoration(
                color: HomeLook.background,
                borderRadius: BorderRadius.circular(posterWidth * .09),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: CalmPoster(
                  title: '',
                  url: shown.elementAtOrNull(index),
                  radius: posterWidth * .075,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox(
        width: posterWidth + spread * (shown.length > 1 ? 2.6 : 0),
        height: posterWidth * 1.72,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (var i = shown.length - 1; i > 0; i--) card(i),
            card(0),
          ],
        ),
      ),
    );
  }
}
