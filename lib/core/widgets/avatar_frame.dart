import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../stable_image_key.dart';

/// A round avatar: the photo, or an initial without one.
class AvatarFrame extends StatelessWidget {
  const AvatarFrame({
    super.key,
    required this.size,
    this.avatarUrl,
    this.initial = '',
    this.backgroundColor,
    this.ringWidth = 0,
    this.ringColor,
  });

  final double size;
  final String? avatarUrl;
  final String initial;

  /// Fill behind the avatar; defaults to [AppColors.surfaceRaised].
  final Color? backgroundColor;

  /// Width of a thin ring around the photo.
  final double ringWidth;

  /// Ring colour; defaults to [AppColors.accentGlow].
  final Color? ringColor;

  @override
  Widget build(BuildContext context) => _Face(
        size: size,
        avatarUrl: avatarUrl,
        initial: initial,
        backgroundColor: backgroundColor ?? AppColors.surfaceRaised,
        ringWidth: ringWidth,
        ringColor: ringColor ?? AppColors.accentGlow,
      );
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
              errorWidget: (context, url, error) => Center(
                child: Text(
                  letter,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: ink,
                    fontSize: size * 0.38,
                  ),
                ),
              ),
            ),
    );
  }
}
