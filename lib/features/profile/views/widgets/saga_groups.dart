import '../../../../l10n/app_localizations.dart';
import '../../data/challenge_repository.dart';

/// The kinds that are not films, in the order of the tabs.
const makerGroups = {'actors', 'directors', 'studios'};

/// [sagas] by kind, in the order they come.
Map<String, List<WatchChallenge>> sagaGroups(List<WatchChallenge> sagas) {
  final groups = <String, List<WatchChallenge>>{};
  for (final saga in sagas) {
    groups.putIfAbsent(saga.group, () => []).add(saga);
  }
  return groups;
}

/// What a kind of sagas is called; empty for one this version does not know.
String sagaGroupName(AppLocalizations l10n, String group) => switch (group) {
      'directors' => l10n.statsDirectors,
      'actors' => l10n.collectionsActors,
      'studios' => l10n.collectionsStudios,
      'heroes' => l10n.sagaGroupHeroes,
      'scifi' => l10n.sagaGroupScifi,
      'action' => l10n.sagaGroupAction,
      'animation' => l10n.genreName('g3', ''),
      'horror' => l10n.genreName('g11', ''),
      'comedy' => l10n.genreName('g4', ''),
      'drama' => l10n.sagaGroupDrama,
      _ => '',
    };
