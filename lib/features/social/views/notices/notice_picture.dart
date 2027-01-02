import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/viewer.dart';
import '../../../../core/widgets/brand.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../film_reviews/domain/film_reaction.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../film_reviews/presentation/widgets/feeling_comb.dart'
    show Honey;
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../streak/views/popcorn/popcorn_bucket.dart';
import '../../data/social_models.dart';
import 'notice_face.dart';

/// What a card shows before a word is read: the film and who it is about, the
/// feeling, the bucket.
class NoticePicture extends StatelessWidget {
  const NoticePicture(
    this.item, {
    super.key,
    required this.width,
    required this.ground,
  });

  final NotificationItem item;

  /// Of a poster; faces and everything else are as wide at most.
  final double width;

  /// The colour behind it. It parts what overlaps.
  final Color ground;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          width: width,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: _of(context),
          ),
        ),
      );

  double get _face => width * .46;

  Widget _of(BuildContext context) {
    final film = item.film;
    final poster = film?.posterUrl ?? item.suggestion?.posterUrl;
    final hasFilm = film != null || item.suggestion != null;
    Widget filmWith(Widget corner, {Widget? top}) => _Corners(
          ground: ground,
          bottom: corner,
          top: top,
          child: _Poster(url: poster, width: width),
        );
    Widget aboutPost(IconData icon) => hasFilm
        ? filmWith(_faceOf(item.actor) ?? _bubble(context, icon))
        : _Corners(
            ground: ground,
            bottom: item.actor == null ? null : _bubble(context, icon),
            child: item.actor == null
                ? _Tile(icon: icon, size: width)
                : _faceOf(item.actor, size: width * .9)!,
          );

    return switch (item.kind) {
      // --- People -----------------------------------------------------------
      NotificationKind.friendRequest => _Corners(
          ground: ground,
          bottom: _bubble(context, CupertinoIcons.person_badge_plus),
          child: _faceOf(item.actor, size: width * .9)!,
        ),
      NotificationKind.friendAccepted => _TwoFaces(
          one: _faceOf(item.actor, size: width * .66)!,
          other: _viewer(width * .66),
          ground: ground,
          width: width,
        ),

      // --- A film and the one who did something with it ----------------------
      NotificationKind.movieSuggestion ||
      NotificationKind.takeShared ||
      NotificationKind.suggestionWatched ||
      NotificationKind.suggestionSaved ||
      NotificationKind.friendTake ||
      NotificationKind.friendWatched ||
      NotificationKind.friendWatchedYours ||
      NotificationKind.changedMind ||
      NotificationKind.fairPoint ||
      NotificationKind.takeMention ||
      NotificationKind.firstAnswer =>
        item.feelings.isEmpty
            ? aboutPost(CupertinoIcons.chat_bubble_fill)
            : filmWith(
                _faceOf(item.actor)!,
                top: _Feeling(item.feelings.first, size: width * .5),
              ),
      NotificationKind.takeComment || NotificationKind.filmMatch => hasFilm
          ? filmWith(_faces(context))
          : _peopleWith(context, CupertinoIcons.chat_bubble_fill),
      NotificationKind.commentReply => item.list != null
          ? _list(context, _faceOf(item.actor))
          : aboutPost(CupertinoIcons.reply),
      NotificationKind.friendTopic => hasFilm
          ? filmWith(_faceOf(item.actor)!, top: _asks(context))
          : _Corners(
              ground: ground,
              bottom: _asks(context),
              child: _faceOf(item.actor, size: width * .9)!,
            ),

      // --- Likes, saves and numbers ------------------------------------------
      NotificationKind.takeLikes || NotificationKind.commentLikes => hasFilm
          ? filmWith(_faces(context), top: _heart())
          : _peopleWith(context, null, corner: _heart()),
      NotificationKind.takeSaves => hasFilm
          ? filmWith(_bubble(context, CupertinoIcons.bookmark_fill))
          : _Tile(icon: CupertinoIcons.bookmark_fill, size: width),
      NotificationKind.takeTop =>
        filmWith(_Honeycomb(text: '1', size: width * .56)),
      NotificationKind.topicBusy =>
        _Tile(icon: CupertinoIcons.chat_bubble_2_fill, size: width),
      NotificationKind.pollVotes => _Ring(
          size: width,
          share: item.fact('percent') / 100,
          child: Text('${item.fact('percent')}%',
              style: HomeLook.text(width * .25,
                  weight: FontWeight.w600, color: HomeLook.ink)),
        ),

      // --- Lists -------------------------------------------------------------
      NotificationKind.friendList ||
      NotificationKind.listMention ||
      NotificationKind.listComment =>
        _list(context, _faces(context)),
      NotificationKind.listLikes => _list(context, _faces(context), _heart()),
      NotificationKind.listSaves =>
        _list(context, _bubble(context, CupertinoIcons.bookmark_fill)),

      // --- Films in common ---------------------------------------------------
      NotificationKind.sameFeeling => filmWith(
          _faceOf(item.actor)!,
          top: switch (item.feeling('feeling')) {
            final feeling? => _Feeling(feeling, size: width * .56),
            null => null,
          },
        ),
      NotificationKind.oppositeFeeling => _Opposites(
          poster: _Poster(url: poster, width: width),
          mine: item.feeling('mine'),
          theirs: item.feeling('theirs'),
          size: width * .56,
        ),
      NotificationKind.friendsWatched => filmWith(_faces(context)),
      NotificationKind.filmBusy =>
        filmWith(_bubble(context, CupertinoIcons.chat_bubble_2_fill)),

      // --- Challenges --------------------------------------------------------
      NotificationKind.challengeOneLeft => _Corners(
          ground: ground,
          bottom: _bubble(context, CupertinoIcons.flag_fill),
          child: _Poster(url: item.race?.next?.posterUrl, width: width),
        ),
      NotificationKind.challengeDone => _Corners(
          ground: ground,
          bottom: _Seal(size: width * .5),
          child: _Fan(urls: item.race?.posters ?? const [], width: width),
        ),
      NotificationKind.challenge ||
      NotificationKind.challengeReminder ||
      NotificationKind.challengeJoined ||
      NotificationKind.challengePassed ||
      NotificationKind.challengeFriendDone ||
      NotificationKind.challengeLastOne =>
        _Corners(
          ground: ground,
          bottom: _faceOf(item.actor),
          child: _Fan(urls: item.race?.posters ?? const [], width: width),
        ),

      // --- Just for you ------------------------------------------------------
      NotificationKind.bucketShaky => _bucket(BucketMood.shaky),
      NotificationKind.bucketFull => _bucket(BucketMood.calm),
      NotificationKind.bucketSpilled => _bucket(BucketMood.spilled),
      NotificationKind.feelingWhy || NotificationKind.yearAgo => _Corners(
          ground: ground,
          bottom: switch (item.feeling('feeling')) {
            final feeling? => _Feeling(feeling, size: width * .62),
            null => _bubble(context, CupertinoIcons.calendar),
          },
          child: _Poster(url: poster, width: width),
        ),
      NotificationKind.watchlistWaiting =>
        filmWith(_bubble(context, CupertinoIcons.clock_fill)),
      NotificationKind.onService =>
        filmWith(_bubble(context, CupertinoIcons.play_fill)),
      NotificationKind.released =>
        filmWith(_bubble(context, CupertinoIcons.sparkles)),
      NotificationKind.filmCount =>
        filmWith(_Honeycomb(text: '${item.fact('count')}', size: width * .68)),
      NotificationKind.topThree => _Podium(item: item, width: width),
      NotificationKind.week || NotificationKind.friendsAway => _Corners(
          ground: ground,
          bottom: switch (item.feeling('feeling')) {
            final feeling? => _Feeling(feeling, size: width * .5),
            null => null,
          },
          child: _Fan(
            urls: [for (final film in item.films) film.posterUrl ?? ''],
            width: width,
          ),
        ),
      NotificationKind.findPeople => SizedBox(
          width: width,
          height: width,
          child: const FittedBox(child: BrandLogo(nameless: true, height: 44)),
        ),
      NotificationKind.editClosing =>
        NoticeClock(from: item.createdAt, until: item.expiresAt, size: width),

      // --- The account -------------------------------------------------------
      NotificationKind.passwordChanged ||
      NotificationKind.emailChanged =>
        _Tile(icon: CupertinoIcons.lock_shield_fill, size: width),
    };
  }

  Widget? _faceOf(SocialUser? user, {double? size}) => user == null
      ? null
      : NoticeFace(
          name: user.username, url: user.avatarUrl, size: size ?? _face);

  Widget _viewer(double size) => ValueListenableBuilder(
        valueListenable: Viewer.current,
        builder: (context, viewer, _) => NoticeFace(
            name: viewer?.name ?? '', url: viewer?.avatarUrl, size: size),
      );

  /// Everyone on the card, each over the edge of the one before.
  Widget _faces(BuildContext context) => _Faces(
        users: item.people.isEmpty
            ? [if (item.actor case final actor?) actor]
            : item.people,
        size: item.people.length > 1 ? width * .4 : _face,
        ground: ground,
      );

  /// For what is about no film: the people are the picture.
  Widget _peopleWith(BuildContext context, IconData? icon, {Widget? corner}) {
    final people = item.people;
    return _Corners(
      ground: ground,
      bottom: corner ?? _bubble(context, icon!),
      child: people.length < 2
          ? _faceOf(item.actor ?? people.firstOrNull, size: width * .9) ??
              _Tile(icon: CupertinoIcons.chat_bubble_fill, size: width)
          : _TwoFaces(
              one: _faceOf(people[0], size: width * .66)!,
              other: _faceOf(people[1], size: width * .66)!,
              ground: ground,
              width: width,
            ),
    );
  }

  Widget _list(BuildContext context, Widget? corner, [Widget? top]) => _Corners(
        ground: ground,
        bottom: corner,
        top: top,
        child: _Mosaic(urls: item.list!.posters, size: width),
      );

  Widget _bubble(BuildContext context, IconData icon) =>
      _Bubble(icon: icon, size: width * .42);

  /// A question, or a poll.
  Widget _asks(BuildContext context) => _bubble(
      context,
      item.poll == null
          ? CupertinoIcons.question
          : CupertinoIcons.chart_bar_alt_fill);

  Widget _heart() => _Bubble(
        icon: CupertinoIcons.heart_fill,
        size: width * .4,
        color: const Color(0xFFFF4D67),
        ink: Colors.white,
      );

  Widget _bucket(BucketMood mood) => PopcornBucket(
        level: 7,
        height: width * (mood == BucketMood.spilled ? .62 : .84),
        size: Size(width, width * 1.16),
        mood: mood,
        from: mood == BucketMood.calm ? 4 : null,
        small: true,
        grounded: false,
        margin: 2,
      );
}

