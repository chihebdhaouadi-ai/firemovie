import 'package:flutter/material.dart';

import '../../../../core/layout/window_size.dart';
import '../../../../features/home/views/explore_link.dart';
import '../../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../../core/l10n_context.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import '../../../movie_lists/data/movie_list.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../../home/views/widgets/collections/list_shelf.dart' show ListWall;
import 'profile_loading.dart';
import 'profile_takes.dart';

/// The takes and lists someone saved, on their own profile.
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
          final (takes, lists) = snapshot.data!;
          if (takes.isEmpty && lists.isEmpty) {
            final wide = WindowSizeClass.of(context).hasSideNav;
            return CalmEmpty(
              text: l10n.profileSavedHint,
              action: wide ? l10n.homeSeeDiscussions : null,
              onAction: wide ? () => openExplore(context) : null,
            );
          }
          // Named only when both kinds are there.
          final both = takes.isNotEmpty && lists.isNotEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (takes.isNotEmpty) ...[
                if (both) FilmHeading(l10n.profileFilterTakes),
                ProfileTakes(items: takes, reviews: _reviews, showAuthor: true),
              ],
              if (both) const SizedBox(height: 36),
              if (lists.isNotEmpty) ...[
                if (both) FilmHeading(l10n.profileFilterLists),
                ListWall(
                  lists: lists,
                  showOwner: true,
                  onOpen: (list) => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          MovieListScreen(list: list, repository: _lists),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      );
}
