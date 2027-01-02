import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../streak/views/popcorn/popcorn_bucket.dart';
import '../../streak/data/streak.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/l10n_context.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/session.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_portrait.dart';
import '../../../core/motion.dart';
import '../../film_reviews/domain/film_reaction.dart';
import '../../film_reviews/domain/take_tag.dart';
import '../../film_reviews/presentation/reaction_labels.dart';
import '../../film_reviews/presentation/widgets/feeling_comb.dart';
import '../../film_reviews/presentation/widgets/feeling_motion.dart';
import '../../home/data/home_models.dart';
import '../../home/views/explore_link.dart';
import '../../home/views/home_navigation.dart' show openOverview;
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/calm_poster.dart';
import '../../home/views/widgets/calm/calm_posts.dart' show topicIcon;
import '../../popular/data/popular_repository.dart';
import 'widgets/about_layout.dart';

/// What there is to do on BFilm, from the end of a film to talking about it:
/// a strip of film whose frames each hold a small working piece of the app.
class NewHerePage extends StatefulWidget implements AddressedPage {
  const NewHerePage({super.key, this.popular});

  /// Where the films in the frames come from; the real API when left out.
  final PopularRepository? popular;

  @override
  String get address => AppAddress.newHere;

  @override
  State<NewHerePage> createState() => _NewHerePageState();
}

class _NewHerePageState extends State<NewHerePage> {
  /// This week's popular films. The frames work without them.
  List<Film> _films = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final films =
          await (widget.popular ?? ApiPopularRepository()).fetchThisWeek();
      if (!mounted) return;
      setState(() => _films = [
            for (final film in films.take(8))
              Film(
                imdbId: film.filmId,
                title: film.title,
                posterUrl: film.posterUrl,
              ),
          ]);
    } catch (_) {
      // Plain frames say enough.
    }
  }

  Future<void> _join() => requireAuth(
        context,
        reason: context.l10n.authReasonHome,
        startOnSignUp: true,
        action: () async {
          if (mounted) openExplore(context);
        },
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final guest = Session.isGuest;
    final steps = [
      (l10n.guideFeelTitle, l10n.guideFeel, const _Feel()),
      (
        l10n.guideTakeTitle,
        l10n.guideTake,
        _ATake(film: _films.firstOrNull),
      ),
      (l10n.guideTopicTitle, l10n.guideTopic, const _ATopic()),
      (
        l10n.guideTopTitle,
        l10n.guideTop,
        _films.isEmpty
            ? const SizedBox.shrink()
            : _TopFive(films: _films.take(5).toList()),
      ),
      (l10n.guideRaceTitle, l10n.guideRace, _ARace(films: _films)),
      (l10n.guideChatTitle, l10n.guideChat, const _AChat()),
      (l10n.guideStreakTitle, l10n.guideStreak, const _ABucket()),
    ];
    return AboutLayout(
      page: AboutPage.newHere,
      maxWidth: 1000,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: AboutTitle(l10n.guideTitle),
        ),
        const SizedBox(height: 18),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(l10n.guideLead, style: HomeLook.text(20, height: 1.5)),
          ),
        ),
        const SizedBox(height: 44),
        LayoutBuilder(
          builder: (context, constraints) {
            final beside = constraints.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (title, body, frame)) in steps.indexed)
                  _Step(
                    key: ValueKey('guide-step-${i + 1}'),
                    title: title,
                    body: body,
                    frame: frame,
                    beside: beside,
                    first: i == 0,
                    last: i == steps.length - 1,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 56),
        Text(
          guest ? l10n.guideEndGuest : l10n.guideEnd,
          style: HomeLook.text(20,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.3,
              tracking: -.02),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (guest)
              CalmPill(
                key: const ValueKey('guide-join'),
                text: l10n.authCreateAccount,
                tone: CalmPillTone.accent,
                onTap: _join,
              ),
            CalmPill(
              key: const ValueKey('guide-explore'),
              text: l10n.homeSeeDiscussions,
              tone: guest ? CalmPillTone.soft : CalmPillTone.accent,
              onTap: () => openExplore(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// One frame of the strip with its words beside it, or above it on phones.
class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.title,
    required this.body,
    required this.frame,
    required this.beside,
    required this.first,
    required this.last,
  });

  final String title;
  final String body;
  final Widget frame;
  final bool beside, first, last;

  @override
  Widget build(BuildContext context) {
    final words = MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title,
                style: HomeLook.text(20,
                    weight: FontWeight.w600,
                    color: HomeLook.ink,
                    height: 1.2,
                    tracking: -.025)),
          ),
          const SizedBox(height: 10),
          Text(body, style: HomeLook.text(17, height: 1.55)),
        ],
      ),
    );
    if (!beside) {
      return Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            words,
            const SizedBox(height: 18),
            _FilmFrame(first: true, last: true, grows: true, child: frame),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          flex: 9,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 56),
            child: words,
          ),
        ),
        Expanded(
          flex: 11,
          child: _FilmFrame(first: first, last: last, child: frame),
        ),
      ],
    );
  }
}

