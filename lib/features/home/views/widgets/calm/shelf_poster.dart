import 'package:flutter/material.dart';

import '../../../../../core/layout/window_size.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../data/home_models.dart';
import '../../home_navigation.dart';
import '../film_tile.dart';
import '../ios_poster_flight.dart';
import 'calm_controls.dart';

/// Width of a poster in a row of films: larger where there is a window's room.
double shelfPosterWidth(BuildContext context) =>
    isGlassLook(context) && WindowSizeClass.of(context).hasSideNav ? 146 : 104;

/// Between two posters of a row.
double shelfGap(BuildContext context) =>
    isGlassLook(context) && WindowSizeClass.of(context).hasSideNav ? 18 : 12;

/// The corner of a poster in such a row.
double shelfRadius(BuildContext context) => !isGlassLook(context)
    ? 8
    : WindowSizeClass.of(context).hasSideNav
        ? 14
        : 12;

/// A film in a row: its poster, its title and a [note] under it.
class ShelfPoster extends StatelessWidget {
  const ShelfPoster({
    super.key,
    required this.film,
    required this.note,
    this.titleLines = 1,
  });

  final Film film;
  final String note;

  /// Two where the films of a series would look the same in one.
  final int titleLines;

  @override
  Widget build(BuildContext context) {
    final radius = shelfRadius(context);
    final tag = iosPosterTag(context, film.imdbId);
    return CalmTap(
      onTap: () => openOverview(context, film, heroTag: tag),
      radius: radius,
      label: note.isEmpty ? film.displayTitle : '${film.displayTitle}, $note',
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalmLift(
            lifted: hovered,
            radius: radius,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: HomeLook.line),
              ),
              child: IosPosterHero(
                tag: tag,
                url: film.posterUrl,
                child: FilmPoster(
                    film: film,
                    width: shelfPosterWidth(context),
                    radius: radius),
              ),
            ),
          ),
          SizedBox(height: isGlassLook(context) ? 10 : 8),
          Text(
            film.displayTitle,
            maxLines: titleLines,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.ink, height: 1.3),
          ),
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(13, color: HomeLook.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Holds a poster's place, so nothing jumps when the films arrive.
class ShelfWaiting extends StatelessWidget {
  const ShelfWaiting({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: shelfPosterWidth(context) * 1.5,
            decoration: BoxDecoration(
              color: HomeLook.soft,
              borderRadius: BorderRadius.circular(shelfRadius(context)),
            ),
          ),
          SizedBox(height: isGlassLook(context) ? 10 : 8),
          Text(' ', style: HomeLook.text(15, height: 1.3)),
          Text(' ', style: HomeLook.text(13, height: 1.4)),
        ],
      );
}
