import 'package:equatable/equatable.dart';

/// The actor, director or other crew member a topic is about.
class TopicPerson extends Equatable {
  const TopicPerson({
    required this.id,
    required this.name,
    this.job = '',
    this.photoUrl,
  });

  /// IMDb name id (`nm…`), which opens their page.
  final String id;
  final String name;

  /// What they are best known as, in the server's English; may be empty.
  final String job;
  final String? photoUrl;

  /// Null when the topic is not about anyone, or by an older server.
  static TopicPerson? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['person_id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      return null;
    }
    return TopicPerson(
      id: id,
      name: name,
      job: json['job'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, job, photoUrl];
}