/// A poster as small as a stamp.
class _Poster extends StatelessWidget {
  const _Poster({required this.url, required this.width});

  final String? url;
  final double width;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(width * .17),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: SizedBox(
          width: width,
          height: width * 1.5,
          child: CalmPoster(title: '', url: url, radius: width * .17),
        ),
      );
}

/// Something small over the lower end corner of a picture, and perhaps
/// something over its upper one. They spring in after it.
class _Corners extends StatelessWidget {
  const _Corners({
    required this.ground,
    required this.child,
    this.bottom,
    this.top,
  });

  final Color ground;
  final Widget child;
  final Widget? bottom;
  final Widget? top;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (top case final top?)
            PositionedDirectional(
              top: -6,
              end: -8,
              child: _SpringIn(after: .5, child: top),
            ),
          if (bottom case final bottom?)
            PositionedDirectional(
              bottom: -5,
              end: -8,
              child: _SpringIn(child: _Ringed(ground: ground, child: bottom)),
            ),
        ],
      );
}

/// A rim in the colour of what is behind, round faces and bubbles. Feelings
/// and numbers have a shape of their own.
class _Ringed extends StatelessWidget {
  const _Ringed({required this.ground, required this.child});

  final Color ground;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (child) {
        NoticeFace() || _Bubble() => Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
            child: child,
          ),
        _ => child,
      };
}

