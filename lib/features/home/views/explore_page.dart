import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/layout/window_size.dart';

import '../../../core/l10n_context.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../core/widgets/sage_nav_bar/sage_nav_tokens.dart';
import '../../create_topic/views/create_topic_screen.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../profile/data/profile_models.dart';
import '../../profile/data/profile_repository.dart';
import 'tabs/explore_tab.dart';
import 'widgets/take_summary_card.dart' show TakeAvatar;
import '../../../core/theme/app_icons.dart';

Color get _exploreBackground =>
    themed(const Color(0xFF131417), const Color(0xFFF2EEE6));

/// Share of the centre column the feed uses on wide windows.
const double _wideWidthFactor = .65;

/// Widest the Explore feed grows on wide windows.
const double _wideMaxWidth = 620;

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    this.reviews,
    this.movieLists,
    this.refreshRevision = 0,
    this.showCommunityLists = true,
    this.onBack,
    this.profiles,
  });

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final back = widget.onBack ?? () => Navigator.maybePop(context);
    final wide = WindowSizeClass.of(context).hasSideNav;

    final title = Semantics(
      header: true,
      child: Text(
        l10n.homeTabExplore,
        style: theme.textTheme.titleLarge?.copyWith(
          color: themed(const Color(0xFFE8E9EE), const Color(0xFF1A1814)),
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    // Phones: back, title and create in the feed's column. Wide windows: the
    // title alone at the start of the page (the side nav does back, the
    // composer bar does create).
    final header = wide
        ? SizedBox(
            key: const ValueKey('explore-header'),
            height: 48,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: title,
            ),
          )
        : Row(
            key: const ValueKey('explore-header'),
            children: [
              // Plain icons, no circles: back on the start edge, create on
              // the end edge, both lined up with the gutter.
              _BarIcon(
                icon: AppIcons.backFor(context),
                label: l10n.overviewBack,
                onTap: back,
                alignment: AlignmentDirectional.centerStart,
              ),
              SizedBox(width: tokens.spaceXs),
              Expanded(child: title),
              _BarIcon(
                icon: BootstrapIcons.plus_lg,
                label: l10n.exploreCreateButton,
                onTap: _openCreate,
                alignment: AlignmentDirectional.centerEnd,
              ),
            ],
          );

    final feed = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!wide) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
            child: header,
          ),
          SizedBox(height: tokens.spaceSm),
        ],
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
          child: _ComposerBar(
            name: _me?.username,
            avatarUrl: _me?.avatarUrl,
            onWrite: _openCreate,
            onPoll: () => _openCreate(tag: TakeTag.poll),
            onPhoto: () => _openCreate(tag: TakeTag.question, photo: true),
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        // The feed runs edge to edge and scrolls under the nav bar; its last
        // post clears the dome and the centre button.
        Expanded(
          child: ExploreTab(
            key: ValueKey(_feedRevision),
            reviews: widget.reviews,
            movieLists: widget.movieLists,
            refreshRevision: widget.refreshRevision,
            showCommunityLists: widget.showCommunityLists,
            bottomPadding: wide
                ? tokens.spaceLg
                : SageNavTokens.domeDepth +
                    SageNavTokens.barBodyHeight +
                    MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );

    // Wide windows: the feed takes 65% of its column between the side nav
    // and the right rail, centred, capped at a feed width.
    // The width is worked out here rather than with a FractionallySizedBox
    // around a max-width box: the fraction's tight width would win over the
    // cap, so the cap would never apply.
    final column = LayoutBuilder(
      builder: (context, constraints) => Center(
        child: SizedBox(
          key: const ValueKey('explore-feed-column'),
          // A feed-width column: wider cards only blow posters up.
          width: math.min(
            constraints.maxWidth * (wide ? _wideWidthFactor : 1),
            wide ? _wideMaxWidth : 480,
          ),
          child: feed,
        ),
      ),
    );

    return ColoredBox(
      color: _exploreBackground,
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: tokens.spaceSm),
        child: wide
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: tokens.spaceXl),
                    child: header,
                  ),
                  SizedBox(height: tokens.spaceSm),
                  Expanded(child: column),
                ],
              )
            : column,
      ),
    );
  }
}

/// A plain top-bar icon: no circle, the glyph pushed to [alignment] so it
/// lines up with the page gutter, with a full 44 × 48 pt tap area.
class _BarIcon extends StatelessWidget {
  const _BarIcon({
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
