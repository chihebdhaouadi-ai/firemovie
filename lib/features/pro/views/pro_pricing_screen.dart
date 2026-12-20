import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/pro_plan.dart';

/// Opens [ProPricingScreen] over the whole window, side nav and rails too.
Future<void> openProPricing(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const ProPricingScreen(),
      ),
    );

/// Full-screen plan picker: Free, Critic and Auteur over the golden eclipse,
/// a Monthly/Yearly switch, and the selected plan's details beside the list
/// (below it on narrow screens). A back arrow at the top left closes it.
///
/// Like the Pro banner, it keeps its own dark look in both themes. There is
/// no purchase yet, so upgrading says Pro is coming soon.
class ProPricingScreen extends StatefulWidget {
  const ProPricingScreen({super.key, this.initialPlan = ProPlanId.critic});

  final ProPlanId initialPlan;

  @override
  State<ProPricingScreen> createState() => _ProPricingScreenState();
}

abstract final class _C {
  static const bg = Color(0xFF0B0B0D);
  static const ink = Colors.white;
  static const mute = Color(0xFFD2C9BA);
  static const line = Color(0x24FFFFFF);
  static const glass = Color(0x940E0D12);
  static const gold = Color(0xFFF0BD4F);
  static const cream = Color(0xFFF4DCAE);
  static const dark = Color(0xFF14110A);

  static Color accent(ProPlanId id) => switch (id) {
        ProPlanId.free => ink,
        ProPlanId.critic => cream,
        ProPlanId.auteur => gold,
      };
}

class _ProPricingScreenState extends State<ProPricingScreen> {
  late ProPlanId _selected = widget.initialPlan;
  bool _yearly = true;

  ProPlan get _plan => ProPlan.all.firstWhere((p) => p.id == _selected);

  void _upgrade() {
    if (_plan.isFree) {
      Navigator.of(context).maybePop();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(context.l10n.proComingSoon),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = _Formats(Localizations.localeOf(context).toString());

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FILMSAGE',
          style: TextStyle(
            fontFamily: AppFonts.brand,
            color: _C.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 40),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '${l10n.pricingTitleLead}\n'),
              TextSpan(
                text: l10n.pricingTitleAccent,
                style: const TextStyle(color: _C.gold),
              ),
            ]),
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: _C.ink,
              fontSize: 48,
              height: 1.02,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
              shadows: [Shadow(color: Color(0x99000000), blurRadius: 30)],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            l10n.pricingSubtitle,
            style: const TextStyle(
              fontFamily: AppFonts.body,
              color: _C.mute,
              fontSize: 17,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _BillingSwitch(
              yearly: _yearly,
              onChanged: (y) => setState(() => _yearly = y),
            ),
            Text(
              l10n.pricingYearlySaves,
              style: const TextStyle(color: _C.mute, fontSize: 14),
            ),
          ],
        ),
      ],
    );

    final list = Semantics(
      label: l10n.pricingPlanLabel,
      child: Column(
        children: [
          for (final p in ProPlan.all) ...[
            _PlanTile(
              plan: p,
              selected: p.id == _selected,
              yearly: _yearly,
              fmt: fmt,
              onTap: () => setState(() => _selected = p.id),
            ),
            if (p != ProPlan.all.last) const SizedBox(height: 12),
          ],
        ],
      ),
    );

    final panel = _PlanPanel(
      plan: _plan,
      yearly: _yearly,
      fmt: fmt,
      onUpgrade: _upgrade,
    );

    return Theme(
      data: AppTheme.dark(),
      child: Scaffold(
        backgroundColor: _C.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _Backdrop(),
            SafeArea(
              child: SingleChildScrollView(
                key: const ValueKey('pro-pricing-scroll'),
                padding: const EdgeInsetsDirectional.fromSTEB(20, 72, 20, 48),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: LayoutBuilder(builder: (context, c) {
                      final wide = c.maxWidth >= 760;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          header,
                          const SizedBox(height: 24),
                          if (wide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 10, child: list),
                                const SizedBox(width: 22),
                                Expanded(flex: 11, child: panel),
                              ],
                            )
                          else ...[
                            list,
                            const SizedBox(height: 18),
                            panel,
                          ],
                          const SizedBox(height: 28),
                          Text(
                            l10n.pricingFinePrint,
                            style: const TextStyle(
                              color: _C.mute,
                              fontSize: 13,
                              height: 1.5,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 10),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
            // The way back, always in the top-left corner.
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _GlassCircleButton(
                    key: const ValueKey('pro-pricing-back'),
                    icon: AppIcons.backFor(context),
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Number and money formats for the current locale. Prices are USD.
class _Formats {
  _Formats(String locale)
      : _count = NumberFormat.decimalPattern(locale),
        _money = NumberFormat.simpleCurrency(locale: locale, name: 'USD'),
        _whole = NumberFormat.simpleCurrency(
            locale: locale, name: 'USD', decimalDigits: 0);

  final NumberFormat _count;
  final NumberFormat _money;
  final NumberFormat _whole;

  String count(int n) => _count.format(n);
  String money(int cents) => cents % 100 == 0
      ? _whole.format(cents ~/ 100)
      : _money.format(cents / 100);
}

/// The golden eclipse photo, darkened on the reading side.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(fit: StackFit.expand, children: [
        Image.asset(
          'assets/promo/pricing_bg.jpg',
          fit: BoxFit.cover,
          alignment: const Alignment(-.1, -.3),
          errorBuilder: (_, __, ___) => const ColoredBox(color: _C.bg),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(.4, -.2),
              radius: 1.2,
              colors: [Color(0x00080809), Color(0x59080809), Color(0xE6080809)],
              stops: [0, .6, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: const [Color(0xCC080809), Color(0x40080809)],
              stops: const [0, .7],
            ),
          ),
        ),
      ]),
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.radius = 20,
    this.borderColor = _C.line,
    this.borderWidth = 1,
    this.shadow,
  });

  final Widget child;
  final double radius;
  final Color borderColor;
  final double borderWidth;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: shape, boxShadow: shadow),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _C.glass,
              borderRadius: shape,
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _Glass(
      radius: 24,
      child: SizedBox(
        width: 48,
        height: 48,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, size: 20, color: _C.ink),
        ),
      ),
    );
  }
}

