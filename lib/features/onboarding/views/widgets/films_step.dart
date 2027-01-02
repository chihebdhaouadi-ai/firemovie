import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../account/views/widgets/auth_shell.dart';
import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../find/data/movie.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/ios_parts.dart';
import 'step_loader.dart';
import 'top_five_tray.dart';

/// Posters to tap, numbered in the order they were chosen, and a search for
/// a film that is not there.
class FilmsStep extends StatefulWidget {
  const FilmsStep({
    super.key,
    required this.films,
    required this.favourites,
    required this.limit,
    required this.onToggle,
    required this.search,
    required this.onRetry,
  });

  final Future<List<Movie>> films;
  final List<Movie> favourites;
  final int limit;
  final ValueChanged<Movie>? onToggle;
  final Future<List<Movie>> Function(String query) search;
  final VoidCallback onRetry;

  @override
  State<FilmsStep> createState() => _FilmsStepState();
}

class _FilmsStepState extends State<FilmsStep> {
  final _query = TextEditingController();
  Timer? _wait;
  Future<List<Movie>>? _found;

  @override
  void dispose() {
    _wait?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _wait?.cancel();
    final query = text.trim();
    if (query.length < 2) {
      if (_found != null) setState(() => _found = null);
      return;
    }
    _wait = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  void _search(String query) {
    if (!mounted) return;
    setState(() {
      _found = widget.search(query)..ignore();
    });
  }

  /// Back to the posters, with the new choice first in line.
  void _choose(Movie film) {
    if (isGlassLook(context)) HapticFeedback.selectionClick();
    widget.onToggle?.call(film);
    if (_found == null) return;
    _wait?.cancel();
    _query.clear();
    setState(() => _found = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final found = _found;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isGlassLook(context)) ...[
          TopFiveTray(
            films: widget.favourites,
            places: widget.limit,
            onRemove: widget.onToggle,
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _query,
          onChanged: _typed,
          textInputAction: TextInputAction.search,
          cursorColor: HomeLook.accent,
          style: HomeLook.text(17, color: HomeLook.ink),
          decoration: _shape(authFieldDecoration(
            context,
            hint: l10n.onboardingFindFilm,
            icon: platformIcon(context, BootstrapIcons.search),
          )),
        ),
        const SizedBox(height: 14),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.onboardingTop5Progress(widget.favourites.length),
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.accent),
          ),
        ),
        const SizedBox(height: 14),
        if (found == null)
          StepLoader(
            future: widget.films,
            onRetry: widget.onRetry,
            builder: (context, films) {
              final known = {for (final film in films) film.id};
              return _grid([
                // Found by searching: kept in sight.
                for (final film in widget.favourites)
                  if (!known.contains(film.id)) film,
                ...films,
              ]);
            },
          )
        else
          FutureBuilder<List<Movie>>(
            future: found,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 24),
                  child: ShimmerLoading(LoadingShape.posters),
                );
              }
              if (snapshot.hasError) {
                return CalmEmpty(
                  text: l10n.onboardingLoadFailed,
                  action: l10n.reviewRetry,
                  onAction: () => _search(_query.text.trim()),
                );
              }
              final films = snapshot.data ?? const [];
              return films.isEmpty
                  ? CalmEmpty(text: l10n.onboardingNoFilms)
                  : _grid(films);
            },
          ),
      ],
    );
  }

  InputDecoration _shape(InputDecoration field) =>
      isGlassLook(context) ? iosSearchShape(field) : field;

  /// A wide window in the glass look.
  bool get _roomy => isGlassLook(context) && !isGlassPhone(context);

  Widget _grid(List<Movie> films) => GridView.builder(
        clipBehavior: _roomy ? Clip.none : Clip.hardEdge,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: _roomy ? 170 : 128,
          mainAxisSpacing: _roomy ? 18 : 12,
          crossAxisSpacing: _roomy ? 18 : 12,
          childAspectRatio: 2 / 3,
        ),
        itemCount: films.length,
        itemBuilder: (context, index) {
          final film = films[index];
          final place =
              widget.favourites.indexWhere((other) => other.id == film.id);
          return IosAppear(
            key: ValueKey('film-in-${film.id}'),
            index: index,
            child: _Poster(
              key: ValueKey('film-${film.id}'),
              film: film,
              place: place < 0 ? null : place + 1,
              // Five are chosen: only those can be tapped, to free a place.
              onTap: widget.onToggle == null ||
                      (place < 0 && widget.favourites.length >= widget.limit)
                  ? null
                  : () => _choose(film),
            ),
          );
        },
      );
}

class _Poster extends StatelessWidget {
  const _Poster({
    super.key,
    required this.film,
    required this.place,
    required this.onTap,
  });

  final Movie film;

  /// 1 to 5 when chosen.
  final int? place;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 12,
        label: film.title,
        tooltip: film.title,
        selected: place != null,
        builder: (context, hovered) => CalmLift(
          lifted: hovered,
          child: Opacity(
            opacity: onTap == null && place == null ? .4 : 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FilmPoster(film: film),
                ),
                if (place case final place?) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HomeLook.accent, width: 4),
                    ),
                  ),
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: HomeLook.accent,
                        borderRadius: const BorderRadiusDirectional.only(
                          topEnd: Radius.circular(12),
                          bottomStart: Radius.circular(12),
                        ),
                      ),
                      child: Text(
                        '$place',
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.onAccent),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}

/// A film's poster, or its title while there is none.
class FilmPoster extends StatelessWidget {
  const FilmPoster({super.key, required this.film});

  final Movie film;

  @override
  Widget build(BuildContext context) {
    final title = Container(
      color: HomeLook.soft,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Text(
        film.title,
        maxLines: 4,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: HomeLook.text(12, color: HomeLook.muted),
      ),
    );
    final url = film.posterUrl;
    return url == null
        ? title
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, __) => title,
            errorWidget: (_, __, ___) => title,
          );
  }
}
