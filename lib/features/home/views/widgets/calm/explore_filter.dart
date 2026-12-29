import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/show_spoilers.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/domain/feed_subject.dart';
import '../../../../find/data/explore_choice.dart';
import '../../../../find/data/find_repository.dart';
import '../../../../find/data/suggestion.dart';
import 'calm_controls.dart';
import 'calm_poster.dart';
import 'subject_search.dart';

/// What Explore is narrowed to. A film stands alone; someone, a streaming
/// service and a production company can be combined.
class ExploreFilter {
  const ExploreFilter({this.subject, this.service, this.company});

  final Suggestion? subject;
  final ExploreChoice? service;
  final ExploreChoice? company;

  bool get isEmpty => count == 0;

  /// How many things it is narrowed by.
  int get count => [subject, service, company].nonNulls.length;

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
                serviceId: service?.id,
                companyId: company?.id,
              ),
      };

  ExploreFilter withSubject(Suggestion? subject) => subject is FilmSuggestion
      ? ExploreFilter(subject: subject)
      : ExploreFilter(subject: subject, service: service, company: company);

  ExploreFilter withService(ExploreChoice? service) =>
      ExploreFilter(subject: _person, service: service, company: company);

  ExploreFilter withCompany(ExploreChoice? company) =>
      ExploreFilter(subject: _person, service: service, company: company);

  Suggestion? get _person => subject is PersonSuggestion ? subject : null;
}

/// Narrows Explore: one field that finds a film, a person, a streaming
/// service or a production company, a chooser for each of the last two, and whether
/// spoilers show. Small while closed, so the posts it changes stay in view.
class ExploreFilterPanel extends StatefulWidget {
  const ExploreFilterPanel({
    super.key,
    required this.finder,
    required this.choices,
    required this.filter,
    required this.onChanged,
    required this.onFound,
    required this.onDone,
  });

  final FindRepository finder;

  /// Null until they arrive, and when they cannot be loaded.
  final ExploreChoices? choices;
  final ExploreFilter filter;

  /// A service or company was tapped; the panel stays for more.
  final ValueChanged<ExploreFilter> onChanged;

  /// Something typed for was picked.
  final ValueChanged<ExploreFilter> onFound;

  /// Closes the panel.
  final VoidCallback onDone;

  @override
  State<ExploreFilterPanel> createState() => _ExploreFilterPanelState();
}

/// The lists that open under the choosers, one at a time.
enum _List { services, companies }

class _ExploreFilterPanelState extends State<ExploreFilterPanel> {
  _List? _open;

  ExploreFilter get filter => widget.filter;

  void _toggle(_List list) =>
      setState(() => _open = _open == list ? null : list);

  /// Choosing says enough: the list closes, the panel stays for more.
  void _choose(ExploreFilter filter) {
    setState(() => _open = null);
    widget.onChanged(filter);
  }

