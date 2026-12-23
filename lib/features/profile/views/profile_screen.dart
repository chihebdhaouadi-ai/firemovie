import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../account/views/widgets/auth_shell.dart' show languageNames;
import '../../../core/auth/sign_in_prompt.dart';
import '../../../core/session.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/app_locale.dart';
import '../../../core/auth/auth_cubit.dart';
import '../../../core/avatar_frames.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/game_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../leaderboard/views/leaderboard_how_it_works_screen.dart';
import '../../leaderboard/views/leaderboard_screen.dart';
import '../../overview/views/widgets/overview_panel.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../social/views/movie_suggestion_screen.dart';
import '../data/challenge_repository.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';
import '../data/public_profile_content.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import 'widgets/profile_saved_grid.dart';
import 'widgets/profile_stats_panel.dart';
import 'widgets/profile_header.dart';
import 'widgets/connections_sheet.dart';
import 'widgets/my_takes_section.dart';
import 'widgets/profile_layout.dart';
import 'widgets/own_profile_header.dart';
import 'profile_settings_screen.dart';
import 'widgets/public_profile_panels.dart';
import 'widgets/profile_widgets.dart';
import '../../../core/theme/app_icons.dart';

class ProfileScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => switch (userId) {
        final id? => AppAddress.user(id),
        null => AppAddress.profile,
      };

  const ProfileScreen({
    super.key,
    this.userId,
    this.repository,
    this.socialRepository,
    this.pickImage,
    this.reviews,
    this.movieLists,
    this.challenges,
  });

  final int? userId;
  final ProfileRepository? repository;
  final SocialRepository? socialRepository;

  /// Where your saved topics load from; the real API when left out.
  final ReviewRepository? reviews;

  /// Where your saved lists load from; the real API when left out.
  final MovieListRepository? movieLists;

  /// Where watch challenges load from; the real API when left out.
  final ChallengeRepository? challenges;
  final Future<XFile?> Function()? pickImage;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileRepository _repository;
  late final SocialRepository _social;
  final FindRepository _find = FindRepository();
  UserProfile? _profile;
  Future<PublicProfileContent>? _publicContent;
  List<SocialUser> _following = const [];
  List<SocialUser> _followers = const [];
  bool _loading = true;
  bool _failed = false;
  bool _friendBusy = false;

  /// Own profile: Takes, Saved, Rewards. Someone else's: Collections,
  /// Takes, Rewards.
  int _tab = 0;

  /// The Stats tab loads several lists; it waits until it is first opened.
  bool _statsOpened = false;

  bool get _isOwn => widget.userId == null;

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProfileRepository();
    _social = widget.socialRepository ?? SocialRepository();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<PublicProfileContent> _fetchPublicContent() {
    final future = _repository.fetchContent(widget.userId!);
    // The next frame attaches FutureBuilder, after the request may have failed.
    future.ignore();
    return future;
  }

  Future<UserProfile> _fetchProfile() =>
      _isOwn ? _repository.fetchMe() : _repository.fetchUser(widget.userId!);

  Future<void> _load() async {
    // Profiles are for members; guests get a way to become one.
    if (Session.isGuest) return;
    try {
      final profile = await _fetchProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
        if (!_isOwn) _publicContent = _fetchPublicContent();
      });
      if (_isOwn) {
        _loadSocial();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _failed = false;
    });
    _load();
  }

  Future<void> _refreshProfile() async {
    try {
      final profile = await _fetchProfile();
      if (!mounted) return;
      setState(() => _profile = profile);
    } catch (_) {
      // Keep the last loaded profile when a refresh fails.
    }
  }

  Future<void> _loadSocial() async {
    try {
      final connections = await _social.connections();
      if (!mounted) return;
      setState(() {
        _following = connections.following;
        _followers = connections.followers;
      });
    } catch (_) {
      // Connection chips are optional; the profile still renders without them.
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openUser(int userId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          userId: userId,
          repository: _repository,
          socialRepository: _social,
        ),
      ),
    );
  }

  void _openLeaderboard() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              tooltip: context.l10n.profileBack,
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(AppIcons.backFor(context),
                  size: 22, color: AppColors.textPrimary),
            ),
          ),
          body: const SafeArea(top: false, child: LeaderboardScreen()),
        ),
      ),
    );
  }

  Future<void> _openSuggest({int? preselectedUserId}) async {
    final l10n = context.l10n;
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MovieSuggestionScreen(
          socialRepository: _social,
          findRepository: _find,
          preselectedUserIds: {
            if (preselectedUserId != null) preselectedUserId,
          },
        ),
      ),
    );
    if (sent == true && mounted) _showSnack(l10n.suggestionSent);
  }

  void _openSettings() {
    final l10n = context.l10n;
    Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => ProfileSettingsScreen(actions: [
        ProfileSettingsAction(
            icon: BootstrapIcons.camera,
            label: l10n.profileEditPhoto,
            onTap: _editAvatar),
        ProfileSettingsAction(
            icon: BootstrapIcons.image,
            label: l10n.profileEditCover,
            onTap: _editCover),
        ProfileSettingsAction(
            icon: BootstrapIcons.pencil,
            label: l10n.profileEditBio,
            onTap: _editBio),
        ProfileSettingsAction(
            icon: BootstrapIcons.camera_reels,
            label: l10n.suggestMovieAction,
            onTap: _openSuggest),
        ProfileSettingsAction(
            icon: BootstrapIcons.trophy,
            label: l10n.leaderboardTabLabel,
            onTap: _openLeaderboard),
        ProfileSettingsAction(
            icon: BootstrapIcons.translate,
            label: l10n.profileLanguageButton,
            onTap: _openLanguagePicker),
        ProfileSettingsAction(
            icon: BootstrapIcons.circle_half,
            label: l10n.profileThemeButton,
            onTap: _openThemePicker),
        ProfileSettingsAction(
            icon: BootstrapIcons.question_circle,
            label: l10n.leaderboardHowItWorks,
            onTap: _openHowItWorks),
        ProfileSettingsAction(
            icon: BootstrapIcons.box_arrow_right,
            label: l10n.profileLogout,
            onTap: _logout,
            destructive: true),
      ]),
    ));
  }

  void _openConnections(ConnectionsTab tab) {
    showConnectionsSheet(
      context,
      followers: _followers,
      following: _following,
      initial: tab,
      onOpen: (user) => _openUser(user.id),
    );
  }

  void _openThemePicker() {
    showDialog<void>(
      context: context,
      builder: (_) => const _ThemePicker(),
    );
  }

  void _openLanguagePicker() {
    showDialog<void>(
      context: context,
      builder: (_) => const _LanguagePicker(),
    );
  }

  void _logout() {
    // Signs out (clears the token everywhere) and returns to Home as a guest.
    context.read<AuthCubit>().signOut();
    // The root navigator: on wide windows this page sits in the centre
    // column's own navigator, which has no named routes.
    Navigator.of(context, rootNavigator: true)
        .pushNamedAndRemoveUntil('/', (route) => false);
  }

  /// A new avatar or cover is uploading.
  bool _avatarBusy = false;
  bool _coverBusy = false;

  Future<void> _editAvatar() async {
    if (_avatarBusy) return;
    final l10n = context.l10n;
    final file = await (widget.pickImage ?? _defaultPickImage)();
    if (file == null || !mounted) return;
    setState(() => _avatarBusy = true);
    try {
      await _repository.uploadAvatar(file);
      await _refreshProfile();
    } catch (_) {
      if (mounted) _showSnack(l10n.profileSaveFailed);
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  Future<void> _editCover() async {
    if (_coverBusy) return;
    final l10n = context.l10n;
    final file = await (widget.pickImage ?? _defaultPickImage)();
    if (file == null || !mounted) return;
    setState(() => _coverBusy = true);
    try {
      await _repository.uploadCover(file);
      await _refreshProfile();
    } catch (_) {
      if (mounted) _showSnack(l10n.profileSaveFailed);
    } finally {
      if (mounted) setState(() => _coverBusy = false);
    }
  }

  /// Equips an unlocked frame straight away; reverts if the server refuses.
  Future<void> _equipFrame(String frameKey) async {
    final profile = _profile;
    if (profile == null || profile.equippedFrame == frameKey) return;
    final previous = profile.equippedFrame;
    setState(() => _profile = profile.withEquippedFrame(frameKey));
    try {
      await _repository.setEquippedFrame(frameKey);
    } catch (_) {
      if (!mounted) return;
      final current = _profile;
      if (current != null) {
        setState(() => _profile = current.withEquippedFrame(previous));
      }
      _showSnack(context.l10n.frameUpdateFailed);
    }
  }

  void _openHowItWorks() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const LeaderboardHowItWorksScreen(),
      ),
    );
  }

  static Future<XFile?> _defaultPickImage() {
    return ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      imageQuality: 85,
    );
  }

  Future<void> _editBio() async {
    final l10n = context.l10n;
    final bio = await showDialog<String>(
      context: context,
      builder: (_) => _BioEditor(initialText: _profile?.bio ?? ''),
    );
    if (bio == null || !mounted) return;
    try {
      await _repository.saveBio(bio);
      await _refreshProfile();
    } catch (_) {
      if (mounted) _showSnack(l10n.profileSaveFailed);
    }
  }

  void _setFriendship(Friendship state, {int? friendRequestId}) {
    final profile = _profile;
    if (profile == null) return;
    setState(() {
      _profile = profile.withFriendship(
        state,
        friendRequestId: friendRequestId,
      );
    });
  }

  Future<void> _addFriend() async {
    final profile = _profile;
    if (profile == null || _friendBusy) return;
    final l10n = context.l10n;
    setState(() => _friendBusy = true);
    _setFriendship(Friendship.outgoing);
    try {
      final requestId = await _social.sendFriendRequest(profile.id);
      if (!mounted) return;
      _setFriendship(Friendship.outgoing, friendRequestId: requestId);
      _showSnack(l10n.friendRequestSent);
    } catch (error) {
      if (!mounted) return;
      if (error is ServerFailure && error.code == 'already_connected') {
        _showSnack(l10n.friendAlreadyConnected);
        _refreshProfile();
      } else {
        _setFriendship(Friendship.none);
        _showSnack(l10n.friendActionFailed);
      }
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  Future<void> _changeFriendship({
    required Friendship next,
    required Friendship previous,
    required int requestId,
    required Future<void> Function() call,
  }) async {
    if (_friendBusy) return;
    final l10n = context.l10n;
    setState(() => _friendBusy = true);
    _setFriendship(next);
    try {
      await call();
    } catch (error) {
      if (!mounted) return;
      if (error is ServerFailure && error.code == 'not_found') {
        _showSnack(l10n.friendRequestGone);
        _refreshProfile();
      } else {
        _setFriendship(previous, friendRequestId: requestId);
        _showSnack(l10n.friendActionFailed);
      }
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  void _onCancel() {
    final requestId = _profile?.friendRequestId;
    if (requestId == null) return;
    _changeFriendship(
      next: Friendship.none,
      previous: Friendship.outgoing,
      requestId: requestId,
      call: () => _social.cancelFriendRequest(requestId),
    );
  }

  void _onAccept() {
    final requestId = _profile?.friendRequestId;
    if (requestId == null) return;
    _changeFriendship(
      next: Friendship.friends,
      previous: Friendship.incoming,
      requestId: requestId,
      call: () => _social.acceptFriendRequest(requestId),
    );
  }

  void _onDecline() {
    final requestId = _profile?.friendRequestId;
    if (requestId == null) return;
    _changeFriendship(
      next: Friendship.none,
      previous: Friendship.incoming,
      requestId: requestId,
      call: () => _social.declineFriendRequest(requestId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final theme = Theme.of(context);
    final background = ProfileColors.background(context);
    final font = AppPalette.current.font;
    if (Session.isGuest) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: Align(
          alignment: const Alignment(0, -.4),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SignInPrompt(
                title: l10n.authProfilesTitle,
                body: l10n.authProfilesBody,
                reason: l10n.authReasonPeople,
                onSignedIn: () {
                  if (!mounted) return;
                  setState(() {});
                  unawaited(_load());
                },
              ),
            ),
          ),
        ),
      );
    }
    return Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamily: font),
          primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: font),
        ),
        child: Scaffold(
          backgroundColor: background,
          // Someone else's profile is the same page as yours, with a back
          // button and the block menu in a plain bar above it.
          appBar: _isOwn
              ? null
              : AppBar(
                  backgroundColor: background,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  leading: IconButton(
                    tooltip: l10n.profileBack,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(AppIcons.backFor(context),
                        size: 22, color: ProfileColors.ink(context)),
                  ),
                  actions: [
                    IconButton(
                      tooltip: l10n.profileMoreTooltip,
                      onPressed: () => showProfileBlockDialog(context),
                      icon: Icon(BootstrapIcons.three_dots_vertical,
                          size: 20, color: ProfileColors.ink(context)),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
          body: SafeArea(
            top: _isOwn,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 935),
                child: _failed
                    ? _ErrorState(onRetry: _retry)
                    : _buildContent(context),
              ),
            ),
          ),
        ));
  }

  Widget _buildContent(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final profile = _profile;
    final isOwn = _isOwn;
    final progress = profile?.progress ?? ProfileProgress.empty;
    final username = profile?.username ?? '';

    final gutter = tokens.spaceLg + 4;
    final header = isOwn
        ? OwnProfileHeader(
            username: username,
            avatarUrl: profile?.avatarUrl,
            frame: profile?.equippedFrame,
            bio: profile?.bio ?? '',
            takes: profile?.reviews ?? 0,
            followers: profile?.followers ?? 0,
            following: profile?.following ?? 0,
            avatarBusy: _avatarBusy,
            onAvatar: _editAvatar,
            onSettings: _openSettings,
            onBio: _editBio,
            onFollowers: () => _openConnections(ConnectionsTab.followers),
            onFollowing: () => _openConnections(ConnectionsTab.following),
          )
        : OwnProfileHeader(
            username: username,
            avatarUrl: profile?.avatarUrl,
            frame: profile?.equippedFrame,
            bio: profile?.bio ?? '',
            takes: profile?.reviews ?? 0,
            followers: profile?.followers ?? 0,
            following: profile?.following ?? 0,
            trailing: profile?.friendship == Friendship.none
                ? FilledButton(
                    onPressed: _friendBusy ? null : _addFriend,
                    style: FilledButton.styleFrom(
                      backgroundColor: ProfileColors.ink(context),
                      foregroundColor: ProfileColors.background(context),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(l10n.friendAdd),
                  )
                : null,
          );

    return ListView(
      controller: _scroll,
      padding: EdgeInsets.only(bottom: tokens.spaceXl + 8),
      children: [
        header,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_loading) ...[
                SizedBox(height: tokens.spaceMd),
                LinearProgressIndicator(
                  color: AppColors.accentGlow,
                  backgroundColor: AppColors.surfaceRaised,
                ),
              ],
              if (!isOwn &&
                  profile != null &&
                  profile.friendship != Friendship.none) ...[
                FriendActionRow(
                  state: profile.friendship,
                  busy: _friendBusy,
                  onAdd: _addFriend,
                  onCancel: _onCancel,
                  onAccept: _onAccept,
                  onDecline: _onDecline,
                  onSuggest: () => _openSuggest(preselectedUserId: profile.id),
                ),
                SizedBox(height: tokens.spaceLg),
              ],
              if (isOwn) ...[
                ProfileTabBar(
                  labels: [
                    l10n.profileStatReviews,
                    l10n.profileSavedTitle,
                    l10n.profileStatRewards,
                    l10n.profileTabStats,
                  ],
                  icons: const [
                    BootstrapIcons.chat_square_text,
                    BootstrapIcons.bookmark,
                    BootstrapIcons.trophy,
                    BootstrapIcons.bar_chart,
                  ],
                  selected: _tab,
                  onChanged: (i) => setState(() {
                    _tab = i;
                    if (i == 3) _statsOpened = true;
                  }),
                ),
                // Keep each panel alive so switching tabs doesn't refetch.
                Visibility(
                  visible: _tab == 0,
                  maintainState: true,
                  child: MyTakesSection(reviews: widget.reviews),
                ),
                Visibility(
                  visible: _tab == 1,
                  maintainState: true,
                  child: _buildSavedPanel(context),
                ),
                Visibility(
                  visible: _tab == 2,
                  maintainState: true,
                  child: _buildRewardsPanel(context, progress),
                ),
                // Built on first open, then kept so switching back is instant.
                if (_statsOpened)
                  Visibility(
                    visible: _tab == 3,
                    maintainState: true,
                    child: ProfileStatsPanel(
                      reviews: widget.reviews,
                      movieLists: widget.movieLists,
                    ),
                  ),
              ] else ...[
                ProfileTabBar(
                  labels: [
                    l10n.homeCollectionsTitle,
                    l10n.profileStatReviews,
                    l10n.profileStatRewards,
                  ],
                  icons: const [
                    BootstrapIcons.collection,
                    BootstrapIcons.chat_square_text,
                    BootstrapIcons.trophy,
                  ],
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                if (_tab == 2)
                  _buildRewardsPanel(context, progress)
                else
                  FutureBuilder<PublicProfileContent>(
                    future: _publicContent,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return TextButton(
                          onPressed: () => setState(() {
                            _publicContent = _fetchPublicContent();
                          }),
                          child: Text(l10n.profileRetry),
                        );
                      }
                      final content = snapshot.data;
                      if (content == null) {
                        return const LinearProgressIndicator();
                      }
                      return _tab == 0
                          ? PublicProfileCollections(
                              content: content, movieLists: widget.movieLists)
                          : PublicProfileTakes(
                              content: content, reviews: widget.reviews);
                    },
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSavedPanel(BuildContext context) => ProfileSavedGrid(
        reviews: widget.reviews,
        movieLists: widget.movieLists,
      );

  /// Rewards shows only the frames collected; challenges moved to their own
  /// page (side bar, or the SAGE menu from 600 pt). On someone else's
  /// profile the frames only show: tapping one equips nothing.
  Widget _buildRewardsPanel(BuildContext context, ProfileProgress progress) {
    final tokens = context.tokens;
    final profile = _profile;
    final username = profile?.username ?? '';
    final initial = username.isEmpty ? '' : username.substring(0, 1);
    final collected = [
      for (final frame in progress.frames)
        if (frame.unlocked) frame,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (collected.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spaceXl),
            child: Text(
              _isOwn
                  ? context.l10n.profileNoFramesYet
                  : context.l10n.profileTheirNoFrames,
              textAlign: TextAlign.center,
              style: TextStyle(color: ProfileColors.muted(context)),
            ),
          )
        else
          ProfileFramesSection(
            frames: collected,
            equipped: profile?.equippedFrame ?? defaultFrameKey,
            initial: initial,
            onSelect: _isOwn ? _equipFrame : null,
          ),
      ],
    );
  }
}

class _BioEditor extends StatefulWidget {
  const _BioEditor({required this.initialText});

  final String initialText;

  @override
  State<_BioEditor> createState() => _BioEditorState();
}

class _BioEditorState extends State<_BioEditor> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(l10n.profileEditBioTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        decoration: InputDecoration(hintText: l10n.profileBioHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.profileCancel),
        ),
        GameButton(
          label: l10n.profileSave,
          style: GameButtonStyle.blue,
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
        ),
      ],
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <(Locale?, String)>[
      (null, l10n.profileLanguageSystem),
      for (final locale in AppLocalizations.supportedLocales)
        (locale, languageNames[locale.languageCode] ?? locale.languageCode),
    ];

    return ValueListenableBuilder<Locale?>(
      valueListenable: AppLocale.current,
      builder: (context, current, child) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.profileLanguageDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (locale, name) in options)
              ListTile(
                title: Text(name),
                trailing: locale?.languageCode == current?.languageCode
                    ? Icon(BootstrapIcons.check_lg, color: AppColors.accentGlow)
                    : null,
                onTap: () {
                  AppLocale.select(locale);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.profileCancel),
          ),
        ],
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <(ThemeMode, String, IconData)>[
      (ThemeMode.system, l10n.profileThemeSystem, BootstrapIcons.circle_half),
      (ThemeMode.light, l10n.profileThemeLight, BootstrapIcons.sun),
      (ThemeMode.dark, l10n.profileThemeDark, BootstrapIcons.moon),
    ];

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppThemeMode.current,
      builder: (context, current, child) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.profileThemeDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (mode, name, icon) in options)
              ListTile(
                leading: Icon(icon, color: AppColors.textSecondary),
                title: Text(name),
                selected: mode == current,
                selectedColor: AppColors.textPrimary,
                trailing: mode == current
                    ? Icon(BootstrapIcons.check_lg, color: AppColors.accentGlow)
                    : null,
                onTap: () {
                  AppThemeMode.select(mode);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.profileCancel),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(tokens.spaceLg),
      child: OverviewPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.profileErrorTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: tokens.spaceSm),
            GameButton(
              label: l10n.profileRetry,
              style: GameButtonStyle.blue,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
