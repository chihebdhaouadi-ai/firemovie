import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../home/views/widgets/calm/calm_controls.dart';
import '../../../data/movie.dart';

/// A heading of the film page.
class FilmHeading extends StatelessWidget {
  const FilmHeading(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  text,
                  style: HomeLook.text(18,
                      weight: FontWeight.w600,
                      color: HomeLook.ink,
                      height: 1.25,
                      tracking: -.015),
                ),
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

/// A few [rows], and the rest on request.
class _Folded extends StatefulWidget {
  const _Folded({required this.rows, required this.limit});

  final List<Widget> rows;
  final int limit;

  @override
  State<_Folded> createState() => _FoldedState();
}

class _FoldedState extends State<_Folded> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Never hides a single row behind a button of the same height.
    final folds = widget.rows.length > widget.limit + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...folds && !_open ? widget.rows.take(widget.limit) : widget.rows,
        if (folds)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmTap(
              onTap: () => setState(() => _open = !_open),
              radius: 8,
              builder: (context, hovered) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _open
                      ? l10n.filmShowLessTakes
                      : l10n.filmShowAll(widget.rows.length),
                  style: HomeLook.text(14,
                          weight: FontWeight.w600, color: HomeLook.accent)
                      .copyWith(
                          decoration:
                              hovered ? TextDecoration.underline : null),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Where the film can be watched: one row per service, with what it asks.
class FilmWatch extends StatelessWidget {
  const FilmWatch({super.key, required this.providers, this.limit = 5});

  final List<StreamingProvider> providers;

  /// Services shown before "Show all".
  final int limit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A service that rents and sells comes twice.
    final services = <String, List<StreamingProvider>>{};
    for (final provider in providers) {
      services.putIfAbsent(provider.name, () => []).add(provider);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilmHeading(l10n.overviewWhereToWatch),
        if (services.isEmpty)
          Text(l10n.overviewNoStreaming,
              style: HomeLook.text(15, color: HomeLook.muted))
        else ...[
          _Folded(
            limit: limit,
            rows: [
              for (final offers in services.values) _Service(offers: offers),
            ],
          ),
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
                        weight: FontWeight.w600, color: HomeLook.ink)),
                if (asks.isNotEmpty)
                  Text(asks,
                      style: HomeLook.text(13,
                          color: HomeLook.muted, height: 1.35)),
              ],
            ),
          ),
          if (url != null)
            Icon(BootstrapIcons.box_arrow_up_right,
                size: 13, color: HomeLook.muted),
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
                HomeLook.text(17, weight: FontWeight.w700, color: HomeLook.ink),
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

/// Cast or crew set as the end credits: the role on one side of the middle,
/// the name on the other.
class FilmCredits extends StatelessWidget {
  const FilmCredits({
    super.key,
    required this.title,
    required this.people,
    required this.onOpen,
  });

  final String title;
  final List<FilmCredit> people;
  final ValueChanged<FilmCredit> onOpen;

  static const _limit = 6;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilmHeading(title),
          _Folded(
            limit: _limit,
            rows: [for (final person in people) _row(person)],
          ),
        ],
      );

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
                  style: HomeLook.text(14, color: HomeLook.muted, height: 1.3),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  person.name,
                  style: HomeLook.text(15,
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.3)
                      .copyWith(
                          decoration:
                              hovered ? TextDecoration.underline : null),
                ),
              ),
            ],
          ),
        );
    return person.personId == null
        ? line(false)
        : CalmTap(
            onTap: () => onOpen(person),
            radius: 8,
            builder: (context, hovered) => line(hovered),
          );
  }
}
