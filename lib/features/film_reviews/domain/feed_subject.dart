import 'package:equatable/equatable.dart';

/// What a feed is narrowed to: a film, or the films someone worked on, a
/// streaming service's or a production company's. Several of these have to match all.
class FeedSubject extends Equatable {
  const FeedSubject(
      {this.filmId, this.personId, this.serviceId, this.companyId});
  const FeedSubject.film(String this.filmId)
      : personId = null,
        serviceId = null,
        companyId = null;
  const FeedSubject.person(String this.personId)
      : filmId = null,
        serviceId = null,
        companyId = null;

  final String? filmId;

  /// Also keeps the topics about them.
  final String? personId;

  /// The server's id of a streaming service.
  final String? serviceId;
  final String? companyId;

  /// As the server's feeds take it.
  Map<String, String> get query => {
        if (filmId case final id?) 'film': id,
        if (personId case final id?) 'person': id,
        if (serviceId case final id?) 'service': id,
        if (companyId case final id?) 'company': id,
      };

  @override
  List<Object?> get props => [filmId, personId, serviceId, companyId];
}
