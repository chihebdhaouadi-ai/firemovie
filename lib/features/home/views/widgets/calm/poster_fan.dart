import 'package:flutter/material.dart';

import '../../../../../core/ios_motion.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import 'calm_poster.dart';

/// The first films of a list or a collection, held like a hand of cards over
/// its page. They open a little under the mouse.
class PosterFan extends StatefulWidget {
  const PosterFan({super.key, required this.films, this.width = 196});

  /// The first of them lies on top, in the middle.
  final List<WallFilm> films;

  /// Of one poster.
  final double width;

  /// The room the fan takes for posters of [width].
  static Size sizeFor(double width) => Size(width * 2.3, width * 1.68);

  @override
  State<PosterFan> createState() => _PosterFanState();
}

class _PosterFanState extends State<PosterFan> {
  bool _open = false;

  /// Where each one goes: how far out, how much turned, how large.
  static const _places = [
    (x: 0.0, turn: 0.0, size: 1.0),
    (x: 1.0, turn: 1.0, size: .92),
    (x: -1.0, turn: -1.0, size: .92),
  ];

  @override
  Widget build(BuildContext context) {
    final films = widget.films.take(_places.length).toList();
    final width = widget.width;
    final room = PosterFan.sizeFor(width);
    final time = motionDuration(context, IosMotion.move);
    return ExcludeSemantics(
      child: MouseRegion(
        onEnter: (_) => setState(() => _open = true),
        onExit: (_) => setState(() => _open = false),
        child: SizedBox(
          width: room.width,
          height: room.height,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              for (final (index, film) in films.indexed.toList().reversed)
                AnimatedSlide(
                  key: ValueKey(film.id),
                  duration: time,
                  curve: IosMotion.spring,
                  offset: Offset(_places[index].x * (_open ? .62 : .5),
                      index == 0 ? (_open ? -.02 : 0) : .02),
                  child: AnimatedRotation(
                    duration: time,
                    curve: IosMotion.spring,
                    turns: _places[index].turn * (_open ? .034 : .024),
                    child: AnimatedScale(
                      duration: time,
                      curve: IosMotion.spring,
                      scale: _places[index].size,
                      child: _card(film, width),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(WallFilm film, double width) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 34,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: HomeLook.line),
          ),
          child: SizedBox(
            width: width,
            height: width * 1.5,
            child:
                CalmPoster(title: film.title, url: film.posterUrl, radius: 16),
          ),
        ),
      );
}
