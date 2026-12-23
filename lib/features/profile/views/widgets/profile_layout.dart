import 'dart:ui' show ImageFilter, TileMode;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/brand.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/avatar_frames.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../../core/widgets/game_button.dart';
import 'connections_sheet.dart';
import 'own_profile_header.dart';
import 'profile_game_kit.dart';

/// Plain icon button used in the profile top bar, drawn over the cover.
class ProfileBarButton extends StatelessWidget {
  const ProfileBarButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.child,
    this.color,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;

  /// Icon colour; white (for the cover) when left out.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Plain icon, no tile behind it: the same 24 pt icon in a 44 pt tap
    // area as the other app bars (Explore, Home).
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: 24,
        child: SizedBox(
          width: 44,
          height: 44,
          child: IconTheme.merge(
            data: IconThemeData(
              color: color ?? Colors.white,
              size: 24,
              // Keeps white icons readable on a light patch of the cover.
              shadows: color == null
                  ? const [Shadow(color: Color(0x66000000), blurRadius: 8)]
                  : null,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// The profile header: a cover across the top with a wave along its bottom
/// edge, the avatar overlapping that edge, the name (and optional connection
/// counts) beside it and the bio underneath.
///
/// The cover is the person's avatar, heavily blurred, so every profile gets
/// its own colours without a separate upload; with no avatar it is a warm
/// gradient. The top bar sits on the cover, so [topInset] (status bar plus
/// app bar) is added to its height.
class ProfileIdentityRow extends StatelessWidget {
  const ProfileIdentityRow({
    super.key,
    required this.username,
    this.takes = 0,
    required this.followers,
    required this.following,
    this.avatarUrl,
    this.coverUrl,
    this.frame = defaultFrameKey,
    this.bio = '',
    this.topInset = 0,
    this.gutter = 20,
    this.onEditAvatar,
    this.onEditCover,
    this.coverBusy = false,
    this.avatarBusy = false,
    this.onEditBio,
    this.onSettings,
    this.onOpenConnections,
    this.showConnectionCounts = true,
  });

  static const avatarSize = 76.0;

  /// Cover height below the top bar.
  static const coverHeight = 150.0;

  final String username;
  final int takes;
  final int followers;
  final int following;
  final String? avatarUrl;

  /// The uploaded cover; the blurred avatar is used when there is none.
  final String? coverUrl;
  final String frame;
  final String bio;

  /// Height of the status bar and app bar drawn over the cover.
  final double topInset;

  /// Side padding of the name, counts and bio.
  final double gutter;
  final VoidCallback? onEditAvatar;

  /// Picks a new cover; the edit button shows only when this is set.
  final VoidCallback? onEditCover;

  /// A new cover is uploading: the edit button shows a spinner.
  final bool coverBusy;

  /// A new avatar is uploading: the avatar shows a spinner.
  final bool avatarBusy;
  final VoidCallback? onEditBio;
  final VoidCallback? onSettings;

  /// Opens the followers or following list.
  final ValueChanged<ConnectionsTab>? onOpenConnections;
  final bool showConnectionCounts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final initial = username.isEmpty ? '' : username.substring(0, 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 640;
        final avatarDiameter = wide ? 166.0 : 86.0;
        final ringWidth = wide ? 5.0 : 3.0;
        final innerSize = avatarDiameter - ringWidth * 2 - 6;

        Widget avatar() => SizedBox.square(
              dimension: avatarDiameter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: EdgeInsets.all(ringWidth),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          LuxeColors.accentHi,
                          LuxeColors.accentLo,
                          LuxeColors.accentHi,
                        ],
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 3,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: avatarBusy ? null : onEditAvatar,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AvatarFrame(
                                  size: innerSize,
                                  frame: frame,
                                  avatarUrl: avatarUrl,
                                  initial: initial,
                                  animate: motionEnabled(context),
                                ),
                                if (avatarBusy)
                                  Container(
                                    width: innerSize,
                                    height: innerSize,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0x73000000),
                                    ),
                                    child:
                                        const BeeLoader(size: 48, dark: true),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (onEditAvatar != null)
                    PositionedDirectional(
                      end: wide ? 2 : -2,
                      bottom: wide ? 4 : -2,
                      child: GameIconButton(
                        tooltip: l10n.profileEditPhoto,
                        onPressed: avatarBusy ? null : onEditAvatar,
                        style: GameButtonStyle.blue,
                        icon: BootstrapIcons.camera,
                        size: 14,
                      ),
                    ),
                ],
              ),
            );

        Widget stat(int count, String label, {VoidCallback? onTap}) =>
            _CountButton(
              count: count,
              label: label,
              onTap: onTap,
              stacked: !wide,
            );

        final stats = [
          stat(takes, l10n.profileStatReviews),
          stat(
            followers,
            l10n.profileFollowersLower,
            onTap: onOpenConnections == null
                ? null
                : () => onOpenConnections!(ConnectionsTab.followers),
          ),
          stat(
            following,
            l10n.profileFollowingLower,
            onTap: onOpenConnections == null
                ? null
                : () => onOpenConnections!(ConnectionsTab.following),
          ),
        ];

        Widget bioLine() => _BioLine(bio: bio, onEdit: onEditBio);

        Widget details() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (onSettings != null)
                      IconButton(
                        tooltip: l10n.profileSettingsTooltip,
                        onPressed: onSettings,
                        icon: const Icon(BootstrapIcons.gear),
                      ),
                  ],
                ),
                if (wide) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < stats.length; i++) ...[
                        if (i > 0) const SizedBox(width: 36),
                        stats[i],
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  bioLine(),
                ],
              ],
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              key: const ValueKey('profile-cover'),
              height: coverHeight + topInset,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ProfileCover(coverUrl: coverUrl, avatarUrl: avatarUrl),
                  if (onEditCover != null)
                    PositionedDirectional(
                      end: gutter,
                      bottom: 20,
                      child: _EditCoverButton(
                        label: l10n.profileEditCover,
                        busy: coverBusy,
                        onPressed: onEditCover!,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                wide ? 28 : 16,
                wide ? 32 : 16,
                wide ? 28 : 16,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: wide ? 230 : 86,
                        child: Center(child: avatar()),
                      ),
                      SizedBox(width: wide ? 30 : 16),
                      Expanded(child: details()),
                    ],
                  ),
                  if (!wide && showConnectionCounts) ...[
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.symmetric(
                          horizontal: BorderSide(color: AppColors.outline),
                        ),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < stats.length; i++)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Center(child: stats[i]),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    bioLine(),
                  ] else if (!wide) ...[
                    const SizedBox(height: 10),
                    bioLine(),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class ProfileMetricsRow extends StatelessWidget {
  const ProfileMetricsRow({
    super.key,
    required this.takes,
    required this.reactions,
    required this.comments,
    required this.followers,
    required this.following,
    this.onOpenFollowers,
    this.onOpenFollowing,
  });

  final int takes;
  final int reactions;
  final int comments;
  final int followers;
  final int following;
  final VoidCallback? onOpenFollowers;
  final VoidCallback? onOpenFollowing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: AppColors.outline),
          ),
        ),
        child: Row(
          children: [
            _Metric(
              value: _compact(takes),
              label: l10n.profileStatReviews,
            ),
            _divider,
            _Metric(
              value: _compact(reactions),
              label: l10n.profileStatReactions,
            ),
            _divider,
            _Metric(
              value: _compact(comments),
              label: l10n.profileStatComments,
            ),
            _divider,
            _Metric(
              value: _compact(followers),
              label: l10n.profileFollowers,
              onTap: onOpenFollowers,
            ),
            _divider,
            _Metric(
              value: _compact(following),
              label: l10n.profileFollowing,
              onTap: onOpenFollowing,
            ),
          ],
        ),
      ),
    );
  }

  Widget get _divider => SizedBox(
        height: 34,
        child: VerticalDivider(
          width: 1,
          thickness: 1,
          color: AppColors.outline,
        ),
      );

  static String _compact(int value) {
    if (value >= 1000) {
      final thousands = value / 1000;
      return '${thousands.toStringAsFixed(thousands >= 10 ? 0 : 1)}K';
    }
    return '$value';
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.label,
    this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ],
    );

    return Expanded(
      child: Semantics(
        button: onTap != null,
        label: '$value $label',
        onTap: onTap,
        child: ExcludeSemantics(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// The cover picture: the uploaded cover, else the avatar blown up and
/// blurred, else a warm gradient. Darkened at the top so the white bar icons
/// stay readable, and cut along the bottom by a wave.
class _ProfileCover extends StatelessWidget {
  const _ProfileCover({this.coverUrl, this.avatarUrl});

  final String? coverUrl;
  final String? avatarUrl;

  static bool _usable(String? url) => url != null && url.startsWith('http');

  /// Fallback cover: amber to wine to aubergine.
  static const _fallback = [
    Color(0xFFB8733A),
    Color(0xFF7A2E33),
    Color(0xFF2A1E2C),
  ];

  @override
  Widget build(BuildContext context) {
    final cover = coverUrl;
    final avatar = avatarUrl;
    final gradient = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: _fallback,
        ),
      ),
    );
    return ClipPath(
      clipper: const _WaveClipper(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          gradient,
          if (_usable(cover))
            _CoverPhoto(url: cover!)
          else if (_usable(avatar))
            ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 36,
                sigmaY: 36,
                tileMode: TileMode.mirror,
              ),
              child: CachedNetworkImage(
                imageUrl: avatar!,
                fit: BoxFit.cover,
                memCacheWidth: 200,
                fadeInDuration:
                    motionDuration(context, const Duration(milliseconds: 300)),
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
                placeholder: (_, __) => const SizedBox.shrink(),
              ),
            ),
          // Shade the top for the bar icons and the status bar.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, .5],
                colors: [Color(0x66000000), Color(0x00000000)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An uploaded cover photo, always softened so the white bar icons stay
/// readable whatever the picture: a light blur over the whole photo, and a
/// stronger one across the top band (where the bar sits) that fades out by
/// the middle.
class _CoverPhoto extends StatelessWidget {
  const _CoverPhoto({required this.url});

  final String url;

  /// Blur over the whole photo: enough to calm detail, the picture still
  /// reads.
  static const _softBlur = 3.0;

  /// Blur behind the top bar.
  static const _topBlur = 14.0;

  @override
  Widget build(BuildContext context) {
    Widget photo(double sigma) => ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.mirror,
          ),
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            fadeInDuration:
                motionDuration(context, const Duration(milliseconds: 300)),
            errorWidget: (_, __, ___) => const SizedBox.shrink(),
            placeholder: (_, __) => const SizedBox.shrink(),
          ),
        );
    return Stack(
      key: const ValueKey('profile-cover-image'),
      fit: StackFit.expand,
      children: [
        photo(_softBlur),
        // The heavier blur, kept only at the top by a fading mask.
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, .35, .6],
            colors: [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
          ).createShader(rect),
          child: photo(_topBlur),
        ),
      ],
    );
  }
}

