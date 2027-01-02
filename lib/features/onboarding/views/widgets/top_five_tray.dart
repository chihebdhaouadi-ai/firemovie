import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../find/data/movie.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import 'films_step.dart';

/// iPhone: the five places of a top 5, filling up while films are chosen. A
/// film in it gives its place back when tapped.
class TopFiveTray extends StatelessWidget {
  const TopFiveTray({
    super.key,
    required this.films,
    required this.places,
    required this.onRemove,
  });

  final List<Movie> films;
  final int places;
  final ValueChanged<Movie>? onRemove;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var i = 0; i < places; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: AspectRatio(
                aspectRatio: 2 / 3,
                child: _place(context, i, films.elementAtOrNull(i)),
              ),
            ),
          ],
        ],
      );

  Widget _place(BuildContext context, int index, Movie? film) {
    final empty = AnimatedContainer(
      duration: motionDuration(context, HomeLook.open),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HomeLook.soft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 1.5,
          // The next one to fill.
          color: index == films.length ? HomeLook.accent : HomeLook.soft,
        ),
      ),
      child: ExcludeSemantics(
        child: Text('${index + 1}',
            style: HomeLook.text(17,
                weight: FontWeight.w600, color: HomeLook.muted)),
      ),
    );
    return IosPop(
      on: film?.id,
      from: .7,
      child: film == null
          ? empty
          : CalmTap(
              key: ValueKey('tray-${film.id}'),
              onTap: onRemove == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onRemove!(film);
                    },
              radius: 10,
              label: film.title,
              selected: true,
              builder: (context, _) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.expand(child: FilmPoster(film: film)),
              ),
            ),
    );
  }
}
