import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/domain/film_reaction.dart';
import '../../../../film_reviews/domain/movie_review_summary.dart';
import '../../../../film_reviews/presentation/reaction_labels.dart';
import '../../../../film_reviews/presentation/widgets/feeling_motion.dart';
import '../../../../home/views/widgets/calm/calm_controls.dart';
import 'film_facts.dart' show FilmPanel;

/// What the film did to people: every feeling, always in the same place, with
/// how many had it. Tapping one adds the viewer's own.
class FilmFeelings extends StatefulWidget {
  const FilmFeelings({
    super.key,
    required this.summary,
    required this.mine,
    required this.onToggle,
  });

  /// As saved on the server.
  final MovieReviewSummary summary;

  /// The viewer's feelings now, saved or not.
  final List<FilmReaction> mine;
  final ValueChanged<FilmReaction> onToggle;

  @override
  State<FilmFeelings> createState() => _FilmFeelingsState();
}

class _FilmFeelingsState extends State<FilmFeelings> {
  Map<FilmReaction, int> _serverCounts() => {
        for (final item in widget.summary.allCounts) item.reaction: item.count,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final saved = widget.summary.feelings;
    final mine = widget.mine;
    final server = _serverCounts();
    // The viewer's change counts at once, before the server knows.
    int countOf(FilmReaction feeling) => math.max(
          0,
          (server[feeling] ?? 0) -
              (saved.contains(feeling) ? 1 : 0) +
              (mine.contains(feeling) ? 1 : 0),
        );
    final people = math.max(
      0,
      widget.summary.total - (saved.isEmpty ? 0 : 1) + (mine.isEmpty ? 0 : 1),
    );
    final full = mine.length >= MovieReviewSummary.maxFeelings;

    final quiet = HomeLook.text(15, color: HomeLook.muted, height: 1.4);

    return FilmPanel(
      title: l10n.filmExperience,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                mine.isEmpty
                    ? l10n.filmFeelingsHint
                    : l10n.filmFeelingsCount('${mine.length}'),
                key: const ValueKey('film-felt'),
                style: quiet,
              ),
            ),
            if (people > 0) ...[
              const SizedBox(width: 12),
              Text(l10n.filmFeltBy(people), style: quiet),
            ],
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final across = constraints.maxWidth >= 480 ? 3 : 2;
            return Column(
              children: [
                for (var i = 0;
                    i < FilmReaction.values.length;
                    i += across) ...[
                  if (i > 0) const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (side, feeling) in FilmReaction.values
                            .skip(i)
                            .take(across)
                            .indexed) ...[
                          if (side > 0) const SizedBox(width: 10),
                          Expanded(
                            child: _Feeling(
                              feeling: feeling,
                              count: countOf(feeling),
                              mine: mine.contains(feeling),
                              onTap: full && !mine.contains(feeling)
                                  ? null
                                  : () => widget.onToggle(feeling),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// One feeling: a box with its picture, its name and how many had it. The
/// viewer's own are yellow.
class _Feeling extends StatelessWidget {
  const _Feeling({
    required this.feeling,
    required this.count,
    required this.mine,
    required this.onTap,
  });

  final FilmReaction feeling;
  final int count;
  final bool mine;
  final VoidCallback? onTap;

  static const _radius = 14.0;
  static const _chosen = Color(0xFFF2B72E);
  static const _onChosen = Color(0xFF17181C);

  @override
  Widget build(BuildContext context) {
    final label = reactionLabel(context.l10n, feeling);
    final ink = mine ? _onChosen : HomeLook.ink;
    final small = MediaQuery.sizeOf(context).width < 600;
    final name = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: HomeLook.text(
        small ? 15 : 15,
        weight: FontWeight.w500,
        color: ink,
        height: 1.2,
      ),
    );
    return CalmTap(
      key: ValueKey('feeling-${feeling.name}'),
      onTap: onTap,
      radius: _radius,
      label: count == 0 ? label : '$label, $count',
      selected: mine,
      builder: (context, hovered) => AnimatedOpacity(
        duration: calmMotion(HomeLook.hover),
        opacity: onTap == null ? .5 : 1,
        child: AnimatedContainer(
          duration: calmMotion(HomeLook.hover),
          constraints: const BoxConstraints(minHeight: 52),
          padding:
              EdgeInsets.symmetric(horizontal: small ? 11 : 14, vertical: 8),
          decoration: BoxDecoration(
            color: mine
                ? _chosen
                : hovered
                    ? HomeLook.soft
                    : HomeLook.card,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              width: 1.5,
              color: mine
                  ? _chosen
                  : themed(const Color(0x52FFFFFF), const Color(0xFF22252B)),
            ),
          ),
          child: Row(
            children: [
              FeelingIcon(feeling: feeling, size: small ? 22 : 24),
              SizedBox(width: small ? 8 : 10),
              Expanded(
                // One long word shrinks a little instead of breaking.
                child: label.contains(RegExp(r'[\s-]'))
                    ? name
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: name,
                      ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Text(
                  '$count',
                  style: HomeLook.text(15,
                      weight: FontWeight.w500,
                      color: mine ? _onChosen : HomeLook.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
