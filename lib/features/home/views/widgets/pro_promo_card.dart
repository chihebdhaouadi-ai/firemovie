import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../pro/views/pro_pricing_screen.dart';

/// FilmSage Pro banner for the Explore page's right column: a film still
/// fading into the card, a PRO badge, a headline, three perks and an
/// Upgrade button.
///
/// The card keeps its own dark look in both themes, like a poster.
/// [onUpgrade] is what the button does; by default it opens the full-screen
/// pricing page.
class ProPromoCard extends StatelessWidget {
  const ProPromoCard({super.key, this.onUpgrade});

  final VoidCallback? onUpgrade;

  static const _card = Color(0xFF12131A);
  static const _imageHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final perks = [l10n.proPerkStats, l10n.proPerkAlerts, l10n.proPerkNoAds];

    return Semantics(
      container: true,
      label: l10n.proLabel,
      child: Container(
        key: const ValueKey('pro-promo-card'),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
        ),
        child: Stack(
          children: [
            // The still, fading into the card colour.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _imageHeight,
              child: ExcludeSemantics(
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(
                    'assets/promo/pro_banner.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(.18, 0),
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: _card),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x1A12131A), _card],
                        stops: [.2, .96],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 150, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF7AB8), Color(0xFFB46BFF)],
                      ),
                    ),
                    child: Text(
                      l10n.proBadge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .9,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.proTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.08,
                        letterSpacing: -.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.proBody,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .75),
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final perk in perks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(BootstrapIcons.check_lg,
                                size: 13, color: Color(0xFFFF9AD0)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              perk,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('pro-promo-upgrade'),
                      onPressed: onUpgrade ?? () => openProPricing(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF14151A),
                        minimumSize: const Size.fromHeight(46),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(l10n.proUpgrade),
                    ),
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
