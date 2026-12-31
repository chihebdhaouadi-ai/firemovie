import 'package:equatable/equatable.dart';

/// What a feed is narrowed to: a film, or the films someone worked on.
class FeedSubject extends Equatable {
  const FeedSubject.film(String this.filmId) : personId = null;
  const FeedSubject.person(String this.personId) : filmId = null;

  final String? filmId;

  /// Also keeps the topics about them.
  final String? personId;

  /// As the server's feeds take it.
  Map<String, String> get query => {
        if (filmId case final id?) 'film': id,
        if (personId case final id?) 'person': id,
      };

  @override
  List<Object?> get props => [filmId, personId];
}
