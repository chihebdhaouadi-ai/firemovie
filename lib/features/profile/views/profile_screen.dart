import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../streak/views/streak_parts.dart';
import '../../streak/views/streak_page.dart';
import '../../streak/bloc/streak_cubit.dart';
import '../../../core/auth/auth_cubit.dart';
import '../../../core/auth/sign_in_prompt.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/viewer.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../l10n/app_localizations.dart';
import '../../about/views/widgets/about_layout.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../find/data/find_repository.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../leaderboard/views/leaderboard_how_it_works_screen.dart';
import '../../leaderboard/views/leaderboard_screen.dart';
import '../../messaging/data/messaging_repository.dart';
import '../../messaging/views/chat_options.dart' show friendLoader;
import '../../social/views/notices/notification_settings.dart';
import '../../messaging/views/chat_screen.dart';
import '../../messaging/views/chat_to_open.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../social/views/movie_suggestion_screen.dart';
import '../data/challenge_repository.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';
import '../data/public_profile_content.dart';
import 'profile_settings_screen.dart';
import 'widgets/account_settings.dart';
import 'widgets/connections_sheet.dart';
import 'widgets/cover_sheet.dart';
import 'widgets/profile_edit_sheet.dart';
import 'widgets/profile_intro.dart';
import 'widgets/profile_layout.dart' show ProfileSettingsAction;
import 'widgets/profile_loading.dart';
import 'widgets/profile_saved_grid.dart';
import 'widgets/profile_stats_panel.dart';
import 'widgets/profile_widgets.dart' show showProfileBlockDialog;
import 'widgets/friend_activity.dart';
import 'widgets/own_films.dart';
import 'widgets/public_profile_panels.dart';
import '../../../core/widgets/under_top_bar.dart';

/// Where one's own profile opens: at its first tab, at the stats, or with the
/// settings over it.
enum ProfileStart { top, stats, settings }

