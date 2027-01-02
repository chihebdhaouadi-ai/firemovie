import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../find/views/widgets/empty_error_views.dart';
import '../../home/data/home_models.dart';
import '../../home/views/widgets/feed_take_card.dart';
import '../data/browse_repository.dart';
import '../../home/views/widgets/calm/calm_posts.dart';
import '../../home/views/widgets/calm/post_ground.dart';
import '../../home/views/widgets/calm/titled_page.dart';

/// The top 100 takes of all time, or only those of one [tag]
/// (polls, conversations, scenes, questions).
class BrowseTakesScreen extends StatefulWidget {
  const BrowseTakesScreen({
    super.key,
    required this.title,
    this.tag,
    this.repository,
    this.reviews,
  });

  final String title;
  final TakeTag? tag;
  final BrowseRepository? repository;
  final ReviewRepository? reviews;

  @override
  State<BrowseTakesScreen> createState() => _BrowseTakesScreenState();
}

class _BrowseTakesScreenState extends State<BrowseTakesScreen> {
  late final BrowseRepository _repository =
      widget.repository ?? ApiBrowseRepository();
  late Future<List<FeedItem>> _takes = _load();

  Future<List<FeedItem>> _load() => _repository.fetchTopTakes(tag: widget.tag);

  void _retry() => setState(() => _takes = _load());

  @override
  Widget build(BuildContext context) => FutureBuilder<List<FeedItem>>(
        future: _takes,
        builder: (context, snapshot) {
          final items = snapshot.data;
          final glass = isGlassLook(context);
          return TitledPage(
            title: widget.title,
            maxWidth: glass ? PageWidth.main : PageWidth.column,
            slivers: [
              if (snapshot.hasError)
                TitledPageNote(child: SearchError(onRetry: _retry))
              else if (items == null)
                const SliverToBoxAdapter(
                    child: ShimmerLoading(LoadingShape.posts))
              else if (items.isEmpty)
                TitledPageNote(
                  child: FindMessageView(
                    icon: BootstrapIcons.chat_square_text,
                    title: context.l10n.browseTakesEmpty,
                  ),
                )
              else
                SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, _) =>
                      SizedBox(height: glass ? PostGround.gapOf(context) : 8),
                  itemBuilder: (context, index) => glass
                      ? _post(items[index])
                      : FeedTakeCard(
                          key: ValueKey(items[index].take.id),
                          item: items[index],
                          heroScope: 'browse-${widget.title}',
                          reviews: widget.reviews,
                        ),
                ),
            ],
          );
        },
      );

  late final ReviewRepository _reviews =
      widget.reviews ?? ApiReviewRepository();

  /// As on Explore.
  Widget _post(FeedItem item) => PostGround(
        key: ValueKey(item.take.id),
        flush: true,
        onTap: () => openPost(context, item, _reviews),
        child: CalmPost(item: item, reviews: _reviews),
      );
}
