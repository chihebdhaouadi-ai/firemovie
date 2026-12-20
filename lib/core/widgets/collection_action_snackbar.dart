import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

const collectionToastDuration = Duration(seconds: 5);
const _darkSuccessColor = Color(0xFF34D399);
const _darkSuccessForeground = Color(0xFF05261B);
const _lightSuccessColor = Color(0xFF0B5D3B);

SnackBar collectionActionSnackBar({
  required BuildContext context,
  required String statusLabel,
  required String title,
  required String undoLabel,
  required VoidCallback onUndo,
  VoidCallback? onVisible,
  String? posterUrl,
  String? subtitle,
}) {
  final palette = AppPalette.of(context);
  final contentKey = GlobalKey<_CollectionActionToastContentState>();
  final width = (MediaQuery.sizeOf(context).width - 32).clamp(0.0, 520.0);

  return SnackBar(
    content: _CollectionActionToastContent(
      key: contentKey,
      statusLabel: statusLabel,
      title: title,
      subtitle: subtitle,
      posterUrl: posterUrl,
      undoLabel: undoLabel,
      onUndo: onUndo,
    ),
    backgroundColor: palette.surfaceRaised,
    elevation: 16,
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        color: Color.lerp(palette.surfaceRaised, palette.textPrimary, 0.12)!,
      ),
    ),
    behavior: SnackBarBehavior.floating,
    width: width.toDouble(),
    duration: collectionToastDuration,
    persist: true,
    showCloseIcon: false,
    onVisible: () {
      contentKey.currentState?.startTimer();
      onVisible?.call();
    },
  );
}

class _CollectionActionToastContent extends StatefulWidget {
  const _CollectionActionToastContent({
    super.key,
    required this.statusLabel,
    required this.title,
    required this.undoLabel,
    required this.onUndo,
    this.subtitle,
    this.posterUrl,
  });

  final String statusLabel;
  final String title;
  final String? subtitle;
  final String? posterUrl;
  final String undoLabel;
  final VoidCallback onUndo;

  @override
  State<_CollectionActionToastContent> createState() =>
      _CollectionActionToastContentState();
}

class _CollectionActionToastContentState
    extends State<_CollectionActionToastContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(vsync: this);
  Timer? _timer;
  Duration _remaining = collectionToastDuration;
  Duration _segmentDuration = collectionToastDuration;
  bool _started = false;
  bool _paused = false;
  bool _mouseHovering = false;
  bool _pointerActive = false;
  bool _accessibleNavigation = false;

  void startTimer() {
    if (_started) return;
    _started = true;
    _accessibleNavigation =
        MediaQuery.maybeOf(context)?.accessibleNavigation ?? false;
    if (_accessibleNavigation) return;
    _resumeTimer();
  }

  void _resumeTimer() {
    if (_remaining <= Duration.zero) {
      _dismiss(SnackBarClosedReason.timeout);
      return;
    }

    _paused = false;
    _segmentDuration = _remaining;
    _progress.animateTo(
      1,
      duration: _segmentDuration,
      curve: Curves.linear,
    );
    _timer = Timer(_segmentDuration, () {
      if (mounted) _dismiss(SnackBarClosedReason.timeout);
    });
  }

  void _pauseTimer() {
    if (!_started || _paused || _accessibleNavigation) return;
    _paused = true;
    final elapsed = _progress.lastElapsedDuration ?? Duration.zero;
    _remaining = _segmentDuration - elapsed;
    if (_remaining.isNegative) _remaining = Duration.zero;
    _timer?.cancel();
    _progress.stop();
  }

  void _resumeWhenPointerLeaves() {
    if (!_mouseHovering && !_pointerActive && _paused) {
      _resumeTimer();
    }
  }

  void _dismiss(SnackBarClosedReason reason) {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar(reason: reason);
  }

  void _undo() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    widget.onUndo();
    messenger?.hideCurrentSnackBar(reason: SnackBarClosedReason.action);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final posterUrl = widget.posterUrl;
    final successColor =
        palette.isDark ? _darkSuccessColor : _lightSuccessColor;
    final successForeground =
        palette.isDark ? _darkSuccessForeground : Colors.white;

    return MouseRegion(
      key: const ValueKey('collection-action-toast'),
      onEnter: (_) {
        _mouseHovering = true;
        _pauseTimer();
      },
      onExit: (_) {
        _mouseHovering = false;
        _resumeWhenPointerLeaves();
      },
      child: Listener(
        onPointerDown: (_) {
          _pointerActive = true;
          _pauseTimer();
        },
        onPointerUp: (_) {
          _pointerActive = false;
          _resumeWhenPointerLeaves();
        },
        onPointerCancel: (_) {
          _pointerActive = false;
          _resumeWhenPointerLeaves();
        },
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 6, 12),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: SizedBox(
                        width: 48,
                        height: 72,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(color: palette.surface),
                            if (posterUrl != null && posterUrl.isNotEmpty)
                              Image.network(
                                posterUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _PosterFallback(
                                  color: palette.surface,
                                  iconColor: palette.textMuted,
                                ),
                              )
                            else
                              _PosterFallback(
                                color: palette.surface,
                                iconColor: palette.textMuted,
                              ),
                            PositionedDirectional(
                              end: 2,
                              bottom: 2,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: successColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: palette.surfaceRaised,
                                    width: 1.5,
                                  ),
                                ),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: successForeground,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.statusLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: successColor,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        if (widget.subtitle case final subtitle?
                            when subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: palette.textMuted,
                                    ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: palette.accentGlow,
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _undo,
                    child: Text(widget.undoLabel),
                  ),
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => _dismiss(SnackBarClosedReason.dismiss),
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 44,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => LinearProgressIndicator(
                    value: 1 - _progress.value,
                    minHeight: 3,
                    color: successColor,
                    backgroundColor: successColor.withAlpha(40),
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

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({required this.color, required this.iconColor});

  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Icon(Icons.local_movies_outlined, color: iconColor, size: 20),
      ),
    );
  }
}
