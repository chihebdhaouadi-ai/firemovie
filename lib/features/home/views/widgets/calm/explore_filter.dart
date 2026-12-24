import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/show_spoilers.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/domain/feed_subject.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/suggestion.dart';
import 'calm_controls.dart';
import 'calm_poster.dart';
import 'subject_search.dart';

/// The feed's subject for a suggestion.
FeedSubject subjectOf(Suggestion suggestion) => switch (suggestion) {
      FilmSuggestion(:final film) => FeedSubject.film(film.id),
      PersonSuggestion(:final person) => FeedSubject.person(person.id),
    };

/// Narrows Explore: a film or a person to read about, and whether spoilers
/// show.
class ExploreFilterPanel extends StatelessWidget {
  const ExploreFilterPanel({
    super.key,
    required this.finder,
    required this.onPicked,
  });

  final FindRepository finder;
  final ValueChanged<Suggestion> onPicked;

  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('explore-filter-panel'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: HomeLook.line),
        ),
        // The switch draws on a Material.
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubjectSearch(
                finder: finder,
                hint: context.l10n.exploreFilterHint,
                onPicked: onPicked,
              ),
              const SizedBox(height: 10),
              const _SpoilerSwitch(),
            ],
          ),
        ),
      );
}

class _SpoilerSwitch extends StatelessWidget {
  const _SpoilerSwitch();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: ShowSpoilers.current,
      builder: (context, show, _) => SwitchListTile(
        key: const ValueKey('show-spoilers'),
        value: show,
        onChanged: (show) => unawaited(ShowSpoilers.select(show)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        activeThumbColor: HomeLook.onAccent,
        activeTrackColor: HomeLook.accent,
        inactiveThumbColor: HomeLook.muted,
        inactiveTrackColor: HomeLook.soft,
        title: Text(l10n.spoilersShow,
            style: HomeLook.text(15,
                weight: FontWeight.w600, color: HomeLook.ink)),
        subtitle: Text(l10n.spoilersShowNote,
            style: HomeLook.text(13, color: HomeLook.muted, height: 1.4)),
      ),
    );
  }
}

/// What Explore is narrowed to, with the way back to everything.
class ExploreSubjectChip extends StatelessWidget {
  const ExploreSubjectChip({
    super.key,
    required this.subject,
    required this.onClear,
  });

  final Suggestion subject;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.exploreFilterClear(subject.name);
    return CalmTap(
      key: const ValueKey('explore-subject'),
      onTap: onClear,
      radius: 24,
      label: label,
      tooltip: label,
      builder: (context, hovered) => Container(
        height: 48,
        padding: const EdgeInsetsDirectional.fromSTEB(6, 5, 14, 5),
        decoration: BoxDecoration(
          color: HomeLook.accent.withValues(alpha: hovered ? .24 : .16),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            switch (subject) {
              FilmSuggestion(:final film) => Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: SizedBox(
                    width: 25,
                    child: CalmPoster(
                        title: '', url: film.posterUrl, radius: 4),
                  ),
                ),
              PersonSuggestion(:final person) => PersonPhoto(
                  person: person, width: 38, height: 38, radius: 19),
            },
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                subject.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(15,
                    weight: FontWeight.w600, color: HomeLook.ink),
              ),
            ),
            const SizedBox(width: 10),
            Icon(BootstrapIcons.x_lg, size: 13, color: HomeLook.ink),
          ],
        ),
      ),
    );
  }
}
