import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../../core/ios_motion.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart';
import '../film_tile.dart';
import 'calm_controls.dart';
import 'subject_search.dart' show PersonPhoto;

/// The cover of a film, or the portrait of a person, as high as one.
class SubjectCover extends StatelessWidget {
  const SubjectCover({
    super.key,
    required this.subject,
    required this.width,
    this.radius = 14,
  });

  final Suggestion subject;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) => switch (subject) {
        FilmSuggestion(:final film) => FilmPoster(
            film: Film(
                imdbId: film.id, title: film.title, posterUrl: film.posterUrl),
            width: width,
            height: width * 1.5,
            radius: radius,
          ),
        PersonSuggestion(:final person) => PersonPhoto(
            person: person,
            width: width,
            height: width * 1.5,
            radius: radius,
          ),
      };
}

/// Where the cover of what a topic is about will be: an empty place that asks
/// for it, then the cover itself. A tap chooses, or chooses again.
class CoverSlot extends StatelessWidget {
  const CoverSlot({
    super.key,
    required this.subject,
    required this.width,
    required this.onChoose,
    required this.onRemove,
    this.filmsOnly = false,
    this.optional = false,
  });

  final Suggestion? subject;
  final double width;

  /// Null while nothing can be changed.
  final VoidCallback? onChoose;
  final VoidCallback? onRemove;
  final bool filmsOnly;

  /// The topic can do without.
  final bool optional;

  static const _radius = 14.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = this.subject;
    return SizedBox(
      width: width,
      height: width * 1.5,
      child: IosPop(
        on: subject?.id,
        from: .82,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CalmTap(
              key: const ValueKey('calm-composer-cover'),
              onTap: onChoose,
              radius: _radius,
              label: subject == null
                  ? (filmsOnly ? l10n.composerSceneFilm : l10n.composerCover)
                  : '${subject.name}, ${l10n.composerRemoveSubject}',
              builder: (context, hovered) => CalmLift(
                lifted: hovered,
                radius: _radius,
                by: 1.03,
                child: subject == null
                    ? _empty(context, hovered)
                    : SubjectCover(
                        subject: subject, width: width, radius: _radius),
              ),
            ),
            if (subject != null)
              PositionedDirectional(
                top: -6,
                end: -6,
                child: _TakeOut(onTap: onRemove),
              ),
          ],
        ),
      ),
    );
  }

  Widget _empty(BuildContext context, bool hovered) {
    final l10n = context.l10n;
    return AnimatedContainer(
      duration: calmMotion(HomeLook.hover),
      width: width,
      height: width * 1.5,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: hovered ? HomeLook.fillHover : HomeLook.fill,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: HomeLook.line),
      ),
      alignment: Alignment.center,
      // Large letters get smaller here, the cover keeps its shape.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: width - 18,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: HomeLook.accent.withValues(alpha: .18),
                ),
                child:
                    Icon(CupertinoIcons.plus, size: 18, color: HomeLook.accent),
              ),
              const SizedBox(height: 10),
              Text(
                filmsOnly ? l10n.createStepFilm : l10n.composerCover,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(13,
                    weight: FontWeight.w500, color: HomeLook.ink, height: 1.3),
              ),
              if (optional) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.composerOptional,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(12, color: HomeLook.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Takes the cover out again: a small round button over its corner.
class _TakeOut extends StatelessWidget {
  const _TakeOut({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: const ValueKey('calm-composer-remove-subject'),
        onTap: onTap,
        radius: 20,
        label: context.l10n.composerRemoveCover,
        tooltip: context.l10n.composerRemoveCover,
        builder: (context, hovered) => SizedBox.square(
          dimension: 40,
          child: Center(child: CloseMark(hovered: hovered)),
        ),
      );
}

/// A cross in a dark circle, to be seen on any picture.
class CloseMark extends StatelessWidget {
  const CloseMark({super.key, this.hovered = false, this.size = 26});

  final bool hovered;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(hovered ? 0xE6000000 : 0xB3000000),
          border: Border.all(color: const Color(0x33FFFFFF)),
        ),
        child: Icon(CupertinoIcons.xmark,
            size: size * .46, color: const Color(0xFFF2F0EB)),
      );
}
