import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/home_look.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_lift.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/data/movie.dart';
import '../../find/views/film_detail_screen.dart';
import '../bloc/person_cubit.dart';
import '../data/person_repository.dart';
import '../domain/person.dart';
import '../../find/views/widgets/empty_error_views.dart';
import '../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/page_bar.dart';

const _bioPreviewLines = 5;
const _photoWidth = 120.0;
const _photoHeight = 168.0;
const _posterAspect = 2 / 3;

/// A cast or crew member's page: photo, height, biography and their films.
///
/// [name] and [subtitle] (the character or job from the film the person was
/// opened from) show straight away while the rest loads.
class PersonScreen extends StatelessWidget implements AddressedPage {
  @override
  String? get address => AppAddress.person(personId);

  const PersonScreen({
    super.key,
    required this.personId,
    required this.name,
    this.subtitle,
    this.repository,
  });

  final String personId;
  final String name;
  final String? subtitle;
  final PersonRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PersonCubit(
        personId: personId,
        repository: repository ?? ApiPersonRepository(),
      )..load(),
      child: isGlassRoomy(context)
          ? BlocBuilder<PersonCubit, PersonState>(
              builder: (context, state) => _WidePerson(
                name: switch (state) {
                  PersonLoaded(:final person) when person.name.isNotEmpty =>
                    person.name,
                  _ => name,
                },
                subtitle: subtitle,
                person: switch (state) {
                  PersonLoaded(:final person) => person,
                  _ => null,
                },
                failed: state is PersonFailed,
              ),
            )
          : Scaffold(
              backgroundColor: LuxeColors.bg,
              appBar: const SubpageAppBar(gutter: 20),
              body: BlocBuilder<PersonCubit, PersonState>(
                builder: (context, state) => switch (state) {
                  PersonLoading() => _PersonBody(
                      name: name,
                      subtitle: subtitle,
                      loading: true,
                    ),
                  PersonFailed() => _PersonError(name: name),
                  PersonLoaded(:final person) => _PersonBody(
                      name: person.name.isEmpty ? name : person.name,
                      subtitle: subtitle,
                      person: person,
                    ),
                },
              ),
            ),
    );
  }
}

/// A person on a wide window: their portrait and name over the portrait's own
/// colours, then their films as large as on every other page.
class _WidePerson extends StatelessWidget {
  const _WidePerson({
    required this.name,
    required this.failed,
    this.subtitle,
    this.person,
  });

  final String name;
  final String? subtitle;

