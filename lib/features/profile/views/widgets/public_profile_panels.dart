import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/movie_list_screen.dart';
import '../../data/public_profile_content.dart';
import 'own_profile_header.dart';
import 'profile_take_grid.dart';

class PublicProfileCollections extends StatelessWidget {
  const PublicProfileCollections(
      {super.key, required this.content, this.movieLists});
  final PublicProfileContent content;
  final MovieListRepository? movieLists;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget shelf(HomeList kind, String title, int limit) {
      final films = content.shelves[kind] ?? const <Film>[];
      if (films.isEmpty) return const SizedBox.shrink();
      void all() => Navigator.of(context).push<void>(MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: ProfileColors.background(context),
              appBar: AppBar(title: Text(title)),
              body: SafeArea(
                  child: GridView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: films.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 140,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2 / 3),
                itemBuilder: (_, i) => _Poster(film: films[i]),
              )),
            ),
          ));
      final preview = films.take(limit).toList();
      return Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(
                    kind == HomeList.top5 ? title : '$title · ${films.length}',
                    style: TextStyle(
                        color: ProfileColors.ink(context),
                        fontSize: 19,
                        fontWeight: FontWeight.w600))),
            if (kind != HomeList.top5 && films.length > limit)
              TextButton(onPressed: all, child: Text(l10n.overviewSeeAll)),
          ]),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, box) {
            final columns =
                kind == HomeList.top5 ? 3 : (box.maxWidth <= 520 ? 3 : 6);
            return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: preview.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2 / 3),
                itemBuilder: (_, i) => Stack(fit: StackFit.expand, children: [
                      _Poster(film: preview[i]),
                      if (kind != HomeList.top5 &&
                          i == preview.length - 1 &&
                          films.length > limit)
                        IgnorePointer(
                            child: Container(
                          decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(10)),
                          alignment: Alignment.center,
                          child: Text('+${films.length - limit + 1}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18)),
                        )),
                    ]));
          }),
        ]),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      shelf(HomeList.top5, l10n.profileTopThree, 3),
      shelf(HomeList.watched, l10n.homeWatchedTitle, 6),
      shelf(HomeList.watchlist, l10n.homeWatchlistTitle, 6),
      if (content.lists.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.homeCollectionsTitle} · ${content.lists.length}',
                    style: TextStyle(
                        color: ProfileColors.ink(context),
                        fontSize: 19,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                LayoutBuilder(
                    builder: (context, box) => GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: content.lists.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: box.maxWidth > 520 ? 2 : 1,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent: 230),
                          itemBuilder: (context, i) {
                            final list = content.lists[i];
                            return InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                      builder: (_) => MovieListScreen(
                                          list: list,
                                          repository: movieLists ??
                                              ApiMovieListRepository()))),
                              child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                      color: ProfileColors.card(context),
                                      border: Border.all(
                                          color: ProfileColors.line(context)),
                                      borderRadius: BorderRadius.circular(18)),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                            child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: GridView.builder(
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  itemCount: 4,
                                                  gridDelegate:
                                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount: 2,
                                                          crossAxisSpacing: 4,
                                                          mainAxisSpacing: 4,
                                                          childAspectRatio:
                                                              1.5),
                                                  itemBuilder: (_, j) => j <
                                                          list.posters.length
                                                      ? CachedNetworkImage(
                                                          imageUrl:
                                                              list.posters[j],
                                                          fit: BoxFit.cover,
                                                          errorWidget: (_, __,
                                                                  ___) =>
                                                              ColoredBox(
                                                                  color: ProfileColors
                                                                      .line(
                                                                          context)))
                                                      : ColoredBox(
                                                          color:
                                                              ProfileColors.line(
                                                                  context)),
                                                ))),
                                        const SizedBox(height: 8),
                                        Text(list.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                color:
                                                    ProfileColors.ink(context),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600)),
                                        Text(
                                            '${l10n.listFilmCount(list.filmCount)} · ♡ ${list.likes} · 💬 ${list.comments}',
                                            style: TextStyle(
                                                color: ProfileColors.muted(
                                                    context),
                                                fontSize: 14)),
                                      ])),
                            );
                          },
                        )),
              ],
            )),
    ]);
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.film});
  final Film film;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
            onTap: () => openOverview(context, film),
            child: film.posterUrl != null && film.posterUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: film.posterUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _fallback(context))
                : _fallback(context)),
      );
  Widget _fallback(BuildContext context) => ColoredBox(
      color: ProfileColors.card(context),
      child: Center(
          child: Text(film.displayTitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: ProfileColors.muted(context)))));
}

class PublicProfileTakes extends StatelessWidget {
  const PublicProfileTakes({super.key, required this.content, this.reviews});
  final PublicProfileContent content;
  final ReviewRepository? reviews;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ProfileTakeGrid(
            items: content.takes,
            reviews: reviews ?? ApiReviewRepository(),
            keyPrefix: 'public-profile-take'),
      );
}
