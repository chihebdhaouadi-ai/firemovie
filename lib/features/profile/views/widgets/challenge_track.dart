import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;
import '../../../profile/data/challenge_repository.dart';
import '../../../social/data/social_models.dart';

/// A person's round photo, or their initial.
class ChallengeFace extends StatelessWidget {
  const ChallengeFace({
    super.key,
    required this.user,
    this.size = 30,
    this.ring,
  });

  final SocialUser user;
  final double size;

  /// A ring around it; the page's colour keeps neighbours apart by default.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final url = absoluteApiUrl(user.avatarUrl);
    final initial = ColoredBox(
      // Seen on the iPhone's rounded groups too.
      color: isGlassLook(context)
          ? Color.alphaBlend(HomeLook.line, HomeLook.soft)
          : HomeLook.soft,
      child: Center(
        child: Text(
          user.username.isEmpty
              ? ''
              : user.username.characters.first.toUpperCase(),
          style: HomeLook.text(size * .42,
              weight: FontWeight.w600, color: HomeLook.ink),
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ring ?? HomeLook.background,
      ),
      child: ClipOval(
        child: url == null
            ? initial
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: (size * 3).round(),
                placeholder: (_, __) => initial,
                errorWidget: (_, __, ___) => initial,
              ),
      ),
    );
  }
}

/// The race: a strip of film with a frame for every film of the challenge,
/// and everyone standing over the number they have reached. The viewer's own
/// frames are exposed, the others still dark.
class ChallengeTrack extends StatefulWidget {
  const ChallengeTrack({
    super.key,
    required this.total,
    required this.watched,
    required this.members,
  });

  final int total;

  /// The viewer's count.
  final int watched;
  final List<ChallengeMember> members;

  @override
  State<ChallengeTrack> createState() => _ChallengeTrackState();
}

class _ChallengeTrackState extends State<ChallengeTrack> {
  static const _face = 34.0;
  static const _step = 26.0;
  static const _shown = 3;
  static const _minFrame = 44.0;
  static const _strip = 64.0;

  /// Film is dark in both themes; a little lighter than a black page.
  static Color get _stock =>
      themed(const Color(0xFF2B2B28), const Color(0xFF0A0A09));

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Everyone by the number of films watched, the viewer first.
  Map<int, List<ChallengeMember>> get _places {
    final places = <int, List<ChallengeMember>>{};
    for (final member in widget.members) {
      // The viewer's own count is ahead of the server while it saves.
      final at = member.isMe ? widget.watched : member.watched;
      final here = places.putIfAbsent(at.clamp(0, widget.total), () => []);
      member.isMe ? here.insert(0, member) : here.add(member);
    }
    return places;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final places = _places;
    final tallest =
        places.values.fold<int>(0, (most, here) => math.max(most, here.length));
    final stack = math.min(tallest, _shown + (tallest > _shown ? 1 : 0));
    final height = tallest == 0 ? 0.0 : _face + (stack - 1) * _step + 6;

    return Semantics(
      label: [
        for (final member in widget.members)
          '${member.user.username}: '
              '${l10n.challengeProgress(member.isMe ? widget.watched : member.watched, widget.total)}',
      ].join('. '),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // The start needs no more room than its faces.
            final even = constraints.maxWidth / (widget.total + 1);
            final start = math.max(_minFrame, math.min(even, 96.0));
            final frame = math.max(
                _minFrame, (constraints.maxWidth - start) / widget.total);
            final width = start + frame * widget.total;
            double edge(int at) => at == 0 ? 0 : start + frame * (at - 1);
            final race = SizedBox(
              width: width,
              child: Column(
                children: [
                  SizedBox(
                    height: height,
                    child: Stack(
                      children: [
                        for (final MapEntry(key: at, value: here)
                            in places.entries)
                          if (here.length > _shown)
                            _standing(
                              start: edge(at),
                              width: at == 0 ? start : frame,
                              index: _shown,
                              child: SizedBox(
                                height: _face,
                                child: Center(
                                  child: Text(
                                    '+${here.length - _shown}',
                                    style: HomeLook.text(13,
                                        weight: FontWeight.w500,
                                        color: HomeLook.muted),
                                  ),
                                ),
                              ),
                            ),
                        for (final MapEntry(key: at, value: here)
                            in places.entries)
                          for (final (index, member) in here
                              .take(_shown)
                              .indexed
                              .toList()
                              // The first stands in front.
                              .reversed)
                            _standing(
                              key: ValueKey('racer-${member.user.id}'),
                              start: edge(at),
                              width: at == 0 ? start : frame,
                              index: index,
                              child: Tooltip(
                                message: member.user.username,
                                child: ChallengeFace(
                                  user: member.user,
                                  size: _face,
                                  ring: member.isMe ? HomeLook.accent : null,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: start,
                        child: Text(
                          '0',
                          textAlign: TextAlign.center,
                          style: HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.muted),
                        ),
                      ),
                      Expanded(child: _film(context, frame)),
                    ],
                  ),
                ],
              ),
            );
            return width <= constraints.maxWidth + .5
                ? race
                : Scrollbar(
                    controller: _scroll,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(bottom: 10),
                      child: race,
                    ),
                  );
          },
        ),
      ),
    );
  }

  /// Someone over a frame, the first closest to it.
  Widget _standing({
    Key? key,
    required double start,
    required double width,
    required int index,
    required Widget child,
  }) =>
      AnimatedPositionedDirectional(
        key: key,
        duration: calmMotion(const Duration(milliseconds: 420)),
        curve: Curves.easeInOutCubic,
        start: start,
        width: width,
        bottom: 6 + index * _step,
        child: Center(child: child),
      );

  Widget _film(BuildContext context, double frame) => Container(
        height: _strip,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _stock,
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomPaint(
          painter: _Perforations(HomeLook.background),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                for (var i = 1; i <= widget.total; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: calmMotion(const Duration(milliseconds: 420)),
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i <= widget.watched
                            ? HomeLook.accent
                            : Colors.white.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        '$i',
                        style: HomeLook.text(15,
                            weight: FontWeight.w500,
                            color: i <= widget.watched
                                ? HomeLook.onAccent
                                : Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// The holes along both edges of a strip of film.
class _Perforations extends CustomPainter {
  const _Perforations(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const hole = Size(7, 5);
    const pitch = 14.0;
    final count = (size.width / pitch).floor();
    final offset = (size.width - (count - 1) * pitch) / 2;
    final paint = Paint()..color = color.withValues(alpha: .9);
    for (var i = 0; i < count; i++) {
      for (final y in [7.0, size.height - 7]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(offset + i * pitch, y),
              width: hole.width,
              height: hole.height,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Perforations old) => old.color != color;
}

/// A few faces, each over the edge of the one before.
class ChallengeFaces extends StatelessWidget {
  const ChallengeFaces({super.key, required this.users, this.size = 28});

  final List<SocialUser> users;
  final double size;

  @override
  Widget build(BuildContext context) {
    final step = size * .72;
    return ExcludeSemantics(
      child: SizedBox(
        width: size + step * (users.length - 1),
        height: size,
        child: Stack(
          children: [
            for (final (index, user) in users.indexed)
              PositionedDirectional(
                start: step * index,
                child: ChallengeFace(user: user, size: size),
              ),
          ],
        ),
      ),
    );
  }
}
