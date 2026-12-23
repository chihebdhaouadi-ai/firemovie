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
import '../../../movie_lists/presentation/widgets/movie_lists_section.dart';
import 'own_profile_header.dart';
import 'profile_take_grid.dart';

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
            return TextButton(
                onPressed: () => setState(() {
                      _data = _load();
                    }),
                child: Text(l10n.profileRetry));
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final (takes, lists) = snapshot.data!;
          if (takes.isEmpty && lists.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 70),
              child: Column(children: [
                Text(l10n.profileNothingSaved,
                    style: TextStyle(
                        color: ProfileColors.ink(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(l10n.profileSavedHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ProfileColors.muted(context))),
                if (WindowSizeClass.of(context).hasSideNav) ...[
                  const SizedBox(height: 18),
                  CalmPill(
                    key: const ValueKey('saved-explore'),
                    text: l10n.homeSeeDiscussions,
                    tone: CalmPillTone.accent,
                    onTap: () => openExplore(context),
                  ),
                ],
              ]),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.only(top: 8),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: takes.length + lists.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                childAspectRatio: 2 / 3),
            itemBuilder: (context, i) {
              if (i < takes.length) {
                return ProfileTakeTile(item: takes[i], reviews: _reviews);
              }
              final list = lists[i - takes.length];
              return ProfileListTile(
                  list: list,
                  onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                            builder: (_) => MovieListScreen(
                                list: list, repository: _lists)),
                      ));
            },
          );
        },
      );
}
