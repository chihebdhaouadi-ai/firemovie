import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/auth/auth_cubit.dart';
import '../../../core/auth/sign_in_prompt.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../about/views/widgets/about_layout.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../find/data/find_repository.dart';
import '../../find/data/movie.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../leaderboard/views/leaderboard_how_it_works_screen.dart';
import '../../leaderboard/views/leaderboard_screen.dart';
import '../../messaging/data/messaging_repository.dart';
import '../../messaging/views/chat_options.dart' show friendLoader;
import '../../messaging/views/chat_screen.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../social/views/movie_suggestion_screen.dart';
import '../data/challenge_repository.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';
import '../data/public_profile_content.dart';
import 'profile_settings_screen.dart';
import 'widgets/connections_sheet.dart';
import 'widgets/cover_sheet.dart';
import 'widgets/my_takes_section.dart';
import 'widgets/profile_edit_sheet.dart';
import 'widgets/profile_intro.dart';
import 'widgets/profile_layout.dart' show ProfileSettingsAction;
import 'widgets/profile_loading.dart';
import 'widgets/profile_saved_grid.dart';
import 'widgets/profile_stats_panel.dart';
import 'widgets/profile_widgets.dart' show showProfileBlockDialog;
import 'widgets/friend_activity.dart';
import 'widgets/public_profile_panels.dart';
import '../../../core/widgets/under_top_bar.dart';

