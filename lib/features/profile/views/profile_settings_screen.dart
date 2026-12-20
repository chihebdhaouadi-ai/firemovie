import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import 'widgets/own_profile_header.dart';
import 'widgets/profile_layout.dart';

/// The settings destination for the signed-in profile.
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key, required this.actions});

  final List<ProfileSettingsAction> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: ProfileColors.background(context),
        appBar: AppBar(
          backgroundColor: ProfileColors.background(context),
          title: Text(context.l10n.profileSettingsTooltip),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                children: [
                  for (final action in actions)
                    ListTile(
                      leading: Icon(action.icon,
                          color: action.destructive
                              ? AppColors.error
                              : ProfileColors.muted(context)),
                      title: Text(action.label,
                          style: TextStyle(
                              color: action.destructive
                                  ? AppColors.error
                                  : ProfileColors.ink(context))),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: action.onTap,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}
