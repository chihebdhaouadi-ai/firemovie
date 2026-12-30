import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/home_models.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../core/layout/window_size.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/text_size.dart';
import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../find/data/find_repository.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import 'tabs/explore_tab.dart';
import 'widgets/calm/calm_composer.dart';
import 'widgets/calm/compose_line.dart';
import 'widgets/calm/explore_side.dart';
import 'widgets/calm/films_shelf.dart';

/// Least room beside the feed on wide windows.
const double _wideGutter = 24;

/// Room beside the feed on phones.
const double _phoneGutter = 16;

/// Between the posts and the column beside them, at its widest.
const double _sideRoom = 86;

/// Widest the Explore feed grows on wide windows: with its side column it is
/// as wide as the other pages.
const double _wideMaxWidth = PageWidth.page - _sideRoom - ExploreSide.width;

/// Page width from which the side column fits beside the feed.
const double _sideFromWidth = 900;

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    this.reviews,
    this.movieLists,
    this.refreshRevision = 0,
    this.topRevision = 0,
    this.showCommunityLists = true,
    this.shell = const ExploreShell(),
    this.finder,
    this.shelf = const FilmsShelf(key: ValueKey('explore-films')),
  });

  /// The films between the posts; null leaves them out.
  final Widget? shelf;

  /// The composer with the line that opens it, and the guest welcome.
  final ExploreShell shell;

  /// Film search for the composer; the API when left out.
  final FindRepository? finder;

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;
  final int refreshRevision;

  /// Bumped to go back to the top.
  final int topRevision;
  final bool showCommunityLists;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  /// Bumped after a topic is posted so the feed reloads with it.
  int _feedRevision = 0;

  /// The newest posts, for the side column.
  List<FeedItem> _recent = const [];

  /// Bumped to bring the top, where the composer is, back into view.
  int _topRevision = 0;

  /// Keeps the draft when the layout gains or loses its side column.
  final GlobalKey _composerKey = GlobalKey();

  late final ReviewRepository _reviews =
      widget.reviews ?? ApiReviewRepository();

  @override
  void didUpdateWidget(ExplorePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shell.composing && !oldWidget.shell.composing) _topRevision++;
  }

  void _onPosted() {
    setState(() => _feedRevision++);
    widget.shell.onCloseComposer?.call();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(context.l10n.createPosted)),
    );
  }

  /// The feed fills the page, so the wheel works over the margins, and keeps
  /// its posts at reading width.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = widget.shell;
    final phone = !WindowSizeClass.of(context).hasSideNav;
    final gutter = phone ? _phoneGutter : _wideGutter;
    final page = Material(
      color: HomeLook.background,
      child: LayoutBuilder(builder: (context, constraints) {
        final withSide = constraints.maxWidth >= _sideFromWidth;
        final beside = withSide ? 56 + ExploreSide.width : 0.0;
        return DefaultTextStyle.merge(
          style: HomeLook.text(15),
          child: ExploreTab(
            reviews: _reviews,
            movieLists: widget.movieLists,
            refreshRevision: widget.refreshRevision,
            topRevision: _topRevision + widget.topRevision,
            postRevision: _feedRevision + shell.posted,
            showCommunityLists: widget.showCommunityLists,
            bottomPadding: context.tokens.spaceLg,
            onRecent: (posts) => setState(() => _recent = posts),
            finder: widget.finder,
            shelf: widget.shelf,
            columnWidth: math.min(
              constraints.maxWidth - beside - 2 * gutter,
              _wideMaxWidth,
            ),
            side: withSide
                ? ExploreSide(
                    reviews: _reviews,
                    recent: _recent,
                    people: shell.people,
                  )
                : null,
            header: Column(
              key: const ValueKey('explore-feed-column'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The bottom bar already says where you are.
                if (!phone)
                  Padding(
                    key: const ValueKey('explore-header'),
                    padding: const EdgeInsets.only(top: 32, bottom: 14),
                    child: CalmPageTitle(l10n.homeTabExplore),
                  ),
                if (shell.guest)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: GuestWelcome(
                      onJoin: shell.onJoin,
                      onSignIn: phone ? null : shell.onSignIn,
                    ),
                  ),
                if (shell.onCompose case final compose? when !shell.composing)
                  Padding(
                    key: const ValueKey('tour-compose'),
                    padding: EdgeInsets.only(top: phone ? 6 : 0, bottom: 10),
                    child: ComposeLine(
                      text: l10n.homeWhatsNew,
                      onTap: compose,
                      name: shell.name,
                      avatarUrl: shell.avatarUrl,
                    ),
                  ),
                if (shell.composing)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 14),
                    child: CalmReveal(
                      child: CalmComposer(
                        key: _composerKey,
                        reviews: _reviews,
                        finder: widget.finder,
                        onPosted: (_) => _onPosted(),
                        onClose: () => shell.onCloseComposer?.call(),
                        name: shell.name,
                        avatarUrl: shell.avatarUrl,
                        pickVideo: shell.pickVideo,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
    if (phone) return page;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: LargerTextScaler(MediaQuery.textScalerOf(context)),
      ),
      child: page,
    );
  }
}
