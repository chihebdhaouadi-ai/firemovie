import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/show_spoilers.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// Words nobody has asked to see yet: out of focus, with a small glass button
/// on them. A tap brings them into focus, then [onShown] is called.
class OutOfFocus extends StatefulWidget {
  const OutOfFocus({super.key, required this.child, required this.onShown});

  /// The spoiler itself, or the first lines of it.
  final Widget child;
  final VoidCallback onShown;

  @override
  State<OutOfFocus> createState() => _OutOfFocusState();
}

class _OutOfFocusState extends State<OutOfFocus>
    with SingleTickerProviderStateMixin {
  /// Far enough out that even a headline cannot be read.
  static const _blur = 12.0;

  /// 0 out of focus, 1 sharp.
  late final _focus = AnimationController(vsync: this);
  bool _asked = false;

  Future<void> _show() async {
    if (_asked) return;
    _asked = true;
    _focus.duration = calmMotion(const Duration(milliseconds: 420));
    if (_focus.duration == Duration.zero) {
      _focus.value = 1;
    } else {
      await _focus
          .animateTo(1, curve: Curves.easeInOutCubic)
          .orCancel
          .catchError((_) {});
    }
    if (mounted) widget.onShown();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CalmTap(
      onTap: _show,
      radius: 14,
      label: '${l10n.spoilerAlert}. ${l10n.homeSpoilerShow}',
      builder: (context, hovered) => AnimatedBuilder(
        animation: _focus,
        // Neither a pointer nor a screen reader gets to the words before.
        child: IgnorePointer(child: ExcludeSemantics(child: widget.child)),
        builder: (context, words) {
          final blur = _blur * (1 - _focus.value);
          return ConstrainedBox(
            // The button fits over a single line too.
            constraints: const BoxConstraints(minHeight: 76),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ImageFiltered(
                    enabled: blur > .05,
                    // No hard edge: the blur runs out into the page.
                    imageFilter: ImageFilter.blur(
                        sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal),
                    child: words,
                  ),
                ),
                Opacity(
                  opacity: (1 - _focus.value * 2.5).clamp(0.0, 1.0),
                  child: _GlassPill(hovered: hovered),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.hovered});

  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shape = BorderRadius.circular(22);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: const [
              BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 24,
                  offset: Offset(0, 6)),
            ],
          ),
          child: ClipRRect(
            borderRadius: shape,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: AnimatedContainer(
                duration: calmMotion(HomeLook.hover),
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: themed(
                    Colors.white.withValues(alpha: hovered ? .2 : .12),
                    Colors.white.withValues(alpha: hovered ? .92 : .72),
                  ),
                  borderRadius: shape,
                  border: Border.all(
                    color: themed(
                        const Color(0x33FFFFFF), const Color(0xF2FFFFFF)),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(BootstrapIcons.eye_slash,
                        size: 17, color: HomeLook.muted),
                    const SizedBox(width: 9),
                    Text(l10n.spoilerAlert,
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.ink)),
                    const SizedBox(width: 16),
                    Text(l10n.homeSpoilerShow,
                        style: HomeLook.text(15,
                            weight: FontWeight.w600, color: HomeLook.accent)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps [child] out of focus while [hidden]. A tap reveals it for as long as
/// this widget lives; the reveal is not remembered.
class SpoilerShield extends StatefulWidget {
  const SpoilerShield({super.key, required this.hidden, required this.child});

  /// Whether the content is a spoiler the reader has not chosen to see.
  final bool hidden;
  final Widget child;

  @override
  State<SpoilerShield> createState() => _SpoilerShieldState();
}

class _SpoilerShieldState extends State<SpoilerShield>
    with FollowsShowSpoilers {
  bool _revealed = false;

  @override
  void didUpdateWidget(SpoilerShield oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A take newly marked as a spoiler hides again.
    if (widget.hidden && !oldWidget.hidden) _revealed = false;
  }

  @override
  Widget build(BuildContext context) =>
      !widget.hidden || _revealed || showSpoilers
          ? widget.child
          : OutOfFocus(
              key: const Key('spoiler-reveal'),
              onShown: () => setState(() => _revealed = true),
              child: widget.child,
            );
}

/// The author's required answer to "Does it have spoilers?". [value] is
/// null until they pick one.
class SpoilerChoice extends StatelessWidget {
  const SpoilerChoice({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.showError = false,
  });

  final bool? value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  /// Whether to remind the author that the answer is still missing.
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget option(bool spoiler, IconData icon, String label) {
      final selected = value == spoiler;
      return Expanded(
        child: ChoiceChip(
          key: Key(spoiler ? 'spoiler-yes' : 'spoiler-no'),
          selected: selected,
          showCheckmark: false,
          avatar: Icon(
            selected ? BootstrapIcons.check_circle_fill : icon,
            size: 18,
            color: selected ? LuxeColors.accentHi : LuxeColors.muted,
          ),
          label: SizedBox(width: double.infinity, child: Text(label)),
          onSelected: enabled ? (_) => onChanged(spoiler) : null,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.takeSpoilerTitle,
          style: TextStyle(
            color: LuxeColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: .3,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            option(false, BootstrapIcons.eye_fill, l10n.takeSpoilerNo),
            const SizedBox(width: 10),
            option(true, BootstrapIcons.eye_slash_fill, l10n.topicSpoilerLabel),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          liveRegion: showError,
          child: Text(
            value == true
                ? l10n.takeSpoilerBlurNote
                : showError
                    ? l10n.takeSpoilerRequired
                    : l10n.takeSpoilerHint,
            style: TextStyle(
              color: showError && value == null
                  ? LuxeColors.accentHi
                  : LuxeColors.muted,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
