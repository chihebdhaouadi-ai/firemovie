import 'package:flutter/material.dart';

import '../../../../core/layout/window_size.dart';
import '../../../../features/home/views/explore_link.dart';
import '../../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../../features/home/views/widgets/calm/ios_parts.dart';
import '../../../../core/l10n_context.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/take_tag.dart';
import '../../../home/data/home_models.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../../home/views/widgets/collections/list_shelf.dart' show ListWall;
import 'profile_loading.dart';
import 'profile_takes.dart';

/// The takes, topics and lists someone saved, on their own profile, one kind
/// at a time.
/// What can be saved.
enum _Kind { takes, topics, lists }

class ProfileSavedGrid extends StatefulWidget {
  const ProfileSavedGrid({super.key, this.reviews, this.movieLists});
  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;

  @override
  State<ProfileSavedGrid> createState() => _ProfileSavedGridState();
}

class _ProfileSavedGridState extends State<ProfileSavedGrid> {
  late final _reviews = widget.reviews ?? ApiReviewRepository();
  late final _lists = widget.movieLists ?? ApiMovieListRepository();
  late Future<(List<FeedItem>, List<MovieList>)> _data = _load();
  _Kind? _chosen;

  Future<(List<FeedItem>, List<MovieList>)> _load() async {
    final results = await Future.wait<Object>([
      _reviews.fetchSavedTakes(),
      _lists.fetchSaved(),
    ]);
    return (results[0] as List<FeedItem>, results[1] as List<MovieList>);
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<(List<FeedItem>, List<MovieList>)>(
        future: _data,
        builder: (context, snapshot) {
          final l10n = context.l10n;
          if (snapshot.hasError) {
            return CalmEmpty(
              text: l10n.homeSectionErrorTitle,
              action: l10n.profileRetry,
              onAction: () => setState(() {
                _data = _load();
              }),
            );
          }
          if (!snapshot.hasData) return const ProfileLoading();
          final (posts, lists) = snapshot.data!;
          final takes = [
            for (final item in posts)
              if (item.take.tag == TakeTag.review) item,
          ];
          final topics = [
            for (final item in posts)
              if (item.take.tag != TakeTag.review) item,
          ];
          final kinds = [
            if (takes.isNotEmpty) _Kind.takes,
            if (topics.isNotEmpty) _Kind.topics,
            if (lists.isNotEmpty) _Kind.lists,
          ];
          if (kinds.isEmpty) {
            final wide = WindowSizeClass.of(context).hasSideNav;
            return CalmEmpty(
              text: l10n.profileSavedHint,
              action: wide ? l10n.homeSeeDiscussions : null,
              onAction: wide ? () => openExplore(context) : null,
            );
          }
          final kind = kinds.contains(_chosen) ? _chosen! : kinds.first;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageTabs<_Kind>(
                quiet: true,
                values: kinds,
                selected: kind,
                label: (kind) => switch (kind) {
                  _Kind.takes => '${l10n.profileFilterTakes} ${takes.length}',
                  _Kind.topics =>
                    '${l10n.exploreFilterTopics} ${topics.length}',
                  _Kind.lists => '${l10n.profileFilterLists} ${lists.length}',
                },
                keyOf: (kind) => 'saved-${kind.name}',
                onSelected: (kind) => setState(() => _chosen = kind),
              ),
              const SizedBox(height: 18),
              switch (kind) {
                _Kind.takes => ProfileTakes(
                    key: const ValueKey('saved-all-takes'),
                    items: takes,
                    reviews: _reviews,
                    showAuthor: true),
                _Kind.topics => ProfileTakes(
                    key: const ValueKey('saved-all-topics'),
                    items: topics,
                    reviews: _reviews,
                    showAuthor: true),
                _Kind.lists => ListWall(
                    lists: lists,
                    showOwner: true,
                    onOpen: (list) => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            MovieListScreen(list: list, repository: _lists),
                      ),
                    ),
                  ),
              },
            ],
          );
        },
      );
}
