import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../calm/calm_controls.dart';
import '../calm/calm_poster.dart';

/// The viewer's five favourite films, in no order: side by side where there is
/// room, three and two on phones. Always larger than the posters of the
/// shelves under them, and no larger than they need to be.
class TopFive extends StatelessWidget {
  const TopFive({
    super.key,
    required this.state,
    required this.onRetry,
    this.onAdd,
    required this.onOpen,
  });

  final SectionState state;
  final VoidCallback onRetry;

  /// Called with the place to fill, 1 to 5. Left out for someone else's:
  /// their free places stay blank.
  final ValueChanged<int>? onAdd;
  final ValueChanged<Film> onOpen;

  static const _gap = 14.0;

  /// Width of one with room for all five.
  static const _wide = 132.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state is SectionError) {
      return CalmEmpty(
        text: l10n.homeSectionErrorTitle,
        action: l10n.homeSectionErrorRetry,
        onAction: onRetry,
      );
    }
    final films = switch (state) {
      SectionContent(:final films) => films,
      _ => const <Film>[],
    };
    final loading = state is SectionLoading;
    final onAdd = this.onAdd;
    Widget place(int index) => onAdd == null && index >= films.length
        ? const SizedBox.expand()
        : _Place(
            position: index + 1,
            film: films.elementAtOrNull(index),
            loading: loading,
            // One invitation stands out: the next free place.
            next: !loading && index == films.length,
            onAdd: () => onAdd?.call(index + 1),
            onOpen: onOpen,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final across = width >= 5 * 100 + 4 * _gap ? 5 : 3;
        final each = math.min(_wide, (width - _gap * (across - 1)) / across);
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (var i = 0; i < 5; i++)
              // Rounding must not push the last one to a new row.
              SizedBox(width: each - .01, height: each * 1.5, child: place(i)),
          ],
        );
      },
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.position,
    required this.film,
    required this.loading,
    required this.next,
    required this.onAdd,
    required this.onOpen,
  });

  final int position;
  final Film? film;
  final bool loading;
  final bool next;
  final VoidCallback onAdd;
  final ValueChanged<Film> onOpen;

  static const _radius = 12.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final film = this.film;
    if (loading) return _empty(hovered: false);
    if (film == null) {
      return CalmTap(
        key: ValueKey('top5-add-$position'),
        onTap: onAdd,
        radius: _radius,
        label: l10n.homeTop5AddLabel,
        tooltip: l10n.homeTop5AddLabel,
        builder: (context, hovered) => _empty(hovered: hovered),
      );
    }
    final title = film.title ?? '';
    return CalmTap(
      key: ValueKey('top5-$position'),
      onTap: () => onOpen(film),
      radius: _radius,
      label: title,
      tooltip: title,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        child: CalmPoster(title: title, url: film.posterUrl, radius: _radius),
      ),
    );
  }

  Widget _empty({required bool hovered}) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(
            width: 2,
            color: hovered
                ? HomeLook.accent
                : HomeLook.accent.withValues(alpha: 0),
          ),
        ),
        child: loading
            ? null
            : Icon(BootstrapIcons.plus_lg,
                size: 24,
                color: next || hovered
                    ? HomeLook.accent
                    : HomeLook.muted.withValues(alpha: .4)),
      );
}
