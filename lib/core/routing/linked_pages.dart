import 'package:flutter/material.dart';

import '../widgets/shimmer_loading.dart';
import '../../features/about/views/new_here_page.dart';
import '../../features/about/views/our_story_page.dart';
import '../../features/about/views/privacy_page.dart';
import '../../features/film_reviews/data/take_actions_repository.dart';
import '../../features/film_reviews/presentation/topic_detail_screen.dart';
import '../../features/find/data/movie.dart' show Movie, ServerFailure;
import '../../features/find/views/film_detail_screen.dart';
import '../../features/find/views/find_film_screen.dart';
import '../../features/home/data/home_models.dart';
import '../../features/movie_lists/data/movie_list.dart';
import '../../features/movie_lists/data/movie_list_repository.dart';
import '../../features/movie_lists/presentation/movie_list_screen.dart';
import '../../features/person/views/person_screen.dart';
import '../../features/profile/views/challenge_screen.dart';
import '../../features/games/views/games_screen.dart';
import '../../features/profile/views/profile_screen.dart';
import '../../features/social/data/social_repository.dart';
import '../../features/social/views/notifications_screen.dart';
import '../l10n_context.dart';
import '../layout/window_size.dart';
import '../theme/app_theme.dart';
import '../theme/home_look.dart';
import 'app_address.dart';
import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../../features/home/views/widgets/calm/page_bar.dart';
import '../widgets/ios_glass.dart';

/// The page at [address], for links, reloads and the browser's Forward.
/// Null when nothing lives there; the visitor then stays on Home.
Widget? pageForAddress(Uri address) {
  final path = address.path;
  switch (path) {
    case AppAddress.search:
      return const FindFilmScreen();
    case AppAddress.challenges:
      return const GamesScreen();
    case AppAddress.newHere:
      return const NewHerePage();
    case AppAddress.story:
      return const OurStoryPage();
    case AppAddress.privacy:
      return const PrivacyPage();
    case AppAddress.profile:
      return const ProfileScreen();
    case AppAddress.notifications:
      final social = SocialRepository();
      return Builder(
        builder: (context) => NotificationsScreen(
          repository: social,
          onOpenUser: (user) => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ProfileScreen(userId: user.id, socialRepository: social),
            ),
          ),
        ),
      ).at(path);
  }
  final parts = address.pathSegments;
  if (parts.length != 2) return null;
  final [kind, value] = parts;
  final number = int.tryParse(value);
  return switch (kind) {
    'film' when RegExp(r'^tt\d{1,10}$').hasMatch(value) =>
      FilmDetailScreen(movie: Movie(id: value, title: '')),
    'person' when RegExp(r'^(nm)?\d{1,10}$').hasMatch(value) =>
      PersonScreen(personId: value, name: ''),
    'challenge' when RegExp(r'^[a-z0-9_]{1,32}$').hasMatch(value) =>
      ChallengeScreen(challengeKey: value),
    'user' when number != null => ProfileScreen(userId: number),
    'take' when number != null => LinkedPage<FeedItem>(
        address: path,
        width: PageWidth.post - 64,
        load: () => ApiTakeActionsRepository().fetchTake(number),
        builder: (item) => TopicDetailScreen(item: item),
      ),
    'list' when number != null => LinkedPage<MovieList>(
        address: path,
        load: () => ApiMovieListRepository().fetchList(number),
        builder: (list) =>
            MovieListScreen(list: list, repository: ApiMovieListRepository()),
      ),
    _ => null,
  };
}

extension on Widget {
  Widget at(String address) => _At(address: address, child: this);
}

class _At extends StatelessWidget implements AddressedPage {
  const _At({required this.address, required this.child});

  @override
  final String address;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A page that needs its content before it can show: loads it, then becomes
/// the page. Says so plainly when the link is dead.
class LinkedPage<T> extends StatefulWidget implements AddressedPage {
  const LinkedPage({
    super.key,
    required this.address,
    required this.load,
    required this.builder,
    this.width = PageWidth.page,
  });

  /// Of the page that is coming, so its place is held on the same edges.
  final double width;

  @override
  final String address;
  final Future<T> Function() load;
  final Widget Function(T content) builder;

  @override
  State<LinkedPage<T>> createState() => _LinkedPageState<T>();
}

class _LinkedPageState<T> extends State<LinkedPage<T>> {
  late Future<T> _content = widget.load();

  /// The server answered and has nothing here, as opposed to being down or
  /// out of reach, which is worth another try.
  static bool _isGone(Object error) =>
      error is ServerFailure &&
      error.code != 'server' &&
      error.code != 'bad_response';

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _content,
        builder: (context, snapshot) {
          final content = snapshot.data;
          if (content != null) return widget.builder(content);
          final l10n = context.l10n;
          final error = snapshot.error;
          // Beside the wide shell the page shares its colour, so loading
          // doesn't flash another one.
          final background = WindowSizeClass.of(context).hasSideNav
              ? HomeLook.background
              : AppColors.background;
          return Scaffold(
            backgroundColor: background,
            appBar: SubpageAppBar(maxWidth: widget.width + 48, gutter: 24),
            body: error == null
                ? _coming(context)
                : Center(
                    child: CalmEmpty(
                      text: _isGone(error)
                          ? l10n.linkGone
                          : l10n.homeSectionErrorTitle,
                      action:
                          _isGone(error) ? null : l10n.homeSectionErrorRetry,
                      onAction: () => setState(() {
                        _content = widget.load();
                      }),
                    ),
                  ),
          );
        },
      );

  /// Holds the place of what is coming: beside a side bar, a page that opens
  /// with a picture.
  Widget _coming(BuildContext context) {
    if (!isGlassLook(context) || !WindowSizeClass.of(context).hasSideNav) {
      return const Center(child: ShimmerLoading(LoadingShape.page));
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.width + 48),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(24, 4, 24, 0),
          child: ShimmerLoading(LoadingShape.hero),
        ),
      ),
    );
  }
}
