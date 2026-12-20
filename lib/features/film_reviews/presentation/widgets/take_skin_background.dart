import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/take_skin.dart';

/// The visible name of [skin].
String takeSkinLabel(AppLocalizations l10n, TakeSkin skin) => switch (skin) {
      TakeSkin.normal => l10n.takeSkinNormal,
      TakeSkin.electricThunder => l10n.takeSkinElectricThunder,
      TakeSkin.wizardExpress => l10n.takeSkinWizardExpress,
    };

/// The icon shown next to [skin]'s name, so the choice is not told by
/// color alone.
IconData takeSkinIcon(TakeSkin skin) => switch (skin) {
      TakeSkin.normal => BootstrapIcons.square,
      TakeSkin.electricThunder => BootstrapIcons.lightning_fill,
      TakeSkin.wizardExpress => BootstrapIcons.train_front_fill,
    };

/// How an animated skin looks: its Lottie scene, the gradient behind it,
/// the edge and glow around the card, and the scrim that keeps text readable.
class _LottieSkinStyle {
  const _LottieSkinStyle({
    required this.asset,
    required this.stillProgress,
    required this.colors,
    required this.edge,
    required this.shadow,
    required this.scrim,
    this.scrimStops,
    this.alignment = Alignment.topCenter,
    this.fit = BoxFit.cover,
    this.bottomInset = 0,
  });

  final String asset;

  /// Frame shown when motion is reduced, as a fraction of the loop.
  final double stillProgress;
  final List<Color> colors;
  final Color edge;
  final Color shadow;

  /// Top-to-bottom veil over the scene that keeps text readable.
  final List<Color> scrim;
  final List<double>? scrimStops;
  final Alignment alignment;
  final BoxFit fit;

  /// Extra space under the text, so it sits mostly above a scene drawn
  /// along the bottom of the card.
  final double bottomInset;
}

/// Lightning over a night sky; the still frame has a bolt lit.
_LottieSkinStyle get _thunderStyle => _LottieSkinStyle(
      asset: 'assets/lottie/skin_electric_thunder.json',
      stillProgress: 16 / 90,
      colors: [
        themed(const Color(0xFF0B1633), const Color(0xFFD8E2F7)),
        themed(const Color(0xFF1B1140), const Color(0xFFE0D8F2)),
      ],
      edge: themed(const Color(0x805CE1FF), const Color(0x993A7BD5)),
      shadow: themed(const Color(0x402F8CFF), const Color(0x332F6FD6)),
      scrim: [
        themed(const Color(0x260A0E1F), const Color(0x1AF2EEE6)),
        themed(const Color(0xA60A0E1F), const Color(0x8CF2EEE6)),
      ],
    );

/// The painted Wizard Express scene (a castle at sunset and a red steam
/// train on a viaduct), animated in Lottie. It sits along the bottom of the
/// card at full width; the painting's own sky colour fills the card above
/// it, and a veil over the top keeps the text readable. The still frame is
/// mid-loop, with the lamps lit and steam rising.
_LottieSkinStyle get _expressStyle => _LottieSkinStyle(
      asset: 'assets/lottie/skin_wizard_express.json',
      stillProgress: 0.35,
      alignment: Alignment.bottomCenter,
      fit: BoxFit.fitWidth,
      bottomInset: 76,
      colors: const [Color(0xFF322B7D), Color(0xFF322B7D)],
      edge: themed(const Color(0x99FFB54D), const Color(0x99C2552B)),
      shadow: themed(const Color(0x40FF8A3D), const Color(0x40B4532C)),
      scrim: [
        themed(const Color(0xD91E1A4D), const Color(0xEDF6F0F8)),
        themed(const Color(0x731E1A4D), const Color(0x99F6F0F8)),
        themed(const Color(0x001E1A4D), const Color(0x00F6F0F8)),
      ],
      scrimStops: const [0, 0.36, 0.66],
    );

/// Draws [child] on the take card background [skin].
///
/// [TakeSkin.normal] returns [child] untouched (the plain card look), unless
/// [framed] asks for a visible card around it. Animated skins
/// ([TakeSkin.electricThunder], [TakeSkin.wizardExpress]) play their loop
/// behind [child], or a still frame when the system asks to reduce motion.
class TakeSkinBackground extends StatelessWidget {
  const TakeSkinBackground({
    super.key,
    required this.skin,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.framed = false,
    this.animate = true,
    this.sceneInset = true,
  });

  final TakeSkin skin;
  final Widget child;

  /// Space between the skin's edge and [child] (not used for a bare normal
  /// skin).
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  /// Whether a normal skin gets its own card surface (previews and pickers).
  final bool framed;

  /// Whether an animated skin plays. When false, or when the system asks to
  /// reduce motion, a still frame is shown.
  final bool animate;

  /// Whether text is lifted above a scene drawn along the card's bottom.
  /// Off for the small swatches in the picker.
  final bool sceneInset;

