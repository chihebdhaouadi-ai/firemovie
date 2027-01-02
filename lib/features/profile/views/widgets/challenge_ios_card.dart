import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../data/challenge_repository.dart';
import 'challenge_card.dart';
import 'challenge_track.dart';

/// A challenge in the glass look: its films fill the top of the card and fade
/// into the words, with how far you are along its foot.
class ChallengeIosCard extends StatelessWidget {
  const ChallengeIosCard({
    super.key,
    required this.challenge,
    required this.onTap,
    this.large = false,
  });

  final WatchChallenge challenge;
  final VoidCallback onTap;

  /// Beside a side bar, where there is room for whole posters.
  final bool large;

  /// Width of one in a row; the next one looks in from the edge.
  static const shelfWidth = 272.0;
  static const largeWidth = 372.0;
  static double _artOf({required bool large}) => large ? 206 : 156;
  double get _radius => large ? 28 : 24;
  static const _films = 3;

  /// As tall as the tallest of [challenges], so a row of them stands level.
  static double shelfHeight(
    BuildContext context,
    List<WatchChallenge> challenges, {
    bool large = false,
  }) {
    final words = MediaQuery.textScalerOf(context);
    final foot =
        challenges.any(_hasFoot) ? 12 + math.max(28, words.scale(17)) : 0;
    final about = challenges.every(_hasFoot) ? 1 : 2;
    final name = words.scale(large ? 25 : 22);
    final line = words.scale(large ? 21 : 18);
    return _artOf(large: large) +
        (large ? 18 : 14) +
        name +
        3 +
        math.max(line * about, line + foot) +
        (large ? 20 : 16);
  }

  static bool _isActive(WatchChallenge c) => c.joined || c.watched > 0;

  /// Something to say about people or progress.
  static bool _hasFoot(WatchChallenge c) => _isActive(c) || c.participants > 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = challenge;
    final active = _isActive(c);
    final foot = _hasFoot(c);
    final owner = c.owner;
    final next = c.nextFilm;
    final about = switch (c) {
      WatchChallenge(:final match?) => l10n.challengeIncludes(match),
      _ when c.completed => l10n.challengeCompleted,
      _ when active && next != null => l10n.challengeNext(next.title),
      _ when owner != null => l10n.listBy(owner.username),
      // The badge has their number.
      _ => [for (final film in c.films.take(4)) film.title].join(', '),
    };
    return CalmTap(
      onTap: onTap,
      radius: _radius,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        radius: _radius,
        by: 1.025,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _ground,
            borderRadius: BorderRadius.circular(_radius),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: HomeLook.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: _artOf(large: large), child: _artwork(context)),
              Padding(
                padding: large
                    ? const EdgeInsets.fromLTRB(20, 18, 20, 20)
                    : const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      challengeName(l10n, c),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(large ? 19 : 16,
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.25,
                          tracking: -.01),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      about,
                      maxLines: foot ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(large ? 15 : 13,
                          color: HomeLook.muted, height: 1.35),
                    ),
                    if (foot) ...[
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 28),
                        child: _foot(context, active: active),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _foot(BuildContext context, {required bool active}) {
    final l10n = context.l10n;
    final c = challenge;
    final quiet = HomeLook.text(13, color: HomeLook.muted, height: 1.2);
    if (active) {
      return Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: c.total == 0 ? 0 : c.watched / c.total,
                  minHeight: 5,
                  color: HomeLook.accent,
                  backgroundColor: HomeLook.line,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Long words shrink rather than lose their numbers.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(l10n.challengeProgress(c.watched, c.total),
                  style: quiet),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        if (c.faces.isNotEmpty) ...[
          ChallengeFaces(users: c.faces),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            l10n.challengesJoinedCount(c.participants),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: quiet,
          ),
        ),
      ],
    );
  }

  Color get _ground => large ? HomeLook.card : HomeLook.soft;

  Widget _artwork(BuildContext context) {
    final ground = _ground;
    final films = challenge.films.take(_films).toList();
    return Stack(
      fit: StackFit.expand,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final film in films)
              Expanded(
                child: CalmPoster(
                    title: film.title, url: film.posterUrl, radius: 0),
              ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ground.withValues(alpha: 0), ground],
              stops: [large ? .62 : .55, 1],
            ),
          ),
        ),
        PositionedDirectional(
          top: 12,
          start: 12,
          child: _Badge(
            icon: challenge.completed
                ? CupertinoIcons.checkmark_alt
                : challenge.isPrivate
                    ? CupertinoIcons.lock_fill
                    : null,
            text: context.l10n.listFilmCount(challenge.total),
          ),
        ),
      ],
    );
  }
}

/// A few words on the artwork; dark in both modes, as posters are any colour.
class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xB3000000),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(text,
                style: HomeLook.text(12,
                    weight: FontWeight.w600, color: Colors.white)),
          ],
        ),
      );
}
