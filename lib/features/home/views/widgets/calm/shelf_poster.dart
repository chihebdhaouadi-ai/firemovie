import 'package:flutter/material.dart';

import '../../../../../core/theme/home_look.dart';
import '../../../data/home_models.dart';
import '../../home_navigation.dart';
import '../film_tile.dart';
import 'calm_controls.dart';

/// Width of a poster in a row of films.
const double shelfPosterWidth = 104;

/// Between two posters of a row.
const double shelfGap = 12;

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
  Widget build(BuildContext context) => CalmTap(
        onTap: () => openOverview(context, film),
        radius: 8,
        label: note.isEmpty ? film.displayTitle : '${film.displayTitle}, $note',
        builder: (context, hovered) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CalmLift(
              lifted: hovered,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: HomeLook.line),
                ),
                child:
                    FilmPoster(film: film, width: shelfPosterWidth, radius: 8),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              film.displayTitle,
              maxLines: titleLines,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.ink, height: 1.3)
                  .copyWith(
                      decoration: hovered ? TextDecoration.underline : null),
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

/// Holds a poster's place, so nothing jumps when the films arrive.
class ShelfWaiting extends StatelessWidget {
  const ShelfWaiting({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: shelfPosterWidth * 1.5,
            decoration: BoxDecoration(
              color: HomeLook.soft,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(' ', style: HomeLook.text(15, height: 1.3)),
          Text(' ', style: HomeLook.text(13, height: 1.4)),
        ],
      );
}
