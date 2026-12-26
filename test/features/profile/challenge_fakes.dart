import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:mocktail/mocktail.dart';

class MockChallenges extends Mock implements ChallengeRepository {}

const ana = SocialUser(id: 1, username: 'ana_films');
const bo = SocialUser(id: 2, username: 'bo_films');
const meUser = SocialUser(id: 9, username: 'maya');

WatchChallenge challenge(
  String key, {
  String? name,
  int watched = 0,
  bool joined = false,
  bool mine = false,
  bool invited = false,
  bool private = false,
  String frame = '',
  String group = '',
  List<String> films = const ['Heat', 'Ronin', 'Thief'],
}) =>
    WatchChallenge(
      key: key,
      name: name,
      frame: frame,
      group: group,
      owner: name == null || group.isNotEmpty ? null : (mine ? meUser : ana),
      isMine: mine,
      invited: invited,
      isPrivate: private,
      joined: joined,
      total: films.length,
      watched: watched,
      completed: watched == films.length,
      participants: 2,
      faces: const [bo],
      films: [
        for (final (i, title) in films.indexed)
          ChallengeFilm(filmId: '$key-$i', title: title, watched: i < watched),
      ],
    );

class FakeHome implements HomeRepository {
  FakeHome({this.fail = false});

  final bool fail;
  final calls = <String>[];

  @override
  Future<void> add(HomeList list, Film film) async {
    if (fail) throw const HomeDataException('down');
    calls.add('add ${list.name} ${film.imdbId}');
  }

  @override
  Future<void> remove(HomeList list, Film film) async {
    if (fail) throw const HomeDataException('down');
    calls.add('remove ${list.name} ${film.imdbId}');
  }

  @override
  Future<List<Film>> fetch(HomeList list) async => const [];

  @override
  Future<List<FeedItem>> fetchFeed(List<Film> films) async => const [];
}
