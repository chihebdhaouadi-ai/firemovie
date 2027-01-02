import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/session.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../../../../../core/widgets/row_ends.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../film_reviews/presentation/widgets/post_tag.dart';
import '../../../../popular/data/popular_film.dart';
import '../../../../popular/data/popular_repository.dart';
import '../../../../profile/views/profile_screen.dart';
import '../../../../social/data/social_repository.dart';
import '../../../../social/views/user_search_screen.dart';
import '../../../../upcoming/data/upcoming_film.dart';
import '../../../../upcoming/data/upcoming_repository.dart';
import '../../../data/home_models.dart';
import 'calm_controls.dart';
import 'ios_parts.dart';
import 'shelf_poster.dart';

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
    unawaited(_load(FilmsShelfTab.soon, _comingSoon));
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

  /// What the open row covers, beside the tabs; nothing when it covers more.
  String? _span(AppLocalizations l10n, List<Object>? sources) => switch (_tab) {
        FilmsShelfTab.popular => l10n.shelfThisWeek,
        FilmsShelfTab.friends => sources != null &&
                sources.isNotEmpty &&
                sources.every((film) => film is PopularFilm && film.thisWeek)
            ? l10n.shelfThisWeek
            : null,
        FilmsShelfTab.soon => sources != null && sources.every(_withinMonth)
            ? l10n.shelfThisMonth
            : null,
      };

  static bool _withinMonth(Object film) =>
      film is UpcomingFilm &&
      film.releaseDate.isBefore(DateTime.now().add(const Duration(days: 31)));

  /// Films out within a month; every one that is known when there are none.
  Future<List<Object>> _comingSoon() async {
    final films = await _upcoming.fetchUpcoming();
    final month = films.where(_withinMonth).toList();
    return month.isEmpty ? films : month;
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
    final ios = isGlassPhone(context);
    String label(FilmsShelfTab tab) => switch (tab) {
          FilmsShelfTab.popular => l10n.shelfPopular,
          FilmsShelfTab.friends => l10n.shelfFriends,
          FilmsShelfTab.soon => l10n.shelfSoon,
        };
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
              child: ios
                  ? IosChips<FilmsShelfTab>(
                      quiet: true,
                      values: tabs,
                      selected: _tab,
                      label: label,
                      keyOf: (tab) => 'films-shelf-${tab.name}',
                      onSelected: _show,
                    )
                  : SingleChildScrollView(
// One line in every language: it slides rather than wraps.
                      scrollDirection: Axis.horizontal,
                      child: CalmTabs<FilmsShelfTab>(
                        values: tabs,
                        selected: _tab,
                        label: label,
                        keyOf: (tab) => 'films-shelf-${tab.name}',
                        onSelected: _show,
                      ),
                    ),
            ),
            if (_span(l10n, sources) case final span?) ...[
              const SizedBox(width: 12),
              // A label like those on posts, so it is not taken for a tab.
              PostTag(span, key: const ValueKey('films-shelf-span')),
            ],
          ],
        ),
        SizedBox(height: wide && isGlassLook(context) ? 18 : 10),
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
          _ends(
            context,
            wide: wide,
            child: SingleChildScrollView(
              key: const ValueKey('films-shelf-row'),
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              // On phones the posters run on to the edge of the screen.
              clipBehavior:
                  wide && !isGlassLook(context) ? Clip.hardEdge : Clip.none,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (films == null)
                    for (var i = 0; i < 6; i++) _slot(i, const ShelfWaiting())
                  else
                    for (final (i, film) in films.indexed)
                      _slot(
                          i,
                          ShelfPoster(
                            key: ValueKey('films-shelf-${film.film.imdbId}'),
                            film: film.film,
                            note: film.note,
                          )),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// What tells that the row goes on, and moves it with a mouse.
  Widget _ends(BuildContext context,
          {required bool wide, required Widget child}) =>
      isGlassLook(context)
          ? RowEnds(
              key: ValueKey('films-shelf-hints-${_tab.name}'),
              name: 'films-shelf',
              controller: _scroll,
              artHeight: shelfPosterWidth(context) * 1.5,
              child: child,
            )
          : _SwipeHints(
              key: ValueKey('films-shelf-hints-${_tab.name}'),
              both: wide,
              onPage: _page,
              child: child,
            );

  Widget _slot(int index, Widget child) => Padding(
        padding: EdgeInsetsDirectional.only(
            start: index == 0 ? 0 : shelfGap(context)),
        child: SizedBox(width: shelfPosterWidth(context), child: child),
      );
}

/// Says that a row goes on: a faint arrow over its last poster that comes and
/// goes until the row is moved. It can be clicked, as can the one back that a
/// mouse gets with [both].
class _SwipeHints extends StatefulWidget {
  const _SwipeHints({
    super.key,
    required this.both,
    required this.onPage,
    required this.child,
  });

  final bool both;
  final ValueChanged<int> onPage;
  final Widget child;

  @override
  State<_SwipeHints> createState() => _SwipeHintsState();
}

class _SwipeHintsState extends State<_SwipeHints>
    with SingleTickerProviderStateMixin {
  /// Long enough to be noticed; then it rests, so the page does too.
  static const _blinks = 10;

  late final _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    // The app turns motion off for the web build; this one answers to the
    // browser's own setting, as [calmMotion] does.
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _before = false;
  bool _after = false;

  @override
  void initState() {
    super.initState();
    if (calmMotion(HomeLook.open) > Duration.zero) {
      unawaited(_blink());
    }
  }

  Future<void> _blink() async {
    try {
      await _glow.repeat(reverse: true, count: _blinks * 2).orCancel;
      _glow.value = 0;
    } on TickerCanceled {
      // Moved, or gone.
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  bool _measure(ScrollMetrics metrics) {
    final before = metrics.extentBefore > 1;
    final after = metrics.extentAfter > 1;
    // Moved once: it is known now.
    if (before && _glow.isAnimating) _glow.value = 0;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (note) => _measure(note.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) => _measure(note.metrics),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              widget.child,
              if (_after) _arrow(context, back: false),
              if (_before && widget.both) _arrow(context, back: true),
            ],
          ),
        ),
      );

  Widget _arrow(BuildContext context, {required bool back}) {
    final l10n = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final label = back ? l10n.shelfBack : l10n.shelfNext;
    return PositionedDirectional(
      start: back ? 6 : null,
      end: back ? null : 6,
      top: 0,
      height: shelfPosterWidth(context) * 1.5,
      child: Center(
        child: CalmTap(
          key: ValueKey(back ? 'films-shelf-back' : 'films-shelf-next'),
          onTap: () => widget.onPage(back ? -1 : 1),
          radius: 22,
          label: label,
          tooltip: label,
          builder: (context, hovered) => FadeTransition(
            opacity: hovered
                ? kAlwaysCompleteAnimation
                : back
                    ? const AlwaysStoppedAnimation(.6)
                    : Tween<double>(begin: .7, end: .2).animate(CurvedAnimation(
                        parent: _glow, curve: Curves.easeInOut)),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xCC000000),
                // Seen on dark covers too.
                border: Border.all(color: const Color(0x66FFFFFF)),
              ),
              child: Icon(
                back == rtl
                    ? BootstrapIcons.chevron_right
                    : BootstrapIcons.chevron_left,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
