import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../data/browse_repository.dart';
import '../domain/browse_option.dart';
import 'browse_films_screen.dart';
import 'browse_pick_screen.dart';
import 'browse_takes_screen.dart';
import 'browse_years_screen.dart';
import 'info_page_screen.dart';
import 'streaming_services_screen.dart';

/// The browse options shown under the search field before the user types:
/// top takes, popular films, films by year or streaming service, takes by
/// kind, and the BFilm info pages.
class BrowseMenu extends StatelessWidget {
  const BrowseMenu({super.key, this.repository});

  final BrowseRepository? repository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;

    // The lists come from signed-in endpoints, so guests log in first.
    void openFilms(String reason, Widget Function() screen) => requireAuth(
          context,
          reason: reason,
          action: () async {
            if (!context.mounted) return;
            await Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => screen()),
            );
          },
        );

    void openTakes(String title, TakeTag? tag) => openFilms(
          l10n.authReasonExplore,
          () =>
              BrowseTakesScreen(title: title, tag: tag, repository: repository),
        );

    void openInfo(String title, IconData icon) =>
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => InfoPageScreen(title: title, icon: icon),
          ),
        );

    final topTakes = _Entry(
      'top-takes',
      l10n.browseTopTakes,
      () => openTakes(l10n.browseTopTakes, null),
    );
    final popular = _Entry(
      'popular-films',
      l10n.browsePopularFilms,
      () => openFilms(
        l10n.authReasonSearch,
        () => BrowseFilmsScreen(
          title: l10n.browsePopularFilms,
          repository: repository,
        ),
      ),
    );
    final browseBy = [
      _Entry(
        'year',
        l10n.browseByYear,
        () => openFilms(
          l10n.authReasonSearch,
          () => BrowseYearsScreen(repository: repository),
        ),
      ),
      _Entry(
        'streaming',
        l10n.browseByStreaming,
        () => openFilms(
          l10n.authReasonSearch,
          () => StreamingServicesScreen(repository: repository),
        ),
      ),
      _Entry(
        'genre',
        l10n.browseByGenre,
        () => openFilms(l10n.authReasonSearch, () => _genrePicker(l10n)),
      ),
      _Entry(
        'country',
        l10n.browseByCountry,
        () => openFilms(l10n.authReasonSearch, () => _countryPicker(l10n)),
      ),
      _Entry(
        'language',
        l10n.browseByLanguage,
        () => openFilms(l10n.authReasonSearch, () => _languagePicker(l10n)),
      ),
    ];
    final topics = [
      _Entry(
        'polls',
        l10n.browsePolls,
        () => openTakes(l10n.browsePolls, TakeTag.poll),
      ),
      _Entry(
        'conversations',
        l10n.browseConversations,
        () => openTakes(l10n.browseConversations, TakeTag.discussion),
      ),
      _Entry(
        'scenes',
        l10n.browseScenes,
        () => openTakes(l10n.browseScenes, TakeTag.scene),
      ),
      _Entry(
        'questions',
        l10n.browseQuestions,
        () => openTakes(l10n.browseQuestions, TakeTag.question),
      ),
    ];
    final info = [
      for (final (iconName, icon, label) in [
        ('new-here', BootstrapIcons.hand_index_thumb, l10n.browseNewHere),
        ('social-media', BootstrapIcons.globe, l10n.browseSocialMedia),
        ('follow-us', BootstrapIcons.person_plus, l10n.browseFollowUs),
        ('gifts', BootstrapIcons.gift, l10n.browseGifts),
        ('contact', BootstrapIcons.envelope, l10n.browseContact),
        ('terms', BootstrapIcons.hammer, l10n.browseTerms),
      ])
        _Entry(iconName, label, () => openInfo(label, icon)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l10n.browseSectionDiscover),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _FeatureTile(entry: topTakes, dark: true)),
              const SizedBox(width: 12),
              Expanded(child: _FeatureTile(entry: popular)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _TileGrid(entries: browseBy),
        SizedBox(height: tokens.spaceXl),
        _SectionTitle(l10n.browseSectionTopics),
        _PillRow(entries: topics),
        if (_showInfoPages) ...[
          SizedBox(height: tokens.spaceXl),
          _SectionTitle(l10n.browseSectionFilmSage),
          _ListCard(entries: info),
        ],
      ],
    );
  }
}

extension on BrowseMenu {
  BrowseRepository get _repo => repository ?? ApiBrowseRepository();

  Widget _genrePicker(AppLocalizations l10n) => BrowsePickScreen(
        title: l10n.browseGenresTitle,
        load: () async => [
          for (final genre in await _repo.fetchGenres())
            BrowsePickOption(
              label: genre.name,
              screen: () => BrowseFilmsScreen(
                title: genre.name,
                genreId: genre.id,
                repository: repository,
              ),
            ),
        ],
      );

  Widget _countryPicker(AppLocalizations l10n) => BrowsePickScreen(
        title: l10n.browseCountriesTitle,
        subtitle: l10n.browseCountriesHint,
        load: () async => [
          for (final country in await _repo.fetchCountries())
            BrowsePickOption(
              label: country.name,
              imageUrl: country.flagUrl,
              screen: () => BrowseFilmsScreen(
                title: l10n.browseStreamingIn(country.name),
                country: country.code,
                repository: repository,
              ),
            ),
        ],
      );