class _SpringIn extends StatelessWidget {
  const _SpringIn({required this.child, this.after = .35});

  final Widget child;

  /// How much of the time passes before it starts.
  final double after;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: motionEnabled(context) ? 0 : 1, end: 1),
        duration: motionDuration(context, const Duration(milliseconds: 760)),
        curve: Interval(after, 1, curve: const SpringCurve(bounce: .35)),
        builder: (context, shown, child) => Transform.scale(
          scale: math.max(0, shown),
          child: child,
        ),
        child: child,
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.icon,
    required this.size,
    this.color,
    this.ink,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final Color? ink;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color ?? HomeLook.accent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: size * .56, color: ink ?? HomeLook.onAccent),
      );
}

/// A rounded square with an icon, where there is no film and nobody to show.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .3),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                  HomeLook.accent.withValues(alpha: .34), HomeLook.card),
              Color.alphaBlend(
                  HomeLook.accent.withValues(alpha: .14), HomeLook.card),
            ],
          ),
        ),
        child: Icon(icon, size: size * .46, color: HomeLook.accent),
      );
}

class _Faces extends StatelessWidget {
  const _Faces({required this.users, required this.size, required this.ground});

  final List<SocialUser> users;
  final double size;
  final Color ground;

  static const _rim = 2.5;

