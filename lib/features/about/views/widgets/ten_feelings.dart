import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart' show AppFonts;
import '../../../../core/theme/home_look.dart';
import '../../../film_reviews/domain/film_reaction.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../film_reviews/presentation/widgets/feeling_motion.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// The idea of BFilm in one move: a score from 1 to 10 turns over, number by
/// number, into the feelings the app asks for instead: twelve, two more than
/// a score has numbers. Choosing one says
/// its name.
class TenFeelings extends StatefulWidget {
  const TenFeelings({super.key});

  @override
  State<TenFeelings> createState() => _TenFeelingsState();
}

class _TenFeelingsState extends State<TenFeelings>
    with SingleTickerProviderStateMixin {
  /// From the lowest score to the highest, roughly.
  static const _feelings = [
    FilmReaction.bored,
    FilmReaction.disappointed,
    FilmReaction.disturbing,
    FilmReaction.scary,
    FilmReaction.madeThink,
    FilmReaction.madeLaugh,
    FilmReaction.feelGood,
    FilmReaction.thrilling,
    FilmReaction.madeCry,
    FilmReaction.blewMind,
    FilmReaction.loved,
    FilmReaction.masterpiece,
  ];

  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  FilmReaction? _named;

  @override
  void initState() {
    super.initState();
    // Plays on the web too, unless the device asks for less motion.
    calmMotion(HomeLook.open) == Duration.zero
        ? _turn.value = 1
        : _turn.forward();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final named = _named;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final columns = constraints.maxWidth >= 720
                ? 12
                : constraints.maxWidth >= 480
                    ? 6
                    : 4;
            final side =
                (constraints.maxWidth - gap * (columns - 1)) / columns - .01;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (i, feeling) in _feelings.indexed)
                  _cell(context, i, feeling, side),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          named == null ? l10n.ourStoryTenFeelings : reactionLabel(l10n, named),
          key: const ValueKey('ten-feelings-caption'),
          style: HomeLook.text(17,
              weight: FontWeight.w600, color: HomeLook.accent, height: 1.4),
        ),
      ],
    );
  }

  Widget _cell(
      BuildContext context, int index, FilmReaction feeling, double side) {
    final label = reactionLabel(context.l10n, feeling);
    void name() => setState(() => _named = _named == feeling ? null : feeling);
    // Time to read the numbers first, then one after the other.
    final start = .3 + index * .045;
    final turn = CurvedAnimation(
      parent: _turn,
      curve: Interval(start, start + .2, curve: Curves.easeInOut),
    );
    return CalmTap(
      key: ValueKey('feeling-${feeling.name}'),
      onTap: name,
      radius: 14,
      label: label,
      tooltip: label,
      selected: _named == feeling,
      builder: (context, hovered) => AnimatedBuilder(
        animation: turn,
        builder: (context, _) {
          final turned = turn.value >= .5;
          // Both halves of the turn end flat, facing the reader.
          final angle =
              turned ? (turn.value - 1) * math.pi : turn.value * math.pi;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .002)
              ..rotateX(angle),
            child: Container(
              width: side,
              height: side * 1.15,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: HomeLook.soft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  width: 1.5,
                  color: _named == feeling || (hovered && turned)
                      ? HomeLook.accent
                      : HomeLook.accent.withValues(alpha: 0),
                ),
              ),
              child: turned
                  ? FeelingIcon(feeling: feeling, size: side * .52)
                  : Text(
                      // No score goes past ten.
                      index < 10 ? '${index + 1}' : '',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: side * .34,
                        fontWeight: FontWeight.w600,
                        color: HomeLook.muted,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
