import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../core/layout/window_size.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import 'calm_controls.dart';

/// A film's poster filling the space it gets, or its title without one. Where
/// the title stands under it anyway, leave [title] empty: a strip of film
/// shows instead.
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
      child: title.isEmpty
          ? Icon(BootstrapIcons.film, size: 26, color: HomeLook.muted)
          : Text(
              title,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: HomeLook.text(13,
                  weight: FontWeight.w500, color: HomeLook.muted),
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
    this.small = false,
  });

  final List<WallFilm> films;
  final ValueChanged<WallFilm> onOpen;

  /// A control in a poster's top end corner.
  final Widget Function(WallFilm film)? cornerOf;

  /// Smaller covers with more air round them, below larger ones.
  final bool small;

  static const _caption = 46.0;

  /// At least three beside each other, on phones too.
  ///
  /// [large] on wide windows of the glass look, where the pictures lead.
  static int columnsFor(double width,
          {bool small = false, bool large = false}) =>
      large && !small
          ? (width / 200).ceil().clamp(4, 8)
          : small
              ? ((width + 20) / (width < 520 ? 90 : 118)).floor().clamp(3, 10)
              : (width / (width < 520 ? 124 : 158)).ceil().clamp(3, 8);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final glass = isGlassLook(context);
          final large = glass && WindowSizeClass.of(context).hasSideNav;
          final columns =
              columnsFor(constraints.maxWidth, small: small, large: large);
          final gap = large
              ? 20.0
              : small && constraints.maxWidth >= 520
                  ? 20.0
                  : 14.0;
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return GridView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            // A lifted poster comes over its neighbours, never cut off.
            clipBehavior: glass ? Clip.none : Clip.hardEdge,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: gap,
              mainAxisSpacing: gap,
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
                by: 1.045,
                child: film.position == null
                    ? CalmPoster(title: film.title, url: film.posterUrl)
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          CalmPoster(title: film.title, url: film.posterUrl),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 8,
                            child: Center(child: _Place(film.position!)),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              film.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(small ? 12 : 13,
                  weight: small ? FontWeight.w400 : FontWeight.w500,
                  color: small ? HomeLook.muted : HomeLook.ink,
                  height: 1.25),
            ),
          ],
        ),
      );
}

/// A film's place in its list, in a circle of dark glass on the cover.
class _Place extends StatelessWidget {
  const _Place(this.position);

  final int position;

  @override
  Widget build(BuildContext context) => Container(
        width: 30,
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC000000),
          border: Border.all(color: const Color(0x59FFFFFF)),
        ),
        // Three figures still fit.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$position',
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: Colors.white, height: 1),
          ),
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
  /// has a soft shade at its end.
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
          final goesOn = posters.isNotEmpty && widget.total > posters.length;
          return MouseRegion(
            opaque: false,
            onHover: (event) => _raise(at(event.localPosition)),
            onExit: (_) => _raise(null),
            child: SizedBox(
              height: width * 1.5,
              child: goesOn
                  ? Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: [
                        row,
                        CoverShade(
                          width: width * .8,
                          from: step * (count - 1) + width - 1.5,
                          radius: radius,
                        ),
                      ],
                    )
                  : row,
            ),
          );
        },
      );
}

/// A soft black shade over the covers at one side of a row: there are more.
/// Stands in a [Stack] over them.
class CoverShade extends StatelessWidget {
  const CoverShade({
    super.key,
    required this.width,
    this.from,
    this.strength = 1,
    this.atStart = false,
    this.radius = 0,
  });

  final double width;

  /// Where the covers end, from the row's start; its end when null.
  final double? from;

  /// 0 when there is nothing more on that side, 1 from a little on.
  final double strength;
  final bool atStart;

  /// The corners of the cover it ends on.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final from = this.from;
    return PositionedDirectional(
      start: atStart ? 0 : (from == null ? null : from - width),
      end: atStart || from != null ? null : 0,
      top: 0,
      bottom: 0,
      width: width,
      child: IgnorePointer(
        child: Opacity(
          opacity: strength.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadiusDirectional.horizontal(
                  end: Radius.circular(radius)),
              gradient: LinearGradient(
                begin: atStart
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                end: atStart
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                colors: const [
                  Color(0x00000000),
                  Color(0x26000000),
                  Color(0x80000000),
                ],
                stops: const [0, .5, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
