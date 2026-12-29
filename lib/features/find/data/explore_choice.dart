import '../../../core/service_logo.dart';

/// A streaming service or a production company Explore can be narrowed to.
class ExploreChoice {
  const ExploreChoice({
    required this.id,
    required this.name,
    required this.posts,
    this.logoUrl,
  });

  /// The server's id.
  final String id;

  final String name;

  /// How many posts and lists it leaves.
  final int posts;

  /// A service's logo; companies have none.
  final String? logoUrl;

  static List<ExploreChoice> _list(Object? rows, String idKey) => [
        if (rows is List)
          for (final row in rows)
            if (row
                case {
                  'name': final String name,
                  'posts': final int posts,
                })
              if (row[idKey] case final String id)
                ExploreChoice(
                  id: id,
                  name: name,
                  posts: posts,
                  logoUrl: switch (row['logo_url']) {
                    final String url => serviceLogoUrl(url),
                    _ => null,
                  },
                ),
      ];
}

/// Every service and company with posts, the most talked about first.
class ExploreChoices {
  const ExploreChoices({this.services = const [], this.companies = const []});

  factory ExploreChoices.fromJson(Map<String, dynamic> json) => ExploreChoices(
        services: ExploreChoice._list(json['services'], 'service_id'),
        companies: ExploreChoice._list(json['companies'], 'company_id'),
      );

  final List<ExploreChoice> services;
  final List<ExploreChoice> companies;
}
