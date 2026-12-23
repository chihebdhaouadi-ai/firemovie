import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/brand.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../calm/calm_controls.dart';
import '../calm/calm_poster.dart';

/// Every film of one collection as a wall of posters, with what can be done
/// with it above. Long ones can be searched and start folded.
class FilmShelf extends StatefulWidget {
  const FilmShelf({
    super.key,
    required this.state,
    required this.emptyText,
    required this.onRetry,
    required this.onAdd,
    required this.onEdit,
    required this.editLabel,
    required this.onOpen,
    this.onRandom,
  });

  final SectionState state;
  final String emptyText;
  final VoidCallback onRetry;
  final VoidCallback onAdd;
  final VoidCallback onEdit;

  /// Names the collection for screen readers.
  final String editLabel;
  final ValueChanged<Film> onOpen;

  /// Lets the app choose; offered from two films.
  final VoidCallback? onRandom;

  static const _folded = 24;
  static const _searchFrom = 13;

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
          padding: EdgeInsets.symmetric(vertical: 56),
          child: Center(child: BeeLoader()),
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

    final buttons = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        CalmPill(
          key: const ValueKey('shelf-add'),
          icon: BootstrapIcons.plus_lg,
          text: l10n.homeSectionEmptyAction,
          tone: CalmPillTone.soft,
          onTap: widget.onAdd,
        ),
        if (random != null && films.length > 1)
          CalmPill(
            key: const ValueKey('shelf-random'),
            icon: BootstrapIcons.shuffle,
            text: l10n.homeListRandom,
            tone: CalmPillTone.soft,
            onTap: random,
          ),
        CalmPill(
          key: const ValueKey('shelf-edit'),
          text: l10n.collectionsEdit,
          label: widget.editLabel,
          tone: CalmPillTone.soft,
          onTap: widget.onEdit,
        ),
      ],
    );
    final search = TextField(
      key: const ValueKey('shelf-search'),
      controller: _query,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      cursorColor: HomeLook.accent,
      style: HomeLook.text(15, color: HomeLook.ink),
      decoration: authFieldDecoration(
        context,
        hint: l10n.collectionsFind(films.length),
        icon: BootstrapIcons.search,
      ).copyWith(
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!searchable)
            buttons
          else if (constraints.maxWidth >= 680)
            Row(
              children: [
                Expanded(child: buttons),
                const SizedBox(width: 16),
                SizedBox(width: 260, child: search),
              ],
            )
          else ...[
            buttons,
            const SizedBox(height: 10),
            search,
          ],
          const SizedBox(height: 20),
          if (shown.isEmpty)
            CalmEmpty(text: l10n.listSearchEmpty)
          else
            PosterWall(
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
                tone: CalmPillTone.outline,
                onTap: () => setState(() => _open = true),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
