/// A country or a production company Explore can be narrowed to.
class ExploreChoice {
  const ExploreChoice({
    required this.id,
    required this.name,
    required this.posts,
  });

  /// The country's two letters, or the server's id of the company.
  final String id;

  /// Countries in the viewer's language, companies as they call themselves.
  final String name;

  /// How many posts and lists it leaves.
  final int posts;

  static List<ExploreChoice> _list(Object? rows, String idKey) => [
        if (rows is List)
          for (final row in rows)
            if (row
                case {
                  'name': final String name,
                  'posts': final int posts,
                })
              if (row[idKey] case final String id)
                ExploreChoice(id: id, name: name, posts: posts),
      ];
}

/// Every country and company with posts, the most talked about first.
class ExploreChoices {
  const ExploreChoices({this.countries = const [], this.companies = const []});

  factory ExploreChoices.fromJson(Map<String, dynamic> json) => ExploreChoices(
        countries: ExploreChoice._list(json['countries'], 'code'),
        companies: ExploreChoice._list(json['companies'], 'company_id'),
      );

  final List<ExploreChoice> countries;
  final List<ExploreChoice> companies;
}
