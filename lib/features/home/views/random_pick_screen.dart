import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_screen_state.dart';
import '../data/home_models.dart';
import 'home_navigation.dart';
import 'widgets/calm/calm_controls.dart';
import 'widgets/calm/calm_poster.dart';
import 'widgets/film_wall.dart';

/// Opens the film wall for [list] over the whole window. The film it picks
/// opens where the wall was opened from, with the menu around it.
Future<void> openRandomPick(BuildContext context, {required HomeList list}) {
  final bloc = context.read<HomeBloc>();
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      builder: (wall) => BlocProvider.value(
        value: bloc,
        child: RandomPickScreen(
          list: list,
          onOpen: (film) {
            Navigator.of(wall).pop();
            if (context.mounted) openOverview(context, film);
          },
        ),
      ),
    ),
  );
}

/// Your films as a wall of covers. Hold, move and let go, or have the ball
/// pick one; the film then turns over, with enough about it to say yes or try
/// again.
class RandomPickScreen extends StatefulWidget {
  const RandomPickScreen(
      {super.key, required this.list, this.finder, this.onOpen});

  final HomeList list;
  final FindRepository? finder;

  /// Opens the picked film; over the wall when left out.
  final ValueChanged<Film>? onOpen;

  @override
  State<RandomPickScreen> createState() => _RandomPickScreenState();
}

class _RandomPickScreenState extends State<RandomPickScreen> {
  // The wall is dark in both themes, so its words are always light.
  static const _ink = Color(0xFFE8E6E1);
  static const _muted = Color(0xFFB4B1AA);
  static const _gold = Color(0xFFF5B921);

  late final FindRepository _finder = widget.finder ?? FindRepository();
  final _wall = GlobalKey<FilmWallState>();

  FilmWallMode _mode = FilmWallMode.free;

  /// The film it stopped at; null until it turns over.
  Film? _landed;
  int _picks = 0;

  /// About the films it stopped at.
  final Map<String, Movie> _details = {};

  Future<void> _picked(Film film) async {
    setState(() {
      _landed = film;
      _picks++;
    });
    if (_details.containsKey(film.imdbId)) return;
    try {
      final detail = await _finder.fetchDetail(film.imdbId);
      if (mounted) setState(() => _details[film.imdbId] = detail);
    } catch (_) {
      // The title is enough.
    }
  }