enum _ProfileTab { own, activity, collections, takes, saved, stats }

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
    this.messaging,
    this.ownFilms,
    this.start = ProfileStart.top,
  });

  final ProfileStart start;

  /// Stands in for the first tab of one's own profile, for tests.
  final Widget? ownFilms;

  final int? userId;
  final ProfileRepository? repository;
  final SocialRepository? socialRepository;

  /// Where your saved topics load from; the real API when left out.
  final ReviewRepository? reviews;

  /// Where your saved lists load from; the real API when left out.
  final MovieListRepository? movieLists;

  /// Where watch challenges load from; the real API when left out.
  final ChallengeRepository? challenges;

  /// Where chats with friends open from; the real API when left out.
  final MessagingRepository? messaging;

  final Future<XFile?> Function()? pickImage;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileRepository _repository;
  late final SocialRepository _social;
  final FindRepository _find = FindRepository();
  UserProfile? _profile;
  PublicProfileContent? _content;
  bool _contentFailed = false;
  List<SocialUser> _following = const [];
  List<SocialUser> _followers = const [];
  bool _loading = true;
  bool _failed = false;
  bool _friendBusy = false;

  /// The name has scrolled away, so the iPhone's bar shows it.
  final _named = ValueNotifier(false);

  /// How high everything over the tabs is, once it has been laid out: the
  /// cover behind it is gone by the tabs.
  double? _introHeight;

  /// Between that and the tabs, where there is room.
  static const _overTabs = 36.0;

  @override
  void dispose() {
    _named.dispose();
    super.dispose();
  }

  /// The chosen tab; null for the first one.
  late _ProfileTab? _chosenTab =
      widget.start == ProfileStart.stats ? _ProfileTab.stats : null;

  /// Tabs that load something of their own wait until they are first opened.
  final Set<_ProfileTab> _opened = {};

  /// Activity is between friends, and what a friend's profile opens with.
  List<_ProfileTab> _tabsOf(UserProfile profile) => _isOwn
      ? const [
          _ProfileTab.own,
          _ProfileTab.saved,
          _ProfileTab.activity,
          _ProfileTab.stats,
        ]
      : [
          _ProfileTab.collections,
          _ProfileTab.takes,
          if (profile.friendship == Friendship.friends) _ProfileTab.activity,
        ];

  bool get _isOwn => widget.userId == null;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProfileRepository();
    _social = widget.socialRepository ?? SocialRepository();
    _load();
  }

  /// Someone else's films, lists and takes.
  Future<void> _loadContent() async {
    final id = _profile?.id;
    if (id == null) return;
    if (_contentFailed) setState(() => _contentFailed = false);
    try {
      final content = await _repository.fetchContent(id);
      if (mounted) setState(() => _content = content);
    } catch (_) {
      if (mounted) setState(() => _contentFailed = true);
    }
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
      });
      unawaited(_isOwn ? _loadSocial() : _loadContent());
      if (widget.start == ProfileStart.settings && !_settingsShown) {
        _settingsShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openSettings();
        });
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
    ScaffoldMessenger.of(context).toastFailed(message);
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
        builder: (context) => isGlassLook(context)
            // It has a bar of its own there.
            ? const LeaderboardScreen()
            : Scaffold(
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

  Future<void> _openSuggest({required int preselectedUserId}) async {
    final l10n = context.l10n;
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MovieSuggestionScreen(
          socialRepository: _social,
          findRepository: _find,
          preselectedUserIds: {preselectedUserId},
        ),
      ),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).toast(l10n.suggestionSent);
    }
  }

  /// Asked for with [ProfileStart.settings], and only once.
  bool _settingsShown = false;

  void _openSettings() {
    final l10n = context.l10n;
    final profile = _profile;
    unawaited(showProfileSettings(
        context,
        [
          ProfileSettingsAction(
              icon: iosIcon(
                  context, CupertinoIcons.rosette, BootstrapIcons.trophy),
              label: l10n.leaderboardTabLabel,
              onTap: _openLeaderboard),
          ProfileSettingsAction(
              icon: iosIcon(context, CupertinoIcons.bell, BootstrapIcons.bell),
              label: l10n.notificationsTitle,
              onTap: () => unawaited(
                  showNotificationSettings(context, social: _social))),
          ProfileSettingsAction(
              icon: iosIcon(context, CupertinoIcons.question_circle,
                  BootstrapIcons.question_circle),
              label: l10n.leaderboardHowItWorks,
              onTap: _openHowItWorks),
          for (final (page, icon) in [
            (
              AboutPage.newHere,
              iosIcon(context, CupertinoIcons.compass, BootstrapIcons.compass)
            ),
            (
              AboutPage.story,
              iosIcon(context, CupertinoIcons.film, BootstrapIcons.film)
            ),
            (
              AboutPage.privacy,
              iosIcon(context, CupertinoIcons.lock_shield,
                  BootstrapIcons.shield_lock)
            ),
          ])
            ProfileSettingsAction(
                icon: icon,
                label: page.label(l10n),
                onTap: () => page.open(context)),
          ProfileSettingsAction(
              icon: iosIcon(context, CupertinoIcons.square_arrow_right,
                  BootstrapIcons.box_arrow_right),
              label: l10n.profileLogout,
              onTap: _logout,
              destructive: true),
        ],
        account: profile == null
            ? null
            : AccountSettings(
                profile: profile,
                repository: _repository,
                onPhoto: () => _changePicture(_repository.uploadAvatar),
                onCover: _changeCover,
                onChanged: () async {
                  await _refreshProfile();
                  final now = _profile;
                  if (now != null) {
                    Viewer.current.value =
                        (name: now.username, avatarUrl: now.avatarUrl);
                  }
                  return now;
                },
                onToken: (token) => context.read<AuthCubit>().signIn(token),
              )));
  }

  void _openEdit() {
    final profile = _profile;
    if (profile == null) return;
    unawaited(showProfileEditSheet(
      context,
      profile: profile,
      onPhoto: () => _changePicture(_repository.uploadAvatar),
      onCover: _changeCover,
      onBio: (bio) async {
        await _repository.saveBio(bio);
        await _refreshProfile();
      },
    ));
  }

  /// Asks for a picture and hands it to [upload]; null when none was chosen.
  Future<UserProfile?> _changePicture(
      Future<void> Function(XFile file) upload) async {
    final file = await (widget.pickImage ?? _defaultPickImage)();
    if (file == null) return null;
    await upload(file);
    await _refreshProfile();
    return _profile;
  }

  bool _chatBusy = false;

  /// Opens the Inbox with this friend's chat.
  Future<void> _chat() async {
    final profile = _profile;
    if (profile == null || _chatBusy) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final router = AppRouterScope.maybeOf(context);
    setState(() => _chatBusy = true);
    try {
      final messaging = widget.messaging ?? ApiMessagingRepository();
      final (chat, me) = await (
        messaging.openDirect(profile.id),
        _repository.fetchMe(),
      ).wait;
      if (!mounted) return;
      if (router?.openRoot(AppAddress.inbox) ?? false) {
        ChatToOpen.instance.value = chat;
        return;
      }
      unawaited(navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(
            conversation: chat,
            repository: messaging,
            meId: me.id,
            loadFriends: friendLoader(_social),
          ),
        ),
      ));
    } catch (_) {
      if (mounted) _showSnack(l10n.friendActionFailed);
    } finally {
      if (mounted) setState(() => _chatBusy = false);
    }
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

  void _logout() {
    // Signs out (clears the token everywhere) and returns to Home as a guest.
    context.read<AuthCubit>().signOut();
    // The root navigator: on wide windows this page sits in the centre
    // column's own navigator, which has no named routes.
    Navigator.of(context, rootNavigator: true)
        .pushNamedAndRemoveUntil('/', (route) => false);
  }

  /// A new photo is uploading.
  bool _avatarBusy = false;

  /// Opens the choice of covers; null when it was closed without a change.
  Future<UserProfile?> _changeCover() async {
    final profile = _profile;
    if (profile == null) return null;
    final changed = await showCoverSheet(
      context,
      profile: profile,
      pickImage: widget.pickImage ?? _defaultPickImage,
      onSave: _repository.uploadCover,
      onRemove: _repository.removeCover,
    );
    if (!changed) return null;
    await _refreshProfile();
    return _profile;
  }

  Future<void> _editAvatar() async {
    if (_avatarBusy) return;
    final l10n = context.l10n;
    setState(() => _avatarBusy = true);
    try {
      await _changePicture(_repository.uploadAvatar);
    } catch (_) {
      if (mounted) _showSnack(l10n.profileSaveFailed);
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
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

  /// Follows them, or stops; the page answers at once and goes back if the
  /// server refuses.
  Future<void> _follow({required bool on}) async {
    final profile = _profile;
    if (profile == null || _friendBusy) return;
    final l10n = context.l10n;
    final before = profile.friendship;
    if (!on && before == Friendship.friends) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l10n.unfollowConfirm(profile.username)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.listCancel),
            ),
            TextButton(
              key: const Key('unfollow-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.friendCancelRequest),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    void show(Friendship state) =>
        setState(() => _profile = _profile?.withFriendship(state));
    setState(() => _friendBusy = true);
    show(switch ((on, before)) {
      (true, Friendship.incoming) => Friendship.friends,
      (true, _) => Friendship.outgoing,
      (false, Friendship.friends) => Friendship.incoming,
      (false, _) => Friendship.none,
    });
    try {
      final now = await (on ? _social.follow : _social.unfollow)(profile.id);
      if (!mounted) return;
      show(now);
      // For the number of followers.
      unawaited(_refreshProfile());
    } catch (_) {
      if (!mounted) return;
      show(before);
      _showSnack(l10n.friendActionFailed);
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    if (Session.isGuest) {
      return Scaffold(
        backgroundColor: HomeLook.background,
        appBar: wide
            ? null
            : AppBar(
                backgroundColor: HomeLook.background,
                surfaceTintColor: Colors.transparent,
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
    final gutter = wide
        ? 24.0
        : isGlassPhone(context)
            ? 16.0
            : 20.0;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    // Wide windows reach your own profile from the bar; it needs no way back.
    final canGoBack = Navigator.of(context).canPop() && !(wide && _isOwn);
    final profile = _loading || _failed ? null : _profile;
    final ios = isGlassPhone(context) && profile != null;
    final bar = TopBarScope.of(context);
    final covered = profile?.coverUrl?.startsWith('http') ?? false;
    final page = Scaffold(
      backgroundColor: HomeLook.background,
      body: SafeArea(
        // The iPhone's cover goes up behind the clock.
        top: !ios,
        bottom: !ios,
        child: UnderTopBar(
            backdrop: ProfileIntro.overBackdrop(context) && profile != null
                ? ProfileBackdrop(
                    url: profile.coverUrl,
                    fadeFrom: bar + ProfileIntro.photoTop(hasCover: covered),
                  )
                : null,
            // The page's own colour by the tabs.
            artHeight: bar +
                (_introHeight ?? ProfileIntro.usualHeight(hasCover: covered)) +
                _overTabs +
                24,
            builder: (context, inset) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(wide ? 12 : 0, inset,
                      wide ? 12 : 0, ios ? 48 + bottomInset : 56),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(maxWidth: PageWidth.page + gutter * 2),
                      child: profile == null
                          ? _waiting(l10n,
                              canGoBack: canGoBack,
                              gutter: isGlassRoomy(context) ? gutter : 16)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                MeasuredHeight(
                                  onHeight: (height) {
                                    if (height != _introHeight) {
                                      setState(() => _introHeight = height);
                                    }
                                  },
                                  child: _intro(l10n, profile,
                                      wide: wide,
                                      gutter: gutter,
                                      canGoBack: canGoBack),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                      gutter, wide ? _overTabs : 24, gutter, 0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: _sections(l10n, profile),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                )),
      ),
    );
    if (!ios) return page;
    return NotificationListener<ScrollNotification>(
      onNotification: (note) {
        if (note.metrics.axis == Axis.vertical) {
          _named.value = note.metrics.pixels > 190;
        }
        return false;
      },
      child: Stack(children: [page, _iosBar(l10n, profile, canGoBack)]),
    );
  }

  Widget _iosBar(AppLocalizations l10n, UserProfile profile, bool canGoBack) {
    final (key, icon, label, open) = _corner(l10n);
    return IosPageBar(
      title: profile.username,
      shown: _named,
      leading: canGoBack ? _back(l10n) : null,
      trailing: [
        if (_isOwn && !(profile.coverUrl?.startsWith('http') ?? false))
          GlassButton(
            key: const Key('profile-add-cover'),
            icon: CupertinoIcons.camera,
            label: l10n.profileAddCover,
            onTap: _changeCover,
          ),
        GlassButton(key: key, icon: icon, label: label, onTap: open),
      ],
    );
  }

  /// What can be done at the end of the cover: your settings, or what there
  /// is to do about someone.
  (Key, IconData, String, VoidCallback) _corner(AppLocalizations l10n) => _isOwn
      ? (
          const ValueKey('profile-settings-button'),
          iosIcon(context, CupertinoIcons.gear_alt, BootstrapIcons.gear),
          l10n.profileSettingsTooltip,
          _openSettings,
        )
      : (
          const ValueKey('profile-more-button'),
          iosIcon(context, CupertinoIcons.ellipsis,
              BootstrapIcons.three_dots_vertical),
          l10n.profileMoreTooltip,
          () => unawaited(showProfileBlockDialog(context)),
        );

  /// Before the profile is there, or instead of it.
  Widget _waiting(AppLocalizations l10n,
          {required bool canGoBack, required double gutter}) =>
      Padding(
        padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 44,
              child: canGoBack
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _back(l10n),
                    )
                  : null,
            ),
            if (_failed)
              CalmEmpty(
                text: l10n.profileErrorTitle,
                action: l10n.profileRetry,
                onAction: _retry,
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: ShimmerLoading(LoadingShape.profile),
              ),
          ],
        ),
      );

  Widget _back(AppLocalizations l10n) {
    const key = ValueKey('profile-back');
    final icon = AppIcons.backFor(context);
    void back() => Navigator.maybePop(context);
    return isGlassPhone(context)
        ? GlassButton(
            key: key, icon: icon, label: l10n.profileBack, onTap: back)
        : CoverButton(
            key: key, icon: icon, label: l10n.profileBack, onTap: back);
  }

  /// The number next to the name. Your own is the one in the bar, as long as
  /// others see it too.
  int _streakOf(UserProfile profile) {
    if (!_isOwn) return profile.streak;
    final own = StreakCubit.watch(context)?.streak;
    return own == null
        ? profile.streak
        : own.onProfile
            ? own.days
            : 0;
  }

  /// What the number means, where no mouse can point at it.
  void _tellStreak(UserProfile profile) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(toastBar(
        length: const Duration(seconds: 3),
        mark: StreakBadge(days: profile.streak, height: 26, fontSize: 17),
        child: Text(
          context.l10n.streakInARow(profile.streak),
          style: HomeLook.text(15,
              weight: FontWeight.w500, color: HomeLook.ink, height: 1.3),
        ),
      ));
  }

  Widget _intro(
    AppLocalizations l10n,
    UserProfile profile, {
    required bool wide,
    required double gutter,
    required bool canGoBack,
  }) {
    final (key, icon, label, open) = _corner(l10n);
    final ios = isGlassPhone(context);
    return ProfileIntro(
      username: profile.username,
      avatarUrl: profile.avatarUrl,
      coverUrl: profile.coverUrl,
      bio: profile.bio,
      streak: _streakOf(profile),
      onStreak: () =>
          _isOwn ? unawaited(showStreak(context)) : _tellStreak(profile),
      followers: profile.followers,
      following: profile.following,
      gutter: gutter,
      photoBusy: _avatarBusy,
      onPhoto: _isOwn ? _editAvatar : null,
      onAddCover: _isOwn ? _changeCover : null,
      onBio: _isOwn ? _openEdit : null,
      onFollowers:
          _isOwn ? () => _openConnections(ConnectionsTab.followers) : null,
      onFollowing:
          _isOwn ? () => _openConnections(ConnectionsTab.following) : null,
      coverStart: canGoBack ? _back(l10n) : null,
      // Phones have no room for it beside the other buttons.
      coverEnd: !wide
          ? CoverButton(key: key, icon: icon, label: label, onTap: open)
          : _isOwn && (profile.coverUrl?.startsWith('http') ?? false)
              ? CoverButton(
                  key: const Key('profile-cover-button'),
                  icon: BootstrapIcons.camera,
                  label: l10n.profileChangeCover,
                  onTap: _changeCover,
                )
              : null,
      actionsBelow: !wide && !_isOwn,
      actions: [
        if (_isOwn)
          CalmPill(
            key: const Key('profile-edit-button'),
            text: l10n.profileEditAction,
            tone: ios ? CalmPillTone.ink : CalmPillTone.soft,
            onTap: _openEdit,
          )
        else
          ..._friendActions(l10n, profile),
        if (wide)
          CalmPill(
            key: key,
            icon: icon,
            label: label,
            tooltip: label,
            tone: CalmPillTone.soft,
            onTap: open,
          ),
      ],
    );
  }

  List<Widget> _friendActions(AppLocalizations l10n, UserProfile profile) {
    CalmPill pill(
      String text,
      CalmPillTone tone,
      VoidCallback? onTap, [
      IconData? icon,
      Key? key,
    ]) =>
        CalmPill(
            key: key,
            text: text,
            icon: icon,
            tone: tone,
            onTap: _friendBusy ? null : onTap);
    // One place and one look for it, whatever it says. On iPhone the first
    // step stands out.
    final ask = isGlassPhone(context) ? CalmPillTone.ink : CalmPillTone.soft;
    final plus = iosIcon(
        context, CupertinoIcons.person_badge_plus, BootstrapIcons.person_plus);
    final follow = switch (profile.friendship) {
      Friendship.self => null,
      Friendship.none =>
        pill(l10n.friendAdd, ask, () => _follow(on: true), plus),
      Friendship.incoming =>
        pill(l10n.friendAccept, ask, () => _follow(on: true), plus),
      Friendship.outgoing || Friendship.friends => pill(
          l10n.friendCancelRequest,
          CalmPillTone.soft,
          () => _follow(on: false),
          iosIcon(context, CupertinoIcons.person_badge_minus,
              BootstrapIcons.person_dash)),
    };
    return [
      if (follow != null) follow,
      if (profile.friendship == Friendship.friends) ...[
        pill(l10n.profileChat, CalmPillTone.soft, _chatBusy ? null : _chat,
            iosIcon(context, CupertinoIcons.chat_bubble, BootstrapIcons.chat)),
        pill(
            l10n.filmSuggest,
            CalmPillTone.soft,
            () => _openSuggest(preselectedUserId: profile.id),
            iosIcon(context, CupertinoIcons.film, BootstrapIcons.person_heart)),
      ],
    ];
  }

  List<Widget> _sections(AppLocalizations l10n, UserProfile profile) {
    final tabs = _tabsOf(profile);
    // A chosen tab can go, such as Activity with the friendship.
    final tab = tabs.contains(_chosenTab) ? _chosenTab! : tabs.first;
    _opened.add(tab);
    // Kept alive, so switching back neither waits nor asks again.
    Widget kept(_ProfileTab of, Widget child) => Visibility(
          key: ValueKey(of),
          visible: tab == of,
          maintainState: true,
          child: child,
        );
    String label(_ProfileTab tab) => switch (tab) {
          _ProfileTab.activity => l10n.activityTab,
          _ProfileTab.own || _ProfileTab.collections => l10n.navProfile,
          _ProfileTab.takes => l10n.profileStatReviews,
          _ProfileTab.saved => l10n.profileSavedTitle,
          _ProfileTab.stats => l10n.profileTabStats,
        };
    String keyOf(_ProfileTab tab) => 'page-tab-${tabs.indexOf(tab)}';
    void choose(_ProfileTab tab) => setState(() => _chosenTab = tab);
    final content = _content;
    return [
      PageTabs<_ProfileTab>(
        values: tabs,
        selected: tab,
        label: label,
        keyOf: keyOf,
        onSelected: choose,
      ),
      SizedBox(
          height: isGlassLook(context) && !isGlassPhone(context) ? 30 : 18),
      if (tabs.contains(_ProfileTab.activity) &&
          _opened.contains(_ProfileTab.activity))
        kept(
          _ProfileTab.activity,
          FriendActivity(
            userId: profile.id,
            username: profile.username,
            repository: _repository,
            isOwn: _isOwn,
          ),
        ),
      if (_isOwn) ...[
        kept(
          _ProfileTab.own,
          widget.ownFilms ??
              OwnFilms(reviews: widget.reviews, movieLists: widget.movieLists),
        ),
        if (_opened.contains(_ProfileTab.saved))
          kept(
            _ProfileTab.saved,
            ProfileSavedGrid(
              reviews: widget.reviews,
              movieLists: widget.movieLists,
            ),
          ),
        if (_opened.contains(_ProfileTab.stats))
          kept(
            _ProfileTab.stats,
            ProfileStatsPanel(
              reviews: widget.reviews,
              movieLists: widget.movieLists,
            ),
          ),
      ] else if (tab == _ProfileTab.activity)
        const SizedBox.shrink()
      else if (_contentFailed)
        CalmEmpty(
          text: l10n.homeSectionErrorTitle,
          action: l10n.profileRetry,
          onAction: _loadContent,
        )
      else if (content == null)
        const ProfileLoading()
      else if (tab == _ProfileTab.collections)
        PublicProfileCollections(
          content: content,
          movieLists: widget.movieLists,
          // Yours are on your own profile's first tab.
          showTopFive: profile.friendship != Friendship.self,
        )
      else
        PublicProfileTakes(content: content, reviews: widget.reviews),
    ];
  }
}
