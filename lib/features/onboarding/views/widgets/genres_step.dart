import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../browse/domain/browse_option.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import 'step_loader.dart';

/// Genres to pick from; they decide which films come next.
class GenresStep extends StatelessWidget {
  const GenresStep({
    super.key,
    required this.genres,
    required this.picked,
    required this.onToggle,
    required this.onRetry,
  });

  final Future<List<BrowseGenre>> genres;
  final Set<int> picked;
  final ValueChanged<int> onToggle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StepLoader(
        future: genres,
        onRetry: onRetry,
        builder: (context, genres) => Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final genre in genres) _chip(context, genre)],
        ),
      );

  Widget _chip(BuildContext context, BrowseGenre genre) {
    final selected = picked.contains(genre.id);
    return CalmTap(
      onTap: () => onToggle(genre.id),
      radius: 24,
      selected: selected,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          color: selected
              ? HomeLook.accent
              : hovered
                  ? HomeLook.line
                  : HomeLook.soft,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          context.l10n.genreName('g${genre.id}', genre.name),
          style: HomeLook.text(15,
              weight: FontWeight.w600,
              color: selected ? HomeLook.onAccent : HomeLook.ink),
        ),
      ),
    );
  }
}
