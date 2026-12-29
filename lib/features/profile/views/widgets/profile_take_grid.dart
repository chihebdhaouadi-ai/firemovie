import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/presentation/topic_detail_screen.dart';
import '../../../home/data/home_models.dart';
import 'profile_tile_overlay.dart';

/// Compact, tappable poster tiles used in the profile's Takes and Saved tabs.
class ProfileTakeGrid extends StatelessWidget {
  const ProfileTakeGrid({
    super.key,
    required this.items,
    required this.reviews,
    required this.keyPrefix,
  });

  final List<FeedItem> items;
  final ReviewRepository reviews;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 2 / 3,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return ProfileTakeTile(
            key: ValueKey('$keyPrefix-${item.take.id}'),
            item: item,
            reviews: reviews,
          );
        },
      );
}

class ProfileTakeTile extends StatelessWidget {
  const ProfileTakeTile({
    super.key,
    required this.item,
    required this.reviews,
  });

  final FeedItem item;
  final ReviewRepository reviews;

  void _open(BuildContext context) => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => TopicDetailScreen(item: item, repository: reviews),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final take = item.take;
    final poster = take.imageUrl ?? item.film.posterUrl;
    final content = take.title.trim().isNotEmpty ? take.title : take.body;
    final votes = take.votes.values.fold<int>(0, (sum, count) => sum + count);

    return Semantics(
      button: true,
      label: '${item.film.displayTitle}: $content',
      onTap: () => _open(context),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _open(context),
        child: ProfileTileOverlay(
            likes: votes,
            comments: take.commentCount,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (poster != null && poster.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: poster,
                    fit: BoxFit.cover,
                    fadeInDuration: motionDuration(
                        context, const Duration(milliseconds: 250)),
                    errorWidget: (_, __, ___) => _tileFallback(context),
                    placeholder: (_, __) => _tileFallback(context),
                  )
                else
                  _tileFallback(context),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xE6000000)],
                      stops: [.28, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '“$content”',
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.film.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFD8D8D8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )),
      ),
    );
  }

  Widget _tileFallback(BuildContext context) => ColoredBox(
        color: AppColors.surfaceRaised,
        child: Center(
          child: Icon(BootstrapIcons.camera_reels,
              color: AppColors.textMuted, size: 28),
        ),
      );
}
