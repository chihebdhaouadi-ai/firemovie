/// What a film did to someone, in the order they are offered.
enum FilmReaction {
  loved('loved'),
  madeLaugh('made_laugh'),
  feelGood('feel_good'),
  madeCry('made_cry'),
  thrilling('thrilling'),
  scary('scary'),
  disturbing('disturbing'),
  blewMind('blew_mind'),
  madeThink('made_think'),
  bored('bored'),
  disappointed('disappointed'),
  masterpiece('masterpiece');

  const FilmReaction(this.apiValue);

  final String apiValue;

  /// The feeling the server calls [value]. Two that are no longer offered
  /// show as what comes closest. Null for one this app does not know.
  static FilmReaction? fromApi(String? value) => switch (value) {
        'broke_heart' => madeCry,
        'shocked' => disturbing,
        _ => values.where((it) => it.apiValue == value).firstOrNull,
      };

  /// Each once, in order: two old feelings can be one now.
  static List<FilmReaction> listFromApi(Iterable<Object?> values) => {
        for (final value in values)
          if (value is String)
            if (fromApi(value) case final feeling?) feeling,
      }.toList();
}