/// "Edit cover" on the cover: a dark translucent pill with a camera, readable
/// on any picture.
class _EditCoverButton extends StatelessWidget {
  const _EditCoverButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Fixed colours: the pill sits on a photo, not on a themed surface.
    const ink = Colors.white;
    return Semantics(
      button: true,
      enabled: !busy,
      label: label,
      excludeSemantics: true,
      onTap: busy ? null : onPressed,
      child: Material(
        color: const Color(0x8C000000),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ink,
                      ),
                    )
                  else
                    const Icon(BootstrapIcons.camera, size: 16, color: ink),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft wave along the bottom: high on the start side, dipping towards the
/// end, like a hill line.
class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..lineTo(0, h * .86)
      ..cubicTo(w * .16, h * .70, w * .38, h * .70, w * .60, h * .88)
      ..cubicTo(w * .78, h * 1.02, w * .92, h * 1.0, w, h * .90)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false;
}

class _CountButton extends StatelessWidget {
  const _CountButton({
    required this.count,
    required this.label,
    this.onTap,
    this.stacked = false,
  });

  final bool stacked;
  final int count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textMuted,
          fontSize: 13,
        );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Align(
          widthFactor: 1,
          child: stacked
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$count',
                        style: style?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        )),
                    Text(label, style: style, textAlign: TextAlign.center),
                  ],
                )
              : Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$count',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: ' $label'),
                    ],
                  ),
                  style: style,
                ),
        ),
      ),
    );
  }
}

