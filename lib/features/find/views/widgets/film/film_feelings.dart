import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/domain/film_reaction.dart';
import '../../../../film_reviews/domain/movie_review_summary.dart';
import '../../../../film_reviews/presentation/reaction_labels.dart';
import '../../../../home/views/widgets/calm/calm_controls.dart';

/// What the film did to people: the two strongest feelings as quotes, like
/// the ones printed on a poster, then every feeling with how many had it.
/// Tapping one adds the viewer's own.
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
  /// Strongest first, as it was when the page opened: a feeling must not
  /// jump away while it is being tapped.
  late final List<FilmReaction> _order = () {
    final counts = _serverCounts();
    final order = List.of(FilmReaction.values);
    int rank(FilmReaction feeling) => counts[feeling] ?? 0;
    // Keeps the usual order between equals.
    return [
      for (final (_, feeling) in (order.indexed.toList()
        ..sort((a, b) {
          final byCount = rank(b.$2).compareTo(rank(a.$2));
          return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
        })))
        feeling,
    ];
  }();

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
    final felt = [
      for (final feeling in _order)
        if (countOf(feeling) > 0) feeling,
    ]..sort((a, b) {
        final byCount = countOf(b).compareTo(countOf(a));
        return byCount != 0
            ? byCount
            : _order.indexOf(a).compareTo(_order.indexOf(b));
      });
    final full = mine.length >= MovieReviewSummary.maxFeelings;

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              felt.isEmpty
                  ? l10n.reviewReactionTitle
                  : [
                      for (final feeling in felt.take(2))
                        l10n.reviewQuote(reactionLabel(l10n, feeling)),
                    ].join('\n'),
              key: const ValueKey('film-felt'),
              style: HomeLook.text(
                constraints.maxWidth < 480 ? 32 : 42,
                weight: FontWeight.w700,
                color: HomeLook.ink,
                height: 1.14,
                tracking: -.035,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            [
              if (people > 0) l10n.filmFeltBy(people),
              mine.isEmpty
                  ? l10n.filmFeelingsHint
                  : l10n.filmFeelingsCount('${mine.length}'),
            ].join(' '),
            style: HomeLook.text(15, color: HomeLook.muted, height: 1.4),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < _order.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (side, feeling)
                      in _order.skip(i).take(2).indexed) ...[
                    if (side > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _Feeling(
                        feeling: feeling,
                        count: countOf(feeling),
                        share: people == 0 ? 0 : countOf(feeling) / people,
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
      ),
    );
  }
}

/// One feeling; its colour fills as much of it as people had it.
class _Feeling extends StatelessWidget {
  const _Feeling({
    required this.feeling,
    required this.count,
    required this.share,
    required this.mine,
    required this.onTap,
  });

  final FilmReaction feeling;
  final int count;
  final double share;
  final bool mine;
  final VoidCallback? onTap;

  static const _radius = 12.0;

  @override
  Widget build(BuildContext context) {
    final label = reactionLabel(context.l10n, feeling);
    final (light, deep) = reactionColors(feeling);
    final dark = AppPalette.current.isDark;
    return CalmTap(
      key: ValueKey('feeling-${feeling.name}'),
      onTap: onTap,
      radius: _radius,
      label: count == 0 ? label : '$label, $count',
      selected: mine,
      builder: (context, hovered) => AnimatedOpacity(
        duration: calmMotion(HomeLook.hover),
        opacity: onTap == null ? .5 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              width: 2,
              color: mine
                  ? HomeLook.ink
                  : hovered
                      ? HomeLook.line
                      : HomeLook.line.withValues(alpha: 0),
            ),
          ),
          decoration: BoxDecoration(
            color: HomeLook.soft,
            borderRadius: BorderRadius.circular(_radius),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              Positioned.fill(
                child: AnimatedFractionallySizedBox(
                  duration: calmMotion(HomeLook.open),
                  curve: Curves.easeOut,
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: share.clamp(0, 1),
                  child: ColoredBox(
                    color: deep.withValues(alpha: dark ? .42 : .24),
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    Icon(reactionLook(feeling).$1,
                        size: 18, color: dark ? light : deep),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(
                          14,
                          weight: mine ? FontWeight.w600 : FontWeight.w500,
                          color: HomeLook.ink,
                          height: 1.2,
                        ),
                      ),
                    ),
                    if (mine) ...[
                      const SizedBox(width: 6),
                      Icon(BootstrapIcons.check_lg,
                          size: 15, color: HomeLook.ink),
                    ],
                    if (count > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '$count',
                        style: HomeLook.text(14,
                            weight: FontWeight.w600, color: HomeLook.ink),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
