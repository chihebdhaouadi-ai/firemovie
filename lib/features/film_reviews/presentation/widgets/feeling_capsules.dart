import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../domain/film_reaction.dart';
import '../reaction_labels.dart';
import 'feeling_comb.dart' show Honey;

/// Feelings as small capsules, a picture and a name each, where the whole
/// comb (`FeelingComb`) is too much: beside the words of a take. The chosen
/// ones are honey here too.
class FeelingCapsules extends StatelessWidget {
  /// Only the ones someone chose.
  const FeelingCapsules({super.key, required this.chosen})
      : onToggle = null,
        _all = false;

  /// All of them, to choose from.
  const FeelingCapsules.choose({
    super.key,
    required this.chosen,
    required this.onToggle,
  }) : _all = true;

  final List<FilmReaction> chosen;
  final ValueChanged<FilmReaction>? onToggle;
  final bool _all;

  @override
  Widget build(BuildContext context) {
    final capsules = [
      for (final feeling in _all ? FilmReaction.values : chosen)
        _Capsule(
          key: ValueKey('feeling-capsule-${feeling.apiValue}'),
          feeling: feeling,
          chosen: chosen.contains(feeling),
          onTap: onToggle == null ? null : () => onToggle!(feeling),
        ),
    ];
    if (!_all) return Wrap(spacing: 8, runSpacing: 8, children: capsules);
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 520) {
        return Wrap(spacing: 8, runSpacing: 8, children: capsules);
      }
      // A phone keeps its height for the words and the keyboard: two rows to
      // swipe.
      final half = (capsules.length / 2).ceil();
      return _Swipe(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(spacing: 8, children: capsules.sublist(0, half)),
            Row(spacing: 8, children: capsules.sublist(half)),
          ],
        ),
      );
    });
  }
}

/// What is wider than its place, to swipe. It fades at each side that has more.
class _Swipe extends StatefulWidget {
  const _Swipe({required this.child});

  final Widget child;

  @override
  State<_Swipe> createState() => _SwipeState();
}

class _SwipeState extends State<_Swipe> {
  final _scroll = ScrollController();

  static const _fade = 32.0;

  /// Around it, for the keyboard's ring on a capsule and one that pops.
  static const _room = 3.0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// What is left of it at the very edge, with [more] past it.
  Color _edge(double more) =>
      Colors.white.withValues(alpha: 1 - (more / _fade).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return Transform.translate(
      // The first one stands under the words over it all the same.
      offset: Offset(direction == TextDirection.ltr ? -_room : _room, 0),
      child: ListenableBuilder(
        listenable: _scroll,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.dstIn,
          // Painted once it is laid out, so how far it goes is known.
          shaderCallback: (rect) => LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [
              _edge(_scroll.position.extentBefore),
              Colors.white,
              Colors.white,
              _edge(_scroll.position.extentAfter),
            ],
            stops: [0, _fade / rect.width, 1 - _fade / rect.width, 1],
          ).createShader(rect, textDirection: direction),
          child: child,
        ),
        // A mouse can pull it too, in a narrow window on a computer.
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
            scrollbars: false,
          ),
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(_room),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule({
    super.key,
    required this.feeling,
    required this.chosen,
    required this.onTap,
  });

  final FilmReaction feeling;
  final bool chosen;
  final VoidCallback? onTap;

  Widget _look(BuildContext context, bool hovered) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 13, 6),
        decoration: BoxDecoration(
          color: chosen
              ? null
              : hovered
                  ? HomeLook.fillHover
                  : HomeLook.fill,
          gradient: chosen
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: Honey.full)
              : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            reactionIcon(feeling, size: 20),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                reactionLabel(context.l10n, feeling),
                style: HomeLook.text(14,
                    weight: FontWeight.w500,
                    color: chosen ? Honey.ink : HomeLook.ink,
                    height: 1.25),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => onTap == null
      ? _look(context, false)
      : IosPop(
          on: chosen,
          child: CalmTap(
            onTap: onTap,
            radius: 18,
            selected: chosen,
            builder: _look,
          ),
        );
}