  @override
  Widget build(BuildContext context) {
    final shown = users.take(3).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    final whole = size + 2 * _rim;
    final step = whole * .56;
    return SizedBox(
      width: whole + step * (shown.length - 1),
      height: whole,
      child: Stack(
        children: [
          // The first of them lies on top.
          for (final (index, user) in shown.indexed.toList().reversed)
            PositionedDirectional(
              end: step * index,
              child: Container(
                padding: const EdgeInsets.all(_rim),
                decoration:
                    BoxDecoration(color: ground, shape: BoxShape.circle),
                child: NoticeFace(
                    name: user.username, url: user.avatarUrl, size: size),
              ),
            ),
        ],
      ),
    );
  }
}

/// Two people side by side, one a little in front of the other.
class _TwoFaces extends StatelessWidget {
  const _TwoFaces({
    required this.one,
    required this.other,
    required this.ground,
    required this.width,
  });

  final Widget one;
  final Widget other;
  final Color ground;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * .94,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(top: 0, end: -2, child: other),
            PositionedDirectional(
              bottom: 0,
              start: 0,
              child: _SpringIn(
                after: .2,
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration:
                      BoxDecoration(color: ground, shape: BoxShape.circle),
                  child: one,
                ),
              ),
            ),
          ],
        ),
      );
}

/// A list's first posters, four to a square.
class _Mosaic extends StatelessWidget {
  const _Mosaic({required this.urls, required this.size});

  final List<String> urls;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tall = size * 1.24;
    Widget cell(int index) => Expanded(
          child: SizedBox.expand(
            child: index < urls.length
                ? CalmPoster(title: '', url: urls[index], radius: 4)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: HomeLook.fill,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
          ),
        );
    return Container(
      width: size,
      height: tall,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: HomeLook.fill,
        borderRadius: BorderRadius.circular(size * .2),
      ),
      child: urls.length == 1
          ? CalmPoster(title: '', url: urls.first, radius: size * .15)
          : Column(
              spacing: 2,
              children: [
                for (final row in [0, 2])
                  Expanded(
                    child: Row(
                      spacing: 2,
                      children: [cell(row), cell(row + 1)],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Up to three posters held like cards.
class _Fan extends StatelessWidget {
  const _Fan({required this.urls, required this.width});

  final List<String> urls;
  final double width;

  @override
  Widget build(BuildContext context) {
    final shown = urls.take(3).toList();
    if (shown.isEmpty) return _Tile(icon: CupertinoIcons.film, size: width);
    final card = width * (shown.length == 1 ? 1 : .74);
    return SizedBox(
      width: width,
      height: card * 1.5 + (shown.length == 1 ? 0 : 4),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final (index, url) in shown.indexed.toList().reversed)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: motionEnabled(context) ? 0 : 1, end: 1),
              duration:
                  motionDuration(context, const Duration(milliseconds: 680)),
              curve: const Interval(.25, 1, curve: SpringCurve(bounce: .25)),
              builder: (context, open, child) {
                final side = index == 0 ? 0 : (index == 1 ? 1 : -1);
                return Transform.translate(
                  offset: Offset(side * width * .17 * open, index == 0 ? 0 : 2),
                  child: Transform.rotate(
                    angle: side * .16 * open,
                    child: Transform.scale(
                        scale: index == 0 ? 1 : .92, child: child),
                  ),
                );
              },
              child: _Poster(url: url, width: card),
            ),
        ],
      ),
    );
  }
}

/// How somebody felt, large enough to be felt.
class _Feeling extends StatelessWidget {
  const _Feeling(this.feeling, {required this.size});

  final FilmReaction feeling;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: reactionIcon(feeling, size: size),
      );
}

/// A film between two feelings: the viewer's above, the friend's below.
class _Opposites extends StatelessWidget {
  const _Opposites({
    required this.poster,
    required this.mine,
    required this.theirs,
    required this.size,
  });

  final Widget poster;
  final FilmReaction? mine;
  final FilmReaction? theirs;
  final double size;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          poster,
          if (mine case final mine?)
            PositionedDirectional(
              top: -7,
              start: -7,
              child: _SpringIn(child: _Feeling(mine, size: size)),
            ),
          if (theirs case final theirs?)
            PositionedDirectional(
              bottom: -7,
              end: -8,
              child: _SpringIn(after: .5, child: _Feeling(theirs, size: size)),
            ),
        ],
      );
}

/// A number in a cell of honey.
class _Honeycomb extends StatelessWidget {
  const _Honeycomb({required this.text, required this.size});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size * 1.08,
        child: CustomPaint(
          painter: _HexPainter(Honey.full),
          child: Padding(
            padding: EdgeInsets.all(size * .18),
            child: FittedBox(
              child: Text(text,
                  style: HomeLook.text(18,
                      weight: FontWeight.w700, color: Honey.ink, height: 1)),
            ),
          ),
        ),
      );
}

