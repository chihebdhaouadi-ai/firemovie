import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../social/data/social_models.dart';

/// Which list the connections sheet opens on.
enum ConnectionsTab { followers, following }

/// Opens the followers / following sheet on [initial], with a search bar
/// that filters the open list by username.
Future<void> showConnectionsSheet(
  BuildContext context, {
  required List<SocialUser> followers,
  required List<SocialUser> following,
  required ConnectionsTab initial,
  required ValueChanged<SocialUser> onOpen,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) => ConnectionsSheet(
      followers: followers,
      following: following,
      initial: initial,
      onOpen: (user) {
        Navigator.of(sheetContext).pop();
        onOpen(user);
      },
    ),
  );
}

/// Followers and following as two tabs over one searchable list.
class ConnectionsSheet extends StatefulWidget {
  const ConnectionsSheet({
    super.key,
    required this.followers,
    required this.following,
    required this.initial,
    required this.onOpen,
  });

  final List<SocialUser> followers;
  final List<SocialUser> following;
  final ConnectionsTab initial;
  final ValueChanged<SocialUser> onOpen;

  @override
  State<ConnectionsSheet> createState() => _ConnectionsSheetState();
}

class _ConnectionsSheetState extends State<ConnectionsSheet> {
  late ConnectionsTab _tab = widget.initial;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SocialUser> get _users =>
      _tab == ConnectionsTab.followers ? widget.followers : widget.following;

  List<SocialUser> get _visible {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _users;
    return [
      for (final user in _users)
        if (user.username.toLowerCase().contains(q)) user,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final visible = _visible;
    final height = MediaQuery.sizeOf(context).height * .72;

    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Tabs(
                selected: _tab,
                followers: widget.followers.length,
                following: widget.following.length,
                onChanged: (tab) => setState(() => _tab = tab),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                key: const Key('connections-search'),
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                autocorrect: false,
                style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: l10n.profileConnectionsSearch,
                  hintStyle:
                      TextStyle(color: AppColors.textMuted, fontSize: 15),
                  prefixIcon: Icon(BootstrapIcons.search,
                      size: 17, color: AppColors.textMuted),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.inboxCloseSearch,
                          icon: Icon(BootstrapIcons.x_circle_fill,
                              size: 17, color: AppColors.textMuted),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                  filled: true,
                  fillColor: AppColors.surfaceRaised,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.outline),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _users.isEmpty
                              ? l10n.profileNoConnections
                              : l10n.profileConnectionsNoMatch,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: visible.length,
                      itemBuilder: (context, i) => _UserRow(
                        key: ValueKey(
                            'connection-${_tab.name}-${visible[i].id}'),
                        user: visible[i],
                        onTap: () => widget.onOpen(visible[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.selected,
    required this.followers,
    required this.following,
    required this.onChanged,
  });

  final ConnectionsTab selected;
  final int followers;
  final int following;
  final ValueChanged<ConnectionsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget tab(ConnectionsTab value, String label, int count) {
      final on = value == selected;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.textPrimary : AppColors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: '$count ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: label),
                ]),
                maxLines: 1,
                overflow: TextOverflow.fade,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: on ? AppColors.background : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          tab(ConnectionsTab.followers, l10n.profileFollowers, followers),
          const SizedBox(width: 4),
          tab(ConnectionsTab.following, l10n.profileFollowing, following),
        ],
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({super.key, required this.user, required this.onTap});

  final SocialUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            AvatarFrame(
              size: 44,
              avatarUrl: user.avatarUrl,
              initial: user.username.isEmpty ? '?' : user.username[0],
              framed: false,
              animate: false,
              ringWidth: 0,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                user.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? BootstrapIcons.chevron_left
                  : BootstrapIcons.chevron_right,
              size: 15,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
