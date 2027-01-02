import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import 'package:film_wise_mobile/core/layout/window_size.dart';
import '../../../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/shimmer_loading.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../calm/calm_controls.dart';
import '../calm/ios_parts.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../calm/calm_poster.dart';

/// Every film of one collection as a wall of posters. Films are added and
/// taken off on their own pages. From two they can be searched, and long ones start folded.
class FilmShelf extends StatefulWidget {
  const FilmShelf({
    super.key,
    required this.state,
    required this.emptyText,
    required this.onRetry,
    required this.onAdd,
    required this.onOpen,
    this.onRandom,
  });

  final SectionState state;
  final String emptyText;
  final VoidCallback onRetry;
  final VoidCallback onAdd;

  final ValueChanged<Film> onOpen;

  /// Lets the app choose; offered from two films.
  final VoidCallback? onRandom;

  static const _folded = 24;
  static const _searchFrom = 2;

  @override
  State<FilmShelf> createState() => _FilmShelfState();
}

class _FilmShelfState extends State<FilmShelf> {
  final _query = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (widget.state) {
      SectionLoading() => const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 24),
          child: ShimmerLoading(LoadingShape.posters),
        ),
      SectionError() => CalmEmpty(
          text: l10n.homeSectionErrorTitle,
          action: l10n.homeSectionErrorRetry,
          onAction: widget.onRetry,
        ),
      SectionContent(:final films) when films.isNotEmpty => _wall(films),
      _ => CalmEmpty(
          text: widget.emptyText,
          action: l10n.homeSectionEmptyAction,
          onAction: widget.onAdd,
        ),
    };
  }

  Widget _wall(List<Film> films) {
    final l10n = context.l10n;
    final searchable = films.length >= FilmShelf._searchFrom;
    final words = searchable ? _query.text.trim().toLowerCase() : '';
    final found = words.isEmpty
        ? films
        : [
            for (final film in films)
              if ((film.title ?? '').toLowerCase().contains(words)) film,
          ];
    final folds = words.isEmpty && !_open && found.length > FilmShelf._folded;
    final shown = folds ? found.take(FilmShelf._folded).toList() : found;
    final random = widget.onRandom;
    // Fingers keep the size they need.
    final small = WindowSizeClass.of(context).hasSideNav;

    final pick = random != null && films.length > 1
        ? CalmPill(
            key: const ValueKey('shelf-random'),
            icon: iosIcon(
                context, CupertinoIcons.shuffle, BootstrapIcons.shuffle),
            text: l10n.homeListRandom,
            tone: CalmPillTone.soft,
            small: small,
            onTap: random,
          )
        : null;
    InputDecoration shape(InputDecoration field) =>
        isGlassLook(context) ? iosSearchShape(field) : field;
    final search = TextField(
      key: const ValueKey('shelf-search'),
      controller: _query,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      cursorColor: HomeLook.accent,
      style: HomeLook.text(small ? 13 : 15, color: HomeLook.ink),
      decoration: shape(authFieldDecoration(
        context,
        hint: l10n.collectionsFind(films.length),
        icon: iosIcon(context, CupertinoIcons.search, BootstrapIcons.search),
      ).copyWith(
        isDense: true,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 12, vertical: small ? 9 : 12),
        hintStyle: small ? HomeLook.text(13, color: HomeLook.muted) : null,
        prefixIcon: small
            ? Icon(BootstrapIcons.search, size: 14, color: HomeLook.muted)
            : null,
        prefixIconConstraints:
            small ? const BoxConstraints(minWidth: 36, minHeight: 32) : null,
      )),
    );

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (searchable || pick != null) ...[
            Wrap(
              spacing: 16,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (pick != null) pick,
                if (searchable)
                  SizedBox(
                    width: constraints.maxWidth >= 680
                        ? (small ? 190 : 260)
                        : constraints.maxWidth,
                    child: search,
                  ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          if (shown.isEmpty)
            CalmEmpty(text: l10n.listSearchEmpty)
          else
            // Smaller than the favourites above them.
            PosterWall(
              small: !isGlassLook(context) || isGlassPhone(context),
              films: [
                for (final film in shown)
                  WallFilm(
                    id: film.imdbId,
                    title: film.title ?? '',
                    posterUrl: film.posterUrl,
                  ),
              ],
              onOpen: (tapped) => widget.onOpen(
                shown.firstWhere((film) => film.imdbId == tapped.id),
              ),
            ),
          if (folds) ...[
            const SizedBox(height: 12),
            Center(
              child: CalmPill(
                key: const ValueKey('shelf-all'),
                text: l10n.filmShowAll(films.length),
                tone: isGlassLook(context)
                    ? CalmPillTone.soft
                    : CalmPillTone.outline,
                onTap: () => setState(() => _open = true),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