enum _ProfileTab { activity, collections, takes, saved, stats }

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

  /// The chosen tab; null for the first one.
  _ProfileTab? _chosenTab;

  /// Tabs that load something of their own wait until they are first opened.
  final Set<_ProfileTab> _opened = {};

  /// Activity is between friends, and what a friend's profile opens with.
  List<_ProfileTab> _tabsOf(UserProfile profile) => _isOwn
      ? const [
          _ProfileTab.takes,
          _ProfileTab.saved,
          _ProfileTab.stats,
          _ProfileTab.activity,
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
    unawaited(showProfileSettings(context, [
      ProfileSettingsAction(
          icon: BootstrapIcons.camera_reels,
          label: l10n.suggestMovieAction,
          onTap: _openSuggest),
      ProfileSettingsAction(
          icon: BootstrapIcons.trophy,
          label: l10n.leaderboardTabLabel,
          onTap: _openLeaderboard),
      ProfileSettingsAction(
          icon: BootstrapIcons.question_circle,
          label: l10n.leaderboardHowItWorks,
          onTap: _openHowItWorks),
      for (final (page, icon) in const [
        (AboutPage.newHere, BootstrapIcons.compass),
        (AboutPage.story, BootstrapIcons.film),
        (AboutPage.privacy, BootstrapIcons.shield_lock),
      ])
        ProfileSettingsAction(
            icon: icon,
            label: page.label(l10n),
            onTap: () => page.open(context)),
      ProfileSettingsAction(
          icon: BootstrapIcons.box_arrow_right,
          label: l10n.profileLogout,
          onTap: _logout,
          destructive: true),
    ]));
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

  /// Opens the chat with this friend.
  Future<void> _chat() async {
    final profile = _profile;
    if (profile == null || _chatBusy) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    setState(() => _chatBusy = true);
    try {
      final messaging = widget.messaging ?? ApiMessagingRepository();
      final (chat, me) = await (
        messaging.openDirect(profile.id),
        _repository.fetchMe(),
      ).wait;
      if (!mounted) return;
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
    final gutter = wide ? 24.0 : 20.0;
    // Wide windows reach your own profile from the bar; it needs no way back.
    final canGoBack = Navigator.of(context).canPop() && !(wide && _isOwn);
    final profile = _loading || _failed ? null : _profile;
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: SafeArea(
        child: UnderTopBar(
            builder: (context, inset) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                      wide ? 12 : 0, inset, wide ? 12 : 0, 56),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 1080 + gutter * 2),
                      child: profile == null
                          ? _waiting(l10n, canGoBack: canGoBack)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _intro(l10n, profile,
                                    wide: wide,
                                    gutter: gutter,
                                    canGoBack: canGoBack),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                      gutter, wide ? 32 : 24, gutter, 0),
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
  }

  /// Before the profile is there, or instead of it.
  Widget _waiting(AppLocalizations l10n, {required bool canGoBack}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                padding: EdgeInsets.only(top: 80),
                child: Center(child: BeeLoader()),
              ),
          ],
        ),
      );

  Widget _back(AppLocalizations l10n) => CoverButton(
        key: const ValueKey('profile-back'),
        icon: AppIcons.backFor(context),
        label: l10n.profileBack,
        onTap: () => Navigator.maybePop(context),
      );

  Widget _intro(
    AppLocalizations l10n,
    UserProfile profile, {
    required bool wide,
    required double gutter,
    required bool canGoBack,
  }) {
    final (key, icon, label, open) = _isOwn
        ? (
            const ValueKey('profile-settings-button'),
            BootstrapIcons.gear,
            l10n.profileSettingsTooltip,
            _openSettings,
          )
        : (
            const ValueKey('profile-more-button'),
            BootstrapIcons.three_dots,
            l10n.profileMoreTooltip,
            () => unawaited(showProfileBlockDialog(context)),
          );
    return ProfileIntro(
      username: profile.username,
      avatarUrl: profile.avatarUrl,
      coverUrl: profile.coverUrl,
      bio: profile.bio,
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
            tone: CalmPillTone.soft,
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
    ]) =>
        CalmPill(
            text: text,
            icon: icon,
            tone: tone,
            onTap: _friendBusy ? null : onTap);
    return switch (profile.friendship) {
      Friendship.self => const [],
      Friendship.none => [
          pill(l10n.friendAdd, CalmPillTone.accent, _addFriend,
              BootstrapIcons.person_plus),
        ],
      Friendship.outgoing => [
          pill(l10n.friendCancelRequest, CalmPillTone.soft, _onCancel),
        ],
      Friendship.incoming => [
          pill(l10n.friendAccept, CalmPillTone.accent, _onAccept),
          pill(l10n.friendDecline, CalmPillTone.soft, _onDecline),
        ],
      Friendship.friends => [
          pill(l10n.profileChat, CalmPillTone.soft, _chatBusy ? null : _chat,
              BootstrapIcons.chat),
          pill(
              l10n.suggestMovieAction,
              CalmPillTone.soft,
              () => _openSuggest(preselectedUserId: profile.id),
              BootstrapIcons.camera_reels),
          _FriendsMark(l10n.friendFriends),
        ],
    };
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
    final content = _content;
    return [
      CalmTabs<_ProfileTab>(
        values: tabs,
        selected: tab,
        label: (tab) => switch (tab) {
          _ProfileTab.activity => l10n.activityTab,
          _ProfileTab.collections => l10n.homeCollectionsTitle,
          _ProfileTab.takes => l10n.profileStatReviews,
          _ProfileTab.saved => l10n.profileSavedTitle,
          _ProfileTab.stats => l10n.profileTabStats,
        },
        keyOf: (tab) => 'page-tab-${tabs.indexOf(tab)}',
        onSelected: (tab) => setState(() => _chosenTab = tab),
      ),
      const SizedBox(height: 18),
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
        kept(_ProfileTab.takes, MyTakesSection(reviews: widget.reviews)),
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
          // Yours are in Collections.
          showTopFive: profile.friendship != Friendship.self,
        )
      else
        PublicProfileTakes(content: content, reviews: widget.reviews),
    ];
  }
}

/// That you are friends, in the shape of the buttons beside it. It does
/// nothing, so it does not answer the mouse either.
class _FriendsMark extends StatelessWidget {
  const _FriendsMark(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(BootstrapIcons.check_lg, size: 19, color: HomeLook.ink),
            const SizedBox(width: 7),
            Text(text,
                style: HomeLook.text(14,
                    weight: FontWeight.w600, color: HomeLook.ink)),
          ],
        ),
      );
}
