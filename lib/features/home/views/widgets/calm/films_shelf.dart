import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/session.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../popular/data/popular_film.dart';
import '../../../../popular/data/popular_repository.dart';
import '../../../../profile/views/profile_screen.dart';
import '../../../../social/data/social_repository.dart';
import '../../../../social/views/user_search_screen.dart';
import '../../../../upcoming/data/upcoming_film.dart';
import '../../../../upcoming/data/upcoming_repository.dart';
import '../../../data/home_models.dart';
import '../../home_navigation.dart';
import '../film_tile.dart';
import 'calm_controls.dart';

/// What [FilmsShelf] can show.
enum FilmsShelfTab { popular, friends, soon }

class _ShelfFilm {
  const _ShelfFilm(this.film, this.note);

  final Film film;

  /// Under the title: the year, how many friends, or the day it comes out.
  final String note;
}

/// One row of posters with three words over it: films popular this week,
/// popular with your friends, and not out yet. Guests have no friends' tab.
///
/// A list that is empty or cannot be read takes its word with it, and without
/// any list there is no shelf at all; it is an extra, not the page.
class FilmsShelf extends StatefulWidget {
  const FilmsShelf({super.key, this.popular, this.upcoming, this.social});

  /// The real API when left out, as the others.
  final PopularRepository? popular;
  final UpcomingRepository? upcoming;
  final SocialRepository? social;

  @override
  State<FilmsShelf> createState() => _FilmsShelfState();
}

