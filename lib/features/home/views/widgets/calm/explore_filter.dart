import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/show_spoilers.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/domain/feed_subject.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/recent_suggestions_store.dart';
import '../../../../find/data/suggestion.dart';
import 'calm_controls.dart';
import 'calm_poster.dart';
import 'subject_search.dart';

/// What Explore is narrowed to, for the feeds; null keeps everything.
FeedSubject? feedSubjectOf(Suggestion? subject) => switch (subject) {
      FilmSuggestion(:final film) => FeedSubject.film(film.id),
      PersonSuggestion(:final person) => FeedSubject.person(person.id),
      null => null,
    };

/// Narrows Explore: one field that finds a film or a person, names to tap
/// before anything is typed (searched lately, then the most talked about),
/// and whether spoilers show.
class ExploreFilterPanel extends StatefulWidget {
  const ExploreFilterPanel({
    super.key,
    required this.finder,
    required this.onFound,
  });

  final FindRepository finder;

  /// A name was tapped or something typed for was picked.
  final ValueChanged<Suggestion> onFound;

  @override
  State<ExploreFilterPanel> createState() => _ExploreFilterPanelState();
}

class _ExploreFilterPanelState extends State<ExploreFilterPanel> {
  final _store = RecentSuggestionsStore();
  List<Suggestion> _recent = const [];
  List<Suggestion> _popular = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadRecent());
    unawaited(_loadPopular());
  }

  Future<void> _loadRecent() async {
    final recent = await _store.load();
    if (mounted) setState(() => _recent = recent);
  }

  Future<void> _loadPopular() async {
    try {
      final popular = await widget.finder.fetchPopularNames();
      if (mounted) setState(() => _popular = popular);
    } catch (_) {
      // The field still finds everything.
    }
  }

  void _pick(Suggestion found) {
    unawaited(_store.add(found));
    widget.onFound(found);
  }

  void _clear() {
    setState(() => _recent = const []);
    unawaited(_store.clear());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final known = {for (final row in _recent) row.id};
    final popular = [
      for (final row in _popular)
        if (!known.contains(row.id)) row,
    ];
    return Container(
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
              finder: widget.finder,
              hint: l10n.exploreFilterHint,
              onPicked: _pick,
              idle: _recent.isEmpty && popular.isEmpty
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_recent.isNotEmpty)
                          _Names(
                            key: const ValueKey('explore-recent'),
                            title: l10n.searchRecent,
                            names: _recent,
                            onPicked: _pick,
                            onClear: _clear,
                          ),
                        if (popular.isNotEmpty)
                          _Names(
                            key: const ValueKey('explore-popular'),
                            title: l10n.exploreFilterPopular,
                            names: popular,
                            onPicked: _pick,
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: HomeLook.line),
            const SizedBox(height: 6),
            const _SpoilerSwitch(),
          ],
        ),
      ),
    );
  }
}

/// Names to tap under the empty field.
class _Names extends StatelessWidget {
  const _Names({
    super.key,
    required this.title,
    required this.names,
    required this.onPicked,
    this.onClear,
  });

  final String title;
  final List<Suggestion> names;
  final ValueChanged<Suggestion> onPicked;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title,
                      style: HomeLook.text(13,
                          weight: FontWeight.w500, color: HomeLook.muted)),
                ),
              ),
              if (onClear case final onClear?)
                CalmTap(
                  key: const ValueKey('explore-recent-clear'),
                  onTap: onClear,
                  radius: 8,
                  builder: (context, hovered) => Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Text(l10n.searchClearRecent,
                        style: HomeLook.text(13,
                            color: hovered ? HomeLook.ink : HomeLook.muted)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in names)
                CalmTap(
                  key: ValueKey('explore-name-${name.id}'),
                  onTap: () => onPicked(name),
                  radius: 20,
                  builder: (context, hovered) => Container(
                    height: 40,
                    padding: const EdgeInsetsDirectional.fromSTEB(5, 4, 14, 4),
                    decoration: BoxDecoration(
                      color: hovered ? HomeLook.soft : null,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: HomeLook.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _NamePicture(name, size: 30),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            name.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeLook.text(13,
                                weight: FontWeight.w500, color: HomeLook.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A person's round photo, or a film's cover standing in the same place.
class _NamePicture extends StatelessWidget {
  const _NamePicture(this.name, {required this.size});

  final Suggestion name;
  final double size;

  @override
  Widget build(BuildContext context) => switch (name) {
        FilmSuggestion(:final film) => SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SizedBox(
                width: size * 2 / 3,
                child: CalmPoster(title: '', url: film.posterUrl, radius: 4),
              ),
            ),
          ),
        PersonSuggestion(:final person) => PersonPhoto(
            person: person, width: size, height: size, radius: size / 2),
      };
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
                weight: FontWeight.w500, color: HomeLook.ink)),
        subtitle: Text(l10n.spoilersShowNote,
            style: HomeLook.text(13, color: HomeLook.muted, height: 1.4)),
      ),
    );
  }
}

/// What Explore is narrowed to, with the way back.
class ExploreFilterChip extends StatelessWidget {
  const ExploreFilterChip({
    super.key,
    required this.subject,
    required this.onClear,
  });

  final Suggestion subject;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => _Chip(
        key: const ValueKey('explore-subject'),
        name: subject.name,
        picture: _NamePicture(subject, size: 38),
        onClear: onClear,
      );
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.name,
    required this.picture,
    required this.onClear,
  });

  final String name;
  final Widget picture;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.exploreFilterClear(name);
    return CalmTap(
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
            picture,
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.ink),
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
