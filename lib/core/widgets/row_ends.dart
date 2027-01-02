import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../ios_motion.dart';
import '../l10n_context.dart';
import '../layout/window_size.dart';
import '../motion.dart';
import '../theme/app_icons.dart';
import '../theme/home_look.dart';
import 'ios_glass.dart';

/// Goes round a sideways row. Where there is a mouse the row thins out at the
/// ends it goes on past, and round glass buttons come up there to move it by
/// what is in sight. Nothing is cut off above or under it, so a lifted poster
/// keeps its shadow. Fingers get the row as it is.
class RowEnds extends StatefulWidget {
  const RowEnds({
    super.key,
    required this.controller,
    required this.child,
    this.artHeight,
    this.name,
    this.ground,
  });

  /// Of the row in [child].
  final ScrollController controller;

  /// How far down the pictures go, for the buttons to stand level with them;
  /// the whole row when left out.
  final double? artHeight;

  /// Before `-back` and `-next` in the buttons' keys.
  final String? name;

  /// What the row lies on; the page when left out.
  final Color? ground;
  final Widget child;

  @override
  State<RowEnds> createState() => _RowEndsState();
}

class _RowEndsState extends State<RowEnds> {
  bool _mouse = false;
  bool _focused = false;
  final _ends = ValueNotifier((before: 0.0, after: 0.0));

  static const _fade = 72.0;

  bool _measure(ScrollMetrics metrics) {
    if (metrics.axis == Axis.horizontal) {
      _ends.value = (
        before: metrics.extentBefore,
        after: metrics.extentAfter,
      );
    }
    return false;
  }

  void _page(int direction) {
    if (!widget.controller.hasClients) return;
    final position = widget.controller.position;
    final to = (position.pixels + direction * position.viewportDimension * .8)
        .clamp(0.0, position.maxScrollExtent);
    final time = calmMotion(const Duration(milliseconds: 560));
    if (time == Duration.zero) return widget.controller.jumpTo(to);
    unawaited(widget.controller
        .animateTo(to, duration: time, curve: IosMotion.smooth));
  }

  @override
  void dispose() {
    _ends.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isGlassLook(context) || !WindowSizeClass.of(context).hasSideNav) {
      return widget.child;
    }
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (note) => _measure(note.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (note) => _measure(note.metrics),
        child: MouseRegion(
          onEnter: (_) => setState(() => _mouse = true),
          onExit: (_) => setState(() => _mouse = false),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRect(clipper: const _Sideways(), child: widget.child),
              ValueListenableBuilder(
                valueListenable: _ends,
                builder: (context, ends, _) => Positioned.fill(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _shade(atStart: true, more: ends.before),
                      _shade(atStart: false, more: ends.after),
                      _button(context, back: true, more: ends.before),
                      _button(context, back: false, more: ends.after),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shade({required bool atStart, required double more}) {
    final ground = widget.ground ?? HomeLook.background;
    return PositionedDirectional(
      start: atStart ? -1 : null,
      end: atStart ? null : -1,
      top: -30,
      bottom: -30,
      width: _fade,
      child: IgnorePointer(
        child: Opacity(
          opacity: (more / 60).clamp(0, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: atStart
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                end: atStart
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                colors: [ground, ground.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    BuildContext context, {
    required bool back,
    required double more,
  }) {
    if (more <= 1) return const SizedBox.shrink();
    final l10n = context.l10n;
    final label = back ? l10n.shelfBack : l10n.shelfNext;
    final shown = _mouse || _focused;
    final name = widget.name;
    return PositionedDirectional(
      start: back ? 4 : null,
      end: back ? null : 4,
      top: 0,
      bottom: widget.artHeight == null ? 0 : null,
      height: widget.artHeight,
      child: Center(
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (on) => setState(() => _focused = on),
          child: AnimatedOpacity(
            duration: calmMotion(HomeLook.open),
            opacity: shown ? 1 : 0,
            child: AnimatedScale(
              duration: motionDuration(context, IosMotion.release),
              curve: IosMotion.spring,
              scale: shown ? 1 : .8,
              child: GlassSurface(
                radius: 24,
                child: CalmTap(
                  key: name == null
                      ? null
                      : ValueKey('$name-${back ? 'back' : 'next'}'),
                  onTap: () => _page(back ? -1 : 1),
                  radius: 24,
                  label: label,
                  tooltip: label,
                  builder: (context, _) => SizedBox.square(
                    dimension: 48,
                    child: Icon(
                      back
                          ? AppIcons.backFor(context)
                          : AppIcons.forwardFor(context),
                      size: 20,
                      color: HomeLook.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuts a row off at its sides only.
class _Sideways extends CustomClipper<Rect> {
  const _Sideways();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-2, -60, size.width + 2, size.height + 60);

  @override
  bool shouldReclip(_Sideways old) => false;
}
