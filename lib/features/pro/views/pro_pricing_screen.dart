import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/session.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/paddle_checkout.dart';
import '../data/pro_repository.dart';
import '../domain/pro_plan.dart';

/// Opens [ProPricingScreen] over the whole window, side nav and rails too.
Future<void> openProPricing(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const ProPricingScreen(),
      ),
    );

/// Full-screen plan picker: Free and BFilm Pro over the golden eclipse,
/// a Monthly/Yearly switch, and the selected plan's details beside the list
/// (below it on narrow screens). A back arrow at the top left closes it.
///
/// Like the Pro banner, it keeps its own dark look in both themes. Pro is
/// bought on the web through Paddle; elsewhere, and until the server has a
/// checkout, upgrading says Pro is coming soon.
class ProPricingScreen extends StatefulWidget {
  const ProPricingScreen({
    super.key,
    this.initialPlan = ProPlanId.pro,
    this.repository,
    this.checkout,
    this.confirmEvery = const Duration(seconds: 2),
  });

  final ProPlanId initialPlan;
  final ProRepository? repository;
  final PaddleCheckout? checkout;

  /// How often the server is asked whether a payment has arrived.
  final Duration confirmEvery;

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
  static const dark = Color(0xFF14110A);

  static Color accent(ProPlanId id) => switch (id) {
        ProPlanId.free => ink,
        ProPlanId.pro => gold,
      };
}

class _ProPricingScreenState extends State<ProPricingScreen> {
  late ProPlanId _selected = widget.initialPlan;
  bool _yearly = true;

  ProPlan get _plan => ProPlan.all.firstWhere((p) => p.id == _selected);

  late final ProRepository _repository =
      widget.repository ?? ApiProRepository();
  late final PaddleCheckout _checkout = widget.checkout ?? PaddleCheckout();
  bool _isPro = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_checkStatus());
  }

  /// Shows "you have Pro" to those who do. A failure here is silent: pressing
  /// Upgrade asks again and reports it.
  Future<void> _checkStatus() async {
    if (!Session.isLoggedIn) return;
    try {
      final status = await _repository.status();
      if (mounted) setState(() => _isPro = status.isPro);
    } catch (_) {}
  }

  void _say(String message, {ToastKind kind = ToastKind.info}) {
    ScaffoldMessenger.of(context).toast(message, kind: kind);
  }

  Future<void> _upgrade() async {
    if (_plan.isFree) {
      await Navigator.of(context).maybePop();
      return;
    }
    if (!_checkout.isSupported) return _say(context.l10n.proComingSoon);
    if (!Session.isLoggedIn) {
      await requireAuth(
        context,
        reason: context.l10n.proSignInReason,
        action: _buy,
      );
      return;
    }
    await _buy();
  }

  Future<void> _buy() async {
    if (_busy || !mounted) return;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      final status = await _repository.status();
      if (!mounted) return;
      if (status.isPro) return setState(() => _isPro = true);
      final checkout = status.checkout;
      if (checkout == null) return _say(l10n.proComingSoon);
      final paid =
          await _checkout.open(checkout, yearly: _yearly, locale: locale);
      if (paid && mounted) await _confirm();
    } catch (_) {
      if (mounted) _say(l10n.proCheckoutFailed, kind: ToastKind.failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Paddle tells the server about a payment a moment after it is made.
  Future<void> _confirm() async {
    final l10n = context.l10n;
    _say(l10n.proPaymentPending);
    for (var attempt = 0; attempt < 10; attempt++) {
      await Future<void>.delayed(widget.confirmEvery);
      if (!mounted) return;
      try {
        if ((await _repository.status()).isPro) {
          if (!mounted) return;
          setState(() => _isPro = true);
          return _say(l10n.proWelcome, kind: ToastKind.done);
        }
      } catch (_) {} // The next attempt may get through.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = _Formats(Localizations.localeOf(context).toString());

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandLogo(height: 40, dark: true),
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
              fontWeight: FontWeight.w600,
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
              style: const TextStyle(color: _C.mute, fontSize: 15),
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
      owned: _isPro && !_plan.isFree,
      onUpgrade: _busy ? null : () => unawaited(_upgrade()),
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
      : _money = NumberFormat.simpleCurrency(locale: locale, name: 'USD'),
        _whole = NumberFormat.simpleCurrency(
            locale: locale, name: 'USD', decimalDigits: 0);

  final NumberFormat _money;
  final NumberFormat _whole;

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
                      fontWeight: FontWeight.w500,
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
      ProPlanId.pro => l10n.proLabel,
    };

String _planTag(AppLocalizations l10n, ProPlanId id) => switch (id) {
      ProPlanId.free => l10n.pricingTagFree,
      ProPlanId.pro => l10n.pricingTagPro,
    };

String _planLead(AppLocalizations l10n, ProPlanId id) => switch (id) {
      ProPlanId.free => l10n.pricingLeadFree,
      ProPlanId.pro => l10n.pricingLeadPro,
    };

/// What a plan includes, plus the promise of no stars.
List<String> _features(AppLocalizations l10n, ProPlan plan) => [
      l10n.pricingFeatNoStars,
      plan.isFree ? l10n.pricingFeatTaggedAds : l10n.proPerkNoAds,
      l10n.pricingFeatJoinChallenges,
    ];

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
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _planTag(l10n, plan.id),
                          style: const TextStyle(color: _C.mute, fontSize: 15),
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
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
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
          fontSize: 12,
          fontWeight: FontWeight.w500,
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
    required this.owned,
    required this.onUpgrade,
  });

  final ProPlan plan;
  final bool yearly;
  final _Formats fmt;
  final bool owned;
  final VoidCallback? onUpgrade;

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
                    plan.isFree ? l10n.pricingPanelFreeTitle : name,
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      color: _C.ink,
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _planLead(l10n, plan.id),
                    style: const TextStyle(
                        color: _C.mute, fontSize: 15, height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  for (final (i, f) in _features(l10n, plan).indexed)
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
                                fontSize: 15,
                                height: 1.4,
                                fontWeight:
                                    i == 0 ? FontWeight.w500 : FontWeight.w400,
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
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          billed,
                          textAlign: TextAlign.end,
                          style: const TextStyle(color: _C.mute, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('pro-pricing-cta'),
                      onPressed: owned ? null : onUpgrade,
                      style: FilledButton.styleFrom(
                        backgroundColor: plan.isFree ? _C.ink : accent,
                        foregroundColor: _C.dark,
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: Text(owned
                          ? l10n.proOwned
                          : plan.isFree
                              ? l10n.pricingCtaFree
                              : l10n.proUpgrade),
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
