import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_palette.dart' show themed;
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/theme/post_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../movie_lists/data/movie_list.dart';
import 'calm_controls.dart';
import 'calm_poster.dart';
import 'film_peek.dart';

/// All covers of a list in one row to scroll: with a finger, a trackpad, by
/// dragging with the mouse or with the arrows a mouse brings up. Holding a
/// cover pops its film up ([FilmPeek]).
///
/// A list arrives with its first [posters] only; the others are asked for
/// with [loadFilms] as soon as the row is there, so none stays empty.
class CoverReel extends StatefulWidget {
  const CoverReel({
    super.key,
    required this.posters,
    required this.total,
    required this.loadFilms,
    required this.onOpenFilm,
  });

  final List<String> posters;
  final int total;
  final Future<List<ListFilm>> Function() loadFilms;
  final ValueChanged<ListFilm> onOpenFilm;

  @override
  State<CoverReel> createState() => _CoverReelState();
}

class _CoverReelState extends State<CoverReel> {
  /// Five places, the first cover in front and each next one a step behind
  /// it. A shorter list leaves the last ones open; a longer one goes on when
  /// it is moved. The wide posts of the glass look have as many as fit.
  static const _places = 5;

  /// How much of a cover shows beside the one in front of it.
  static const _shown = .64;

  /// Large enough to tell the films, small enough to leave the post its words.
  static const _widest = PostLook.posterWidth;
  static const _hold = Duration(milliseconds: 320);
  static const _again = Duration(seconds: 4);

  final _scroll = ScrollController();
  late final ValueNotifier<List<ListFilm>> _films =
      ValueNotifier(_known(widget));
  bool _asked = false;
  bool _mouse = false;
  int? _raised;
  FilmPeek? _peek;
  Timer? _retry;

  /// What the list came with; films without a name are not loaded yet.
  static List<ListFilm> _known(CoverReel reel) => [
        for (var i = 0; i < math.max(reel.total, reel.posters.length); i++)
          ListFilm(
            filmId: '',
            title: '',
            posterUrl: reel.posters.elementAtOrNull(i),
          ),
      ];

  @override
  void initState() {
    super.initState();
    _fill();
  }

  /// Covers are missing: ask now, and once more when that fails. After that
  /// the next touch does.
  void _fill() {
    _retry?.cancel();
    if (widget.posters.length >= widget.total) return;
    unawaited(_reach());
    _retry = Timer(_again, () => unawaited(_reach()));
  }

  @override
  void didUpdateWidget(CoverReel old) {
    super.didUpdateWidget(old);
    if (old.total != widget.total ||
        old.posters.join() != widget.posters.join()) {
      // Another list, or this one after an edit.
      _asked = false;
      _raised = null;
      _films.value = _known(widget);
      _fill();
    }
  }

  @override
  void dispose() {
    _retry?.cancel();
    _peek?.close();
    _scroll.dispose();
    _films.dispose();
    super.dispose();
  }

  Future<void> _reach() async {
    if (_asked) return;
    _asked = true;
    final shown = _films.value;
    try {
      final films = await widget.loadFilms();
      if (!mounted || !identical(_films.value, shown) || films.isEmpty) return;
      _retry?.cancel();
      setState(() => _films.value = films);
    } catch (_) {
      // The next touch tries again.
      _asked = false;
    }
  }

  void _raise(int? index) {
    if (index != _raised) setState(() => _raised = index);
  }

  void _page(int direction) {
    final position = _scroll.position;
    final to = (position.pixels + direction * position.viewportDimension * .75)
        .clamp(0.0, position.maxScrollExtent);
    final time = calmMotion(const Duration(milliseconds: 380));
    if (time == Duration.zero) {
      _scroll.jumpTo(to);
    } else {
      unawaited(
          _scroll.animateTo(to, duration: time, curve: Curves.easeInOutCubic));
    }
  }

  void _pop(int index, Rect from) {
    unawaited(_reach());
    unawaited(HapticFeedback.mediumImpact());
    _raise(null);
    _peek = FilmPeek.show(
      context,
      films: _films,
      index: index,
      from: from,
      onOpen: widget.onOpenFilm,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final films = _films.value;
          final count = math.max(1, films.length);
          final fits =
              1 + ((constraints.maxWidth / _widest - 1) / _shown).floor();
          final slots = isGlassLook(context)
              ? math.max(_places, math.min(fits, count))
              : _places;
          final across = 1 + (slots - 1) * _shown;
          final width = math.min(constraints.maxWidth / across, _widest);
          final wide = width * across;
          final step = width * _shown;
          final scrolls = count > slots;
          final length = width + (math.max(count, slots) - 1) * step;
          final radius = (width * .07).clamp(5.0, PostLook.posterRadius);
          final rtl = Directionality.of(context) == TextDirection.rtl;

          double offset() => _scroll.hasClients ? _scroll.offset : 0;

          int? at(Offset position) {
            final x = (rtl ? wide - position.dx : position.dx) + offset();
            if (x < 0) return null;
            final index = x <= width ? 0 : ((x - width) / step).ceil();
            return index < count ? index : null;
          }

          Rect place(int index) {
            final start = index * step - offset();
            final box = context.findRenderObject()! as RenderBox;
            // In a wider post the row stands at the start.
            return box.localToGlobal(Offset(
                    rtl ? constraints.maxWidth - start - width : start, 0)) &
                Size(width, width * 1.5);
          }

          Widget cover(int index) => PositionedDirectional(
                key: ValueKey('movie-list-poster-$index'),
                start: step * index,
                top: 0,
                bottom: 0,
                width: width,
                child: DecoratedBox(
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
                      title: films.elementAtOrNull(index)?.title ?? '',
                      url: films.elementAtOrNull(index)?.posterUrl,
                      radius: radius - 1.5,
                    ),
                  ),
                ),
              );

