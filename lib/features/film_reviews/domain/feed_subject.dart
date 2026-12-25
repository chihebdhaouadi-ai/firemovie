import 'package:equatable/equatable.dart';

/// What a feed is narrowed to: a film, or the films someone worked on, a
/// country's or a production company's. Several of these have to match all.
class FeedSubject extends Equatable {
  const FeedSubject({this.filmId, this.personId, this.country, this.companyId});
  const FeedSubject.film(String this.filmId)
      : personId = null,
        country = null,
        companyId = null;
  const FeedSubject.person(String this.personId)
      : filmId = null,
        country = null,
        companyId = null;

  final String? filmId;

  /// Also keeps the topics about them.
  final String? personId;

  /// Two letters, such as JP.
  final String? country;
  final String? companyId;

  /// As the server's feeds take it.
  Map<String, String> get query => {
        if (filmId case final id?) 'film': id,
        if (personId case final id?) 'person': id,
        if (country case final code?) 'country': code,
        if (companyId case final id?) 'company': id,
      };

  @override
  List<Object?> get props => [filmId, personId, country, companyId];
}
