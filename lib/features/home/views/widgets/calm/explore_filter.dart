import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/show_spoilers.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/domain/feed_subject.dart';
import '../../../../find/data/explore_choice.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/suggestion.dart';
import 'calm_controls.dart';
import 'calm_poster.dart';
import 'subject_search.dart';

/// What Explore is narrowed to. A film stands alone; someone, a country and a
/// production company can be combined.
class ExploreFilter {
  const ExploreFilter({this.subject, this.country, this.company});

  final Suggestion? subject;
  final ExploreChoice? country;
  final ExploreChoice? company;

  bool get isEmpty => subject == null && country == null && company == null;

  /// For the feeds; null keeps everything.
  FeedSubject? get feedSubject => switch (subject) {
        FilmSuggestion(:final film) => FeedSubject.film(film.id),
        final subject => isEmpty
            ? null
            : FeedSubject(
                personId: switch (subject) {
                  PersonSuggestion(:final person) => person.id,
                  _ => null,
                },
                country: country?.id,
                companyId: company?.id,
              ),
      };

  ExploreFilter withSubject(Suggestion? subject) => subject is FilmSuggestion
      ? ExploreFilter(subject: subject)
      : ExploreFilter(subject: subject, country: country, company: company);

  ExploreFilter withCountry(ExploreChoice? country) =>
      ExploreFilter(subject: _person, country: country, company: company);

  ExploreFilter withCompany(ExploreChoice? company) =>
      ExploreFilter(subject: _person, country: country, company: company);

  Suggestion? get _person => subject is PersonSuggestion ? subject : null;
}

/// Narrows Explore: one field that finds a film, a person, a country or a
/// production company, the most talked about of the last two to tap, and
/// whether spoilers show.
class ExploreFilterPanel extends StatelessWidget {
  const ExploreFilterPanel({
    super.key,
    required this.finder,
    required this.choices,
    required this.filter,
    required this.onChanged,
    required this.onFound,
  });

  final FindRepository finder;

  /// Null until they arrive, and when they cannot be loaded.
  final ExploreChoices? choices;
  final ExploreFilter filter;

  /// A country or company was tapped; the panel stays for more.
  final ValueChanged<ExploreFilter> onChanged;

  /// Something typed for was picked.
  final ValueChanged<ExploreFilter> onFound;