class _FilmsShelfState extends State<FilmsShelf>
    with AutomaticKeepAliveClientMixin {
  static const _posterWidth = 104.0;
  static const _gap = 12.0;

  final _scroll = ScrollController();
  FilmsShelfTab _tab = FilmsShelfTab.popular;

  late final PopularRepository _popular =
      widget.popular ?? ApiPopularRepository();
  late final UpcomingRepository _upcoming =
      widget.upcoming ?? ApiUpcomingRepository();

  /// Null while a list is on its way; empty when it has nothing or failed.
  final Map<FilmsShelfTab, List<Object>?> _films = {};

  /// Scrolled away and back, it is as it was left.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    unawaited(_load(FilmsShelfTab.popular, _popular.fetchThisWeek));
    if (Session.isLoggedIn) {
      unawaited(_load(FilmsShelfTab.friends, _popular.fetchWithFriends));
    }
    unawaited(_load(FilmsShelfTab.soon, _upcoming.fetchUpcoming));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load(
      FilmsShelfTab tab, Future<List<Object>> Function() read) async {
    _films[tab] = null;
    List<Object>? films;
    try {
      films = await read();
    } catch (_) {
      // An older server, or none: the tab goes.
    }
    if (!mounted) return;
    setState(() {
      if (films == null) {
        _films.remove(tab);
      } else {
        _films[tab] = films;
      }
    });
  }

  /// Friends stay with an empty list: there is something to do about it.
  List<FilmsShelfTab> get _tabs => [
        for (final tab in FilmsShelfTab.values)
          if (_films.containsKey(tab) &&
              (tab == FilmsShelfTab.friends ||
                  (_films[tab]?.isNotEmpty ?? true)))
            tab,
      ];

  _ShelfFilm? _shelfFilm(BuildContext context, Object source) =>
      switch (source) {
        PopularFilm(:final filmId, :final title, :final posterUrl) =>
          _ShelfFilm(
            Film(imdbId: filmId, title: title, posterUrl: posterUrl),
            _tab == FilmsShelfTab.friends
                ? context.l10n.shelfFriendCount(source.friends)
                : source.year?.toString() ?? '',
          ),
        // Without an id it has no page to open.
        UpcomingFilm(:final filmId?, :final title, :final posterUrl) =>
          _ShelfFilm(
            Film(imdbId: filmId, title: title, posterUrl: posterUrl),
            MaterialLocalizations.of(context)
                .formatShortDate(source.releaseDate),
          ),
        _ => null,
      };

  void _show(FilmsShelfTab tab) {
    setState(() => _tab = tab);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _page(int direction) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final to = (position.pixels + direction * position.viewportDimension * .8)
        .clamp(0.0, position.maxScrollExtent);
    final duration = calmMotion(HomeLook.open);
    if (duration == Duration.zero) {
      _scroll.jumpTo(to);
    } else {
      unawaited(
          _scroll.animateTo(to, duration: duration, curve: Curves.easeOut));
    }
  }

  void _findFriends() {
    final social = widget.social ?? SocialRepository();
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => UserSearchScreen(
          repository: social,
          onOpenUser: (user) => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ProfileScreen(userId: user.id, socialRepository: social),
            ),
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final tabs = _tabs;
    if (tabs.isEmpty) return const SizedBox.shrink();
    if (!tabs.contains(_tab)) _tab = tabs.first;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final sources = _films[_tab];
    final films = sources == null
        ? null
        : [
            for (final source in sources)
              if (_shelfFilm(context, source) case final film?) film,
          ];
    return Column(
      key: const ValueKey('films-shelf'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: CalmTabs<FilmsShelfTab>(
                values: tabs,
                selected: _tab,
                label: (tab) => switch (tab) {
                  FilmsShelfTab.popular => l10n.shelfPopular,
                  FilmsShelfTab.friends => l10n.shelfFriends,
                  FilmsShelfTab.soon => l10n.shelfSoon,
                },
                keyOf: (tab) => 'films-shelf-${tab.name}',
                onSelected: _show,
              ),
            ),
            // A mouse has no finger to swipe with.
            if (wide && (films?.isNotEmpty ?? false)) ...[
              CalmPill(
                key: const ValueKey('films-shelf-back'),
                icon: Directionality.of(context) == TextDirection.rtl
                    ? BootstrapIcons.chevron_right
                    : BootstrapIcons.chevron_left,
                label: l10n.shelfBack,
                tooltip: l10n.shelfBack,
                onTap: () => _page(-1),
              ),
              CalmPill(
                key: const ValueKey('films-shelf-next'),
                icon: Directionality.of(context) == TextDirection.rtl
                    ? BootstrapIcons.chevron_left
                    : BootstrapIcons.chevron_right,
                label: l10n.shelfNext,
                tooltip: l10n.shelfNext,
                onTap: () => _page(1),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (films != null && films.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(l10n.shelfFriendsEmpty,
                      style: HomeLook.text(15,
                          color: HomeLook.muted, height: 1.4)),
                ),
                const SizedBox(width: 12),
                CalmPill(
                  key: const ValueKey('films-shelf-find-friends'),
                  text: l10n.shelfFindFriends,
                  tone: CalmPillTone.soft,
                  onTap: _findFriends,
                ),
              ],
            ),
          )
        else
          SingleChildScrollView(
            key: const ValueKey('films-shelf-row'),
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            // On phones the posters run on to the edge of the screen.
            clipBehavior: wide ? Clip.hardEdge : Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (films == null)
                  for (var i = 0; i < 6; i++) _slot(i, const _Waiting())
                else
                  for (final (i, film) in films.indexed)
                    _slot(i, _Poster(film)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _slot(int index, Widget child) => Padding(
        padding: EdgeInsetsDirectional.only(start: index == 0 ? 0 : _gap),
        child: SizedBox(width: _posterWidth, child: child),
      );
}

class _Poster extends StatelessWidget {
  const _Poster(this.item);

  final _ShelfFilm item;

  @override
  Widget build(BuildContext context) {
    final film = item.film;
    return CalmTap(
      key: ValueKey('films-shelf-${film.imdbId}'),
      onTap: () => openOverview(context, film),
      radius: 8,
      label: '${film.displayTitle}, ${item.note}',
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: HomeLook.line),
            ),
            child: FilmPoster(
              film: film,
              width: _FilmsShelfState._posterWidth,
              radius: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            film.displayTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(14,
                    weight: FontWeight.w600, color: HomeLook.ink, height: 1.3)
                .copyWith(
                    decoration: hovered ? TextDecoration.underline : null),
          ),
          Text(
            item.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(13, color: HomeLook.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Holds a poster's place, so nothing jumps when the films arrive.
class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: _FilmsShelfState._posterWidth * 1.5,
            decoration: BoxDecoration(
              color: HomeLook.soft,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(' ', style: HomeLook.text(14, height: 1.3)),
          Text(' ', style: HomeLook.text(13, height: 1.4)),
        ],
      );
}