  /// Null while they are on their way, or could not be read.
  final PersonDetail? person;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final person = this.person;
    final films = person?.knownFor ?? const <PersonCredit>[];
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: UnderTopBar(
        art: person?.photoUrl ?? films.firstOrNull?.posterUrl,
        artHeight: 700,
        builder: (context, inset) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              24, topOf(context, inset) + PageBar.top, 24, 56),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PageWidth.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageBar(back: PageBack()),
                  const SizedBox(height: 28),
                  if (failed)
                    FindMessageView(
                      icon: BootstrapIcons.person,
                      title: l10n.personLoadFailed,
                      actionLabel: l10n.reviewRetry,
                      onAction: () => context.read<PersonCubit>().load(),
                    )
                  else ...[
                    _hero(context, l10n),
                    const SizedBox(height: 64),
                    if (person == null)
                      const ShimmerLoading(LoadingShape.posters, count: 1)
                    else ...[
                      FilmHeading(l10n.personFilmography),
                      if (films.isEmpty)
                        Text(l10n.personNoFilms,
                            style: HomeLook.text(17, color: HomeLook.muted))
                      else
                        _Filmography(credits: films),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, AppLocalizations l10n) {
    final person = this.person;
    final biography = person?.biography;
    final subtitle = this.subtitle ?? '';
    return Row(
      children: [
        HoverLift(
          radius: 24,
          child: _Photo(
            url: person?.photoUrl,
            name: name,
            size: MediaQuery.sizeOf(context).width < 1100
                ? const Size(230, 322)
                : const Size(300, 420),
            corner: 24,
          ),
        ),
        SizedBox(width: MediaQuery.sizeOf(context).width < 1100 ? 36 : 60),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle.isNotEmpty) ...[
                Text(subtitle,
                    style: HomeLook.text(17,
                        weight: FontWeight.w500, color: HomeLook.accent)),
                const SizedBox(height: 8),
              ],
              Semantics(
                header: true,
                child: Text(
                  name,
                  style: HomeLook.text(
                    MediaQuery.sizeOf(context).width < 1100
                        ? 40
                        : name.length <= 24
                            ? 60
                            : 44,
                    weight: FontWeight.w600,
                    color: HomeLook.ink,
                    height: 1.06,
                    tracking: -.05,
                  ),
                ),
              ),
              if (person != null) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final fact in _personFacts(context, l10n, person))
                      _FactPill(fact),
                  ],
                ),
              ],
              if (biography != null) ...[
                const SizedBox(height: 22),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: _Biography(text: biography),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One thing about a person, as a quiet capsule.
class _FactPill extends StatelessWidget {
  const _FactPill(this.fact);

  final _Fact fact;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(13, 8, 16, 8),
        decoration: BoxDecoration(
          color: HomeLook.fill,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(fact.icon, size: 15, color: HomeLook.accent),
            const SizedBox(width: 9),
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: fact.label == null ? null : '${fact.label}  ',
                  style: HomeLook.text(15, color: HomeLook.muted),
                  children: [
                    TextSpan(
                      text: fact.value,
                      style: HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.ink),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

List<_Fact> _personFacts(
  BuildContext context,
  AppLocalizations l10n,
  PersonDetail person,
) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final dates = DateFormat.yMMMd(locale);
  final born = person.birthDate;
  final died = person.deathDate;
  return [
    if (person.heightDisplay case final height?)
      _Fact(
          icon: BootstrapIcons.arrows_vertical,
          label: l10n.personHeight,
          value: height),
    if (born != null)
      _Fact(
        icon: BootstrapIcons.cake,
        label: l10n.personBorn,
        value: dates.format(born),
      ),
    if (person.birthPlace case final place?)
      _Fact(icon: BootstrapIcons.geo_alt, label: null, value: place),
    if (died != null)
      _Fact(
        icon: BootstrapIcons.flower1,
        label: l10n.personDied,
        value: dates.format(died),
      ),
  ];
}

class _PersonBody extends StatelessWidget {
  const _PersonBody({
    required this.name,
    this.subtitle,
    this.person,
    this.loading = false,
  });

  final String name;
  final String? subtitle;
  final PersonDetail? person;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final person = this.person;
    final biography = person?.biography;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.tokens.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            _Header(
              name: name,
              subtitle: subtitle,
              person: person,
              loading: loading,
            ),
            const SizedBox(height: 24),
            if (loading)
              const _SkeletonBlock(height: 120)
            else if (biography != null) ...[
              _SectionTitle(l10n.personBiography),
              _Card(child: _Biography(text: biography)),
              const SizedBox(height: 24),
            ],
            if (!loading && person != null) ...[
              _SectionTitle(l10n.personFilmography),
              if (person.knownFor.isEmpty)
                _Card(
                  child: Text(
                    l10n.personNoFilms,
                    style: TextStyle(color: LuxeColors.muted),
                  ),
                )
              else
                _Filmography(credits: person.knownFor),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.loading,
    this.subtitle,
    this.person,
  });

  final String name;
  final String? subtitle;
  final PersonDetail? person;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final person = this.person;
    final subtitle = this.subtitle;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Photo(url: person?.photoUrl, name: name),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                // As large as a film's or a list's name.
                style: HomeLook.text(
                  WindowSizeClass.of(context).hasSideNav ? 32 : 24,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.1,
                  tracking: -.03,
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: LuxeColors.accent, fontSize: 15),
                ),
              ],
              const SizedBox(height: 14),
              if (loading)
                const _SkeletonBlock(height: 64)
              else if (person != null)
                ..._facts(context, l10n, person),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _facts(
    BuildContext context,
    AppLocalizations l10n,
    PersonDetail person,
  ) =>
      _personFacts(context, l10n, person);
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.url,
    required this.name,
    this.size = const Size(_photoWidth, _photoHeight),
    this.corner = 16,
  });

  final String? url;
  final String name;
  final Size size;
  final double corner;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final fallback = Container(
      color: LuxeColors.surface2,
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          color: LuxeColors.accent,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(corner),
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: url == null
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: (size.width * 3).round(),
                placeholder: (_, __) => fallback,
                errorWidget: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String? label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: LuxeColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (label != null)
                    TextSpan(
                      text: '$label  ',
                      style: TextStyle(color: LuxeColors.muted),
                    ),
                  TextSpan(
                    text: value,
                    style: TextStyle(color: LuxeColors.text),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 13, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _Biography extends StatefulWidget {
  const _Biography({required this.text});

  final String text;

  @override
  State<_Biography> createState() => _BiographyState();
}

class _BiographyState extends State<_Biography> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = HomeLook.text(17, color: HomeLook.body, height: 1.55);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _bioPreviewLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : _bioPreviewLines,
                overflow: _expanded ? null : TextOverflow.fade,
              ),
            ),
            if (overflows || _expanded)
              CalmTap(
                onTap: () => setState(() => _expanded = !_expanded),
                radius: 6,
                builder: (context, hovered) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    _expanded ? l10n.overviewShowLess : l10n.overviewShowMore,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500,
                        color: hovered ? HomeLook.ink : HomeLook.accent),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Filmography extends StatelessWidget {
  const _Filmography({required this.credits});

  final List<PersonCredit> credits;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            isGlassLook(context) && WindowSizeClass.of(context).hasSideNav;
        final spacing = wide ? 22.0 : 12.0;
        final columns = wide
            ? (constraints.maxWidth / 200).ceil().clamp(3, 8)
            : constraints.maxWidth >= 600
                ? 5
                : 3;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: wide ? 28 : 16,
          children: [
            for (final credit in credits)
              SizedBox(width: width, child: _CreditTile(credit: credit)),
          ],
        );
      },
    );
  }
}

