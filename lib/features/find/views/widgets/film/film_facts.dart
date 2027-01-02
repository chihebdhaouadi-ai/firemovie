import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../home/views/widgets/calm/calm_controls.dart';
import '../../../data/movie.dart';

/// A ground for one part of a page. Headings in it are a step smaller than
/// those of the page.
class CardGround extends StatelessWidget {
  const CardGround({super.key, required this.child, this.padding});

  final Widget child;

  /// [FilmPanel.inset] all round when left out.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: FilmPanel.look,
        child: Padding(
          padding: padding ?? EdgeInsets.all(FilmPanel.inset(context)),
          child: _InCard(child: child),
        ),
      );
}

class _InCard extends InheritedWidget {
  const _InCard({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InCard>() != null;

  @override
  bool updateShouldNotify(_InCard old) => false;
}

/// A heading of the film page.
class FilmHeading extends StatelessWidget {
  const FilmHeading(this.text,
      {super.key, this.trailing, this.light = false, this.onTap});

  final String text;
  final Widget? trailing;

  /// Under a page's own title, which it should not compete with.
  final bool light;

  /// Opens all of what it stands over; a chevron says so.
  final VoidCallback? onTap;

  Widget _words(BuildContext context, bool hovered) => Text(
        text,
        // Larger over rows of cards, which it has to hold together.
        style: HomeLook.text(
            light
                ? 17
                : _InCard.of(context)
                    ? 18
                    : isGlassPhone(context)
                        ? 19
                        : WindowSizeClass.of(context).hasSideNav
                            ? 23
                            : 19,
            weight: light ? FontWeight.w400 : FontWeight.w600,
            color: light ? HomeLook.body : HomeLook.ink,
            height: 1.25,
            tracking: -.02),
      );

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
            bottom:
                WindowSizeClass.of(context).hasSideNav && !_InCard.of(context)
                    ? 16
                    : 12),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: switch (onTap) {
                  null => _words(context, false),
                  final onTap => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CalmTap(
                        onTap: onTap,
                        radius: 8,
                        builder: (context, hovered) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(child: _words(context, hovered)),
                              const SizedBox(width: 8),
                              // Leaves for where it leads.
                              AnimatedSlide(
                                duration: calmMotion(HomeLook.hover),
                                offset: Offset(
                                    hovered
                                        ? (Directionality.of(context) ==
                                                TextDirection.ltr
                                            ? .25
                                            : -.25)
                                        : 0,
                                    0),
                                child: Icon(
                                  AppIcons.forwardFor(context),
                                  size: 16,
                                  color:
                                      hovered ? HomeLook.ink : HomeLook.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                },
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: 12),
              trailing,
            ],
          ],
        ),
      );
}