  @override
  Widget build(BuildContext context) {
    return switch (skin) {
      TakeSkin.normal when !framed => child,
      TakeSkin.normal => DecoratedBox(
          decoration: BoxDecoration(
            color: LuxeColors.surface2,
            borderRadius: borderRadius,
            border: Border.all(color: LuxeColors.hair),
          ),
          child: Padding(padding: padding, child: child),
        ),
      TakeSkin.electricThunder => _LottieSkinBackground(
          style: _thunderStyle,
          animate: animate,
          sceneInset: sceneInset,
          padding: padding,
          borderRadius: borderRadius,
          child: child,
        ),
      TakeSkin.wizardExpress => _LottieSkinBackground(
          style: _expressStyle,
          animate: animate,
          sceneInset: sceneInset,
          padding: padding,
          borderRadius: borderRadius,
          child: child,
        ),
    };
  }
}

class _LottieSkinBackground extends StatelessWidget {
  const _LottieSkinBackground({
    required this.style,
    required this.child,
    required this.padding,
    required this.borderRadius,
    required this.animate,
    required this.sceneInset,
  });

  final _LottieSkinStyle style;
  final bool sceneInset;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final inheritedReduceMotion = MediaQuery.disableAnimationsOf(context);
    final reduceMotion = kIsWeb
        ? WidgetsBinding
            .instance.platformDispatcher.accessibilityFeatures.disableAnimations
        : inheritedReduceMotion;
    final still = !animate || reduceMotion;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: style.colors,
        ),
        border: Border.all(color: style.edge),
        boxShadow: [BoxShadow(color: style.shadow, blurRadius: 18)],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: Lottie.asset(
                      style.asset,
                      animate: !still,
                      repeat: !still,
                      fit: style.fit,
                      alignment: style.alignment,
                      controller: still
                          ? AlwaysStoppedAnimation(style.stillProgress)
                          : null,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
            // Keeps the text readable over the moving scene.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: style.scrim,
                      stops: style.scrimStops,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: padding.add(
                EdgeInsets.only(bottom: sceneInset ? style.bottomInset : 0),
              ),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Lets the author pick a card skin; each option shows the skin itself.
///
/// Only the first row shows at first; "See more" opens the rest. A selected
/// skin from the hidden rows keeps the list open, so the choice stays visible.
class TakeSkinPicker extends StatefulWidget {
  const TakeSkinPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final TakeSkin selected;
  final ValueChanged<TakeSkin> onChanged;
  final bool enabled;

  /// How many skins show before "See more".
  static const collapsedCount = 2;

  @override
  State<TakeSkinPicker> createState() => _TakeSkinPickerState();
}

class _TakeSkinPickerState extends State<TakeSkinPicker> {
  late bool _expanded =
      TakeSkin.values.indexOf(widget.selected) >= TakeSkinPicker.collapsedCount;

  @override
  Widget build(BuildContext context) {
    const gap = 10.0;
    final l10n = context.l10n;
    const all = TakeSkin.values;
    final hidden = all.length - TakeSkinPicker.collapsedCount;
    final shown = _expanded || hidden <= 0
        ? all
        : all.take(TakeSkinPicker.collapsedCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Two per row, so each option keeps room for its name.
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final skin in shown)
                  SizedBox(
                    width: width,
                    child: _SkinOption(
                      skin: skin,
                      selected: skin == widget.selected,
                      onTap:
                          widget.enabled ? () => widget.onChanged(skin) : null,
                    ),
                  ),
              ],
            );
          },
        ),
        if (hidden > 0)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('take-skin-see-more'),
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(
                _expanded
                    ? BootstrapIcons.chevron_up
                    : BootstrapIcons.chevron_down,
                size: 14,
              ),
              label: Text(
                _expanded ? l10n.takeSkinSeeLess : l10n.takeSkinSeeMore(hidden),
              ),
            ),
          ),
      ],
    );
  }
}

class _SkinOption extends StatelessWidget {
  const _SkinOption({
    required this.skin,
    required this.selected,
    required this.onTap,
  });

  final TakeSkin skin;
  final bool selected;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final label = takeSkinLabel(context.l10n, skin);

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: _radius,
            border: Border.all(
              color: selected ? LuxeColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: TakeSkinBackground(
            skin: skin,
            framed: true,
            // A still swatch; the live preview shows the skin moving.
            animate: false,
            sceneInset: false,
            borderRadius: const BorderRadius.all(Radius.circular(11)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Icon(takeSkinIcon(skin), size: 20, color: LuxeColors.text),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      BootstrapIcons.check_circle_fill,
                      size: 20,
                      color: LuxeColors.accentHi,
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

/// A live look at the take as others will see it: [text] (or a placeholder
/// while empty) on the chosen [skin].
class TakeSkinPreview extends StatelessWidget {
  const TakeSkinPreview({super.key, required this.skin, required this.text});

  final TakeSkin skin;
  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trimmed = text.trim();
    final empty = trimmed.isEmpty;

    return TakeSkinBackground(
      skin: skin,
      framed: true,
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            empty ? l10n.takeSkinPreviewEmpty : l10n.reviewQuote(trimmed),
            maxLines: 6,
            overflow: TextOverflow.fade,
            style: TextStyle(
              color: empty ? LuxeColors.muted : LuxeColors.text,
              fontSize: 15,
              height: 1.5,
              fontStyle: empty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ),
      ),
    );
  }
}
