import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../core/motion.dart';
import '../../../../core/widgets/avatar_frame.dart';

/// Colours used by the profile references in both brightness modes.
abstract final class ProfileColors {
  static Color background(BuildContext context) => AppPalette.current.calm
      ? AppPalette.current.background
      : Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0E0F13)
          : const Color(0xFFF1EEE7);
  static Color card(BuildContext context) => AppPalette.current.calm
      ? AppPalette.current.surface
      : Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF17181D)
          : const Color(0xFFE8E4DA);
  static Color line(BuildContext context) => AppPalette.current.calm
      ? AppPalette.current.panelBorder
      : Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF2A2B31)
          : const Color(0xFFD3CEBF);
  static Color ink(BuildContext context) => AppPalette.current.calm
      ? AppPalette.current.textPrimary
      : Theme.of(context).brightness == Brightness.dark
          ? Colors.white
          : const Color(0xFF1D1B19);
  static Color muted(BuildContext context) => AppPalette.current.calm
      ? AppPalette.current.textMuted
      : Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFA6A8B2)
          : const Color(0xFF6F6B63);

  /// The profile's accent: pearl on dark, ink on light (no hue).
  static Color get blue => LuxeColors.accent;
}

/// The profile header: framed photo, name, counts and bio.
///
/// Your own profile passes [onAvatar], [onSettings] and [onBio], which make
/// the photo, the gear and the bio editable. Someone else's profile leaves
/// them out: nothing is editable, an empty bio is hidden, and [trailing]
/// (an Add friend button) takes the gear's place after the name.
class OwnProfileHeader extends StatelessWidget {
  const OwnProfileHeader({
    super.key,
    required this.username,
    required this.avatarUrl,
    required this.bio,
    required this.takes,
    required this.followers,
    required this.following,
    this.frame,
    this.avatarBusy = false,
    this.onAvatar,
    this.onSettings,
    this.onBio,
    this.onFollowers,
    this.onFollowing,
    this.trailing,
  });

  final String username, bio;
  final String? avatarUrl;
  final int takes, followers, following;

  /// The equipped frame drawn around the photo; null shows the default.
  final String? frame;
  final bool avatarBusy;
  final VoidCallback? onAvatar, onSettings, onBio;
  final VoidCallback? onFollowers, onFollowing;

  /// Shown after the name when there is no gear (someone else's profile).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 640;
      // The photo; its frame's artwork reaches past it, so the slot it sits
      // in is wider and taller than the photo.
      final size = wide ? 128.0 : 64.0;
      final ink = ProfileColors.ink(context);
      final muted = ProfileColors.muted(context);
      final photo = Stack(alignment: Alignment.center, children: [
        AvatarFrame(
          size: size,
          frame: frame,
          avatarUrl: avatarUrl,
          initial: username,
          backgroundColor: LuxeColors.surface2,
          animate: motionEnabled(context),
        ),
        if (avatarBusy) const CircularProgressIndicator(),
      ]);
      final avatar = onAvatar == null
          ? photo
          : Tooltip(
              message: l10n.profileEditPhoto,
              child: Semantics(
                button: true,
                label: l10n.profileEditPhoto,
                child: GestureDetector(
                  onTap: avatarBusy ? null : onAvatar,
                  child: photo,
                ),
              ));
      // The gear sits right after the name, 10 px from it. Its 44 pt tap
      // area extends to the end side, so the glyph itself is what starts
      // 10 px after the text.
      final top = Row(children: [
        Flexible(
            child: Text(username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: ink,
                    fontSize: wide ? 22 : 20,
                    fontWeight: FontWeight.w600))),
        if (onSettings != null) ...[
          const SizedBox(width: 10),
          Tooltip(
            message: l10n.profileSettingsTooltip,
            child: Semantics(
              button: true,
              label: l10n.profileSettingsTooltip,
              excludeSemantics: true,
              onTap: onSettings,
              child: InkResponse(
                onTap: onSettings,
                radius: 22,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Icon(BootstrapIcons.gear, color: ink, size: 20),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ]);
      Widget stat(int value, String label, VoidCallback? tap) => InkWell(
            onTap: tap,
            child: wide
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('$value',
                        style: TextStyle(
                            color: ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    Text(label, style: TextStyle(color: ink, fontSize: 16)),
                  ])
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('$value',
                        style: TextStyle(
                            color: ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    Text(label, style: TextStyle(color: muted, fontSize: 13)),
                  ]),
          );
      final stats = wide
          ? Wrap(
              spacing: 36,
              runSpacing: 8,
              children: [
                stat(takes, l10n.profileTakesWord(takes), null),
                stat(followers, l10n.profileFollowersLower, onFollowers),
                stat(following, l10n.profileFollowingLower, onFollowing),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              mainAxisSize: MainAxisSize.max,
              children: [
                stat(takes, l10n.profileTakesWord(takes), null),
                if (wide) const SizedBox(width: 36),
                stat(followers, l10n.profileFollowersLower, onFollowers),
                if (wide) const SizedBox(width: 36),
                stat(following, l10n.profileFollowingLower, onFollowing),
              ],
            );
      final Widget? bioLine = onBio == null
          ? (bio.isEmpty
              ? null
              : Text(bio, style: TextStyle(fontSize: 15, color: ink)))
          : Tooltip(
              message: l10n.profileEditBio,
              child: InkWell(
                  onTap: onBio,
                  child: Text(
                    bio.isEmpty ? l10n.profileAddBio : bio,
                    style: TextStyle(
                        fontSize: 15,
                        color: bio.isEmpty ? ProfileColors.blue : ink,
                        fontWeight:
                            bio.isEmpty ? FontWeight.w600 : FontWeight.normal),
                  )));
      return Padding(
        // Bottom padding keeps the avatar ring (wide) and the bio (narrow)
        // off the tab bar's top border.
        padding: EdgeInsets.fromLTRB(
            wide ? 20 : 12, wide ? 16 : 8, wide ? 20 : 12, wide ? 16 : 16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(
              crossAxisAlignment:
                  wide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                SizedBox(
                    width: wide ? 230 : 100,
                    height: wide ? 196 : 100,
                    child: Center(child: avatar)),
                SizedBox(width: wide ? 30 : 8),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      top,
                      if (wide) ...[
                        const SizedBox(height: 18),
                        stats,
                        if (bioLine != null) ...[
                          const SizedBox(height: 14),
                          bioLine
                        ],
                      ],
                    ])),
              ]),
          if (!wide) ...[
            const SizedBox(height: 16),
            Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                    border: Border.symmetric(
                        horizontal:
                            BorderSide(color: ProfileColors.line(context)))),
                child: stats),
            if (bioLine != null) ...[const SizedBox(height: 10), bioLine],
          ],
        ]),
      );
    });
  }
}

class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto(
      {super.key, required this.url, required this.name, required this.size});
  final String? url;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: LuxeColors.surface2,
      child: Center(
          child: Text(name.isEmpty ? '' : name.substring(0, 1),
              style: TextStyle(
                  color: Colors.white,
                  fontSize: size * .34,
                  fontWeight: FontWeight.w600))),
    );
    return SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: url != null && url!.startsWith('http')
              ? CachedNetworkImage(
                  imageUrl: url!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => fallback,
                  errorWidget: (_, __, ___) => fallback)
              : fallback,
        ));
  }
}
