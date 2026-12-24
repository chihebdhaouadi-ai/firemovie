import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../data/home_models.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/layout/window_size.dart';

import '../../../core/l10n_context.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../core/widgets/sage_nav_bar/sage_nav_tokens.dart';
import '../../create_topic/views/create_topic_screen.dart';
import '../../film_reviews/data/api_review_repository.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../find/data/find_repository.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../profile/data/profile_models.dart';
import '../../profile/data/profile_repository.dart';
import 'tabs/explore_tab.dart';
import 'widgets/calm/calm_composer.dart';
import 'widgets/calm/explore_side.dart';
import 'widgets/take_summary_card.dart' show TakeAvatar;
import '../../../core/theme/app_icons.dart';

Color get _exploreBackground =>
    themed(const Color(0xFF131417), const Color(0xFFF2EEE6));

/// Least room beside the feed on wide windows.
const double _wideGutter = 24;

/// Widest the Explore feed grows on wide windows.
const double _wideMaxWidth = 700;

/// Page width from which the side column fits beside the feed.
const double _sideFromWidth = 900;

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    this.reviews,
    this.movieLists,
    this.refreshRevision = 0,
    this.showCommunityLists = true,
    this.onBack,
    this.profiles,
    this.shell = const ExploreShell(),
    this.finder,
  });

  /// The composer, stories and guest welcome on wide windows.
  final ExploreShell shell;

  /// Film search for the composer; the API when left out.
  final FindRepository? finder;

  /// Who you are, for the composer bar; the real API when left out.
  final ProfileRepository? profiles;

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;
  final int refreshRevision;
  final bool showCommunityLists;

  /// Called by the top-left back arrow. Falls back to popping the route.
  final VoidCallback? onBack;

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

  /// Phones: the filter opens from the page's own bar.
  final _filterOpen = ValueNotifier(false);

  @override
  void dispose() {
    _filterOpen.dispose();
    super.dispose();
  }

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

  /// You, for the composer bar's avatar and greeting; null for guests or
  /// until it loads.
  UserProfile? _me;

  @override
  void initState() {
    super.initState();
    if (Session.isLoggedIn) {
      unawaited((widget.profiles ?? ProfileRepository()).fetchMe().then((me) {
        if (mounted) setState(() => _me = me);
      }).catchError((Object _) {}));
    }
  }

  Future<void> _openCreate({
    TakeTag tag = TakeTag.review,
    bool photo = false,
  }) async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonPost)) {
      return;
    }
    if (!mounted) return;
    final me = _me;
    // The app's own navigator, not the centre column's: on wide windows the
    // sheet and its blur cover the whole window, side columns included.
    final posted = await Navigator.of(context, rootNavigator: true).push<bool>(
      CreateTopicScreen.route(
        reviews: widget.reviews,
        initialTag: tag,
        startWithPhoto: photo,
        authorName: me?.username,
        authorAvatarUrl: me?.avatarUrl,
      ),
    );
    if (posted == true && mounted) {
      setState(() => _feedRevision++);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.l10n.createPosted)),
      );
    }
  }

  /// The main page on wide windows. The feed fills it, so the wheel works
  /// over the margins, and keeps its posts at reading width.
  Widget _wide(BuildContext context) {
    final l10n = context.l10n;
    final shell = widget.shell;
    return Material(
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
            topRevision: _topRevision,
            postRevision: _feedRevision,
            showCommunityLists: widget.showCommunityLists,
            bottomPadding: context.tokens.spaceLg,
            onRecent: (posts) => setState(() => _recent = posts),
            finder: widget.finder,
            columnWidth: math.min(
              constraints.maxWidth - beside - 2 * _wideGutter,
              _wideMaxWidth,
            ),
            side: withSide
                ? ExploreSide(
                    reviews: _reviews,
                    shell: shell,
                    recent: _recent,
                  )
                : null,
            header: Column(
              key: const ValueKey('explore-feed-column'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!withSide && shell.stories.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  ExploreStories(shell: shell),
                ],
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
                      onSignIn: shell.onSignIn,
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
                        onNewList: shell.onNewList,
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final back = widget.onBack ?? () => Navigator.maybePop(context);
    final wide = WindowSizeClass.of(context).hasSideNav;

    final composer = Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
      child: _ComposerBar(
        name: _me?.username,
        avatarUrl: _me?.avatarUrl,
        onWrite: _openCreate,
        onPoll: () => _openCreate(tag: TakeTag.poll),
        onPhoto: () => _openCreate(tag: TakeTag.question, photo: true),
      ),
    );

    if (wide) return _wide(context);

    // Plain icons, no circles: back on the start edge, create on the end
    // edge, both lined up with the gutter.
    final header = Row(
      key: const ValueKey('explore-header'),
      children: [
        _BarIcon(
          icon: AppIcons.backFor(context),
          label: l10n.overviewBack,
          onTap: back,
          alignment: AlignmentDirectional.centerStart,
        ),
        SizedBox(width: tokens.spaceXs),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l10n.homeTabExplore,
              style: theme.textTheme.titleLarge?.copyWith(
                color: themed(const Color(0xFFE8E9EE), const Color(0xFF1A1814)),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _filterOpen,
          builder: (context, open, _) => _BarIcon(
            key: const ValueKey('explore-filter-button'),
            icon: open ? BootstrapIcons.funnel_fill : BootstrapIcons.funnel,
            label: l10n.exploreFilter,
            onTap: () => _filterOpen.value = !open,
            alignment: AlignmentDirectional.centerEnd,
          ),
        ),
        SizedBox(width: tokens.spaceXs),
        _BarIcon(
          icon: BootstrapIcons.plus_lg,
          label: l10n.exploreCreateButton,
          onTap: _openCreate,
          alignment: AlignmentDirectional.centerEnd,
        ),
      ],
    );

    return ColoredBox(
      color: _exploreBackground,
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: tokens.spaceSm),
        child: Center(
          child: ConstrainedBox(
            key: const ValueKey('explore-feed-column'),
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
                  child: header,
                ),
                SizedBox(height: tokens.spaceSm),
                composer,
                SizedBox(height: tokens.spaceMd),
                // The feed runs edge to edge and scrolls under the nav bar;
                // its last post clears the dome and the centre button.
                Expanded(
                  child: ExploreTab(
                    key: ValueKey(_feedRevision),
                    reviews: widget.reviews,
                    movieLists: widget.movieLists,
                    refreshRevision: widget.refreshRevision,
                    showCommunityLists: widget.showCommunityLists,
                    finder: widget.finder,
                    filterOpen: _filterOpen,
                    bottomPadding: SageNavTokens.domeDepth +
                        SageNavTokens.barBodyHeight +
                        MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A plain top-bar icon: no circle, the glyph pushed to [alignment] so it
/// lines up with the page gutter, with a full 44 × 48 pt tap area.
class _BarIcon extends StatelessWidget {
  const _BarIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.alignment,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        // The tap area is excluded below; keep its action for screen readers.
        onTap: onTap,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox(
            width: 44,
            height: 48,
            child: Align(
              alignment: alignment,
              child: Icon(icon, size: 24, color: LuxeColors.text),
            ),
          ),
        ),
      ),
    );
  }
}

/// "What's on your mind?" at the top of Explore: your avatar, a field that
/// opens the composer, and shortcuts straight to a take, a poll or a photo.
class _ComposerBar extends StatelessWidget {
  const _ComposerBar({
    required this.onWrite,
    required this.onPoll,
    required this.onPhoto,
    this.name,
    this.avatarUrl,
  });

  final String? name;
  final String? avatarUrl;
  final VoidCallback onWrite;
  final VoidCallback onPoll;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final who = name;
    final hint = who == null || who.isEmpty
        ? l10n.exploreComposerHintGuest
        : l10n.exploreComposerHint(who);
    return Container(
      key: const ValueKey('explore-composer'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LuxeColors.hair),
      ),
      child: Row(
        children: [
          TakeAvatar(name: who ?? '', url: avatarUrl, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Material(
              color: LuxeColors.surface2,
              shape: const StadiumBorder(),
              child: InkWell(
                key: const ValueKey('explore-composer-field'),
                customBorder: const StadiumBorder(),
                onTap: onWrite,
                child: Container(
                  height: 44,
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: LuxeColors.muted, fontSize: 15),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          _Shortcut(
            key: const ValueKey('explore-composer-take'),
            icon: BootstrapIcons.pencil_square,
            color: AppColors.textPrimary,
            label: l10n.topicTagReview,
            onTap: onWrite,
          ),
          _Shortcut(
            key: const ValueKey('explore-composer-poll'),
            icon: BootstrapIcons.bar_chart_fill,
            color: AppColors.textPrimary,
            label: l10n.topicTagPoll,
            onTap: onPoll,
          ),
          _Shortcut(
            key: const ValueKey('explore-composer-photo'),
            icon: BootstrapIcons.image_fill,
            color: AppColors.textPrimary,
            label: l10n.createSubjectPhoto,
            onTap: onPhoto,
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: label,
        onPressed: onTap,
        icon: Icon(icon, color: color, size: 22),
      );
}
