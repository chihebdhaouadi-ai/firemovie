import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../calm/calm_controls.dart';
import '../calm/calm_poster.dart';

/// Over the five favourites, close to them, with what can be done right beside
/// the words.
class FavoritesHeading extends StatelessWidget {
  const FavoritesHeading({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
            bottom: isGlassPhone(context)
                ? 12
                : isGlassLook(context)
                    ? 16
                    : 8),
        child: Row(
          // The words stand on the films, however high the button is.
          crossAxisAlignment: isGlassLook(context)
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  context.l10n.homeTop5Title,
                  style: isGlassLook(context)
                      ? HomeLook.text(isGlassPhone(context) ? 19 : 23,
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.25,
                          tracking: -.02)
                      : HomeLook.text(17, height: 1.25, tracking: -.015),
                ),
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: 14),
              trailing,
            ],
          ],
        ),
      );
}

/// The viewer's five favourite films, in no order: side by side where there is
/// room, three and two on phones. Always larger than the posters of the
/// shelves under them, and no larger than they need to be.
class TopFive extends StatelessWidget {
  const TopFive({
    super.key,
    required this.state,
    required this.onRetry,
    this.onAdd,
    this.onRemove,
    required this.onOpen,
  });

  final SectionState state;
  final VoidCallback onRetry;

  /// Called with the place to fill, 1 to 5. Left out for someone else's:
  /// their free places stay blank.
  final ValueChanged<int>? onAdd;
  final ValueChanged<Film> onOpen;

  /// While they are being changed: a cross on each film takes it out.
  final ValueChanged<Film>? onRemove;

  static const _gap = 14.0;

  /// Width of one with room for all five.
  static const _wide = 132.0;

  /// The same beside a side panel in the glass look.
  static const _large = 196.0;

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
            onRemove: onRemove,
          );
    if (isGlassPhone(context)) {
      // One row to swipe, with a third film looking in from the edge.
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              SizedBox(width: _wide, height: _wide * 1.5, child: place(i)),
            ],
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final large =
            isGlassLook(context) && WindowSizeClass.of(context).hasSideNav;
        final gap = large ? 20.0 : _gap;
        final across = width >= 5 * 100 + 4 * gap ? 5 : 3;
        final each = math.min(
            large ? _large : _wide, (width - gap * (across - 1)) / across);
        return Wrap(
          spacing: gap,
          runSpacing: gap,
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
    required this.onRemove,
  });

  final int position;
  final Film? film;
  final bool loading;
  final bool next;
  final VoidCallback onAdd;
  final ValueChanged<Film> onOpen;
  final ValueChanged<Film>? onRemove;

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
    final poster = CalmTap(
      key: ValueKey('top5-$position'),
      onTap: () => onOpen(film),
      radius: _radius,
      label: title,
      tooltip: title,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        radius: _radius,
        child: CalmPoster(title: title, url: film.posterUrl, radius: _radius),
      ),
    );
    final onRemove = this.onRemove;
    if (onRemove == null) return poster;
    final remove = l10n.homeEditListRemove(title);
    return Stack(
      fit: StackFit.expand,
      children: [
        poster,
        PositionedDirectional(
          top: 2,
          end: 2,
          child: CalmTap(
            key: ValueKey('top5-remove-$position'),
            onTap: () => onRemove(film),
            radius: 22,
            label: remove,
            tooltip: remove,
            builder: (context, hovered) => SizedBox.square(
              dimension: 44,
              child: Center(
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(hovered ? 0xFF000000 : 0xD9000000),
                    border: Border.all(color: const Color(0x66FFFFFF)),
                  ),
                  child: const Icon(BootstrapIcons.x_lg,
                      size: 13, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ],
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