/// A frame on a strip of film: dark stock with holes down both sides, and a
/// window in the page's own colour.
class _FilmFrame extends StatelessWidget {
  const _FilmFrame({
    required this.first,
    required this.last,
    required this.child,
    this.grows = false,
  });

  /// The strip's ends are rounded.
  final bool first, last;

  /// Standing alone it may be as tall as its content.
  final bool grows;
  final Widget child;

  /// A whole number of holes, so they run on from frame to frame.
  static const _height = _Holes.pitch * 11;

  static Color get _stock =>
      themed(const Color(0xFF2B2B28), const Color(0xFF0A0A09));

  @override
  Widget build(BuildContext context) => Container(
        height: grows
            ? null
            // Larger text needs a taller frame, still in whole holes.
            : _height *
                math.max(1,
                    (MediaQuery.textScalerOf(context).scale(10) / 10).ceil()),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _stock,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(first ? 16 : 0),
            bottom: Radius.circular(last ? 16 : 0),
          ),
        ),
        child: CustomPaint(
          painter: _Holes(HomeLook.background),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: _Holes.margin, vertical: 7),
            child: Container(
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: HomeLook.background,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: BoxConstraints(minHeight: grows ? _height - 90 : 0),
              child: Center(heightFactor: grows ? 1 : null, child: child),
            ),
          ),
        ),
      );
}

class _Holes extends CustomPainter {
  const _Holes(this.color);

  final Color color;

  static const pitch = 30.0;
  static const margin = 30.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = pitch / 2; y < size.height; y += pitch) {
      for (final x in [margin / 2, size.width - margin / 2]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 13, height: 16),
            const Radius.circular(3.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Holes old) => old.color != color;
}

/// The people in the frames.
const _bees = [
  BeeLook(prop: BeeProp.glasses3d, backdrop: BeeBackdrop.sunset),
  BeeLook(skin: BeeSkin.sky, prop: BeeProp.beret, backdrop: BeeBackdrop.lagoon),
  BeeLook(
      skin: BeeSkin.rose,
      mood: BeeMood.love,
      prop: BeeProp.popcorn,
      backdrop: BeeBackdrop.night),
];

/// Feelings to try, on the film page's own comb.
class _Feel extends StatefulWidget {
  const _Feel();

  @override
  State<_Feel> createState() => _FeelState();
}

class _FeelState extends State<_Feel> {
  final _chosen = [FilmReaction.blewMind];

  void _toggle(FilmReaction feeling) => setState(() => _chosen.contains(feeling)
      ? _chosen.remove(feeling)
      : _chosen.add(feeling));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          // Phones have a narrow frame: there the names stand under the comb.
          final named = constraints.maxWidth >= 300;
          final names = [
            for (final feeling in _chosen) reactionLabel(context.l10n, feeling),
          ].join(', ');
          return SingleChildScrollView(
            // The glow of a chosen one goes past the comb.
            clipBehavior: Clip.none,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FeelingComb(
                  mine: List.of(_chosen),
                  named: named,
                  onToggle: _toggle,
                ),
                if (!named) ...[
                  const SizedBox(height: 8),
                  Text(
                    names,
                    textAlign: TextAlign.center,
                    style: HomeLook.text(13,
                        weight: FontWeight.w500, color: HomeLook.ink),
                  ),
                ],
              ],
            ),
          );
        },
      );
}

/// The popcorn bucket, a day with every tap: it fills up, and after the last
/// one it shows what a missed day does.
class _ABucket extends StatefulWidget {
  const _ABucket();

  @override
  State<_ABucket> createState() => _ABucketState();
}

class _ABucketState extends State<_ABucket> {
  int _days = 3;
  bool _spilled = false;