class _BioLine extends StatelessWidget {
  const _BioLine({required this.bio, this.onEdit});

  final String bio;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasBio = bio.isNotEmpty;
    if (!hasBio && onEdit == null) return const SizedBox.shrink();

    final text = Text(
      hasBio ? bio : l10n.profileAddBio,
      maxLines: 3,
      overflow: TextOverflow.fade,
      style: hasBio
          ? theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            )
          : theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.accentGlow,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
    );

    if (onEdit == null) {
      return Padding(padding: const EdgeInsets.only(top: 6), child: text);
    }
    return Tooltip(
      message: l10n.profileEditBio,
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: text,
          ),
        ),
      ),
    );
  }
}

/// "CAST & CREW" as "Cast & crew": some labels were written for the
/// all-capitals strip on phones.
String _sentence(String label) {
  if (label.isEmpty || label != label.toUpperCase()) return label;
  final lower = label.toLowerCase();
  return lower[0].toUpperCase() + lower.substring(1);
}

/// Icon-led profile tab strip with a clear underline for the active section;
/// plain words on wide windows.
class ProfileTabBar extends StatelessWidget {
  const ProfileTabBar({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.publicStyle = false,
    this.icons,
    this.alwaysShowLabels = false,
  });

  final bool publicStyle;

  /// Shows the labels next to the icons at every width, not only on wide
  /// layouts. Narrow strips split the width evenly and shrink long labels.
  final bool alwaysShowLabels;

