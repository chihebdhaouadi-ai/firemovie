import 'package:flutter/material.dart';

import '../motion.dart';
import '../theme/home_look.dart';
import 'page_art.dart';

/// Tells the pages of the shell how tall the see-through bar above them is,
/// and how wide the panel beside them.
class TopBarScope extends InheritedWidget {
  const TopBarScope({
    super.key,
    required this.height,
    this.side = 0,
    required super.child,
  });

  final double height;

  /// 0 where pages have the whole width, as on phones.
  final double side;

  /// 0 where a page has no such bar, as on pages over the whole window.
  static double of(BuildContext context) => _find(context)?.height ?? 0;

  /// How far a picture has to reach out of its page to run on under the panel
  /// beside it.
  static double sideOf(BuildContext context) => _find(context)?.side ?? 0;

  static TopBarScope? _find(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TopBarScope>();

  @override
  bool updateShouldNotify(TopBarScope old) =>
      old.height != height || old.side != side;
}

/// How far down the content of a page starts that runs on under what is above
/// it: [inset] of the shell's bar, or the clock where the page has the whole
/// screen.
double topOf(BuildContext context, double inset) =>
    inset > 0 ? inset : MediaQuery.paddingOf(context).top;

/// Lets a scrolling page run on under the shell's top bar. The shell places
/// pages below the bar; this one reaches up behind it and starts its content
/// [builder]'s `inset` lower. The bar itself has no ground: once the page has
/// moved, it fades out towards the top instead.
class UnderTopBar extends StatefulWidget {
  const UnderTopBar({
    super.key,
    required this.builder,
    this.reach = 28,
    this.art,
    this.backdrop,
    this.artHeight = 760,
  });

  /// A picture whose colours lie behind the top of the page, under the bar
  /// and the panel too (`PageArt`). The page over it must be see-through.
  final String? art;

  /// A picture of its own instead, sharp: someone's cover.
  final Widget? backdrop;
  final double artHeight;

  bool get _hasArt => art != null || backdrop != null;

  /// How far under the bar the page still fades. 0 where something of the
  /// page's own stands right under it.
  final double reach;

  final Widget Function(BuildContext context, double inset) builder;

  @override
  State<UnderTopBar> createState() => _UnderTopBarState();
}

class _UnderTopBarState extends State<UnderTopBar> {
  final _moved = ValueNotifier(false);

  /// How far down the page is, for the picture behind it.
  final _offset = ValueNotifier<double>(0);

  bool _onScroll(ScrollNotification note) {
    // The page's own scrolling, not that of a row or a list in it.
    if (note.depth == 0 && note.metrics.axis == Axis.vertical) {
      _moved.value = note.metrics.pixels > 6;
      if (widget._hasArt) _offset.value = note.metrics.pixels;
    }
    return false;
  }

  @override
  void dispose() {
    _moved.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = TopBarScope.of(context);
    final side = TopBarScope.sideOf(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (widget._hasArt)
          PositionedDirectional(
            top: -inset,
            start: -side,
            end: 0,
            height: widget.artHeight,
            child: ValueListenableBuilder<double>(
              valueListenable: _offset,
              // Slower than the page over it, and gone when it is. The page's
              // colour comes over it, which costs less than fading it.
              builder: (context, down, art) {
                final gone = (down / (widget.artHeight * .8)).clamp(0.0, 1.0);
                if (gone == 1) return const SizedBox.shrink();
                return Transform.translate(
                  offset: Offset(0, -down.clamp(0, widget.artHeight) * .6),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      art!,
                      ColoredBox(
                          color: HomeLook.background.withValues(alpha: gone)),
                    ],
                  ),
                );
              },
              child: widget.backdrop ?? PageArt(url: widget.art),
            ),
          ),
        Positioned.fill(
          top: -inset,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.builder(context, inset),
          ),
        ),
        if (inset > 0)
          PositionedDirectional(
            top: -inset,
            start: -side,
            end: 0,
            height: inset + widget.reach,
            child: IgnorePointer(
              child: ValueListenableBuilder<bool>(
                valueListenable: _moved,
                builder: (context, moved, veil) => AnimatedOpacity(
                  duration: calmMotion(HomeLook.open),
                  opacity: moved ? 1 : 0,
                  child: veil,
                ),
                child: TopVeil(solid: widget.reach == 0),
              ),
            ),
          ),
      ],
    );
  }
}

/// The page's own colour, thinning out downwards: what scrolls up fades away
/// behind the bar instead of being cut by an edge.
class TopVeil extends StatelessWidget {
  const TopVeil({super.key, this.solid = false});

  /// Nothing shows through: what stands right under it is as solid.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final page = HomeLook.background;
    if (solid) return ColoredBox(color: page);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            page,
            page.withValues(alpha: .95),
            page.withValues(alpha: 0),
          ],
          stops: const [0, .6, 1],
        ),
      ),
    );
  }
}