class _BillingSwitch extends StatelessWidget {
  const _BillingSwitch({required this.yearly, required this.onChanged});

  final bool yearly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget option(String label, bool value, Key key) {
      final on = yearly == value;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? _C.ink : Colors.transparent,
          shape: const StadiumBorder(),
          child: InkWell(
            key: key,
            customBorder: const StadiumBorder(),
            onTap: () => onChanged(value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: on ? _C.bg : _C.mute,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: l10n.pricingBillingLabel,
      container: true,
      child: _Glass(
        radius: 999,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            option(l10n.pricingMonthly, false,
                const ValueKey('pro-pricing-monthly')),
            option(
                l10n.pricingYearly, true, const ValueKey('pro-pricing-yearly')),
          ]),
        ),
      ),
    );
  }
}

String _planName(AppLocalizations l10n, ProPlanId id) => switch (id) {
      ProPlanId.free => l10n.pricingPlanFree,
      ProPlanId.critic => l10n.pricingPlanCritic,
      ProPlanId.auteur => l10n.pricingPlanAuteur,
    };

String _planTag(AppLocalizations l10n, ProPlanId id) => switch (id) {
      ProPlanId.free => l10n.pricingTagFree,
      ProPlanId.critic => l10n.pricingTagCritic,
      ProPlanId.auteur => l10n.pricingTagAuteur,
    };

String _planLead(AppLocalizations l10n, ProPlanId id) => switch (id) {
      ProPlanId.free => l10n.pricingLeadFree,
      ProPlanId.critic => l10n.pricingLeadCritic,
      ProPlanId.auteur => l10n.pricingLeadAuteur,
    };

