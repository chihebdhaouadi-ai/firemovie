import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;

import '../../../streak/views/streak_parts.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/ios_motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../../core/widgets/ios_glass.dart';

/// Who a profile is about: the cover across the top, the photo over its
/// edge with the actions beside it, then name, numbers and bio.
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
    this.streak = 0,
    this.onStreak,
  });

  final String username, bio;
  final String? avatarUrl, coverUrl;
  final int followers, following;

  /// How far the cover reaches past the words on both sides.
  final double gutter;

  /// A new photo is on its way.
  final bool photoBusy;
  final VoidCallback? onPhoto, onAddCover, onBio, onFollowers, onFollowing;

  /// The buttons beside the photo, or under the bio with [actionsBelow].
  final List<Widget> actions;
  final bool actionsBelow;

  /// Days in a row in their popcorn bucket, next to the name; none at 0.
  final int streak;
  final VoidCallback? onStreak;

  /// Controls on the cover's top corners.
  final Widget? coverStart, coverEnd;

  /// iPhone: the cover fills the top of the screen and fades into the page,
  /// with everything about the person in the middle of it. What is on its
  /// corners belongs to the page's bar.
  Widget _ios(BuildContext context) {
    final page = HomeLook.background;
    final top = MediaQuery.viewPaddingOf(context).top;
    final url = coverUrl;
    final has = url != null && url.startsWith('http');
    // Without a cover, their page has a light of its own.
    final glow = Color.alphaBlend(HomeLook.accent.withValues(alpha: .42), page);
    return ClipRect(
        clipper: const OpenTopClip(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Down to the tabs, however much the bio and the buttons take. The
            // fade starts halfway down the photo, and the last of the picture
            // goes out behind the bio.
            Positioned.fill(child: LayoutBuilder(builder: (context, box) {
              final height = box.maxHeight;
              double at(double under) =>
                  ((top + under) / height).clamp(0.0, 1.0);
              return IosStretch(
                  height: height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (has)
                        CachedNetworkImage(
                          key: const ValueKey('profile-cover'),
                          imageUrl: url,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              ColoredBox(color: HomeLook.soft),
                          errorWidget: (_, __, ___) => ColoredBox(color: glow),
                        )
                      else
                        ColoredBox(color: glow),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              // The clock stays readable on any picture.
                              page.withValues(alpha: has ? .45 : 0),
                              page.withValues(alpha: has ? .08 : 0),
                              page.withValues(alpha: has ? .1 : .2),
                              page.withValues(alpha: .42),
                              page.withValues(alpha: .74),
                              page.withValues(alpha: .92),
                              page,
                            ],
                            stops: [
                              0,
                              at(60),
                              at(134),
                              at(214),
                              at(262),
                              (at(262) + 1) / 2,
                              1,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ));
            })),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, top + 84, gutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: _photo(context, 100)),
                  const SizedBox(height: 14),
                  _named(
                    context,
                    middle: true,
                    bucket: 25,
                    Text(
                      username,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: HomeLook.text(
                        username.length > 16 ? 22 : 28,
                        weight: FontWeight.w600,
                        color: HomeLook.ink,
                        height: 1.12,
                        tracking: -.03,
                      ).copyWith(shadows: _clear(has)),
                    ),
                  ),
                  _numbers(context),
                  if (bio.isNotEmpty || onBio != null)
                    Center(child: _bio(context)),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ));
  }

  /// Whether the cover is the page's own backdrop, with this over its foot.
  static bool overBackdrop(BuildContext context) =>
      isGlassRoomy(context) && MediaQuery.sizeOf(context).width >= 700;

  /// Around the name, where the cover has only begun to fade behind it.
  static List<Shadow> _clear(bool hasCover) => [
        if (hasCover)
          Shadow(
              color: HomeLook.background.withValues(alpha: .5), blurRadius: 22),
      ];

  /// How far down the photo and the name start there.
  static double photoTop({required bool hasCover}) =>
      60 + (hasCover ? 128 : 72);

  /// How high all of it is there with a short bio, before it is measured.
  static double usualHeight({required bool hasCover}) =>
      photoTop(hasCover: hasCover) + 168;

  /// On wide pages in the glass look: over the foot of the cover, which
  /// is the page's own backdrop ([ProfileBackdrop]).
  Widget _glass(BuildContext context) {
    final has = coverUrl?.startsWith('http') ?? false;
    final add = onAddCover;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44,
            child: Row(
              children: [
                if (coverStart case final control?) control,
                const Spacer(),
                if (coverEnd case final control?)
                  control
                else if (!has && add != null)
                  CalmPill(
                    key: const Key('profile-add-cover'),
                    icon: BootstrapIcons.camera,
                    text: context.l10n.profileAddCover,
                    tone: CalmPillTone.soft,
                    onTap: add,
                  ),
              ],
            ),
          ),
          // Under the 60 of the buttons over it.
          SizedBox(height: photoTop(hasCover: has) - 60),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 40,
                      offset: Offset(0, 14),
                    ),
                  ],
                  border: Border.all(
                      color: HomeLook.ink.withValues(alpha: .9), width: 3),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: _photo(context, 156),
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _named(
                      context,
                      bucket: 42,
                      Text(
                        username,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(
                          username.length > 18 ? 40 : 52,
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.08,
                          tracking: -.045,
                        ).copyWith(shadows: _clear(has)),
                      ),
                    ),
                    if (bio.isNotEmpty || onBio != null) ...[
                      const SizedBox(height: 4),
                      _bio(context),
                    ],
                    _numbers(context),
                  ],
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(width: 24),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 8, runSpacing: 8, children: actions),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          if (isGlassPhone(context)) return _ios(context);
          if (overBackdrop(context)) {
            return _glass(context);
          }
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
                          // Clear of the cover, still above the name.
                          top: wide ? 24 : 14,
                        ),
                        alignment: AlignmentDirectional.topEnd,
                        child: actionsBelow || actions.isEmpty ? null : row,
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
                    _named(
                      context,
                      bucket: 22,
                      Text(
                        username,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(
                          wide ? 24 : (username.length > 20 ? 20 : 24),
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.12,
                          tracking: -.03,
                        ),
                      ),
                    ),
                    _numbers(context),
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

  /// The [name] with their popcorn bucket next to it, [bucket] high.
  Widget _named(BuildContext context, Widget name,
      {required double bucket, bool middle = false}) {
    final named = Semantics(header: true, child: name);
    if (streak <= 0) return named;
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment:
          middle ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Flexible(child: named),
        SizedBox(width: bucket * .3),
        CalmTap(
          key: const ValueKey('profile-streak'),
          onTap: onStreak,
          radius: 16,
          label: '${l10n.streakTitle}, ${l10n.streakRow(streak)}',
          tooltip: l10n.streakRow(streak),
          builder: (context, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: StreakBadge(
              days: streak,
              height: bucket,
              fontSize: bucket * .68,
            ),
          ),
        ),
      ],
    );
  }

  Widget _numbers(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 20,
      alignment:
          isGlassPhone(context) ? WrapAlignment.center : WrapAlignment.start,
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
        textAlign: isGlassPhone(context) ? TextAlign.center : null,
        style: bio.isEmpty
            ? HomeLook.text(17,
                weight: FontWeight.w600, color: HomeLook.accent, height: 1.5)
            : HomeLook.text(17, height: 1.5),
      ),
    );
    if (edit == null) return words;
    return Align(
      alignment: isGlassPhone(context)
          ? Alignment.center
          : AlignmentDirectional.centerStart,
      heightFactor: 1,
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

/// Someone's cover behind the top of their page on a wide window, or without
/// one a light of its own. It fades out into the page.
class ProfileBackdrop extends StatelessWidget {
  const ProfileBackdrop({super.key, required this.url, required this.fadeFrom});

  final String? url;

  /// How far down the cover starts to fade: right over the photo and the
  /// name. At its foot, by the tabs, nothing of it is left.
  final double fadeFrom;

  /// How much of the page's colour lies over the cover, from [fadeFrom] down.
  static const _fade = [
    (0.0, .04),
    (.15, .13),
    (.3, .3),
    (.5, .58),
    (.7, .84),
    (.85, .96),
    (1.0, 1.0),
  ];

  @override
  Widget build(BuildContext context) {
    final page = HomeLook.background;
    final url = this.url;
    final has = url != null && url.startsWith('http');
    final light = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-.3, -1),
          radius: 1.2,
          colors: [
            Color.alphaBlend(HomeLook.accent.withValues(alpha: .5), page),
            Color.alphaBlend(HomeLook.accent.withValues(alpha: .12), page),
            page,
          ],
          stops: const [0, .5, 1],
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        if (has)
          CachedNetworkImage(
            key: const ValueKey('profile-cover'),
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, __) => const SizedBox.expand(),
            errorWidget: (_, __, ___) => light,
          )
        else
          light,
        LayoutBuilder(builder: (context, constraints) {
          final height = constraints.maxHeight;
          final from = (fadeFrom / height).clamp(.1, .9);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  // The search field stays readable on any picture.
                  page.withValues(alpha: has ? .34 : 0),
                  page.withValues(alpha: has ? .04 : 0),
                  for (final (_, alpha) in _fade) page.withValues(alpha: alpha),
                ],
                stops: [
                  0,
                  from * .6,
                  for (final (at, _) in _fade) from + (1 - from) * at,
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Tells how high its child turned out, and again when that changes.
class MeasuredHeight extends SingleChildRenderObjectWidget {
  const MeasuredHeight({super.key, required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasuredHeight(onHeight);

  @override
  void updateRenderObject(
          BuildContext context, covariant RenderObject renderObject) =>
      (renderObject as _RenderMeasuredHeight).onHeight = onHeight;
}

class _RenderMeasuredHeight extends RenderProxyBox {
  _RenderMeasuredHeight(this.onHeight);

  ValueChanged<double> onHeight;
  double? _told;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _told) return;
    final height = _told = size.height;
    // Whoever listens may build again, which a layout cannot wait for.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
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
                      fontWeight: FontWeight.w600, color: HomeLook.ink),
                ),
                TextSpan(text: ' $label'),
              ]),
              style: HomeLook.text(15,
                  color: hovered ? HomeLook.ink : HomeLook.body),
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