  void _changed(FilmWallMode mode) {
    // The wall may report while it is being rebuilt with another list.
    void apply() {
      if (!mounted) return;
      setState(() {
        _mode = mode;
        if (mode != FilmWallMode.picked) _landed = null;
      });
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: BlocBuilder<HomeBloc, HomeScreenState>(
        builder: (context, state) {
          final section =
              state is HomeLoaded ? state.sections[widget.list] : null;
          final films = switch (section) {
            SectionContent(:final films) => films,
            _ => const <Film>[],
          };
          final film = films.isEmpty ? null : _landed;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (films.isNotEmpty)
                _pickable(
                  l10n.randomPick,
                  FilmWall(
                    key: _wall,
                    films: films,
                    onModeChanged: _changed,
                    onPicked: (film) => unawaited(_picked(film)),
                  ),
                ),
              SafeArea(child: _header(context)),
              if (films.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l10n.homeEditListEmpty,
                        textAlign: TextAlign.center,
                        style: HomeLook.text(15, color: _muted)),
                  ),
                ),
              if (film != null) _result(context, film, films.length),
            ],
          );
        },
      ),
    );
  }

  void _open(Film film) => widget.onOpen == null
      ? openOverview(context, film)
      : widget.onOpen!(film);

  /// Nothing is written on the wall: a click or letting go picks. The keyboard
  /// and screen readers have the ball do it, and Escape goes back.
  Widget _pickable(String label, Widget wall) {
    void roll() {
      if (_mode == FilmWallMode.free) _wall.currentState?.roll();
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): roll,
        const SingleActivator(LogicalKeyboardKey.space): roll,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.maybePop(context),
      },
      child: Focus(
        autofocus: true,
        child: Semantics(
          key: const Key('random-wall'),
          button: true,
          label: label,
          onTap: roll,
          child: wall,
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final back = context.l10n.overviewBack;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: CalmPill(
          key: const Key('random-back'),
          icon: AppIcons.backFor(context),
          label: back,
          tooltip: back,
          tone: CalmPillTone.soft,
          onTap: () => Navigator.maybePop(context),
        ),
      ),
    );
  }

  Widget _result(BuildContext context, Film film, int count) {
    final l10n = context.l10n;
    final detail = _details[film.imdbId];
    final facts = [
      if (detail?.year case final year?) '$year',
      if (detail?.runtime case final minutes?) l10n.findDetailsRuntime(minutes),
      ...?detail?.genres.take(2),
    ].join(', ');
    final roomy = isGlassRoomy(context);
    return ColoredBox(
      color: const Color(0xC7000000),
      child: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          final poster = (box.maxHeight * .42)
              .clamp(180.0, roomy ? 500.0 : 380.0)
              .toDouble();
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: roomy ? 680 : 600),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TurningPoster(
                      key: ValueKey(_picks),
                      film: film,
                      height: poster,
                      onTap: () => _open(film),
                    ),
                    SizedBox(height: roomy ? 28 : 18),
                    Semantics(
                      liveRegion: true,
                      child: Column(
                        children: [
                          Text(
                            film.displayTitle,
                            key: const Key('random-title'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: HomeLook.text(roomy ? 36 : 24,
                                weight: FontWeight.w600,
                                color: _ink,
                                height: 1.15,
                                tracking: -.03),
                          ),
                          const SizedBox(height: 6),
                          Text(facts,
                              textAlign: TextAlign.center,
                              style: HomeLook.text(15, color: _gold)),
                          if (detail?.overview case final story?
                              when story.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              story,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style:
                                  HomeLook.text(15, color: _muted, height: 1.5),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: roomy ? 26 : 18),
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
                          onTap: count > 1
                              ? () => _wall.currentState?.roll()
                              : null,
                        ),
                        CalmPill(
                          key: const Key('random-open'),
                          text: l10n.randomOpen,
                          tone: CalmPillTone.soft,
                          onTap: () => _open(film),
                        ),
                        CalmPill(
                          key: const Key('random-close'),
                          text: l10n.randomClose,
                          tone: CalmPillTone.soft,
                          onTap: () => _wall.currentState?.reset(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// The winner as a card that turns over from a question mark.
class _TurningPoster extends StatelessWidget {
  const _TurningPoster({
    super.key,
    required this.film,
    required this.height,
    required this.onTap,
  });

  final Film film;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: calmMotion(const Duration(milliseconds: 1000)),
      curve: Curves.easeInOutCubic,
      builder: (context, v, _) {
        final angle = (1 - v) * math.pi;
        final back = angle > math.pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0012)
            ..rotateY(back ? angle - math.pi : angle),
          child: Semantics(
            button: true,
            label: context.l10n.homeLensOpen(film.displayTitle),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: const Key('random-picked'),
                onTap: onTap,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFFF5B921).withValues(alpha: .4 * v),
                        blurRadius: 56,
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: height * 2 / 3,
                    height: height,
                    child: back
                        ? const _Unknown()
                        : CalmPoster(
                            title: film.displayTitle,
                            url: film.posterUrl,
                            radius: 16),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The back of the card.
class _Unknown extends StatelessWidget {
  const _Unknown();

  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF17120A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF5B921), width: 2),
        ),
        child: const ExcludeSemantics(
          child: Text('?',
              style: TextStyle(
                  color: Color(0xFFF5B921),
                  fontSize: 80,
                  fontWeight: FontWeight.w600)),
        ),
      );
}
