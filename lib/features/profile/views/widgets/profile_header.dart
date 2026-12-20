import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/profile_models.dart';
import '../../../../core/widgets/game_button.dart';

class FriendActionRow extends StatelessWidget {
  const FriendActionRow({
    super.key,
    required this.state,
    required this.busy,
    required this.onAdd,
    required this.onCancel,
    required this.onAccept,
    required this.onDecline,
    this.onSuggest,
    this.addLabel,
  });

  final Friendship state;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onCancel;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback? onSuggest;
  final String? addLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return switch (state) {
      Friendship.self => const SizedBox.shrink(),
      Friendship.none => SizedBox(
          width: double.infinity,
          child: GameButton(
            onPressed: busy ? null : onAdd,
            icon: BootstrapIcons.person_plus,
            label: addLabel ?? l10n.friendAdd,
            style: GameButtonStyle.blue,
          ),
        ),
      Friendship.outgoing => SizedBox(
          width: double.infinity,
          child: GameButton(
            onPressed: busy ? null : onCancel,
            label: l10n.friendCancelRequest,
          ),
        ),
      Friendship.incoming => Row(
          children: [
            Expanded(
              child: GameButton(
                onPressed: busy ? null : onAccept,
                label: l10n.friendAccept,
                style: GameButtonStyle.blue,
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: GameButton(
                onPressed: busy ? null : onDecline,
                label: l10n.friendDecline,
              ),
            ),
          ],
        ),
      Friendship.friends when onSuggest != null => Row(
          children: [
            Expanded(
              child: GameButton(
                onPressed: null,
                icon: BootstrapIcons.people,
                label: l10n.friendFriends,
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: GameButton(
                onPressed: busy ? null : onSuggest,
                icon: BootstrapIcons.camera_reels,
                label: l10n.suggestMovieAction,
                style: GameButtonStyle.blue,
              ),
            ),
          ],
        ),
      Friendship.friends => SizedBox(
          width: double.infinity,
          child: GameButton(
            onPressed: null,
            icon: BootstrapIcons.people,
            label: l10n.friendFriends,
          ),
        ),
    };
  }
}
