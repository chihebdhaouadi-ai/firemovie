import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;

/// Somebody's face on a card. Without a picture, or until it is there, their
/// first letter on a ground of its own, which shows on a poster and on a card
/// that is new as well as on one that is read.
class NoticeFace extends StatelessWidget {
  const NoticeFace({
    super.key,
    required this.name,
    required this.size,
    this.url,
  });

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.alphaBlend(
            HomeLook.accent.withValues(alpha: .42), HomeLook.card),
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: HomeLook.text(size * .44,
            weight: FontWeight.w600, color: HomeLook.ink, height: 1),
      ),
    );
    final photo = (url?.isNotEmpty ?? false) ? absoluteApiUrl(url) : null;
    if (photo == null) return letter;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: photo,
          fit: BoxFit.cover,
          memCacheWidth: pixels,
          memCacheHeight: pixels,
          placeholder: (_, __) => letter,
          errorWidget: (_, __, ___) => letter,
        ),
      ),
    );
  }
}
