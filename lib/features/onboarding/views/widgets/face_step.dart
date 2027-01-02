import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/bee_portrait.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// What the choices under the bee change.
enum _Part { prop, mood, skin, backdrop }

/// Dress up a bee, or use a photo instead. One part at a time, so the bee stays
/// in view while its look changes.
class FaceStep extends StatefulWidget {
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

  @override
  State<FaceStep> createState() => _FaceStepState();
}

class _FaceStepState extends State<FaceStep> {
  double get _size => isGlassLook(context) ? 176 : 208;
  static final _random = math.Random();

  _Part _part = _Part.prop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photo = widget.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: IosPop(
            on: photo ?? widget.bee,
            child: photo == null
                ? BeePortrait(
                    key: const ValueKey('onboarding-bee'),
                    size: _size,
                    look: widget.bee,
                  )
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
                        child:
                            Icon(BootstrapIcons.image, color: HomeLook.muted),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            if (photo == null)
              CalmPill(
                icon: BootstrapIcons.shuffle,
                text: l10n.onboardingBeeSurprise,
                tone: isGlassLook(context)
                    ? CalmPillTone.soft
                    : CalmPillTone.outline,
                onTap: () {
                  if (isGlassLook(context)) HapticFeedback.lightImpact();
                  widget.onBee(BeeLook.random(_random, not: widget.bee));
                },
              ),
            CalmPill(
              icon: photo == null ? BootstrapIcons.camera : null,
              text: photo == null
                  ? l10n.onboardingUploadPhoto
                  : l10n.onboardingUseBee,
              tone: isGlassLook(context)
                  ? CalmPillTone.soft
                  : CalmPillTone.outline,
              onTap: photo == null ? widget.onChoosePhoto : widget.onUseBee,
            ),
          ],
        ),
        if (photo == null) ...[
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final part in _Part.values)
                _tab(
                  part,
                  switch (part) {
                    _Part.prop => l10n.onboardingBeeProp,
                    _Part.mood => l10n.onboardingBeeMood,
                    _Part.skin => l10n.onboardingBeeSkin,
                    _Part.backdrop => l10n.onboardingBeeColor,
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: _arriving(switch (_part) {
              _Part.prop => [
                  for (final prop in BeeProp.values)
                    _choice(l10n.beePropName(prop.name),
                        widget.bee.copyWith(prop: prop)),
                ],
              _Part.mood => [
                  for (final mood in BeeMood.values)
                    // Without glasses, which would hide the eyes.
                    _choice(l10n.beeMoodName(mood.name),
                        widget.bee.copyWith(mood: mood),
                        bare: true),
                ],
              _Part.skin => [
                  for (final skin in BeeSkin.values)
                    _choice(l10n.beeSkinName(skin.name),
                        widget.bee.copyWith(skin: skin)),
                ],
              _Part.backdrop => [
                  for (final backdrop in BeeBackdrop.values)
                    _choice(l10n.beeColorName(backdrop.name),
                        widget.bee.copyWith(backdrop: backdrop)),
                ],
            }),
          ),
        ],
      ],
    );
  }

  /// iPhone: the choices of a part come in one after the other.
  List<Widget> _arriving(List<Widget> choices) => [
        for (final (index, choice) in choices.indexed)
          IosAppear(
            key: ValueKey((_part, index)),
            index: index,
            rise: 10,
            child: choice,
          ),
      ];

  /// Narrower than a pill, so all four fit side by side on phones.
  Widget _tab(_Part part, String name) {
    final on = part == _part;
    return CalmTap(
      onTap: () => setState(() => _part = part),
      radius: 22,
      selected: on,
      builder: (context, hovered) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: on || hovered ? HomeLook.soft : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            name,
            style: HomeLook.text(15,
                weight: FontWeight.w500,
                color: on ? HomeLook.ink : HomeLook.muted),
          ),
        ),
      ),
    );
  }

  /// The bee as it would look; the chosen one has a ring.
  Widget _choice(String name, BeeLook look, {bool bare = false}) {
    final selected = look == widget.bee;
    return CalmTap(
      onTap: () {
        if (isGlassLook(context)) HapticFeedback.selectionClick();
        widget.onBee(look);
      },
      radius: 34,
      label: name,
      tooltip: name,
      selected: selected,
      builder: (context, hovered) => Container(
        width: 68,
        height: 68,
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
        child: BeePortrait(
          size: 56,
          look: bare ? look.copyWith(prop: BeeProp.none) : look,
        ),
      ),
    );
  }
}
