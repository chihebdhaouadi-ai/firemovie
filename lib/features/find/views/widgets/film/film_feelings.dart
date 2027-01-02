import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/widgets/shimmer_loading.dart';
import '../../../../film_reviews/domain/film_reaction.dart';
import '../../../../film_reviews/domain/movie_review_summary.dart';
import '../../../../film_reviews/presentation/widgets/feeling_comb.dart';
import 'film_facts.dart' show FilmPanel;

/// What the film did to people, and to the viewer: tapping a feeling adds
/// theirs.
class FilmFeelings extends StatelessWidget {
  const FilmFeelings({
    super.key,
    required this.summary,
    required this.mine,
    required this.onToggle,
    this.onSayWhy,
  });

  /// As saved on the server.
  final MovieReviewSummary summary;

  /// The viewer's feelings now, saved or not.
  final List<FilmReaction> mine;
  final ValueChanged<FilmReaction> onToggle;

  /// Writes a take. Null when the viewer's stands on the page already.
  final VoidCallback? onSayWhy;

  @override
  Widget build(BuildContext context) => FilmPanel(
        title: context.l10n.filmExperience,
        trailing: FeelingTally(picked: mine.length),
        children: [
          FeelingPicker(
            summary: summary,
            mine: mine,
            onToggle: onToggle,
            onSayWhy: onSayWhy,
          ),
        ],
      );
}

/// [FilmFeelings] on its way: the same box, the same comb, nothing in it.
class FilmFeelingsLoading extends StatelessWidget {
  const FilmFeelingsLoading({super.key});

  @override
  Widget build(BuildContext context) => FilmPanel(
        title: context.l10n.filmExperience,
        children: const [
          SizedBox(height: 44 + 14),
          ShimmerLoading(LoadingShape.feelings),
        ],
      );
}
