import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../calm/calm_controls.dart';
import '../calm/calm_poster.dart';

/// The viewer's five favourite films, in no order. With room they stand side by
/// side; on phones the first is as tall as the other four together.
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

  static const _gap = 8.0;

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
        if (width >= 600) {
          return Row(
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(width: _gap * 1.75),
                Expanded(
                  child: AspectRatio(aspectRatio: 2 / 3, child: place(i)),
                ),
              ],
            ],
          );
        }
        // Every poster keeps its 2:3 shape in this arrangement.
        final first = (width - _gap * 4 / 3) / 2;
        return SizedBox(
          height: first * 1.5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: first, child: place(0)),
              for (final pair in const [(1, 3), (2, 4)]) ...[
                const SizedBox(width: _gap),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: place(pair.$1)),
                      const SizedBox(height: _gap),
                      Expanded(child: place(pair.$2)),
                    ],
                  ),
                ),
              ],
            ],
          ),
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

  static const _radius = 14.0;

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