class _CreditTile extends StatelessWidget {
  const _CreditTile({required this.credit});

  final PersonCredit credit;

  void _open(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FilmDetailScreen(
          movie: Movie(
            id: credit.filmId,
            title: credit.title,
            year: credit.year,
            posterUrl: credit.posterUrl,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final poster = credit.posterUrl;
    final part = credit.isCast
        ? (credit.characters.isEmpty
            ? null
            : l10n.personAsCharacter(credit.characters.join(', ')))
        : credit.job;
    final fallback = Container(
      color: LuxeColors.surface2,
      alignment: Alignment.center,
      child: Icon(BootstrapIcons.film, color: LuxeColors.muted),
    );

    return CalmTap(
      onTap: () => _open(context),
      radius: 12,
      label: [
        credit.title,
        if (credit.year case final year?) '$year',
        if (part != null) part,
      ].join(', '),
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: _posterAspect,
            child: CalmLift(
              lifted: hovered,
              radius: 12,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: poster == null
                    ? fallback
                    : CachedNetworkImage(
                        imageUrl: poster,
                        fit: BoxFit.cover,
                        memCacheWidth: 380,
                        placeholder: (_, __) => fallback,
                        errorWidget: (_, __, ___) => fallback,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            credit.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(14,
                weight: FontWeight.w500, color: HomeLook.ink, height: 1.25),
          ),
          if (credit.year case final year?)
            Text('$year',
                style: HomeLook.text(13, color: HomeLook.muted, height: 1.4)),
          if (part != null)
            Text(
              part,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(13, color: HomeLook.accent, height: 1.3),
            ),
        ],
      ),
    );
  }
}

class _PersonError extends StatelessWidget {
  const _PersonError({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: LuxeColors.text,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.personLoadFailed,
              textAlign: TextAlign.center,
              style: TextStyle(color: LuxeColors.muted),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<PersonCubit>().load(),
              child: Text(l10n.reviewRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 0, 0, 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: LuxeColors.text,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LuxeColors.hair),
      ),
      child: child,
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
