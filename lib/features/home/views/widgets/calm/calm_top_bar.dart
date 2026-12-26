import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/widgets/brand.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/theme/home_look.dart';
import '../take_summary_card.dart' show TakeAvatar;
import 'calm_controls.dart';

/// The wide shell's top bar for signed-in people: the wordmark, search,
/// light or dark, notifications, Post and the profile. Pages scroll under it.
class CalmTopBar extends StatelessWidget {
  const CalmTopBar({
    super.key,
    required this.onHome,
    required this.search,
    required this.onNotifications,
    required this.onPost,
    required this.onProfile,
    this.unread = 0,
    this.name,
    this.avatarUrl,
    this.showSearch = true,
    this.onSignIn,
    this.onJoin,
  });

  /// Set for guests: Sign in and Create account take the place of
  /// notifications, Post and the profile.
  final VoidCallback? onSignIn;
  final VoidCallback? onJoin;

  /// Off on the search page, which has its own larger field.
  final bool showSearch;

  final VoidCallback onHome;

  /// The search field with its panel.
  final Widget search;
  final VoidCallback onNotifications;
  final VoidCallback onPost;
  final VoidCallback onProfile;
  final int unread;
  final String? name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bar = Container(
      key: const ValueKey('calm-top-bar'),
      height: HomeLook.barHeight,
      padding: const EdgeInsetsDirectional.only(start: 26, end: 28),
      decoration: BoxDecoration(
        color: HomeLook.glass,
        border: Border(bottom: BorderSide(color: HomeLook.line)),
      ),
      child: Row(
        children: [
          CalmTap(
            onTap: onHome,
            label: l10n.navHome,
            builder: (context, _) => SizedBox(
              height: 44,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: const BrandLogo(height: 38),
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: showSearch
                    ? KeyedSubtree(
                        key: const ValueKey('tour-search'), child: search)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(width: 24),
          CalmPill(
            key: const ValueKey('calm-theme'),
            icon: BootstrapIcons.circle_half,
            label: l10n.homeThemeSwitch,
            tooltip: l10n.homeThemeSwitch,
            onTap: () =>
                AppThemeMode.select(dark ? ThemeMode.light : ThemeMode.dark),
          ),
          if (onSignIn != null) ...[
            const SizedBox(width: 6),
            CalmPill(
              key: const ValueKey('calm-sign-in'),
              text: l10n.authSignIn,
              onTap: onSignIn,
            ),
            const SizedBox(width: 6),
            CalmPill(
              key: const ValueKey('calm-join'),
              text: l10n.authCreateAccount,
              tone: CalmPillTone.ink,
              onTap: onJoin,
            ),
          ] else ...[
            CalmPill(
              key: const ValueKey('calm-notifications'),
              icon: BootstrapIcons.bell,
              label: unread > 0
                  ? '${l10n.notificationsTitle}, $unread'
                  : l10n.notificationsTitle,
              tooltip: l10n.notificationsTitle,
              badge: unread,
              onTap: onNotifications,
            ),
            const SizedBox(width: 10),
            CalmPill(
              key: const ValueKey('calm-post'),
              text: l10n.homePost,
              tone: CalmPillTone.ink,
              onTap: onPost,
            ),
            const SizedBox(width: 14),
            CalmTap(
              key: const ValueKey('calm-profile'),
              onTap: onProfile,
              radius: 20,
              label: l10n.navProfile,
              tooltip: l10n.navProfile,
              builder: (context, _) =>
                  TakeAvatar(name: name ?? '', url: avatarUrl, size: 38),
            ),
          ],
        ],
      ),
    );
    return FrostedGlass(child: bar);
  }
}

/// Blurs what passes behind [child], whose colour is see-through
/// ([HomeLook.glass]).
class FrostedGlass extends StatelessWidget {
  const FrostedGlass({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: child,
        ),
      );
}