class _HexPainter extends CustomPainter {
  const _HexPainter(this.colors);

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 3 * i - math.pi / 2;
      final point = rect.center +
          Offset(math.cos(angle) * size.width / 2,
              math.sin(angle) * size.height / 2);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    final round = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect)
      ..style = PaintingStyle.fill;
    canvas
      ..drawShadow(path, const Color(0xFF000000), 3, false)
      ..drawPath(path, round)
      // The corners of wax are never sharp.
      ..drawPath(
          path,
          Paint()
            ..shader = round.shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * .1
            ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_HexPainter old) => old.colors != colors;
}

/// A ring that fills up to [share] of the way.
class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.share, required this.child});

  final double size;
  final double share;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: share.clamp(0, 1)),
        duration: motionDuration(context, const Duration(milliseconds: 900)),
        curve: const Interval(.2, 1, curve: IosMotion.smooth),
        builder: (context, share, child) => CustomPaint(
          painter: RingPainter(
            share: share,
            color: HomeLook.accent,
            track: HomeLook.fillHover,
            width: size * .1,
          ),
          child: child,
        ),
        child: SizedBox.square(dimension: size, child: Center(child: child)),
      );
}

/// A round line filled [share] of the way, from the top on.
class RingPainter extends CustomPainter {
  const RingPainter({
    required this.share,
    required this.color,
    required this.track,
    required this.width,
  });

  final double share;
  final Color color;
  final Color track;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(width / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(ring, 0, math.pi * 2, false, line..color = track);
    if (share > 0) {
      canvas.drawArc(
          ring, -math.pi / 2, math.pi * 2 * share, false, line..color = color);
    }
  }

  @override
  bool shouldRepaint(RingPainter old) =>
      old.share != share || old.color != color || old.track != track;
}

/// The time that is left, as a ring that empties while one looks at it.
class NoticeClock extends StatelessWidget {
  const NoticeClock({
    super.key,
    required this.from,
    required this.until,
    required this.size,
  });

  final DateTime? from;
  final DateTime? until;
  final double size;

  @override
  Widget build(BuildContext context) {
    final until = this.until;
    final from = this.from;
    final left = until?.difference(DateTime.now()) ?? Duration.zero;
    final whole = until == null || from == null
        ? const Duration(hours: 1)
        : until.difference(from);
    final share =
        (left.inSeconds / math.max(1, whole.inSeconds)).clamp(0.0, 1.0);
    return CustomPaint(
      painter: RingPainter(
        share: share,
        color: Honey.drop,
        track: HomeLook.fillHover,
        width: size * .1,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Icon(
              isGlassLook(context)
                  ? CupertinoIcons.pencil
                  : BootstrapIcons.pencil,
              size: size * .42,
              color: HomeLook.ink),
        ),
      ),
    );
  }
}

/// A seal on something finished.
class _Seal extends StatelessWidget {
  const _Seal({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: Honey.full,
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Icon(CupertinoIcons.checkmark_alt,
            size: size * .66, color: Honey.ink),
      );
}

/// The three best of a week on their steps, the viewer's in honey.
class _Podium extends StatelessWidget {
  const _Podium({required this.item, required this.width});

  final NotificationItem item;
  final double width;

  /// Left, middle and right: the second, the first and the third.
  static const _order = [1, 0, 2];
  static const _heights = [1.0, .72, .5];

  @override
  Widget build(BuildContext context) {
    final rank = item.fact('rank');
    final step = (width - 4) / 3;
    final tall = width * .62;
    return SizedBox(
      width: width,
      height: tall + step + 3,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 2,
        children: [
          for (final place in _order)
            SizedBox(
              width: step,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (place < item.people.length)
                    NoticeFace(
                      name: item.people[place].username,
                      url: item.people[place].avatarUrl,
                      size: step,
                    ),
                  const SizedBox(height: 3),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _heights[place]),
                    duration: motionDuration(
                        context, Duration(milliseconds: 560 + 120 * place)),
                    curve:
                        const Interval(.2, 1, curve: SpringCurve(bounce: .2)),
                    builder: (context, height, _) => Container(
                      // It springs a little over its height, never over its place.
                      height: tall * height.clamp(0, 1),
                      decoration: BoxDecoration(
                        color: place == rank - 1 ? null : HomeLook.fillHover,
                        gradient: place == rank - 1
                            ? LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: Honey.full)
                            : null,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                            bottom: Radius.circular(2)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