/// A box of the film page. They stand beside and under each other, so they
/// share one look: your experience, the cast, the crew, where to watch.
class FilmPanel extends StatelessWidget {
  const FilmPanel({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;

  /// At the end of the title's line.
  final Widget? trailing;

  static const radius = 24.0;

  /// Space inside, less of it on phones.
  static double inset(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? 16 : 24;

  static BoxDecoration get look => BoxDecoration(
        color: HomeLook.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: HomeLook.line),
      );

  static Widget heading(String title) => Semantics(
        header: true,
        child: Text(
          title,
          style: HomeLook.text(18,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.25,
              tracking: -.015),
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        decoration: look,
        padding: EdgeInsets.all(inset(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (trailing case final trailing?)
              Row(
                children: [
                  Expanded(child: heading(title)),
                  const SizedBox(width: 12),
                  trailing,
                ],
              )
            else
              heading(title),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      );
}

/// Where the film can be watched: one row per service, with what it asks.
class FilmWatch extends StatelessWidget {
  const FilmWatch({super.key, required this.providers});

  final List<StreamingProvider> providers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A service that rents and sells comes twice.
    final services = <String, List<StreamingProvider>>{};
    for (final provider in providers) {
      services.putIfAbsent(provider.name, () => []).add(provider);
    }
    return FilmPanel(
      title: l10n.overviewWhereToWatch,
      children: [
        if (services.isEmpty)
          Text(l10n.overviewNoStreaming,
              style: HomeLook.text(15, color: HomeLook.muted))
        else ...[
          for (final offers in services.values) _Service(offers: offers),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            // The server asks for the services of one country, the US.
            child: Text(l10n.filmWatchCountry,
                style: HomeLook.text(13, color: HomeLook.muted, height: 1.4)),
          ),
        ],
      ],
    );
  }
}

class _Service extends StatelessWidget {
  const _Service({required this.offers});

  final List<StreamingProvider> offers;

  static String _offer(AppLocalizations l10n, StreamingProvider provider) {
    final kind = switch (provider.offer) {
      ProviderOffer.subscription => l10n.overviewOfferStream,
      ProviderOffer.free => l10n.overviewOfferFree,
      ProviderOffer.tvProvider => l10n.overviewOfferTvProvider,
      ProviderOffer.rent => l10n.overviewOfferRent,
      ProviderOffer.buy => l10n.overviewOfferBuy,
      null => '',
    };
    final price = provider.price;
    return [
      if (kind.isNotEmpty) kind,
      if (price != null) NumberFormat.simpleCurrency(name: 'USD').format(price),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = offers.first;
    final asks = {
      for (final offer in offers)
        if (_offer(l10n, offer) case final text when text.isNotEmpty) text,
    }.join(', ');
    final url = offers.map((offer) => offer.url).nonNulls.firstOrNull;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: SizedBox.square(
              dimension: 38,
              child: first.logoUrl == null
                  ? _initial(first.name)
                  : CachedNetworkImage(
                      imageUrl: first.logoUrl!,
                      fit: BoxFit.cover,
                      memCacheWidth: 114,
                      placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                      errorWidget: (_, __, ___) => _initial(first.name),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(first.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink)),
                if (asks.isNotEmpty)
                  Text(asks,
                      style: HomeLook.text(13,
                          color: HomeLook.muted, height: 1.35)),
              ],
            ),
          ),
          if (url != null) ...[
            const SizedBox(width: 10),
            Icon(BootstrapIcons.box_arrow_up_right,
                size: 13, color: HomeLook.muted),
          ],
        ],
      ),
    );
    if (url == null) return row;
    return CalmTap(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      radius: 10,
      label: asks.isEmpty ? first.name : '${first.name}, $asks',
      builder: (context, hovered) => Opacity(
        opacity: hovered ? .7 : 1,
        child: row,
      ),
    );
  }

  /// Stands in for a logo that is missing or does not load.
  Widget _initial(String name) => ColoredBox(
        color: HomeLook.soft,
        child: Center(
          child: Text(
            name.characters.first.toUpperCase(),
            style:
                HomeLook.text(17, weight: FontWeight.w600, color: HomeLook.ink),
          ),
        ),
      );
}

/// One line of the credits.
class FilmCredit {
  const FilmCredit({required this.name, this.role = '', this.personId});

  final String name;
  final String role;

  /// Set when the person has a page.
  final String? personId;
}

/// Cast or crew: its name alone until it is opened, then everyone set as the
/// end credits, the role on one side of the middle and the name on the other.
class FilmCredits extends StatefulWidget {
  const FilmCredits({
    super.key,
    required this.title,
    required this.people,
    required this.onOpen,
  });

  final String title;
  final List<FilmCredit> people;
  final ValueChanged<FilmCredit> onOpen;

  @override
  State<FilmCredits> createState() => _FilmCreditsState();
}

class _FilmCreditsState extends State<FilmCredits> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final inset = FilmPanel.inset(context);
    return Container(
      decoration: FilmPanel.look,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: _open,
            child: CalmTap(
              onTap: () => setState(() => _open = !_open),
              radius: FilmPanel.radius,
              builder: (context, hovered) => Container(
                padding: EdgeInsets.all(inset),
                decoration: BoxDecoration(
                  color: hovered ? HomeLook.soft : null,
                  borderRadius: BorderRadius.circular(FilmPanel.radius - 1),
                ),
                child: Row(
                  children: [
                    Expanded(child: FilmPanel.heading(widget.title)),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      duration: calmMotion(HomeLook.open),
                      curve: Curves.easeOut,
                      turns: _open ? .5 : 0,
                      child: Icon(BootstrapIcons.chevron_down,
                          size: 16, color: HomeLook.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: calmMotion(HomeLook.open),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: EdgeInsets.fromLTRB(inset, 0, inset, inset - 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final person in widget.people) _row(person),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _row(FilmCredit person) {
    Widget line(bool hovered) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  person.role,
                  textAlign: TextAlign.end,
                  style: HomeLook.text(15, color: HomeLook.muted, height: 1.3),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  person.name,
                  style: hoverStyle(
                      context,
                      HomeLook.text(15,
                          weight: FontWeight.w500,
                          color: HomeLook.ink,
                          height: 1.3),
                      hovered: hovered),
                ),
              ),
            ],
          ),
        );
    return person.personId == null
        ? line(false)
        : CalmTap(
            onTap: () => widget.onOpen(person),
            radius: 8,
            builder: (context, hovered) => line(hovered),
          );
  }
}
