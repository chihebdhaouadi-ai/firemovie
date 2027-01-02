import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../profile/views/profile_screen.dart';
import '../data/social_models.dart';
import '../data/social_repository.dart';
import '../../../core/widgets/game_button.dart';
import '../../find/views/widgets/film/film_facts.dart'
    show CardGround, FilmHeading;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/page_bar.dart';
import '../../home/views/widgets/calm/titled_page.dart';
import '../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import 'user_search_screen.dart';

const _debounce = Duration(milliseconds: 350);
const _minQueryLength = 2;
const _commentMaxLength = 280;

class MovieSuggestionScreen extends StatefulWidget {
  const MovieSuggestionScreen({
    super.key,
    required this.socialRepository,
    required this.findRepository,
    this.preselectedUserIds = const {},
    this.initialMovie,
  });

  final SocialRepository socialRepository;
  final FindRepository findRepository;
  final Set<int> preselectedUserIds;

  /// The film to suggest, already picked (opened from a film page).
  final Movie? initialMovie;

  @override
  State<MovieSuggestionScreen> createState() => _MovieSuggestionScreenState();
}

class _MovieSuggestionScreenState extends State<MovieSuggestionScreen> {
  final _searchController = TextEditingController();
  final _commentController = TextEditingController();
  final _friendController = TextEditingController();
  final Set<int> _selected = {};
  Timer? _timer;
  int _searchSequence = 0;
  String _query = '';
  bool _searching = false;
  bool _searchFailed = false;
  List<Movie> _results = const [];
  Movie? _movie;

