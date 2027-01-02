import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/ios_glass.dart';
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
          alignment: isGlassPhone(context) || !isGlassLook(context)
              ? WrapAlignment.start
              : WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, genre) in genres.indexed)
              IosAppear(
                index: index,
                rise: 12,
                child: _chip(context, genre),
              ),
          ],
        ),
      );

  Widget _chip(BuildContext context, BrowseGenre genre) {
    final selected = picked.contains(genre.id);
    return CalmTap(
      onTap: () {
        if (isGlassLook(context)) HapticFeedback.selectionClick();
        onToggle(genre.id);
      },
      radius: 24,
      selected: selected,
      builder: (context, hovered) => AnimatedContainer(
        duration: isGlassLook(context)
            ? motionDuration(context, const Duration(milliseconds: 260))
            : Duration.zero,
        curve: Curves.easeOutCubic,
        padding: isGlassLook(context)
            ? const EdgeInsets.symmetric(horizontal: 18, vertical: 12)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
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
              weight: FontWeight.w500,
              color: selected ? HomeLook.onAccent : HomeLook.ink),
        ),
      ),
    );
  }
}
