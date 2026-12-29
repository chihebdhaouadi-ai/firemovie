import '../../film_reviews/domain/topic_person.dart';
import 'movie.dart';
import 'movie_parser.dart';

/// What to look for: everything when null.
enum SuggestionKind { film, person }

/// Something found while typing: a film or someone who makes them.
sealed class Suggestion {
  const Suggestion();

  String get name;

  /// Unknown kinds are left out rather than failing the list.
  static List<Suggestion> listFromJson(Map<String, dynamic> json) => [
        if (json['results'] case final List<dynamic> rows)
          for (final row in rows)
            if (row is Map<String, dynamic>)
              if (row['type'] == 'film')
                FilmSuggestion(MovieParser.searchResult(row))
              else if (TopicPerson.fromJson(row) case final person?)
                PersonSuggestion(person),
      ];
}

final class FilmSuggestion extends Suggestion {
  const FilmSuggestion(this.film);

  final Movie film;

  @override
  String get name => film.title;
}

final class PersonSuggestion extends Suggestion {
  const PersonSuggestion(this.person);

  final TopicPerson person;

  @override
  String get name => person.name;
}