  /// The services and companies that go with what is typed: names that start
  /// with it, or have a word that does.
  List<SubjectExtra> _matching(BuildContext context, String query) {
    final l10n = context.l10n;
    bool fits(ExploreChoice choice) {
      final name = choice.name.toLowerCase();
      return name.startsWith(query) || name.contains(' $query');
    }

    final choices = widget.choices ?? const ExploreChoices();
    return [
      for (final service in choices.services.where(fits).take(2))
        SubjectExtra(
          id: service.id,
          name: service.name,
          detail:
              '${l10n.exploreFilterService}, ${l10n.exploreFilterPosts(service.posts)}',
          icon: BootstrapIcons.play_btn,
          onPicked: () => widget.onFound(filter.withService(service)),
        ),
      for (final company in choices.companies.where(fits).take(3))
        SubjectExtra(
          id: company.id,
          name: company.name,
          detail:
              '${l10n.exploreFilterCompany}, ${l10n.exploreFilterPosts(company.posts)}',
          icon: BootstrapIcons.camera_reels,
          onPicked: () => widget.onFound(filter.withCompany(company)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = widget.choices;
    final services = choices?.services ?? const <ExploreChoice>[];
    final companies = choices?.companies ?? const <ExploreChoice>[];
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
              finder: widget.finder,
              hint: l10n.exploreFilterHint,
              onPicked: (found) => widget.onFound(filter.withSubject(found)),
              extras: (query) => _matching(context, query),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Chooser(
                    key: const ValueKey('explore-services'),
                    title: l10n.exploreFilterService,
                    icon: const Icon(BootstrapIcons.play_btn),
                    selected: filter.service,
                    logos: true,
                    open: _open == _List.services,
                    onTap:
                        services.isEmpty ? null : () => _toggle(_List.services),
                    onClear: () => _choose(filter.withService(null)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Chooser(
                    key: const ValueKey('explore-companies'),
                    title: l10n.exploreFilterCompany,
                    icon: const Icon(BootstrapIcons.camera_reels),
                    selected: filter.company,
                    open: _open == _List.companies,
                    onTap: companies.isEmpty
                        ? null
                        : () => _toggle(_List.companies),
                    onClear: () => _choose(filter.withCompany(null)),
                  ),
                ),
              ],
            ),
            if (_open case final list?)
              CalmReveal(
                key: ValueKey(list),
                child: switch (list) {
                  _List.services => _ChoiceList(
                      choices: services,
                      hint: l10n.exploreFilterFindService,
                      selected: filter.service,
                      logos: true,
                      onSelected: (it) => _choose(filter.withService(it)),
                      onClose: () => _toggle(list),
                    ),
                  _List.companies => _ChoiceList(
                      choices: companies,
                      hint: l10n.exploreFilterFindCompany,
                      selected: filter.company,
                      onSelected: (it) => _choose(filter.withCompany(it)),
                      onClose: () => _toggle(list),
                    ),
                },
              ),
            const SizedBox(height: 6),
            const _SpoilerSwitch(),
            if (!filter.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Row(
                  children: [
                    CalmPill(
                      key: const ValueKey('explore-filter-clear'),
                      text: l10n.exploreFilterClearAll,
                      height: 40,
                      onTap: () => _choose(const ExploreFilter()),
                    ),
                    const Spacer(),
                    CalmPill(
                      key: const ValueKey('explore-filter-done'),
                      text: l10n.exploreFilterDone,
                      tone: CalmPillTone.accent,
                      height: 40,
                      onTap: widget.onDone,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A streaming service's logo, or its first letter without one.
class _Logo extends StatelessWidget {
  const _Logo(this.service);

  final ExploreChoice service;

  @override
  Widget build(BuildContext context) {
    final initial = ColoredBox(
      color: HomeLook.soft,
      child: Center(
        child: Text(
          service.name.characters.first.toUpperCase(),
          style:
              HomeLook.text(13, weight: FontWeight.w500, color: HomeLook.ink),
        ),
      ),
    );
    final url = service.logoUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox.square(
        dimension: 24,
        child: url == null
            ? initial
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: 72,
                placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                errorWidget: (_, __, ___) => initial,
              ),
      ),
    );
  }
}

/// What is chosen of a kind, and the way to its list.
class _Chooser extends StatelessWidget {
  const _Chooser({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.open,
    required this.onTap,
    required this.onClear,
    this.logos = false,
  });

  final String title;
  final Widget icon;
  final ExploreChoice? selected;
  final bool open;
  final bool logos;

  /// Null until the choices arrive.
  final VoidCallback? onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = this.selected;
    final id = (key! as ValueKey<String>).value;
    // Two side by side on a phone: the name gets every point there is.
    final tight = selected != null && MediaQuery.sizeOf(context).width < 600;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: selected == null ? null : HomeLook.accent.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: open || selected != null ? HomeLook.accent : HomeLook.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              expanded: open,
              child: CalmTap(
                key: ValueKey('$id-open'),
                onTap: onTap,
                radius: 14,
                label: '$title, ${selected?.name ?? l10n.exploreFilterAny}',
                builder: (context, hovered) => Opacity(
                  opacity: onTap == null ? .5 : 1,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                        tight ? 10 : 14, 8, selected == null ? 14 : 2, 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Center(
                            child: selected != null && logos
                                ? _Logo(selected)
                                : IconTheme(
                                    data: IconThemeData(
                                      size: 17,
                                      color: selected == null
                                          ? HomeLook.muted
                                          : HomeLook.accent,
                                    ),
                                    child: icon,
                                  ),
                          ),
                        ),
                        SizedBox(width: tight ? 7 : 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: HomeLook.text(13,
                                    color: HomeLook.muted, height: 1.3),
                              ),
                              Text(
                                selected?.name ?? l10n.exploreFilterAny,
                                // Phones have little room beside the logo.
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: HomeLook.text(15,
                                    weight: FontWeight.w500,
                                    color: HomeLook.ink,
                                    height: 1.3),
                              ),
                            ],
                          ),
                        ),
                        if (selected == null) ...[
                          const SizedBox(width: 6),
                          AnimatedRotation(
                            duration: calmMotion(HomeLook.open),
                            turns: open ? .5 : 0,
                            child: Icon(BootstrapIcons.chevron_down,
                                size: 14,
                                color: hovered ? HomeLook.ink : HomeLook.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (selected != null)
            CalmTap(
              key: ValueKey('$id-clear'),
              onTap: onClear,
              radius: 14,
              label: l10n.exploreFilterClear(selected.name),
              tooltip: l10n.exploreFilterClear(selected.name),
              builder: (context, hovered) => SizedBox(
                width: tight ? 34 : 44,
                height: 54,
                child: Icon(BootstrapIcons.x_lg,
                    size: 13, color: hovered ? HomeLook.ink : HomeLook.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Every choice of a kind, the most talked about first, with a field that
/// narrows the list while typing.
class _ChoiceList extends StatefulWidget {
  const _ChoiceList({
    required this.choices,
    required this.hint,
    required this.selected,
    required this.onSelected,
    required this.onClose,
    this.logos = false,
  });

  final List<ExploreChoice> choices;
  final String hint;
  final ExploreChoice? selected;
  final bool logos;

  /// Null when the chosen one is tapped again.
  final ValueChanged<ExploreChoice?> onSelected;
  final VoidCallback onClose;

  @override
  State<_ChoiceList> createState() => _ChoiceListState();
}

class _ChoiceListState extends State<_ChoiceList> {
  String _query = '';

  List<ExploreChoice> get _shown {
    final query = SuggestionSearch.normal(_query);
    if (query.isEmpty) return widget.choices;
    // Names that start with the words come before ones that only hold them.
    final starts = <ExploreChoice>[], holds = <ExploreChoice>[];
    for (final choice in widget.choices) {
      final name = choice.name.toLowerCase();
      if (name.startsWith(query)) {
        starts.add(choice);
      } else if (name.contains(query)) {
        holds.add(choice);
      }
    }
    return [...starts, ...holds];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = _shown;
    Widget row(ExploreChoice choice) => _ChoiceRow(
          choice: choice,
          logo: widget.logos,
          selected: choice.id == widget.selected?.id,
          onTap: () => widget
              .onSelected(choice.id == widget.selected?.id ? null : choice),
        );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: Container(
        key: const ValueKey('explore-choices'),
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: HomeLook.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HomeLook.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.choices.length > 8) ...[
              TextField(
                key: const ValueKey('explore-choices-find'),
                // Phones would cover the list with their keyboard.
                autofocus: WindowSizeClass.of(context).hasSideNav,
                autocorrect: false,
                enableSuggestions: false,
                cursorColor: HomeLook.accent,
                textInputAction: TextInputAction.done,
                style: HomeLook.text(15, color: HomeLook.ink),
                onChanged: (words) => setState(() => _query = words),
                onSubmitted: (_) {
                  if (_query.trim().isNotEmpty && shown.isNotEmpty) {
                    widget.onSelected(shown.first);
                  }
                },
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: HomeLook.text(15, color: HomeLook.muted),
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  prefixIcon: Icon(BootstrapIcons.search,
                      size: 15, color: HomeLook.muted),
                ),
              ),
              Divider(height: 1, color: HomeLook.line),
            ],
            if (shown.isEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                child: Text(l10n.exploreFilterNothing(_query.trim()),
                    style: HomeLook.text(15, color: HomeLook.muted)),
              )
            else
              ConstrainedBox(
                // The posts stay in reach under a long list.
                constraints: const BoxConstraints(maxHeight: 244),
                child: LayoutBuilder(builder: (context, box) {
                  final across = box.maxWidth >= 520 ? 2 : 1;
                  return ListView.builder(
                    primary: false,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(6),
                    itemCount: (shown.length / across).ceil(),
                    itemBuilder: (context, i) => Row(
                      children: [
                        for (var k = i * across; k < (i + 1) * across; k++)
                          Expanded(
                            child: k < shown.length
                                ? row(shown[k])
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.choice,
    required this.logo,
    required this.selected,
    required this.onTap,
  });

  final ExploreChoice choice;
  final bool logo;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: ValueKey('explore-choice-${choice.id}'),
        onTap: onTap,
        radius: 10,
        selected: selected,
        label:
            '${choice.name}, ${context.l10n.exploreFilterPosts(choice.posts)}',
        builder: (context, hovered) => Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? HomeLook.accent.withValues(alpha: .16)
                : hovered
                    ? HomeLook.soft
                    : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              if (logo) ...[
                SizedBox(width: 26, child: Center(child: _Logo(choice))),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  choice.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(15,
                      weight: selected ? FontWeight.w500 : FontWeight.w500,
                      color: HomeLook.ink),
                ),
              ),
              const SizedBox(width: 10),
              if (selected)
                Icon(BootstrapIcons.check_lg, size: 15, color: HomeLook.accent)
              else
                Text('${choice.posts}',
                    style: HomeLook.text(13, color: HomeLook.muted)),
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
                weight: FontWeight.w500, color: HomeLook.ink)),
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
    this.subjectOnly = false,
  });

  final ExploreFilter filter;
  final ValueChanged<ExploreFilter> onChanged;

  /// The open panel shows the service and the company itself.
  final bool subjectOnly;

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
          if (filter.service case final service? when !subjectOnly)
            _Chip(
              key: const ValueKey('explore-service'),
              name: service.name,
              picture: Padding(
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: _Logo(service),
              ),
              onClear: () => onChanged(filter.withService(null)),
            ),
          if (filter.company case final company? when !subjectOnly)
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
