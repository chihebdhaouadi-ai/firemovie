import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../movie_lists/data/movie_list.dart';
import 'calm_controls.dart';
import 'calm_poster.dart';

/// A film popped up from a row of covers, large over the darkened page, with
/// its neighbours beside it to scroll to.
///
/// It lives in the overlay and not on a page of its own: opening a page would
/// cancel the finger that is still holding the cover. Back still closes it.
class FilmPeek {
  FilmPeek._(this._films, int index, this._from, this._onOpen) : _index = index;

  /// Shows the film at [index], growing out of [from] on the screen.
  static FilmPeek show(
    BuildContext context, {
    required ValueNotifier<List<ListFilm>> films,
    required int index,
    required Rect from,
    required ValueChanged<ListFilm> onOpen,
  }) {
    final peek = FilmPeek._(films, index, from, onOpen);
    peek._entry = OverlayEntry(builder: (_) => _Peek(peek: peek));
    final back = LocalHistoryEntry(
      impliesAppBarDismissal: false,
      onRemove: peek._leave,
    );
    peek._back = back;
    ModalRoute.of(context)?.addLocalHistoryEntry(back);
    Overlay.of(context, rootOverlay: true).insert(peek._entry);
    return peek;
  }

  final ValueNotifier<List<ListFilm>> _films;
  final int _index;
  final Rect _from;
  final ValueChanged<ListFilm> _onOpen;
  late final OverlayEntry _entry;
  late final LocalHistoryEntry _back;
  _PeekState? _state;
  bool _left = false;

  /// While the cover is still held: [dx] is how far the finger went.
  void slide(double dx) => _state?._slide(dx);

  /// The finger let go; the nearest film takes the middle.
  void settle() => _state?._settle();

  /// Takes it away at once.
  void close() {
    if (_left) return;
    _back.remove();
    _leave();
  }

  void _leave() {
    if (_left) return;
    _left = true;
    _entry.remove();
  }
}

class _Peek extends StatefulWidget {
  const _Peek({required this.peek});

  final FilmPeek peek;

  @override
  State<_Peek> createState() => _PeekState();
}

class _PeekState extends State<_Peek> with SingleTickerProviderStateMixin {
  late final _open = AnimationController(
    vsync: this,
    duration: calmMotion(const Duration(milliseconds: 340)),
    reverseDuration: calmMotion(const Duration(milliseconds: 200)),
  );
  late final _grow = CurvedAnimation(parent: _open, curve: Curves.easeOutCubic);
  PageController? _pages;
  double _fraction = 0;
  late int _index = widget.peek._index;
  double? _heldFrom;
  final _keys = FocusScopeNode(debugLabel: 'FilmPeek');

  /// Has the keyboard again afterwards.
  FocusNode? _before;

  /// Under a held finger one film goes by in this many pixels.
  static const _slidePerFilm = 90.0;

  List<ListFilm> get _films => widget.peek._films.value;

