import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// Who a profile is about: the cover across the top, the photo over its
/// edge, then name, numbers and bio. The actions stand across from the name;
/// on phones beside the photo.
///
/// Your own passes [onPhoto], [onBio] and [onAddCover], which make those
/// editable. Someone else's leaves them out, and hides a bio that is not
/// there.
class ProfileIntro extends StatelessWidget {
  const ProfileIntro({
    super.key,
    required this.username,
    required this.avatarUrl,
    required this.bio,
    required this.followers,
    required this.following,
    required this.gutter,
    this.coverUrl,
    this.photoBusy = false,
    this.onPhoto,
    this.onAddCover,
    this.onBio,
    this.onFollowers,
    this.onFollowing,
    this.actions = const [],
    this.actionsBelow = false,
    this.coverStart,
    this.coverEnd,
  });

  final String username, bio;
  final String? avatarUrl, coverUrl;
  final int followers, following;

  /// How far the cover reaches past the words on both sides.
  final double gutter;

  /// A new photo is on its way.
  final bool photoBusy;
  final VoidCallback? onPhoto, onAddCover, onBio, onFollowers, onFollowing;

  /// The buttons, under the bio with [actionsBelow].
  final List<Widget> actions;
  final bool actionsBelow;

  /// Controls on the cover's top corners.
  final Widget? coverStart, coverEnd;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 600;
          final photo = wide ? 136.0 : 96.0;
          final cover = wide ? 220.0 : 132.0;
          // A little more of the photo is under the edge than over it.
          final over = photo * .46;
          final row = Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: actionsBelow ? WrapAlignment.start : WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Cover(
                        url: coverUrl,
                        height: cover,
                        rounded: wide,
                        onAdd: onAddCover,
                      ),
                      Container(
                        constraints: BoxConstraints(minHeight: photo - over),
                        padding: EdgeInsetsDirectional.only(
                          start: gutter + photo + 16,
                          end: gutter,
                          top: 14,
                        ),
                        alignment: AlignmentDirectional.topEnd,
                        child: wide || actionsBelow || actions.isEmpty
                            ? null
                            : row,
                      ),
                    ],
                  ),
                  PositionedDirectional(
                    start: gutter - 5,
                    top: cover - over - 5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: HomeLook.background,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: _photo(context, photo),
                      ),
                    ),
                  ),
                  if (coverStart case final control?)
                    PositionedDirectional(
                        start: gutter - 4, top: 12, child: control),
                  if (coverEnd case final control?)
                    PositionedDirectional(
                        end: gutter - 4, top: 12, child: control),
                ],
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  username,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: HomeLook.text(
                                    wide
                                        ? 28
                                        : (username.length > 20 ? 20 : 23),
                                    weight: FontWeight.w700,
                                    color: HomeLook.ink,
                                    height: 1.12,
                                    tracking: -.03,
                                  ),
                                ),
                              ),
                              _numbers(context),
                            ],
                          ),
                        ),
                        // Level with the name and the numbers across from it.
                        if (wide && !actionsBelow && actions.isNotEmpty) ...[
                          const SizedBox(width: 24),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth * .6),
                            child: row,
                          ),
                        ],
                      ],
                    ),
                    if (bio.isNotEmpty || onBio != null) ...[
                      const SizedBox(height: 4),
                      _bio(context),
                    ],
                    if (actionsBelow && actions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      row,
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      );

  Widget _numbers(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 20,
      children: [
        _Number(
          key: const Key('profile-followers'),
          count: followers,
          label: l10n.profileFollowers,
          onTap: onFollowers,
        ),
        _Number(
          key: const Key('profile-following'),
          count: following,
          label: l10n.profileFollowing,
          onTap: onFollowing,
        ),
      ],
    );
  }

  Widget _photo(BuildContext context, double size) {
    final label = context.l10n.profileEditPhoto;
    Widget face({bool hovered = false}) => SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AvatarFrame(
                size: size,
                avatarUrl: avatarUrl,
                initial: username,
                backgroundColor: HomeLook.accent,
                framed: false,
                animate: false,
                ringWidth: 0,
              ),
              if (photoBusy || hovered)
                DecoratedBox(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0x73000000),
                  ),
                  child: Center(
                    child: photoBusy
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Icon(BootstrapIcons.camera,
                            color: Colors.white, size: 24),
                  ),
                ),
            ],
          ),
        );
    if (onPhoto == null) return face();
    return CalmTap(
      key: const Key('profile-photo'),
      onTap: photoBusy ? null : onPhoto,
      radius: size / 2,
      label: label,
      tooltip: label,
      builder: (context, hovered) => face(hovered: hovered),
    );
  }

  Widget _bio(BuildContext context) {
    final edit = onBio;
    final words = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Text(
        bio.isEmpty ? context.l10n.profileAddBio : bio,
        style: bio.isEmpty
            ? HomeLook.text(16,
                weight: FontWeight.w600, color: HomeLook.accent, height: 1.5)
            : HomeLook.text(17, height: 1.5),
      ),
    );
    if (edit == null) return words;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: CalmTap(
        key: const Key('profile-bio'),
        onTap: edit,
        radius: 8,
        tooltip: context.l10n.profileEditBio,
        builder: (context, hovered) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: words,
        ),
      ),
    );
  }
}

/// "5 followers"; opens the list when it can.
class _Number extends StatelessWidget {
  const _Number({
    super.key,
    required this.count,
    required this.label,
    this.onTap,
  });

  final int count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget words(bool hovered) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: '$count',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: HomeLook.ink),
                ),
                TextSpan(text: ' $label'),
              ]),
              style: HomeLook.text(15, color: HomeLook.muted).copyWith(
                  decoration: hovered ? TextDecoration.underline : null),
            ),
          ),
        );
    return onTap == null
        ? words(false)
        : CalmTap(
            onTap: onTap,
            radius: 8,
            builder: (context, hovered) => words(hovered),
          );
  }
}

/// The cover picture. Without one: a quiet ground with the holes of a strip
/// of film, and on your own profile a way to add one.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.url,
    required this.height,
    required this.rounded,
    required this.onAdd,
  });

  final String? url;
  final double height;

  /// Rounded below, where the page is wider than the cover.
  final bool rounded;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final has = url != null && url.startsWith('http');
    final add = onAdd;
    return ClipRRect(
      borderRadius:
          BorderRadius.vertical(bottom: Radius.circular(rounded ? 20 : 0)),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _Strip(ground: HomeLook.soft, hole: HomeLook.background),
            ),
            if (has)
              CachedNetworkImage(
                key: const ValueKey('profile-cover'),
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              )
            else if (add != null)
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: HomeLook.background,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: CalmPill(
                    key: const Key('profile-add-cover'),
                    icon: BootstrapIcons.camera,
                    text: context.l10n.profileAddCover,
                    onTap: add,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Strip extends CustomPainter {
  const _Strip({required this.ground, required this.hole});

  final Color ground, hole;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final paint = Paint()..color = hole.withValues(alpha: .75);
    const pitch = 34.0;
    final first = (size.width % pitch) / 2 + pitch / 2;
    for (final y in [18.0, size.height - 18]) {
      for (var x = first; x < size.width; x += pitch) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 18, height: 13),
            const Radius.circular(4),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Strip old) => old.ground != ground || old.hole != hole;
}

/// A round control that stays readable on any cover.
class CoverButton extends StatelessWidget {
  const CoverButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 22,
        label: label,
        tooltip: label,
        builder: (context, hovered) => Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(hovered ? 0xB3000000 : 0x80000000),
          ),
          child: Icon(icon, size: 19, color: Colors.white),
        ),
      );
}