  List<SocialUser> _friends = const [];
  bool _friendsLoading = true;
  bool _friendsFailed = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _selected.addAll(widget.preselectedUserIds);
    _movie = widget.initialMovie;
    _loadFriends();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    _commentController.dispose();
    _friendController.dispose();
    super.dispose();
  }

  Future<void> _loadFriends() async {
    try {
      final connections = await widget.socialRepository.connections();
      if (!mounted) return;
      setState(() {
        _friends = connections.friends;
        _selected.removeWhere(
          (id) => !_friends.any((friend) => friend.id == id),
        );
        _friendsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _friendsLoading = false;
        _friendsFailed = true;
      });
    }
  }

  void _onQueryChanged(String value) {
    _timer?.cancel();
    final query = value.trim();
    if (query.length < _minQueryLength) {
      _searchSequence++;
      setState(() {
        _query = '';
        _searching = false;
        _searchFailed = false;
        _results = const [];
      });
      return;
    }
    _timer = Timer(_debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final sequence = ++_searchSequence;
    setState(() {
      _query = query;
      _searching = true;
      _searchFailed = false;
    });
    try {
      final page = await widget.findRepository.search(query);
      if (!mounted || sequence != _searchSequence) return;
      setState(() {
        _results = page.results;
        _searching = false;
      });
    } catch (_) {
      if (!mounted || sequence != _searchSequence) return;
      setState(() {
        _results = const [];
        _searching = false;
        _searchFailed = true;
      });
    }
  }

  void _pickMovie(Movie movie) {
    _timer?.cancel();
    _searchSequence++;
    _searchController.clear();
    setState(() {
      _movie = movie;
      _query = '';
      _results = const [];
      _searching = false;
    });
  }

  void _clearMovie() => setState(() => _movie = null);

  bool get _allSelected =>
      _friends.isNotEmpty && _selected.length == _friends.length;

  void _toggleAll(bool? value) {
    setState(() {
      if (value ?? false) {
        _selected
          ..clear()
          ..addAll(_friends.map((friend) => friend.id));
      } else {
        _selected.clear();
      }
    });
  }

  void _toggleFriend(int id, bool? value) {
    setState(() {
      if (value ?? false) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
  }

  bool get _canSend => _movie != null && _selected.isNotEmpty && !_sending;

  Future<void> _send() async {
    final movie = _movie;
    if (movie == null || !_canSend) return;
    final l10n = context.l10n;
    setState(() => _sending = true);
    try {
      await widget.socialRepository.sendMovieSuggestion(
        movie: movie,
        comment: _commentController.text.trim(),
        recipientIds: _selected.toList(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      final message = error is ServerFailure && error.code == 'not_friends'
          ? l10n.suggestionNotFriends
          : l10n.suggestionFailed;
      ScaffoldMessenger.of(context).toastFailed(message);
    }
  }

  @override
  Widget build(BuildContext context) =>
      isGlassLook(context) ? _glass(context) : _page(context);

  /// The glass look: the film, then friends on one ground to tick, a line to
  /// go with it and the button that sends it.
  Widget _glass(BuildContext context) {
    final l10n = context.l10n;
    final movie = _movie;
    InputDecoration field(String hint, {IconData? icon}) =>
        iosSearchShape(InputDecoration(
          hintText: hint,
          hintStyle: HomeLook.text(16, color: HomeLook.muted),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          counterText: '',
          prefixIcon: icon == null
              ? null
              : Icon(platformIcon(context, icon),
                  size: 18, color: HomeLook.muted),
        ));
    final words = _friendController.text.trim().toLowerCase();
    final shown = [
      for (final friend in _friends)
        if (friend.username.toLowerCase().contains(words)) friend,
    ];
    final style = HomeLook.text(16, color: HomeLook.ink);
    Widget note(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(text, style: HomeLook.text(15, color: HomeLook.muted)),
        );
    return TitledPage(
      title: movie == null
          ? l10n.suggestionTitle
          : l10n.suggestionTitleFor(movie.displayTitle),
      maxWidth: PageWidth.column,
      art: movie?.posterUrl,
      slivers: [
        SliverList.list(
          children: [
            if (movie != null)
              IosGroup(children: [
                _GlassFilm(
                  movie: movie,
                  end: CalmPill(
                    text: l10n.suggestionChange,
                    tone: CalmPillTone.soft,
                    height: 38,
                    onTap: _clearMovie,
                  ),
                ),
              ])
            else ...[
              TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                cursorColor: HomeLook.accent,
                style: style,
                onChanged: _onQueryChanged,
                decoration: field(l10n.suggestionSearchHint,
                    icon: BootstrapIcons.search),
              ),
              const SizedBox(height: 12),
              if (_results.isNotEmpty && !_searching && !_searchFailed)
                IosGroup(
                  indent: 78,
                  children: [
                    for (final movie in _results)
                      _GlassFilm(movie: movie, onTap: () => _pickMovie(movie)),
                  ],
                )
              else
                _searchBody(context),
            ],
            const SizedBox(height: 32),
            FilmHeading(l10n.suggestionRecipientsSection),
            if (_friendsLoading)
              const ShimmerLoading(LoadingShape.rows, count: 3)
            else if (_friendsFailed)
              note(l10n.suggestionFriendsFailed)
            else if (_friends.isEmpty)
              CardGround(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.suggestionNoFriends,
                        style: HomeLook.text(16,
                            color: HomeLook.muted, height: 1.45)),
                    const SizedBox(height: 16),
                    CalmPill(
                      key: const ValueKey('suggestion-find-friends'),
                      text: l10n.shelfFindFriends,
                      icon: BootstrapIcons.person_plus,
                      tone: CalmPillTone.ink,
                      onTap: _findFriends,
                    ),
                  ],
                ),
              )
            else ...[
              TextField(
                key: const ValueKey('suggestion-find-friend'),
                controller: _friendController,
                cursorColor: HomeLook.accent,
                style: style,
                onChanged: (_) => setState(() {}),
                decoration: field(l10n.suggestionFindFriend,
                    icon: BootstrapIcons.search),
              ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                note(l10n.suggestionNoFriendFound)
              else
                IosGroup(
                  indent: 74,
                  children: [
                    // Everyone, so not beside a few found by name.
                    if (words.isEmpty)
                      _GlassFriend(
                        name: l10n.suggestionSelectAll,
                        on: _allSelected,
                        onTap: () => _toggleAll(!_allSelected),
                      ),
                    for (final friend in shown)
                      _GlassFriend(
                        name: friend.username,
                        url: friend.avatarUrl,
                        face: true,
                        on: _selected.contains(friend.id),
                        onTap: () => _toggleFriend(
                            friend.id, !_selected.contains(friend.id)),
                      ),
                  ],
                ),
            ],
            if (_friendsLoading || _friendsFailed || _friends.isNotEmpty) ...[
              const SizedBox(height: 24),
              TextField(
                controller: _commentController,
                maxLength: _commentMaxLength,
                minLines: 2,
                maxLines: 4,
                cursorColor: HomeLook.accent,
                style: style,
                decoration: field(l10n.suggestionCommentHint),
              ),
              const SizedBox(height: 24),
              CalmPill(
                text: l10n.suggestionSend,
                tone: CalmPillTone.ink,
                height: 50,
                expand: true,
                onTap: _canSend ? _send : null,
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// To someone's profile, where they are asked. Whoever said yes since is
  /// here on the way back.
  Future<void> _findFriends() async {
    final navigator = Navigator.of(context);
    await navigator.push<void>(MaterialPageRoute<void>(
      builder: (_) => UserSearchScreen(
        repository: widget.socialRepository,
        onOpenUser: (user) => navigator.push<void>(MaterialPageRoute<void>(
          builder: (_) => ProfileScreen(
              userId: user.id, socialRepository: widget.socialRepository),
        )),
      ),
    ));
    if (mounted) unawaited(_loadFriends());
  }

  Widget _page(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: SubpageAppBar(
        title: switch (_movie) {
          final movie? => l10n.suggestionTitleFor(movie.displayTitle),
          null => l10n.suggestionTitle,
        },
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
              children: [
                _movieSection(context),
                SizedBox(height: tokens.spaceLg),
                _SectionTitle(title: l10n.suggestionRecipientsSection),
                SizedBox(height: tokens.spaceSm),
                _recipientsSection(context),
                SizedBox(height: tokens.spaceLg),
                TextField(
                  controller: _commentController,
                  maxLength: _commentMaxLength,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: l10n.suggestionCommentHint,
                  ),
                ),
                SizedBox(height: tokens.spaceLg),
                SizedBox(
                  width: double.infinity,
                  child: GameButton(
                    onPressed: _canSend ? _send : null,
                    label: l10n.suggestionSend,
                    style: GameButtonStyle.blue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _movieSection(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final movie = _movie;
    if (movie != null) {
      return _MovieRow(
        movie: movie,
        trailing: TextButton(
          onPressed: _clearMovie,
          child: Text(l10n.suggestionChange),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
          decoration: InputDecoration(
            hintText: l10n.suggestionSearchHint,
            prefixIcon: const Icon(BootstrapIcons.search),
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        _searchBody(context),
      ],
    );
  }

  Widget _searchBody(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    if (_searchFailed) return _Message(text: l10n.suggestionSearchFailed);
    if (_searching) {
      return LinearProgressIndicator(
        color: AppColors.accentGlow,
        backgroundColor: AppColors.surfaceRaised,
      );
    }
    if (_results.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final movie in _results)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spaceSm),
              child: _MovieRow(
                movie: movie,
                onTap: () => _pickMovie(movie),
                trailing: const Icon(BootstrapIcons.chevron_right),
              ),
            ),
        ],
      );
    }
    final typed = _searchController.text.trim();
    if (typed.isEmpty) return _Message(text: l10n.suggestionPickMovie);
    if (typed.length < _minQueryLength) {
      return _Message(text: l10n.suggestionSearchMinChars);
    }
    if (_query == typed) return _Message(text: l10n.suggestionSearchEmpty);
    return const SizedBox.shrink();
  }

  Widget _recipientsSection(BuildContext context) {
    final l10n = context.l10n;

    if (_friendsLoading) {
      return LinearProgressIndicator(
        color: AppColors.accentGlow,
        backgroundColor: AppColors.surfaceRaised,
      );
    }
    if (_friendsFailed) return _Message(text: l10n.suggestionFriendsFailed);
    if (_friends.isEmpty) return _Message(text: l10n.suggestionNoFriends);

    final words = _friendController.text.trim().toLowerCase();
    final shown = [
      for (final friend in _friends)
        if (friend.username.toLowerCase().contains(words)) friend,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('suggestion-find-friend'),
          controller: _friendController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.suggestionFindFriend,
            prefixIcon: const Icon(BootstrapIcons.search, size: 18),
          ),
        ),
        const SizedBox(height: 6),
        if (shown.isEmpty) _Message(text: l10n.suggestionNoFriendFound),
        // Everyone, so not beside a few found by name.
        if (words.isEmpty)
          CheckboxListTile(
            value: _allSelected,
            onChanged: _toggleAll,
            title: Text(l10n.suggestionSelectAll),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        for (final friend in shown)
          CheckboxListTile(
            value: _selected.contains(friend.id),
            onChanged: (value) => _toggleFriend(friend.id, value),
            title: Text(friend.username),
            secondary: _FriendAvatar(user: friend),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
          ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
      ),
    );
  }
}

class _MovieRow extends StatelessWidget {
  const _MovieRow({required this.movie, required this.trailing, this.onTap});

  final Movie movie;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final year = movie.year;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(tokens.radiusMd),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusMd),
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceSm),
          child: Row(
            children: [
              _PosterThumb(url: movie.posterUrl),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (year != null)
                      Text(
                        '$year',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterThumb extends StatelessWidget {
  const _PosterThumb({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final poster = url;
    return SizedBox(
      width: 40,
      height: 60,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        child: poster == null
            ? ColoredBox(color: AppColors.panelBorder)
            : CachedNetworkImage(
                imageUrl: poster,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) =>
                    ColoredBox(color: AppColors.panelBorder),
              ),
      ),
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.user});

  final SocialUser user;

  @override
  Widget build(BuildContext context) {
    final avatar = user.avatarUrl;
    final initial = user.username.isEmpty
        ? ''
        : user.username.substring(0, 1).toUpperCase();

    return CircleAvatar(
      backgroundColor: AppColors.surfaceRaised,
      backgroundImage:
          avatar == null ? null : CachedNetworkImageProvider(avatar),
      child: avatar == null
          ? Text(
              initial,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.accentGlow,
                  ),
            )
          : null,
    );
  }
}

/// A film to send, or one that was found.
class _GlassFilm extends StatelessWidget {
  const _GlassFilm({required this.movie, this.onTap, this.end});

  final Movie movie;
  final VoidCallback? onTap;
  final Widget? end;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 0,
        sinks: false,
        label: movie.displayTitle,
        builder: (context, hovered) => Container(
          color: hovered && onTap != null ? HomeLook.fill : null,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                height: 72,
                child: CalmPoster(
                    title: movie.title, url: movie.posterUrl, radius: 8),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(17,
                          weight: FontWeight.w500, color: HomeLook.ink),
                    ),
                    if (movie.year case final year?)
                      Text('$year',
                          style: HomeLook.text(14, color: HomeLook.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              end ??
                  Icon(AppIcons.forwardFor(context),
                      size: 14, color: HomeLook.muted),
            ],
          ),
        ),
      );
}

/// Someone to send it to, with a tick once they are chosen.
class _GlassFriend extends StatelessWidget {
  const _GlassFriend({
    required this.name,
    required this.on,
    required this.onTap,
    this.url,
    this.face = false,
  });

  final String name;
  final String? url;
  final bool face;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 0,
        sinks: false,
        selected: on,
        label: name,
        builder: (context, hovered) => Container(
          color: hovered ? HomeLook.fill : null,
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              if (face)
                TakeAvatar(name: name, url: url, size: 42)
              else
                SizedBox(
                  width: 42,
                  child: Icon(platformIcon(context, BootstrapIcons.people),
                      size: 22, color: HomeLook.accent),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(16,
                        weight: FontWeight.w500, color: HomeLook.ink)),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: calmMotion(HomeLook.hover),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? HomeLook.accent : null,
                  border: Border.all(
                      width: 1.5, color: on ? HomeLook.accent : HomeLook.muted),
                ),
                child: on
                    ? Icon(platformIcon(context, BootstrapIcons.check_lg),
                        size: 14, color: HomeLook.onAccent)
                    : null,
              ),
            ],
          ),
        ),
      );
}
