import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../motion.dart';
import '../theme/app_theme.dart';

/// Window width from which a composer opens as a sheet over the page, with
/// its live preview beside it.
const double composerWideBreakpoint = 980;

/// Width of a composer's sheet on wide windows.
const double composerSheetWidth = 520;

/// A route for a composer (Create post, New list): it fades in and leaves
/// the page underneath drawn, so wide windows can blur it behind the sheet.
Route<T> composerRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (context, _, __) => builder(context),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );

/// The wide composer layout: the page blurred and dimmed behind, [preview]
/// centred on the left under [previewLabel], and [sheet] on the right. A
/// tap outside the sheet calls [onDismiss].
class ComposerOverlay extends StatelessWidget {
  const ComposerOverlay({
    super.key,
    required this.width,
    required this.previewLabel,
    required this.preview,
    required this.sheet,
    required this.onDismiss,
  });

  /// The window's width, from the caller's LayoutBuilder.
  final double width;
  final String previewLabel;
  final Widget preview;
  final Widget sheet;
  final VoidCallback onDismiss;

  static const _inset = 24.0;

  @override
  Widget build(BuildContext context) {
    final sheetWidth = math.min(composerSheetWidth, width - _inset * 2);
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey('composer-scrim'),
              behavior: HitTestBehavior.opaque,
              onTap: onDismiss,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: ColoredBox(color: Colors.black.withValues(alpha: .55)),
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            end: sheetWidth + _inset,
            // Only a picture of the result: taps go through to the scrim.
            child: IgnorePointer(
              child: SafeArea(
                child: _Stage(label: previewLabel, child: preview),
              ),
            ),
          ),
          PositionedDirectional(
            top: _inset,
            bottom: _inset,
            end: _inset,
            width: sheetWidth,
            child: SafeArea(
              child: ComposerSheetEntrance(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.outline),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .45),
                        blurRadius: 60,
                        offset: const Offset(0, 24),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: sheet,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The left side of the wide layout: the result, centred over the blurred
/// page.
class _Stage extends StatelessWidget {
  const _Stage({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white.withValues(alpha: .7),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// The sheet slides in from its edge as the composer opens.
class ComposerSheetEntrance extends StatelessWidget {
  const ComposerSheetEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!motionEnabled(context)) return child;
    final direction =
        Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(36 * (1 - t) * direction, 0),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A composer's steps as numbered circles joined by a line. Finished steps
/// turn into a check and can be tapped to go back to.
class ComposerStepBar extends StatelessWidget {
  const ComposerStepBar({
    super.key,
    required this.labels,
    required this.current,
    required this.done,
    required this.onTap,
    required this.semanticLabel,
    this.keyPrefix = 'composer-stepbar',
  });

  /// The steps' names, in order.
  final List<String> labels;

  /// The step on screen, from 0.
  final int current;

  /// Steps that are finished and can be gone back to.
  final Set<int> done;
  final ValueChanged<int> onTap;

  /// What a screen reader says for a step: (number, total, name).
  final String Function(int number, int total, String name) semanticLabel;

  /// Each dot is keyed `<keyPrefix>-<index>`.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Narrow sheets name only the step you are on.
        final compact = constraints.maxWidth < 360;
        return Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: i <= current
                          ? AppColors.accentGlow
                          : AppColors.outline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              _StepDot(
                key: ValueKey('$keyPrefix-$i'),
                number: i + 1,
                label: labels[i],
                semantics: semanticLabel(i + 1, labels.length, labels[i]),
                showLabel: !compact || i == current,
                state: i == current
                    ? _DotState.current
                    : done.contains(i)
                        ? _DotState.done
                        : _DotState.upcoming,
                onTap: done.contains(i) ? () => onTap(i) : null,
              ),
            ],
          ],
        );
      },
    );
  }
}

enum _DotState { current, done, upcoming }

class _StepDot extends StatelessWidget {
  const _StepDot({
    super.key,
    required this.number,
    required this.label,
    required this.semantics,
    required this.showLabel,
    required this.state,
    this.onTap,
  });

  final int number;
  final String label;
  final String semantics;
  final bool showLabel;
  final _DotState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentGlow;
    final (fill, border, ink) = switch (state) {
      _DotState.current => (accent, accent, AppColors.background),
      _DotState.done => (accent.withValues(alpha: .16), accent, accent),
      _DotState.upcoming => (
          Colors.transparent,
          AppColors.outline,
          AppColors.textMuted
        ),
    };
    return Semantics(
      button: onTap != null,
      selected: state == _DotState.current,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 1.5),
                ),
                child: state == _DotState.done
                    ? Icon(BootstrapIcons.check_lg, size: 14, color: ink)
                    : Text(
                        '$number',
                        style: TextStyle(
                          color: ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
              if (showLabel) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: state == _DotState.current
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A step's heading, one line on what it is for, then its fields.
class ComposerPane extends StatelessWidget {
  const ComposerPane({
    super.key,
    required this.lead,
    required this.sub,
    required this.children,
  });

  final String lead;
  final String sub;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            lead,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              height: 1.15,
              letterSpacing: -.3,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          sub,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}
