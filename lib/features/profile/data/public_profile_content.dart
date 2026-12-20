import '../../film_reviews/data/review_parser.dart';
import '../../home/data/home_models.dart';
import '../../movie_lists/data/movie_list.dart';

class PublicProfileContent {
  const PublicProfileContent(
      {required this.shelves, required this.lists, required this.takes});

  factory PublicProfileContent.fromJson(Map<String, dynamic> json) {
    final shelves = json['shelves'] as Map<String, dynamic>? ?? const {};
    List<Film> films(String key) => [
          for (final row in shelves[key] as List? ?? const [])
            Film(
                imdbId: row['film_id'] as String,
                title: row['title'] as String?,
                posterUrl: row['poster_url'] as String?),
        ];
    return PublicProfileContent(
      shelves: {
        HomeList.top5: films('top_5'),
        HomeList.watched: films('watched'),
        HomeList.watchlist: films('watchlist')
      },
      lists: [
        for (final row in json['lists'] as List? ?? const [])
          MovieList.fromJson((row as Map).cast<String, dynamic>())
      ],
      takes: ReviewParser.exploreItems([
        for (final row in json['takes'] as List? ?? const [])
          (row as Map).cast<String, dynamic>(),
      ]),
    );
  }

  final Map<HomeList, List<Film>> shelves;
  final List<MovieList> lists;
  final List<FeedItem> takes;
}
