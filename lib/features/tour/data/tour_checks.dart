import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';
import '../../profile/data/challenge_repository.dart';
import '../../profile/data/profile_models.dart';
import '../../profile/data/profile_repository.dart';
import '../../social/data/social_repository.dart';

/// How far someone is in the film sagas.
typedef SagaProgress = ({int joined, int watched});

/// What the bee looks at to know a task of the tour is done. It only reads.
abstract interface class TourChecks {
  /// The films waiting in To watch.
  Future<Set<String>> watchlist();

  Future<SagaProgress> sagas();

  /// Whether a friend request to [username] is out, or you are friends.
  Future<bool> askedToBeFriends(String username);
}

class ApiTourChecks implements TourChecks {
  ApiTourChecks({
    HomeRepository? home,
    ChallengeRepository? challenges,
    SocialRepository? social,
    ProfileRepository? profiles,
  })  : _home = home ?? ApiHomeRepository(),
        _challenges = challenges ?? ChallengeRepository(),
        _social = social ?? SocialRepository(),
        _profiles = profiles ?? ProfileRepository();

  final HomeRepository _home;
  final ChallengeRepository _challenges;
  final SocialRepository _social;
  final ProfileRepository _profiles;

  int? _friendId;

  @override
  Future<Set<String>> watchlist() async => {
        for (final film in await _home.fetch(HomeList.watchlist)) film.imdbId,
      };

  @override
  Future<SagaProgress> sagas() async {
    var joined = 0;
    var watched = 0;
    for (final saga in await _challenges.fetchAll()) {
      if (!saga.joined) continue;
      joined++;
      watched += saga.watched;
    }
    return (joined: joined, watched: watched);
  }

  @override
  Future<bool> askedToBeFriends(String username) async {
    var id = _friendId;
    if (id == null) {
      final wanted = username.toLowerCase();
      for (final user in await _social.searchUsers(username)) {
        if (user.username.toLowerCase() == wanted) id = _friendId = user.id;
      }
    }
    if (id == null) return false;
    final friendship = (await _profiles.fetchUser(id)).friendship;
    return friendship == Friendship.outgoing ||
        friendship == Friendship.friends;
  }
}
