import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_screen_state.dart';
import '../data/home_models.dart';
import 'home_navigation.dart';
import 'widgets/calm/calm_controls.dart';
import 'widgets/calm/calm_poster.dart';

/// Opens the reel for [list]; it stops at a random film.
Future<void> openRandomPick(BuildContext context, {required HomeList list}) {
  final bloc = context.read<HomeBloc>();
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: RandomPickScreen(list: list),
      ),
    ),
  );
}

/// Your films on a strip of film that runs past and stops at one of them,
/// with enough about it to say yes or run it again.
class RandomPickScreen extends StatefulWidget {
  const RandomPickScreen({super.key, required this.list, this.finder});

  final HomeList list;
  final FindRepository? finder;

  @override
  State<RandomPickScreen> createState() => _RandomPickScreenState();
}

class _RandomPickScreenState extends State<RandomPickScreen>
    with SingleTickerProviderStateMixin {
  late final FindRepository _finder = widget.finder ?? FindRepository();
  final _random = math.Random();

  /// Which frame is in the middle, counted along an endless strip.
  late final _place = AnimationController.unbounded(vsync: this);

  /// The films in the order they lie on the strip.
  List<Film> _strip = const [];

  /// The film it stopped at; null while it runs.
  Film? _landed;

  /// About the films it stopped at.
  final Map<String, Movie> _details = {};

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Film _at(int place) => _strip[place % _strip.length];

  /// Keeps the strip in step with the list; the first time, it runs.
  void _lay(List<Film> films) {
    final ids = {for (final film in films) film.imdbId};
    if (ids.length == _strip.length &&
        _strip.every((film) => ids.contains(film.imdbId))) {
      return;
    }
    _strip = [...films]..shuffle(_random);
    _landed = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _strip.isNotEmpty) _run();
    });
  }

  /// Runs past a dozen films or more and stops at any but the last one.
  void _run() {
    final here = _place.value.round();
    var steps = 14 + _random.nextInt(_strip.length);
    if (_strip.length > 1 && steps % _strip.length == 0) steps++;
    unawaited(_moveTo(
        here + steps, const Duration(milliseconds: 1900), Curves.easeOutQuart));
  }

  Future<void> _moveTo(int place, Duration duration, Curve curve) async {
    if (_landed != null) setState(() => _landed = null);
    final time = calmMotion(duration);
    if (time == Duration.zero) {
      _place.value = place.toDouble();
    } else {
      try {
        await _place
            .animateTo(place.toDouble(), duration: time, curve: curve)
            .orCancel;
      } on TickerCanceled {
        // Taken by hand, or sent on.
        return;
      }
    }
    if (!mounted || _strip.isEmpty) return;
    final film = _at(place);
    setState(() => _landed = film);
    unawaited(HapticFeedback.mediumImpact());
    if (_details.containsKey(film.imdbId)) return;
    try {
      final detail = await _finder.fetchDetail(film.imdbId);
      if (mounted) setState(() => _details[film.imdbId] = detail);
    } catch (_) {
      // The title is enough.
    }
  }

  void _dragEnd(double velocity, double pitch) {
    final thrown = _place.value - velocity / pitch * .35;
    unawaited(_moveTo(thrown.round(), const Duration(milliseconds: 700),
        Curves.easeOutCubic));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeScreenState>(
          builder: (context, state) {
            final section =
                state is HomeLoaded ? state.sections[widget.list] : null;
            final films = switch (section) {
              SectionContent(:final films) => films,
              _ => const <Film>[],
            };
            _lay(films);
            return LayoutBuilder(builder: (context, box) {
              final poster =
                  (box.maxHeight * .46).clamp(190.0, 400.0).toDouble();
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 20, 0),
                      child: Row(
                        children: [
                          CalmPill(
                            key: const Key('random-back'),
                            icon: AppIcons.backFor(context),
                            label: l10n.overviewBack,
                            tooltip: l10n.overviewBack,
                            onTap: () => Navigator.maybePop(context),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(l10n.homeListRandom,
                                  style: HomeLook.text(18,
                                      weight: FontWeight.w600,
                                      color: HomeLook.ink)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (films.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: CalmEmpty(text: l10n.homeEditListEmpty),
                      )
                    else ...[
                      SizedBox(height: box.maxHeight >= 700 ? 28 : 16),
                      _reel(box.maxWidth, poster),
                      SizedBox(height: box.maxHeight >= 700 ? 32 : 20),
                      _about(context),
                      const SizedBox(height: 32),
                    ],
                  ],
                ),
              );
            });
          },
        ),
      ),
    );
  }

  /// The strip, the film in the middle at full size and light.
  Widget _reel(double width, double posterHeight) {
    const edge = 26.0;
    final posterWidth = posterHeight * 2 / 3;
    final pitch = posterWidth + 14;
    final height = posterHeight + edge * 2;
    return GestureDetector(
      key: const Key('random-reel'),
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {
        _place.stop();
        if (_landed != null) setState(() => _landed = null);
      },
      onHorizontalDragUpdate: (drag) =>
          _place.value -= (drag.primaryDelta ?? 0) / pitch,
      onHorizontalDragEnd: (drag) => _dragEnd(drag.primaryVelocity ?? 0, pitch),
      child: ClipRect(
        child: SizedBox(
          height: height,
          child: AnimatedBuilder(
            animation: _place,
            builder: (context, _) {
              final place = _place.value;
              final reach = (width / pitch / 2).ceil() + 1;
              final middle = place.round();
              return CustomPaint(
                painter: _Stock(
                  shift: place * pitch,
                  hole: HomeLook.background,
                  stock: HomeLook.soft,
                ),
                child: Stack(
                  children: [
                    for (var i = middle - reach; i <= middle + reach; i++)
                      Positioned(
                        key: ValueKey(i),
                        left: width / 2 + (i - place) * pitch - posterWidth / 2,
                        top: edge,
                        width: posterWidth,
                        height: posterHeight,
                        child: _frame(i, place),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _frame(int i, double place) {
    final film = _at(i);
    // Lit in the gate, dim on its way there and after.
    final light = 1 - ((i - place).abs()).clamp(0.0, 1.0) * .68;
    final chosen = _landed != null && i == place.round();
    return ExcludeSemantics(
      excluding: !chosen,
      child: Semantics(
        button: chosen,
        label: chosen ? context.l10n.homeLensOpen(film.displayTitle) : null,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: chosen ? const Key('random-picked') : null,
            onTap: () => chosen
                ? openOverview(context, film)
                : unawaited(_moveTo(i, const Duration(milliseconds: 500),
                    Curves.easeInOutCubic)),
            child: Opacity(
              opacity: light,
              child: CalmPoster(
                  title: film.displayTitle, url: film.posterUrl, radius: 6),
            ),
          ),
        ),
      ),
    );
  }

  /// What it stopped at, and what to do about it. Keeps its place while the
  /// strip runs, so the buttons stay under the pointer.
  Widget _about(BuildContext context) {
    final l10n = context.l10n;
    final film = _landed;
    final detail = film == null ? null : _details[film.imdbId];
    final facts = [
      if (detail?.year case final year?) '$year',
      if (detail?.runtime case final minutes?) l10n.findDetailsRuntime(minutes),
      ...?detail?.genres.take(2),
    ].join(', ');
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 148),
                child: AnimatedOpacity(
                  duration: calmMotion(HomeLook.open),
                  opacity: film == null ? 0 : 1,
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      children: [
                        Text(
                          film?.displayTitle ?? '',
                          key: const Key('random-title'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: HomeLook.text(28,
                              weight: FontWeight.w700,
                              color: HomeLook.ink,
                              height: 1.15,
                              tracking: -.03),
                        ),
                        const SizedBox(height: 6),
                        Text(facts,
                            textAlign: TextAlign.center,
                            style: HomeLook.text(15, color: HomeLook.muted)),
                        if (detail?.overview case final story?
                            when story.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            story,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: HomeLook.text(15,
                                color: HomeLook.body, height: 1.5),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  CalmPill(
                    key: const Key('random-again'),
                    icon: BootstrapIcons.shuffle,
                    text: l10n.homeListShuffle,
                    tone: CalmPillTone.accent,
                    onTap: _strip.length > 1 ? _run : null,
                  ),
                  CalmPill(
                    key: const Key('random-open'),
                    text: l10n.randomOpen,
                    tone: CalmPillTone.soft,
                    onTap:
                        film == null ? null : () => openOverview(context, film),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The film the posters are on: its base and the holes along both edges,
/// which run with it.
class _Stock extends CustomPainter {
  const _Stock({required this.shift, required this.hole, required this.stock});

  final double shift;
  final Color hole;
  final Color stock;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = stock);
    const pitch = 22.0;
    final paint = Paint()..color = hole;
    for (var x = -(shift % pitch); x < size.width + pitch; x += pitch) {
      for (final y in [13.0, size.height - 13]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 11, height: 8),
            const Radius.circular(2),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Stock old) =>
      old.shift != shift || old.hole != hole || old.stock != stock;
}
