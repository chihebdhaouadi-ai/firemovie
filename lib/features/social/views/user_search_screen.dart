import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/titled_page.dart';
import '../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../../../core/widgets/luxe_palette.dart';
import '../../find/views/widgets/search_field.dart';
import '../data/social_models.dart';
import '../data/social_repository.dart';

const _debounce = Duration(milliseconds: 350);
const _minQueryLength = 2;

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({
    super.key,
    required this.repository,
    required this.onOpenUser,
  });

  final SocialRepository repository;
  final ValueChanged<SocialUser> onOpenUser;

  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final _controller = TextEditingController();
  Timer? _timer;
  int _sequence = 0;
  String _query = '';
  bool _loading = false;
  bool _failed = false;
  List<SocialUser> _results = const [];

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    final query = value.trim();
    if (query.length < _minQueryLength) {
      _sequence++;
      setState(() {
        _query = '';
        _loading = false;
        _failed = false;
        _results = const [];
      });
      return;
    }

    final sequence = ++_sequence;
    setState(() {
      _query = query;
      _loading = true;
      _failed = false;
      _results = const [];
    });
    _timer = Timer(_debounce, () => _search(query, sequence: sequence));
  }

  void _onSubmitted(String value) {
    _timer?.cancel();
    final query = value.trim();
    if (query.length < _minQueryLength) return;
    unawaited(_search(query, sequence: ++_sequence));
  }

  Future<void> _search(String query, {required int sequence}) async {
    setState(() {
      _query = query;
      _loading = true;
      _failed = false;
      _results = const [];
    });
    try {
      final results = await widget.repository.searchUsers(query);
      if (!mounted || sequence != _sequence) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || sequence != _sequence) return;
      setState(() {
        _results = const [];
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) =>
      isGlassLook(context) ? _glass(context) : _page(context);

  /// The glass look: the search capsule under the title, and who was found on
  /// one ground.
  Widget _glass(BuildContext context) {
    final l10n = context.l10n;
    return TitledPage(
      title: l10n.searchPeopleTitle,
      maxWidth: PageWidth.column,
      slivers: [
        SliverToBoxAdapter(
          child: TextField(
            controller: _controller,
            autofocus: true,
            onChanged: _onChanged,
            onSubmitted: _onSubmitted,
            textInputAction: TextInputAction.search,
            cursorColor: HomeLook.accent,
            style: HomeLook.text(17, color: HomeLook.ink),
            decoration: iosSearchShape(InputDecoration(
              hintText: l10n.searchPeopleHint,
              hintStyle: HomeLook.text(17, color: HomeLook.muted),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              prefixIcon: Icon(platformIcon(context, BootstrapIcons.search),
                  size: 18, color: HomeLook.muted),
              suffixIcon: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: l10n.findSearchClear,
                        icon: Icon(platformIcon(context, BootstrapIcons.x_lg),
                            size: 16, color: HomeLook.muted),
                        onPressed: () {
                          _controller.clear();
                          _onChanged('');
                        },
                      ),
              ),
            )),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        if (_loading)
          const SliverToBoxAdapter(child: ShimmerLoading(LoadingShape.rows))
        else if (_failed || _query.isEmpty || _results.isEmpty)
          TitledPageNote(
            child: Center(
              child: CalmEmpty(
                text: _failed
                    ? l10n.searchPeopleFailed
                    : _query.isEmpty
                        ? l10n.searchPeopleMinChars
                        : l10n.searchPeopleEmpty,
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: IosGroup(
              indent: 74,
              children: [
                for (final user in _results)
                  CalmTap(
                    onTap: () => widget.onOpenUser(user),
                    radius: 0,
                    sinks: false,
                    label: user.username,
                    builder: (context, hovered) => Container(
                      color: hovered ? HomeLook.fill : null,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      child: Row(
                        children: [
                          TakeAvatar(
                              name: user.username,
                              url: user.avatarUrl,
                              size: 44),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              user.username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeLook.text(16,
                                  weight: FontWeight.w500, color: HomeLook.ink),
                            ),
                          ),
                          Icon(AppIcons.forwardFor(context),
                              size: 14, color: HomeLook.muted),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _page(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: IconButton(
                tooltip: l10n.overviewBack,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(
                  AppIcons.backFor(context),
                  size: 22,
                  color: AppColors.textPrimary,
                ),
              ),
              title: Text(
                l10n.searchPeopleTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            SliverToBoxAdapter(
              child: _centered(
                context,
                padding: EdgeInsetsDirectional.fromSTEB(
                  tokens.spaceLg,
                  tokens.spaceSm,
                  tokens.spaceLg,
                  tokens.spaceMd,
                ),
                child: SearchField(
                  controller: _controller,
                  hint: l10n.searchPeopleHint,
                  onChanged: _onChanged,
                  onSubmitted: _onSubmitted,
                  clearLabel: l10n.findSearchClear,
                ),
              ),
            ),
            ..._contentSlivers(context),
            SliverToBoxAdapter(
              child: SizedBox(height: tokens.spaceLg),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _contentSlivers(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final header = _query.isEmpty ? <Widget>[] : [_resultsHeader(context)];

    if (_loading) {
      return [
        ...header,
        SliverFillRemaining(
          hasScrollBody: false,
          child: const ShimmerLoading(LoadingShape.rows),
        ),
      ];
    }

    if (_failed || _query.isEmpty || _results.isEmpty) {
      final message = _failed
          ? l10n.searchPeopleFailed
          : _query.isEmpty
              ? l10n.searchPeopleMinChars
              : l10n.searchPeopleEmpty;
      final icon = _failed
          ? BootstrapIcons.exclamation_circle
          : _query.isEmpty
              ? BootstrapIcons.search
              : BootstrapIcons.person;
      return [
        ...header,
        SliverFillRemaining(
          hasScrollBody: false,
          child: _centered(
            context,
            padding: EdgeInsets.all(tokens.spaceLg),
            child: _SearchStateCard(message: message, icon: icon),
          ),
        ),
      ];
    }

    return [
      ...header,
      SliverList.separated(
        itemCount: _results.length,
        separatorBuilder: (_, __) => SizedBox(height: tokens.spaceSm),
        itemBuilder: (context, index) {
          final user = _results[index];
          return _centered(
            context,
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceLg,
            ),
            child: _UserRow(
              user: user,
              query: _query,
              onTap: () => widget.onOpenUser(user),
            ),
          );
        },
      ),
    ];
  }

  Widget _resultsHeader(BuildContext context) {
    final tokens = context.tokens;
    return SliverToBoxAdapter(
      child: _centered(
        context,
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceLg,
          tokens.spaceSm,
          tokens.spaceLg,
          tokens.spaceMd,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            context.l10n.searchPeopleResults,
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.muted),
          ),
        ),
      ),
    );
  }

  Widget _centered(
    BuildContext context, {
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.tokens.maxContentWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _SearchStateCard extends StatelessWidget {
  const _SearchStateCard({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(tokens.spaceLg),
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        border: Border.all(color: LuxeColors.hair),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: LuxeColors.hair),
            ),
            child: Icon(icon, size: 22, color: AppColors.accentGlow),
          ),
          SizedBox(height: tokens.spaceMd),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({
    required this.user,
    required this.query,
    required this.onTap,
  });

  final SocialUser user;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        );
    final match = user.username.toLowerCase().indexOf(query.toLowerCase());
    final username = TextSpan(
      style: textStyle,
      children: match < 0
          ? [TextSpan(text: user.username)]
          : [
              TextSpan(text: user.username.substring(0, match)),
              TextSpan(
                text: user.username.substring(match, match + query.length),
                style: textStyle?.copyWith(
                  color: AppColors.accentGlow,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: user.username.substring(match + query.length)),
            ],
    );

    return Material(
      color: LuxeColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: LuxeColors.hair),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            tokens.spaceMd,
            tokens.spaceSm,
            tokens.spaceMd,
            tokens.spaceSm,
          ),
          child: Row(
            children: [
              _UserAvatar(user: user),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: Text.rich(
                  username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  AppIcons.forwardFor(context),
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user});

  final SocialUser user;

  @override
  Widget build(BuildContext context) {
    final avatar = user.avatarUrl;
    final initial = user.username.isEmpty
        ? ''
        : user.username.substring(0, 1).toUpperCase();
    return Container(
      width: 50,
      height: 50,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: LuxeColors.hair),
      ),
      child: ClipOval(
        child: avatar == null
            ? _fallback(context, initial)
            : CachedNetworkImage(
                imageUrl: avatar,
                fit: BoxFit.cover,
                memCacheWidth: 120,
                placeholder: (_, __) => _fallback(context, initial),
                errorWidget: (_, __, ___) => _fallback(context, initial),
              ),
      ),
    );
  }

  Widget _fallback(BuildContext context, String initial) {
    return ColoredBox(
      color: AppColors.surfaceRaised,
      child: Center(
        child: initial.isEmpty
            ? Icon(
                BootstrapIcons.person_fill,
                size: 20,
                color: AppColors.textMuted,
              )
            : Text(
                initial,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.accentGlow,
                      fontWeight: FontWeight.w600,
                    ),
              ),
      ),
    );
  }
}