  Widget _languagePicker(AppLocalizations l10n) {
    final options = [
      for (final code in browseLanguageCodes)
        (code: code, name: browseLanguageName(l10n, code)),
    ]..sort((a, b) => a.name.compareTo(b.name));
    return BrowsePickScreen(
      title: l10n.browseLanguagesTitle,
      load: () async => [
        for (final option in options)
          BrowsePickOption(
            label: option.name,
            screen: () => BrowseFilmsScreen(
              title: option.name,
              language: option.code,
              repository: repository,
            ),
          ),
      ],
    );
  }
}

String browseLanguageName(AppLocalizations l10n, String code) => switch (code) {
      'en' => l10n.browseLanguageEn,
      'fr' => l10n.browseLanguageFr,
      'es' => l10n.browseLanguageEs,
      'it' => l10n.browseLanguageIt,
      'de' => l10n.browseLanguageDe,
      'pt' => l10n.browseLanguagePt,
      'ru' => l10n.browseLanguageRu,
      'ar' => l10n.browseLanguageAr,
      'tr' => l10n.browseLanguageTr,
      'hi' => l10n.browseLanguageHi,
      'ko' => l10n.browseLanguageKo,
      'ja' => l10n.browseLanguageJa,
      'zh' => l10n.browseLanguageZh,
      'sv' => l10n.browseLanguageSv,
      _ => code.toUpperCase(),
    };

/// About, contact and terms. Hidden while every one of them only says
/// "Coming soon".
const _showInfoPages = false;

/// Tiles take Home's colours beside the wide shell.
Color _surface(BuildContext context) =>
    WindowSizeClass.of(context).hasSideNav ? HomeLook.card : LuxeColors.surface;

class _Entry {
  const _Entry(this.iconName, this.label, this.onTap);

  final String iconName;
  final String label;
  final VoidCallback onTap;
}

/// A section heading in the app's quiet uppercase style.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 2, bottom: 12),
        child: Semantics(
          header: true,
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              color: LuxeColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
      );
}

/// A tappable surface with the shared radius, hairline and ripple.
class _Tap extends StatelessWidget {
  const _Tap({
    required this.entry,
    required this.child,
    this.color,
    this.radius = 18,
    this.bordered = true,
  });

  final _Entry entry;
  final Widget child;
  final Color? color;
  final double radius;
  final bool bordered;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: entry.label,
        excludeSemantics: true,
        child: Material(
          color: color ?? _surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side:
                bordered ? BorderSide(color: LuxeColors.hair) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: entry.onTap, child: child),
        ),
      );
}

/// The ink square that holds an entry's icon.
class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.iconName, this.size = 38});

  final String iconName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = AppPalette.of(context);
    final asset =
        'assets/svg/filmsage-icons/${theme.isDark ? 'dark' : 'light'}/$iconName.svg';
    return SvgPicture.asset(
      asset,
      key: ValueKey(asset),
      width: size,
      height: size,
    );
  }
}

/// One of the two big Discover cards; [dark] inverts it to ink.
class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.entry, this.dark = false});

  final _Entry entry;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? LuxeColors.bg : LuxeColors.text;
    return _Tap(
      entry: entry,
      color: dark ? LuxeColors.text : _surface(context),
      bordered: !dark,
      radius: 20,
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _IconBadge(iconName: entry.iconName),
                const Spacer(),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? BootstrapIcons.arrow_up_left
                      : BootstrapIcons.arrow_up_right,
                  size: 15,
                  color: fg.withValues(alpha: .6),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              entry.label,
              maxLines: 2,
              style: TextStyle(
                color: fg,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The "browse by" entries as a two-column grid of compact tiles.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.entries});

  final List<_Entry> entries;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          const gap = 12.0;
          final width = (box.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final entry in entries)
                SizedBox(
                  width: width,
                  child: _Tap(
                    entry: entry,
                    radius: 16,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 60),
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(10, 10, 12, 10),
                      child: Row(
                        children: [
                          _IconBadge(iconName: entry.iconName, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              entry.label,
                              maxLines: 2,
                              style: TextStyle(
                                color: LuxeColors.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

/// Topic kinds as wrapping pills.
class _PillRow extends StatelessWidget {
  const _PillRow({required this.entries});

  final List<_Entry> entries;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in entries)
            _Tap(
              entry: entry,
              radius: 22,
              child: Container(
                height: 44,
                padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 16, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _IconBadge(iconName: entry.iconName, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      entry.label,
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
}

/// A grouped card of plain rows split by inset hairlines.
class _ListCard extends StatelessWidget {
  const _ListCard({required this.entries});

  final List<_Entry> entries;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: _surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: LuxeColors.hair),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 62, color: LuxeColors.hair),
            Semantics(
              button: true,
              label: entries[i].label,
              // The tap area is excluded below; keep its action for screen readers.
              onTap: entries[i].onTap,
              excludeSemantics: true,
              child: InkWell(
                onTap: entries[i].onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 54),
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      _IconBadge(iconName: entries[i].iconName, size: 36),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          entries[i].label,
                          style: TextStyle(
                            color: LuxeColors.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        rtl
                            ? BootstrapIcons.chevron_left
                            : BootstrapIcons.chevron_right,
                        size: 14,
                        color: LuxeColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