/// One line per thing the formula prices, plus the promise of no stars.
List<String> _features(AppLocalizations l10n, ProPlan plan, _Formats fmt) {
  final a = plan.allowance;
  return [
    l10n.pricingFeatNoStars,
    l10n.pricingFeatWords(fmt.count(a.wordsPerTake)),
    l10n.pricingFeatReviews(fmt.count(a.reviewsPerMonth)),
    a.adFree ? l10n.pricingFeatNoAds : l10n.pricingFeatTaggedAds,
    a.hostedChallenges == 0
        ? l10n.pricingFeatJoinChallenges
        : l10n.pricingFeatHostChallenges(fmt.count(a.hostedChallenges)),
    switch (a.level) {
      PlanLevel.basic => l10n.pricingFeatDataEssential,
      PlanLevel.deep => l10n.pricingFeatDataDeep,
      PlanLevel.archive => l10n.pricingFeatDataArchive,
    },
    l10n.pricingFeatFriends(fmt.count(a.friends)),
    switch (a.level) {
      PlanLevel.basic => l10n.pricingFeatSearchBasic,
      PlanLevel.deep => l10n.pricingFeatSearchFilters,
      PlanLevel.archive => l10n.pricingFeatSearchDescribe,
    },
    switch (a.level) {
      PlanLevel.basic => l10n.pricingFeatSupportCommunity,
      PlanLevel.deep => l10n.pricingFeatSupportEmail,
      PlanLevel.archive => l10n.pricingFeatSupportPriority,
    },
  ];
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.plan,
    required this.selected,
    required this.yearly,
    required this.fmt,
    required this.onTap,
  });

  final ProPlan plan;
  final bool selected;
  final bool yearly;
  final _Formats fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = _C.accent(plan.id);
    final cents = yearly ? plan.yearlyCents : plan.monthlyCents;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: _Glass(
        borderColor: selected ? accent : _C.line,
        borderWidth: selected ? 1.5 : 1,
        shadow: selected
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: .28),
                  blurRadius: 40,
                  spreadRadius: -8,
                ),
              ]
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey('pro-plan-${plan.id.name}'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Row(
                children: [
                  _RadioDot(on: selected, color: accent),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _planName(l10n, plan.id),
                              style: TextStyle(
                                color: plan.isFree ? _C.ink : accent,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (plan.id == ProPlanId.critic)
                              _Badge(
                                text: l10n.pricingMostChosen,
                                color: _C.cream,
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _planTag(l10n, plan.id),
                          style: const TextStyle(color: _C.mute, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: fmt.money(cents)),
                      if (!plan.isFree)
                        TextSpan(
                          text: yearly
                              ? l10n.pricingPerYear
                              : l10n.pricingPerMonth,
                          style: const TextStyle(
                            color: _C.mute,
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ]),
                    style: const TextStyle(
                      color: _C.ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.on, required this.color});

  final bool on;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: on ? color : _C.line, width: 2),
      ),
      alignment: Alignment.center,
      child: on
          ? Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _C.dark,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: .8,
        ),
      ),
    );
  }
}

class _PlanPanel extends StatelessWidget {
  const _PlanPanel({
    required this.plan,
    required this.yearly,
    required this.fmt,
    required this.onUpgrade,
  });

  final ProPlan plan;
  final bool yearly;
  final _Formats fmt;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = _C.accent(plan.id);
    final name = _planName(l10n, plan.id);
    final cents = yearly ? plan.yearlyCents : plan.monthlyCents;
    final billed = plan.isFree
        ? l10n.pricingNoPayment
        : (yearly ? l10n.pricingBilledYearly : l10n.pricingBilledMonthly);

    return Semantics(
      liveRegion: true,
      container: true,
      child: _Glass(
        borderColor: accent.withValues(alpha: .45),
        shadow: [
          BoxShadow(
            color: accent.withValues(alpha: .22),
            blurRadius: 60,
            spreadRadius: -20,
            offset: const Offset(0, 20),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: accent),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!plan.isFree) ...[
                    _Badge(text: name.toUpperCase(), color: accent),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    key: const ValueKey('pro-pricing-panel-title'),
                    plan.isFree
                        ? l10n.pricingPanelFreeTitle
                        : l10n.pricingPanelTitle(name),
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      color: _C.ink,
                      fontSize: 27,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _planLead(l10n, plan.id),
                    style: const TextStyle(
                        color: _C.mute, fontSize: 15, height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  for (final (i, f) in _features(l10n, plan, fmt).indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : const Border(top: BorderSide(color: _C.line)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Icon(
                              i == 0
                                  ? BootstrapIcons.chat_quote
                                  : BootstrapIcons.check_lg,
                              size: 14,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              f,
                              style: TextStyle(
                                color: _C.ink,
                                fontSize: 14.5,
                                height: 1.4,
                                fontWeight:
                                    i == 0 ? FontWeight.w700 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        key: const ValueKey('pro-pricing-total'),
                        fmt.money(cents),
                        style: const TextStyle(
                          color: _C.ink,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          billed,
                          textAlign: TextAlign.end,
                          style: const TextStyle(color: _C.mute, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('pro-pricing-cta'),
                      onPressed: onUpgrade,
                      style: FilledButton.styleFrom(
                        backgroundColor: plan.isFree ? _C.ink : accent,
                        foregroundColor: _C.dark,
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(plan.isFree
                          ? l10n.pricingCtaFree
                          : l10n.pricingCtaUpgrade(name)),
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