          // Where a film could still be.
          Widget open(int index) => PositionedDirectional(
                start: step * index,
                top: 0,
                bottom: 0,
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    // A shade off the page, so it reads as a free place.
                    color: themed(
                        const Color(0xFF141413), const Color(0xFFF3F0E9)),
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: HomeLook.line),
                  ),
                ),
              );

          final row = SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            physics: scrolls ? null : const NeverScrollableScrollPhysics(),
            child: SizedBox(
              width: math.max(length, wide),
              // Only the covers in sight, and the next ones, are there.
              child: ListenableBuilder(
                listenable: _scroll,
                builder: (context, _) {
                  final first = ((offset() - width) / step).floor() - 1;
                  final last = ((offset() + wide) / step).ceil() + 1;
                  final raised = _raised;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = slots - 1; i >= count; i--) open(i),
                      for (var i = math.min(last, count - 1);
                          i >= math.max(first, 0);
                          i--)
                        if (i != raised) cover(i),
                      if (raised != null && raised < count) cover(raised),
                    ],
                  );
                },
              ),
            ),
          );

          return Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: SizedBox(
              width: wide,
              child: RawGestureDetector(
                gestures: {
                  LongPressGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                          LongPressGestureRecognizer>(
                    () => LongPressGestureRecognizer(duration: _hold),
                    (recognizer) => recognizer
                      ..onLongPressStart = (details) {
                        final index = at(details.localPosition);
                        if (index != null) _pop(index, place(index));
                      }
                      // Still held: sliding runs through the films.
                      ..onLongPressMoveUpdate = (details) {
                        _peek?.slide(details.localOffsetFromOrigin.dx);
                      }
                      ..onLongPressEnd = (_) {
                        _peek?.settle();
                      },
                  ),
                },
                excludeFromSemantics: true,
                child: Listener(
                  onPointerDown: (_) => unawaited(_reach()),
                  child: MouseRegion(
                    onEnter: (_) {
                      unawaited(_reach());
                      setState(() => _mouse = true);
                    },
                    onHover: (event) => _raise(at(event.localPosition)),
                    onExit: (_) => setState(() {
                      _mouse = false;
                      _raised = null;
                    }),
                    child: SizedBox(
                      height: width * 1.5,
                      child: ClipRect(
                        clipper: const _Sideways(),
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            ScrollConfiguration(
                              behavior:
                                  ScrollConfiguration.of(context).copyWith(
                                scrollbars: false,
                                // The mouse drags the row like a finger.
                                dragDevices: PointerDeviceKind.values.toSet(),
                              ),
                              child: row,
                            ),
                            if (scrolls)
                              ListenableBuilder(
                                listenable: _scroll,
                                builder: (context, _) {
                                  final left = offset();
                                  final right = length - wide - left;
                                  return Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      CoverShade(
                                          width: width * .35,
                                          strength: left / 60,
                                          atStart: true),
                                      CoverShade(
                                          width: width * .35,
                                          strength: right / 60),
                                      if (_mouse && left > 1)
                                        _Arrow(
                                            back: true, onTap: () => _page(-1)),
                                      if (_mouse && right > 1)
                                        _Arrow(
                                            back: false, onTap: () => _page(1)),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Cuts the row off at its sides and leaves the covers' shadows above and
/// under it.
class _Sideways extends CustomClipper<Rect> {
  const _Sideways();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -12, size.width, size.height + 12);

  @override
  bool shouldReclip(_Sideways old) => false;
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.back, required this.onTap});

  final bool back;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final label = back ? l10n.shelfBack : l10n.shelfNext;
    return PositionedDirectional(
      start: back ? 10 : null,
      end: back ? null : 10,
      top: 0,
      bottom: 0,
      child: Center(
        child: CalmTap(
          key: ValueKey(back ? 'reel-back' : 'reel-next'),
          onTap: onTap,
          radius: 22,
          label: label,
          tooltip: label,
          builder: (context, hovered) => Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(hovered ? 0xE6000000 : 0x99000000),
              border: Border.all(color: const Color(0x33FFFFFF)),
            ),
            child: Icon(
              back == rtl
                  ? BootstrapIcons.chevron_right
                  : BootstrapIcons.chevron_left,
              size: 17,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