  void _next() => setState(() {
        if (_spilled) {
          _spilled = false;
          _days = 1;
        } else if (_days == Streak.full) {
          _spilled = true;
        } else {
          _days++;
        }
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        // Popcorn falls in from above the frame.
        clipBehavior: Clip.none,
        child: CalmTap(
          key: const ValueKey('guide-bucket'),
          onTap: _next,
          radius: 20,
          label: l10n.guideStreakTry,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PopcornBucket(
                level: _days,
                mood: _spilled ? BucketMood.spilled : BucketMood.calm,
                height: 118,
                size: Size(constraints.maxWidth, 178),
                margin: 14,
              ),
              Text(
                _spilled ? l10n.streakSpilled : l10n.streakDayNumber(_days),
                textAlign: TextAlign.center,
                style: HomeLook.text(20,
                    weight: FontWeight.w600, color: HomeLook.ink, height: 1.3),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.guideStreakTry,
                textAlign: TextAlign.center,
                style: HomeLook.text(15, color: HomeLook.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A take: the film first, then what someone made of it.
class _ATake extends StatelessWidget {
  const _ATake({required this.film});

  final Film? film;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final film = this.film;
    final small = MediaQuery.sizeOf(context).width < 400;
    return Row(
      children: [
        SizedBox(
          width: small ? 72 : 104,
          height: small ? 108 : 156,
          child: CalmPoster(
              title: film?.displayTitle ?? '',
              url: film?.posterUrl,
              radius: 10),
        ),
        SizedBox(width: small ? 14 : 18),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (film != null)
                Text(film.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(17,
                        weight: FontWeight.w600, color: HomeLook.ink)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const FeelingIcon(feeling: FilmReaction.loved, size: 18),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(reactionLabel(l10n, FilmReaction.loved),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.ink)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(l10n.guideTakeSample,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(17, color: HomeLook.ink, height: 1.45)),
              const SizedBox(height: 12),
              BeePortrait(size: 30, look: _bees[0]),
            ],
          ),
        ),
      ],
    );
  }
}

/// A topic: the words are the whole of it, and people answer.
class _ATopic extends StatelessWidget {
  const _ATopic();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(topicIcon(TakeTag.question), size: 16, color: HomeLook.accent),
            const SizedBox(width: 7),
            Text(topicTagLabel(l10n, TakeTag.question),
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.accent)),
          ],
        ),
        const SizedBox(height: 10),
        Text(l10n.guideTopicSample,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(20,
                weight: FontWeight.w600,
                color: HomeLook.ink,
                height: 1.27,
                tracking: -.02)),
        const SizedBox(height: 20),
        Row(
          children: [
            for (final look in _bees)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: BeePortrait(size: 34, look: look),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(l10n.homeReplies(_bees.length),
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.muted)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Five favourites, side by side with their place under them.
class _TopFive extends StatelessWidget {
  const _TopFive({required this.films});

  final List<Film> films;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final (i, film) in films.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: CalmTap(
                onTap: () => openOverview(context, film),
                radius: 8,
                label: '${i + 1}. ${film.displayTitle}',
                builder: (context, hovered) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AspectRatio(
                      aspectRatio: 2 / 3,
                      child: CalmLift(
                        lifted: hovered,
                        child: CalmPoster(
                            title: film.displayTitle,
                            url: film.posterUrl,
                            radius: 8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('${i + 1}',
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.accent)),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
}

/// A challenge in small. The button moves your own bee a film further.
class _ARace extends StatefulWidget {
  const _ARace({required this.films});

  final List<Film> films;

  @override
  State<_ARace> createState() => _ARaceState();
}

class _ARaceState extends State<_ARace> {
  static const _total = 6;
  static const _others = [3, 5];
  int _mine = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = _mine == _total;
    final next = widget.films.elementAtOrNull(_mine);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final step = constraints.maxWidth / _total;
            final face = math.min(step - 4, 40.0);
            Widget bee(int at, BeeLook look) => AnimatedPositionedDirectional(
                  duration: calmMotion(const Duration(milliseconds: 420)),
                  curve: Curves.easeInOut,
                  start: step * (at - 1) + (step - face) / 2,
                  bottom: 0,
                  child: BeePortrait(size: face, look: look),
                );
            return Column(
              children: [
                SizedBox(
                  height: face + 6,
                  child: Stack(
                    children: [
                      bee(_others[0], _bees[1]),
                      bee(_others[1], _bees[2]),
                      bee(_mine, _bees[0]),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (var i = 0; i < _total; i++)
                      SizedBox(
                        width: step,
                        height: step * 1.4,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: AnimatedOpacity(
                            duration: calmMotion(HomeLook.open),
                            opacity: i < _mine ? 1 : .28,
                            child: CalmPoster(
                              title: '',
                              url: widget.films.elementAtOrNull(i)?.posterUrl,
                              radius: 6,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        CalmPill(
          key: const ValueKey('guide-race'),
          text: done
              ? l10n.guideRaceAgain
              : next == null
                  ? l10n.guideRaceNext
                  : l10n.challengeMark(next.displayTitle),
          tone: CalmPillTone.soft,
          onTap: () => setState(() => _mine = done ? 1 : _mine + 1),
        ),
      ],
    );
  }
}

class _AChat extends StatelessWidget {
  const _AChat();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget line(String text, {BeeLook? from}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            mainAxisAlignment:
                from == null ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (from != null) ...[
                BeePortrait(size: 32, look: from),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  decoration: BoxDecoration(
                    color: from == null ? HomeLook.accent : HomeLook.soft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(text,
                      style: HomeLook.text(15,
                          height: 1.35,
                          color:
                              from == null ? HomeLook.onAccent : HomeLook.ink)),
                ),
              ),
            ],
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        line(l10n.guideChatOne, from: _bees[1]),
        line(l10n.guideChatTwo),
        line(l10n.guideChatThree, from: _bees[1]),
      ],
    );
  }
}