  @override
  void initState() {
    super.initState();
    widget.peek._state = this;
    _before = FocusManager.instance.primaryFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _keys.requestFocus();
    });
    unawaited(_open.forward());
  }

  @override
  void dispose() {
    widget.peek._state = null;
    _keys.dispose();
    if (_before?.context != null) _before?.requestFocus();
    _grow.dispose();
    _open.dispose();
    _pages?.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_open.status == AnimationStatus.reverse) return;
    try {
      await _open.reverse().orCancel;
    } on TickerCanceled {
      return;
    }
    if (mounted) widget.peek.close();
  }

  void _slide(double dx) {
    final pages = _pages;
    if (pages == null || !pages.hasClients) return;
    final position = pages.position;
    final start = _heldFrom ??= position.pixels;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final page = position.viewportDimension * _fraction;
    position.jumpTo((start - (rtl ? -dx : dx) * page / _slidePerFilm)
        .clamp(0.0, position.maxScrollExtent));
  }

  void _settle() {
    if (_heldFrom == null) return;
    _heldFrom = null;
    _go((_pages?.page ?? _index.toDouble()).round());
  }

  void _go(int index) {
    final pages = _pages;
    if (pages == null || !pages.hasClients) return;
    if (index < 0 || index >= _films.length) return;
    final time = calmMotion(const Duration(milliseconds: 260));
    if (time == Duration.zero) {
      pages.jumpToPage(index);
    } else {
      unawaited(pages.animateToPage(index,
          duration: time, curve: Curves.easeOutCubic));
    }
  }

  void _openFilm() {
    final film = _films[_index];
    if (film.filmId.isEmpty) return;
    widget.peek.close();
    widget.peek._onOpen(film);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      unawaited(_close());
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _go(_index + (rtl ? -1 : 1));
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _go(_index + (rtl ? 1 : -1));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final height =
        math.min(math.min(size.height * .6, 600.0), size.width * .66 * 1.5);
    final width = height / 1.5;
    final fraction = math.min(1.0, (width + 20) / size.width);
    if (_pages == null || (fraction - _fraction).abs() > .001) {
      final old = _pages;
      _fraction = fraction;
      _pages = PageController(initialPage: _index, viewportFraction: fraction);
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
    }
    // Out of the cover in the row, into the middle of the screen.
    final middle = Offset(size.width / 2, size.height / 2 - 34);
    final from = widget.peek._from;
    return FocusScope(
      node: _keys,
      onKeyEvent: _onKey,
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        child: Material(
          type: MaterialType.transparency,
          child: ValueListenableBuilder(
            valueListenable: widget.peek._films,
            builder: (context, films, _) => AnimatedBuilder(
              animation: _grow,
              builder: (context, covers) {
                final t = _grow.value;
                final scale = from.width / width;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      key: const ValueKey('film-peek-behind'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _close,
                      child: _Behind(
                          url: films.elementAtOrNull(_index)?.posterUrl,
                          shown: t),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: middle.dy - height / 2 - 20,
                      height: height + 40,
                      child: Transform.translate(
                        offset: (from.center - middle) * (1 - t),
                        child: Transform.scale(
                          scale: scale + (1 - scale) * t,
                          child: covers,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      right: 24,
                      top: middle.dy + height / 2 + 26,
                      child: Opacity(
                        opacity: (t * 2 - 1).clamp(0.0, 1.0),
                        child: _words(films),
                      ),
                    ),
                    PositionedDirectional(
                      top: 12,
                      end: 12,
                      child: SafeArea(
                        child: Opacity(
                          opacity: t,
                          child: IconButton(
                            key: const ValueKey('film-peek-close'),
                            tooltip: context.l10n.authClose,
                            style: IconButton.styleFrom(
                                backgroundColor: const Color(0x66000000)),
                            icon: const Icon(BootstrapIcons.x_lg,
                                color: Colors.white, size: 18),
                            onPressed: _close,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
              child: _covers(films, width, height),
            ),
          ),
        ),
      ),
    );
  }

  Widget _covers(List<ListFilm> films, double width, double height) {
    final pages = _pages!;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: PageView.builder(
        key: const ValueKey('film-peek'),
        controller: pages,
        clipBehavior: Clip.none,
        itemCount: films.length,
        onPageChanged: (index) {
          setState(() => _index = index);
          unawaited(HapticFeedback.selectionClick());
        },
        itemBuilder: (context, index) => AnimatedBuilder(
          animation: Listenable.merge([pages, _grow]),
          builder: (context, cover) {
            final page = pages.hasClients && pages.position.haveDimensions
                ? pages.page ?? _index.toDouble()
                : _index.toDouble();
            final away = (index - page).abs().clamp(0.0, 1.0);
            return Opacity(
              // The neighbours come once the film has grown.
              opacity: 1 - away * (1 - .42 * _grow.value),
              child: Transform.scale(scale: 1 - away * .14, child: cover),
            );
          },
          child: Center(
            child: Semantics(
              button: true,
              label: films[index].title.isEmpty
                  ? null
                  : context.l10n.homeLensOpen(films[index].title),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => index == _index ? _openFilm() : _go(index),
                  child: Container(
                    width: width,
                    height: height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x99000000),
                            blurRadius: 44,
                            offset: Offset(0, 18)),
                      ],
                    ),
                    child: CalmPoster(
                      title: films[index].title,
                      url: films[index].posterUrl,
                      radius: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(List<ListFilm> films) {
    final film = films.elementAtOrNull(_index);
    final ready = film != null && film.filmId.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            film?.title ?? '',
            key: const ValueKey('film-peek-title'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: HomeLook.text(24,
                weight: FontWeight.w600,
                color: Colors.white,
                height: 1.2,
                tracking: -.02),
          ),
        ),
        const SizedBox(height: 14),
        Opacity(
          opacity: ready ? 1 : 0,
          child: CalmTap(
            key: const ValueKey('film-peek-open'),
            onTap: ready ? _openFilm : null,
            radius: 22,
            label: ready ? context.l10n.homeLensOpen(film.title) : null,
            builder: (context, hovered) => Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 30),
              decoration: BoxDecoration(
                color: Color(hovered ? 0xFFFFFFFF : 0xE6FFFFFF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(context.l10n.storyOpen,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: Colors.black)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The page out of focus and dark, with a little of the film's own colours.
class _Behind extends StatelessWidget {
  const _Behind({required this.url, required this.shown});

  final String? url;
  final double shown;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return Stack(
      fit: StackFit.expand,
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18 * shown, sigmaY: 18 * shown),
          child: ColoredBox(color: Color.fromRGBO(0, 0, 0, .84 * shown)),
        ),
        if (url != null && url.isNotEmpty)
          Opacity(
            opacity: .34 * shown,
            child: AnimatedSwitcher(
              duration: calmMotion(const Duration(milliseconds: 420)),
              child: SizedBox.expand(
                key: ValueKey(url),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                      sigmaX: 70, sigmaY: 70, tileMode: TileMode.clamp),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