  /// The countries and companies that go with what is typed: names that start
  /// with it, or have a word that does.
  List<SubjectExtra> _matching(BuildContext context, String query) {
    final l10n = context.l10n;
    bool fits(ExploreChoice choice) {
      final name = choice.name.toLowerCase();
      return name.startsWith(query) || name.contains(' $query');
    }

    final choices = this.choices ?? const ExploreChoices();
    return [
      for (final country in choices.countries.where(fits).take(2))
        SubjectExtra(
          id: country.id,
          name: country.name,
          detail:
              '${l10n.exploreFilterCountry}, ${l10n.exploreFilterPosts(country.posts)}',
          icon: BootstrapIcons.globe2,
          onPicked: () => onFound(filter.withCountry(country)),
        ),
      for (final company in choices.companies.where(fits).take(3))
        SubjectExtra(
          id: company.id,
          name: company.name,
          detail:
              '${l10n.exploreFilterCompany}, ${l10n.exploreFilterPosts(company.posts)}',
          icon: BootstrapIcons.camera_reels,
          onPicked: () => onFound(filter.withCompany(company)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = this.choices;
    return Container(
      key: const ValueKey('explore-filter-panel'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      // Rows that are swiped end at the panel's edge.
      clipBehavior: Clip.antiAlias,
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
              hint: l10n.exploreFilterHint,
              onPicked: (found) => onFound(filter.withSubject(found)),
              extras: (query) => _matching(context, query),
            ),
            if (choices != null && choices.countries.isNotEmpty)
              _Choices(
                key: const ValueKey('explore-countries'),
                title: l10n.exploreFilterCountry,
                choices: choices.countries,
                selected: filter.country,
                onSelected: (country) => onChanged(filter.withCountry(country)),
              ),
            if (choices != null && choices.companies.isNotEmpty)
              _Choices(
                key: const ValueKey('explore-companies'),
                title: l10n.exploreFilterCompany,
                choices: choices.companies,
                selected: filter.company,
                onSelected: (company) => onChanged(filter.withCompany(company)),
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

/// The first few of a kind to tap, and the way to all of them.
class _Choices extends StatefulWidget {
  const _Choices({
    super.key,
    required this.title,
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<ExploreChoice> choices;
  final ExploreChoice? selected;

  /// Null when the selected one is tapped again.
  final ValueChanged<ExploreChoice?> onSelected;

  @override
  State<_Choices> createState() => _ChoicesState();
}

class _ChoicesState extends State<_Choices> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = widget.choices;
    // Phones keep one row to swipe, so the posts are not pushed far down.
    final phone = MediaQuery.sizeOf(context).width < 600;
    final few = phone ? 10 : 7;
    final first = choices.take(few).toList();
    final selected = widget.selected;
    final pills = [
      for (final choice in [
        // What is chosen is always there to undo.
        if (!_all &&
            selected != null &&
            first.every((choice) => choice.id != selected.id))
          selected,
        ...(_all ? choices : first),
      ])
        _ChoicePill(
          choice: choice,
          selected: choice.id == selected?.id,
          onTap: () =>
              widget.onSelected(choice.id == selected?.id ? null : choice),
        ),
    ];
    final wrapped = Wrap(spacing: 8, runSpacing: 8, children: pills);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(widget.title,
                      style: HomeLook.text(14,
                          weight: FontWeight.w600, color: HomeLook.ink)),
                ),
              ),
              if (choices.length > few)
                CalmTap(
                  key: ValueKey('${(widget.key! as ValueKey).value}-all'),
                  onTap: () => setState(() => _all = !_all),
                  radius: 10,
                  builder: (context, hovered) => Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      _all
                          ? l10n.exploreFilterFewer
                          : l10n.exploreFilterAllChoices(choices.length),
                      style: HomeLook.text(14,
                          weight: FontWeight.w500,
                          color: hovered ? HomeLook.ink : HomeLook.muted),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (_all)
            ConstrainedBox(
              // The posts stay in reach under a long list.
              constraints: const BoxConstraints(maxHeight: 260),
              child: SingleChildScrollView(primary: false, child: wrapped),
            )
          else if (phone)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // Runs to the panel's edges.
              clipBehavior: Clip.none,
              child: Row(spacing: 8, children: pills),
            )
          else
            wrapped,
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final ExploreChoice choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: ValueKey('explore-choice-${choice.id}'),
        onTap: onTap,
        radius: 19,
        selected: selected,
        label:
            '${choice.name}, ${context.l10n.exploreFilterPosts(choice.posts)}',
        builder: (context, hovered) => Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? HomeLook.accent
                : hovered
                    ? HomeLook.soft
                    : null,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
                color: selected ? HomeLook.accent : HomeLook.line, width: 1),
          ),
          child: Text.rich(
            TextSpan(
              text: choice.name,
              children: [
                TextSpan(
                  text: '  ${choice.posts}',
                  style: HomeLook.text(13,
                      color: selected ? HomeLook.onAccent : HomeLook.muted),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(14,
                weight: FontWeight.w500,
                color: selected ? HomeLook.onAccent : HomeLook.ink),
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

/// What Explore is narrowed to, each part with the way back.
class ExploreFilterChips extends StatelessWidget {
  const ExploreFilterChips({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final ExploreFilter filter;
  final ValueChanged<ExploreFilter> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (filter.subject case final subject?)
            _Chip(
              key: const ValueKey('explore-subject'),
              name: subject.name,
              picture: switch (subject) {
                FilmSuggestion(:final film) => Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: SizedBox(
                      width: 25,
                      child:
                          CalmPoster(title: '', url: film.posterUrl, radius: 4),
                    ),
                  ),
                PersonSuggestion(:final person) => PersonPhoto(
                    person: person, width: 38, height: 38, radius: 19),
              },
              onClear: () => onChanged(filter.withSubject(null)),
            ),
          if (filter.country case final country?)
            _Chip(
              key: const ValueKey('explore-country'),
              name: country.name,
              picture: const _ChipIcon(BootstrapIcons.globe2),
              onClear: () => onChanged(filter.withCountry(null)),
            ),
          if (filter.company case final company?)
            _Chip(
              key: const ValueKey('explore-company'),
              name: company.name,
              picture: const _ChipIcon(BootstrapIcons.camera_reels),
              onClear: () => onChanged(filter.withCompany(null)),
            ),
        ],
      );
}

class _ChipIcon extends StatelessWidget {
  const _ChipIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Icon(icon, size: 18, color: HomeLook.accent),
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
