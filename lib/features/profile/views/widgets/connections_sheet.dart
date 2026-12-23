import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/l10n_context.dart';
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
    backgroundColor: HomeLook.background,
    constraints: const BoxConstraints(maxWidth: 520),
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
                style: HomeLook.text(16, color: HomeLook.ink),
                decoration: authFieldDecoration(
                  context,
                  hint: l10n.profileConnectionsSearch,
                  icon: BootstrapIcons.search,
                  suffix: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.inboxCloseSearch,
                          icon: Icon(BootstrapIcons.x_lg,
                              size: 16, color: HomeLook.muted),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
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
                          style: HomeLook.text(16,
                              color: HomeLook.muted, height: 1.45),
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
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: CalmTabs<ConnectionsTab>(
        values: ConnectionsTab.values,
        selected: selected,
        label: (tab) => switch (tab) {
          ConnectionsTab.followers => '${l10n.profileFollowers} $followers',
          ConnectionsTab.following => '${l10n.profileFollowing} $following',
        },
        keyOf: (tab) => 'connections-${tab.name}',
        onSelected: onChanged,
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
    return CalmTap(
      onTap: onTap,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: hovered ? HomeLook.soft : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            AvatarFrame(
              size: 44,
              avatarUrl: user.avatarUrl,
              initial: user.username,
              backgroundColor: HomeLook.accent,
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
                style: HomeLook.text(16,
                    weight: FontWeight.w600, color: HomeLook.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
