import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../avatar_frames.dart';
import '../theme/app_theme.dart';
import '../stable_image_key.dart';

/// A round avatar. People's photos are plain; only where a frame is shown as a
/// prize is it drawn around the circle ([framed]). Its artwork is sized and
/// shifted from its measured opening ([frameOpening]) so it always wraps the
/// circle, whatever the size.
class AvatarFrame extends StatelessWidget {
  const AvatarFrame({
    super.key,
    required this.size,
    this.frame,
    this.avatarUrl,
    this.initial = '',
    this.backgroundColor,
    this.animate = true,
    this.ringWidth,
    this.framed = false,
    this.ringColor,
  });

  /// Diameter of the avatar itself (the frame overlays a bigger area).
  final double size;

  /// Frame key such as `explorer` or `gold`. Null falls back to the default.
  final String? frame;
  final String? avatarUrl;
  final String initial;

  /// Fill behind the avatar; defaults to [AppColors.surfaceRaised].
  final Color? backgroundColor;
  final bool animate;

  /// Width of the thin ring around the photo: none, or 2 inside a frame.
  final double? ringWidth;

  /// Draws [frame] around the circle, to show it as a prize.
  final bool framed;

  /// Colour of the thin ring around the photo, inside the frame.
  /// Ring colour; defaults to [AppColors.accentGlow].
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    final frameKey = frameKeyOrDefault(frame);
    final overlay = frameArtSize(frameKey, size);

    final face = _Face(
      size: size,
      avatarUrl: avatarUrl,
      initial: initial,
      backgroundColor: backgroundColor ?? AppColors.surfaceRaised,
      ringWidth: framed && framePaintsEdge(frameKey)
          ? 0
          : ringWidth ?? (framed ? 2 : 0),
      ringColor: ringColor ?? AppColors.accentGlow,
    );
    if (!framed) return face;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          face,
          IgnorePointer(
            child: Transform.translate(
              offset: frameArtShift(frameKey, size),
              child: OverflowBox(
                maxWidth: overlay,
                maxHeight: overlay,
                child: Lottie.asset(
                  'assets/lottie/frame_$frameKey.json',
                  width: overlay,
                  height: overlay,
                  fit: BoxFit.contain,
                  repeat: animate,
                  animate: animate,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The plain round avatar: photo when available, otherwise the initial.
class _Face extends StatelessWidget {
  const _Face({
    required this.size,
    required this.avatarUrl,
    required this.initial,
    required this.backgroundColor,
    required this.ringWidth,
    required this.ringColor,
  });

  final double size;
  final String? avatarUrl;
  final String initial;
  final Color backgroundColor;
  final double ringWidth;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    final theme = Theme.of(context);
    final letter = initial.isEmpty ? '' : initial.substring(0, 1).toUpperCase();
    // White does not show on the pale grounds of the light theme, nor on sage.
    // At this luminance white and black read equally well.
    final ink = backgroundColor.computeLuminance() > .18
        ? const Color(0xFF1F1E1B)
        : Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: ringWidth > 0
            ? Border.all(color: ringColor, width: ringWidth)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: url == null || url.isEmpty
          ? Text(
              letter,
              style: theme.textTheme.titleMedium?.copyWith(
                color: ink,
                fontSize: size * 0.38,
                fontWeight: FontWeight.w600,
              ),
            )
          : CachedNetworkImage(
              imageUrl: url,
              cacheKey: stableImageKey(url),
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorWidget: (context, url, error) => Text(
                letter,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: ink,
                  fontSize: size * 0.38,
                ),
              ),
            ),
    );
  }
}