  /// One icon per label; left out, the Collections, Takes, Saved, Rewards
  /// icons are used in that order.
  final List<IconData>? icons;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icons = this.icons ??
        const [
          BootstrapIcons.collection,
          BootstrapIcons.chat_square_text,
          BootstrapIcons.bookmark,
          BootstrapIcons.trophy,
        ];

    // Wide windows: the same quiet words as Explore and search.
    if (AppPalette.current.calm) {
      return SizedBox(
        height: 54,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: CalmTabs<int>(
              values: [for (var i = 0; i < labels.length; i++) i],
              selected: selected,
              label: (i) => _sentence(labels[i]),
              keyOf: (i) => 'page-tab-$i',
              onSelected: onChanged,
            ),
          ),
        ),
      );
    }

    if (publicStyle) {
      return Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
              child: Semantics(
            selected: i == selected,
            button: true,
            child: InkWell(
              onTap: () => onChanged(i),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            width: 3,
                            color: i == selected
                                ? ProfileColors.blue
                                : Colors.transparent))),
                child: Text(labels[i],
                    style: TextStyle(
                        color: i == selected
                            ? ProfileColors.ink(context)
                            : ProfileColors.muted(context),
                        fontWeight: i == selected
                            ? FontWeight.w600
                            : FontWeight.normal)),
              ),
            ),
          )),
      ]);
    }

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 640;
      final showLabels = wide || alwaysShowLabels;
      // Labels on a narrow strip: equal slots, so long labels shrink to fit.
      final even = showLabels && !wide;
      return DecoratedBox(
        decoration: BoxDecoration(
            border:
                Border(top: BorderSide(color: ProfileColors.line(context)))),
        child: Row(
          mainAxisAlignment:
              wide ? MainAxisAlignment.center : MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (wide && i > 0) const SizedBox(width: 56),
              _slot(
                  even,
                  Semantics(
                    selected: i == selected,
                    button: true,
                    label: labels[i],
                    child: ExcludeSemantics(
                        child: InkWell(
                      onTap: () => onChanged(i),
                      child: Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                            border: Border(
                                top: BorderSide(
                                    width: 2,
                                    color: i == selected
                                        ? ProfileColors.ink(context)
                                        : Colors.transparent))),
                        child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icons[i % icons.length],
                                  size: 20,
                                  color: i == selected
                                      ? ProfileColors.ink(context)
                                      : ProfileColors.muted(context)),
                              if (showLabels) ...[
                                SizedBox(width: even ? 6 : 8),
                                _fitLabel(
                                    even,
                                    Text(labels[i].toUpperCase(),
                                        maxLines: 1,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 1,
                                                color: i == selected
                                                    ? ProfileColors.ink(context)
                                                    : ProfileColors.muted(
                                                        context)))),
                              ],
                            ]),
                      ),
                    )),
                  )),
            ],
          ],
        ),
      );
    });
  }
}

Widget _slot(bool even, Widget child) => even ? Expanded(child: child) : child;

/// In an even slot the label may shrink to fit; elsewhere it keeps its size
/// (a flexible child there would get unbounded width).
Widget _fitLabel(bool even, Widget label) => even
    ? Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: label))
    : label;

/// Pill filter chips; the selected one is inverted (ink on paper flips).
class ProfileFilterChips extends StatelessWidget {
  const ProfileFilterChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Wrap(
      spacing: tokens.spaceSm,
      runSpacing: tokens.spaceSm,
      children: [
        for (var i = 0; i < labels.length; i++)
          Semantics(
            selected: i == selected,
            button: true,
            child: Material(
              color: i == selected
                  ? AppColors.textPrimary
                  : AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(i),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      labels[i],
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: i == selected
                            ? AppColors.background
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One row in the profile settings sheet.
class ProfileSettingsAction {
  const ProfileSettingsAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
}

/// Bottom sheet holding the actions that used to crowd the profile page.
Future<void> showProfileSettingsSheet(
  BuildContext context,
  List<ProfileSettingsAction> actions,
) {
  return showAppSheet<void>(
    menu: true,
    context: context,
    backgroundColor: AppColors.background,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in actions)
            ListTile(
              minTileHeight: 52,
              leading: Icon(
                action.icon,
                color: action.destructive
                    ? AppColors.error
                    : AppColors.textSecondary,
              ),
              title: Text(
                action.label,
                style: TextStyle(
                  color: action.destructive
                      ? AppColors.error
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                action.onTap();
              },
            ),
        ],
      )),
    ),
  );
}
