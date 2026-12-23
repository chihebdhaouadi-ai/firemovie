import 'dart:typed_data';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/bee_face.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// Backgrounds a bee can have; dark enough for its white face.
enum BeeColor {
  sage(Color(0xFF41604B)),
  night(Color(0xFF27436B)),
  velvet(Color(0xFF8C2F39)),
  amber(Color(0xFFB4741E)),
  plum(Color(0xFF5E4B80)),
  ink(Color(0xFF3A3733));

  const BeeColor(this.value);

  final Color value;
}

@immutable
class BeeLook {
  const BeeLook({this.color = BeeColor.sage, this.prop = BeeProp.glasses3d});

  final BeeColor color;
  final BeeProp prop;

  @override
  bool operator ==(Object other) =>
      other is BeeLook && other.color == color && other.prop == prop;

  @override
  int get hashCode => Object.hash(color, prop);
}

/// Dress up a bee, or use a photo instead.
class FaceStep extends StatelessWidget {
  const FaceStep({
    super.key,
    required this.bee,
    required this.photo,
    required this.onBee,
    required this.onChoosePhoto,
    required this.onUseBee,
  });

  final BeeLook bee;
  final Uint8List? photo;
  final ValueChanged<BeeLook> onBee;
  final VoidCallback? onChoosePhoto;
  final VoidCallback onUseBee;

  static const _size = 176.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photo = this.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: photo == null
              ? BeePortrait(
                  size: _size, background: bee.color.value, prop: bee.prop)
              : ClipOval(
                  child: Image.memory(
                    photo,
                    key: const ValueKey('onboarding-photo'),
                    width: _size,
                    height: _size,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: _size,
                      height: _size,
                      color: HomeLook.soft,
                      child: Icon(BootstrapIcons.image, color: HomeLook.muted),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Center(
          child: CalmPill(
            icon: photo == null ? BootstrapIcons.camera : null,
            text: photo == null
                ? l10n.onboardingUploadPhoto
                : l10n.onboardingUseBee,
            tone: CalmPillTone.outline,
            onTap: photo == null ? onChoosePhoto : onUseBee,
          ),
        ),
        if (photo == null) ...[
          const SizedBox(height: 24),
          _label(l10n.onboardingBeeProp),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final prop in BeeProp.values)
                _choice(
                  name: l10n.beePropName(prop.name),
                  selected: prop == bee.prop,
                  onTap: () => onBee(BeeLook(color: bee.color, prop: prop)),
                  fill: bee.color.value,
                  child: Center(
                    child: BeeFace(
                      size: 34,
                      color: const Color(0xFFFFFFFF),
                      eyeColor: bee.color.value,
                      prop: prop,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _label(l10n.onboardingBeeColor),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in BeeColor.values)
                _choice(
                  name: l10n.beeColorName(color.name),
                  selected: color == bee.color,
                  onTap: () => onBee(BeeLook(color: color, prop: bee.prop)),
                  fill: color.value,
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: HomeLook.text(14,
                weight: FontWeight.w600, color: HomeLook.ink)),
      );

  /// A round choice; the chosen one has a ring.
  Widget _choice({
    required String name,
    required bool selected,
    required VoidCallback onTap,
    required Color fill,
    Widget? child,
  }) =>
      CalmTap(
        onTap: onTap,
        radius: 28,
        label: name,
        tooltip: name,
        selected: selected,
        builder: (context, hovered) => Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2,
              color: selected
                  ? HomeLook.ink
                  : hovered
                      ? HomeLook.muted
                      : HomeLook.ink.withValues(alpha: 0),
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
            child: child,
          ),
        ),
      );
}
