import 'dart:math' as math;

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

/// A list's covers side by side, each one whole, the first in front. They
/// overlap a little when there are many; the one under the mouse comes
/// forward, so none stays hidden.
class PosterRow extends StatefulWidget {
  const PosterRow({super.key, required this.posters, this.total = 0});

  final List<String> posters;

  /// How many films the set has. With more than there are covers, the row
  /// fades out at its end and says how many are left.
  final int total;

  static const _most = 5;

  /// Fewer covers than this keep the size they have in a longer list.
  static const _least = 4;

  /// How much of a cover shows beside the one in front of it.
  static const _shown = .82;
  static const _widest = 210.0;

  @override
  State<PosterRow> createState() => _PosterRowState();
}

class _PosterRowState extends State<PosterRow> {
  int? _raised;

  void _raise(int? index) {
    if (index != _raised) setState(() => _raised = index);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final posters = widget.posters.take(PosterRow._most).toList();
          final count = math.max(1, posters.length);
          final slots = math.max(PosterRow._least, count);
          final width = math.min(
            constraints.maxWidth / (1 + (slots - 1) * PosterRow._shown),
            PosterRow._widest,
          );
          // With room to spare they stand apart.
          final step = count == 1
              ? 0.0
              : math.min(
                  width + 6, (constraints.maxWidth - width) / (count - 1));
          final radius = (width * .07).clamp(5.0, 12.0);
          final rtl = Directionality.of(context) == TextDirection.rtl;

          int? at(Offset position) {
            final x = rtl ? constraints.maxWidth - position.dx : position.dx;
            final index = x <= width ? 0 : ((x - width) / step).ceil();
            return index < count ? index : null;
          }

          Widget cover(int index) {
            final poster = DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                // An edge of the page's colour keeps dark covers apart.
                color: HomeLook.background,
                boxShadow: const [
                  BoxShadow(color: Color(0x40000000), blurRadius: 7),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(1.5),
                child: CalmPoster(
                  title: '',
                  url: posters.elementAtOrNull(index),
                  radius: radius - 1.5,
                ),
              ),
            );
            return PositionedDirectional(
              key: ValueKey('movie-list-poster-$index'),
              start: step * index,
              top: 0,
              bottom: 0,
              width: width,
              child: poster,
            );
          }

          final raised = _raised;
          final row = Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = count - 1; i >= 0; i--)
                if (i != raised) cover(i),
              if (raised != null && raised < count) cover(raised),
            ],
          );
          final more = posters.isEmpty ? 0 : widget.total - posters.length;
          return MouseRegion(
            opaque: false,
            onHover: (event) => _raise(at(event.localPosition)),
            onExit: (_) => _raise(null),
            child: SizedBox(
              height: width * 1.5,
              child: more <= 0
                  ? row
                  : _GoesOn(
                      more: more,
                      end: step * (count - 1) + width,
                      fade: width * (count == 1 ? .7 : 1.2),
                      child: row,
                    ),
            ),
          );
        },
      );
}

/// A row of covers that dissolves into the page at [end], over the last [fade]
/// of it, with how many films are still to come where it does.
class _GoesOn extends StatelessWidget {
  const _GoesOn({
    required this.more,
    required this.end,
    required this.fade,
    required this.child,
  });

  final int more;
  final double end;
  final double fade;
  final Widget child;

  static const _shadow = 14.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth;
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              // Reaches past the covers, so their shadow fades with them.
              Positioned.fill(
                left: -_shadow,
                right: -_shadow,
                top: -_shadow,
                bottom: -_shadow,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  // Slow at first, so no edge shows where it starts; gone
                  // before the number.
                  shaderCallback: (bounds) => LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: const [
                      Color(0xFF000000),
                      Color(0xE0000000),
                      Color(0x80000000),
                      Color(0x26000000),
                      Color(0x00000000),
                    ],
                    stops: [
                      for (final part in const [0.0, .18, .4, .6, .74])
                        ((_shadow + end - fade * (1 - part)) /
                                (wide + 2 * _shadow))
                            .clamp(0.0, 1.0),
                    ],
                  ).createShader(bounds,
                      textDirection: Directionality.of(context)),
                  child: Padding(
                    padding: const EdgeInsets.all(_shadow),
                    child: child,
                  ),
                ),
              ),
              PositionedDirectional(
                start: end - fade * .34,
                width: fade * .34,
                top: 0,
                bottom: 0,
                // The number of films is said in words beside the title.
                child: ExcludeSemantics(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '+$more',
                        key: const ValueKey('poster-row-more'),
                        // The plus leads in Arabic too.
                        textDirection: TextDirection.ltr,
                        style: HomeLook.text((fade * .15).clamp(16.0, 26.0),
                            weight: FontWeight.w600,
                            color: HomeLook.ink,
                            tracking: -.01),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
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
