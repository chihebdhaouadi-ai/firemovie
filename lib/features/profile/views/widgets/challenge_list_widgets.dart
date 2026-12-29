import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../data/challenge_repository.dart';
import 'challenge_theme.dart';
import 'watch_challenge_card.dart';

/// What a challenge's main button does, in the order a player meets them.
enum ChallengeStep { start, keepGoing, equip, equipped }

ChallengeStep challengeStep(WatchChallenge c, {required bool equipped}) {
  return switch (c) {
    WatchChallenge(completed: true) =>
      equipped ? ChallengeStep.equipped : ChallengeStep.equip,
    WatchChallenge(inProgress: true) => ChallengeStep.keepGoing,
    _ => ChallengeStep.start,
  };
}

/// Callbacks a challenge hero or row hands back to the page.
class ChallengeActions {
  const ChallengeActions({
    required this.onOpen,
    required this.onStart,
    required this.onContinue,
    required this.onEquip,
    required this.onToggleFilm,
  });

  /// Opens the full challenge sheet (every film, with its status).
  final VoidCallback onOpen;
  final VoidCallback onStart;

  /// Opens the next film to watch.
  final ValueChanged<ChallengeFilm> onContinue;
  final VoidCallback onEquip;

  /// Marks a film watched, or not watched when it already is.
  final ValueChanged<ChallengeFilm> onToggleFilm;
}

/// Your photo inside a ring that fills as you watch the set. A lock sits on
/// the ring until the frame is won, then turns into an open lock and the
/// ring glows.
class ChallengeProgressRing extends StatelessWidget {
  const ChallengeProgressRing({
    super.key,
    required this.challenge,
    required this.size,
    this.avatarUrl,
    this.initial = '',
  });

  final WatchChallenge challenge;
  final double size;
  final String? avatarUrl;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final look = challengeTheme(challenge.key);
    final done = challenge.completed;
    final badge = math.max(20.0, size * .26);
    final l10n = context.l10n;

    return Semantics(
      label: l10n.challengeProgress(challenge.watched, challenge.total),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(clipBehavior: Clip.none, children: [
            if (done)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: LuxeColors.accent.withValues(alpha: .22),
                        blurRadius: size * .3,
                      ),
                    ],
                  ),
                ),
              ),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: challenge.fraction),
                duration:
                    motionDuration(context, const Duration(milliseconds: 500)),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => CustomPaint(
                  painter: _RingPainter(
                    fraction: value,
                    from: LuxeColors.accentHi,
                    to: LuxeColors.accentLo,
                    track: AppColors.textPrimary.withValues(alpha: .1),
                    width: math.max(3, size * .07),
                  ),
                ),
              ),
            ),
            Center(
              child: AvatarFrame(
                size: size * .8,
                avatarUrl: avatarUrl,
                initial: initial,
                framed: false,
                ringWidth: 0,
                backgroundColor: look.surface,
              ),
            ),
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: badge,
                height: badge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                  border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: .1)),
                ),
                child: Icon(
                  done ? BootstrapIcons.unlock_fill : BootstrapIcons.lock_fill,
                  size: badge * .5,
                  color: done ? LuxeColors.accent : AppColors.textMuted,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.from,
    required this.to,
    required this.track,
    required this.width,
  });

  final double fraction;
  final Color from, to, track;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = rect.deflate(width / 2);
    canvas.drawArc(
      ring,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = track,
    );
    if (fraction <= 0) return;
    final sweep = math.pi * 2 * fraction.clamp(0, 1);
    canvas.drawArc(
      ring,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [from, to],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.from != from ||
      old.to != to ||
      old.track != track ||
      old.width != width;
}

/// The set's posters in order. Watched ones are in colour with a tick;
/// the rest are greyed out. Tapping one marks it watched (or not).
class ChallengePosterStrip extends StatelessWidget {
  const ChallengePosterStrip({
    super.key,
    required this.challenge,
    required this.posterWidth,
    required this.onToggle,
  });

  final WatchChallenge challenge;
  final double posterWidth;
  final ValueChanged<ChallengeFilm> onToggle;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final film in challenge.films)
            _ToggleablePoster(
              key: ValueKey('challenge-poster-${film.filmId}'),
              film: film,
              width: posterWidth,
              accent: LuxeColors.accent,
              onTap: () => onToggle(film),
            ),
        ],
      );
}

class _ToggleablePoster extends StatelessWidget {
  const _ToggleablePoster({
    super.key,
    required this.film,
    required this.width,
    required this.accent,
    required this.onTap,
  });

  final ChallengeFilm film;
  final double width;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final watched = film.watched;
    final radius = BorderRadius.circular(width < 40 ? 5 : 8);
    final placeholder = ColoredBox(color: AppColors.surfaceRaised);
    final url = film.posterUrl;
    final image = url == null || url.isEmpty
        ? placeholder
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            memCacheWidth: (width * 3).round(),
            placeholder: (_, __) => placeholder,
            errorWidget: (_, __, ___) => placeholder,
          );
    final tick = math.max(12.0, width * .3);

    return Semantics(
      button: true,
      toggled: watched,
      label: l10n.challengesPosterLabel(
        film.title,
        watched ? l10n.challengeWatched : l10n.challengeTodo,
      ),
      child: ExcludeSemantics(
        child: Tooltip(
          message: film.title,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: AnimatedOpacity(
              duration:
                  motionDuration(context, const Duration(milliseconds: 200)),
              opacity: watched ? 1 : .45,
              child: SizedBox(
                width: width,
                height: width * 1.5,
                child: Stack(fit: StackFit.expand, children: [
                  ClipRRect(
                    borderRadius: radius,
                    child: watched
                        ? image
                        : ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              .2126, .7152, .0722, 0, 0, //
                              .2126, .7152, .0722, 0, 0, //
                              .2126, .7152, .0722, 0, 0, //
                              0, 0, 0, 1, 0,
                            ]),
                            child: image,
                          ),
                  ),
                  if (watched)
                    PositionedDirectional(
                      top: 3,
                      end: 3,
                      child: Container(
                        width: tick,
                        height: tick,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: accent),
                        child: Icon(BootstrapIcons.check,
                            size: tick * .85, color: LuxeColors.onAccent),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "3 of 8 watched · 5 to go", or "Frame unlocked" once it's done.
class ChallengeCountLine extends StatelessWidget {
  const ChallengeCountLine({super.key, required this.challenge});

  final WatchChallenge challenge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final left = math.max(0, challenge.total - challenge.watched);
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: l10n.challengeProgress(challenge.watched, challenge.total),
          style: TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        ),
        TextSpan(
          text:
              '  ·  ${challenge.completed ? l10n.challengesFrameUnlocked : l10n.challengesToGo(left)}',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ]),
      style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
    );
  }
}

/// How many people joined, or joined this week when [recent] is set.
class ChallengeJoinedLine extends StatelessWidget {
  const ChallengeJoinedLine(
      {super.key, required this.challenge, this.recent = false});

  final WatchChallenge challenge;
  final bool recent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useRecent = recent && challenge.recentJoins > 0;
    if (!useRecent && challenge.participants <= 0) {
      return const SizedBox.shrink();
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(useRecent ? BootstrapIcons.graph_up_arrow : BootstrapIcons.people,
          size: 13, color: AppColors.textMuted),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          useRecent
              ? l10n.challengesJoinedThisWeek(challenge.recentJoins)
              : l10n.challengesJoinedCount(challenge.participants),
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ),
    ]);
  }
}

/// The main button: Start / Continue with the next film / Equip / Equipped.
class ChallengeCta extends StatelessWidget {
  const ChallengeCta({
    super.key,
    required this.challenge,
    required this.equipped,
    required this.actions,
  });

  final WatchChallenge challenge;
  final bool equipped;
  final ChallengeActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copy = challengeCopy(l10n, challenge.key);
    final next = challenge.nextFilm;
    final (label, icon, onPressed, quiet) =
        switch (challengeStep(challenge, equipped: equipped)) {
      ChallengeStep.start => (
          l10n.challengeStart,
          BootstrapIcons.play_fill,
          actions.onStart,
          false,
        ),
      ChallengeStep.keepGoing => (
          next == null
              ? l10n.challengeKeepGoing
              : l10n.challengesContinueWith(next.title),
          BootstrapIcons.play_fill,
          next == null ? actions.onOpen : () => actions.onContinue(next),
          false,
        ),
      ChallengeStep.equip => (
          l10n.challengesEquipNamed(copy.reward),
          BootstrapIcons.stars,
          actions.onEquip,
          true,
        ),
      ChallengeStep.equipped => (
          l10n.challengesEquippedAsYours,
          BootstrapIcons.check2_circle,
          null,
          true,
        ),
    };

    final shape = const StadiumBorder();
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 10);
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: quiet
          ? OutlinedButton.icon(
              key: ValueKey('challenge-cta-${challenge.key}'),
              onPressed: onPressed,
              icon: Icon(icon, size: 15),
              label: text,
              style: OutlinedButton.styleFrom(
                shape: shape,
                padding: padding,
                foregroundColor: AppColors.textPrimary,
                disabledForegroundColor: AppColors.textSecondary,
                side: BorderSide(
                    color: AppColors.textPrimary.withValues(alpha: .15)),
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : FilledButton.icon(
              key: ValueKey('challenge-cta-${challenge.key}'),
              onPressed: onPressed,
              icon: Icon(icon, size: 15),
              label: text,
              style: FilledButton.styleFrom(
                shape: shape,
                padding: padding,
                backgroundColor: AppColors.primaryButton,
                foregroundColor: AppColors.onPrimaryButton,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
    );
  }
}

/// Title and blurb; tapping them opens the full challenge.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.challenge,
    required this.onOpen,
    required this.big,
  });

  final WatchChallenge challenge;
  final VoidCallback onOpen;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final copy = challengeCopy(context.l10n, challenge.key);
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.title,
              style: (big
                      ? theme.textTheme.titleLarge
                      : theme.textTheme.titleMedium)
                  ?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                letterSpacing: -.3,
              ),
            ),
            if (copy.blurb.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  copy.blurb,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The featured challenge: the first one you're part-way through, on a soft
/// glow in its own colours, with bigger posters.
class ChallengeHero extends StatelessWidget {
  const ChallengeHero({
    super.key,
    required this.challenge,
    required this.equipped,
    required this.actions,
    this.avatarUrl,
    this.initial = '',
  });

  final WatchChallenge challenge;
  final bool equipped;
  final ChallengeActions actions;
  final String? avatarUrl;
  final String initial;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final narrow = box.maxWidth < 560;
      final ring = ChallengeProgressRing(
        challenge: challenge,
        size: narrow ? 72 : 96,
        avatarUrl: avatarUrl,
        initial: initial,
      );
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TitleBlock(challenge: challenge, onOpen: actions.onOpen, big: true),
          const SizedBox(height: 10),
          ChallengeCountLine(challenge: challenge),
          const SizedBox(height: 8),
          ChallengePosterStrip(
            challenge: challenge,
            posterWidth: narrow ? 40 : 48,
            onToggle: actions.onToggleFilm,
          ),
          const SizedBox(height: 14),
          ChallengeCta(
              challenge: challenge, equipped: equipped, actions: actions),
          const SizedBox(height: 10),
          ChallengeJoinedLine(challenge: challenge),
        ],
      );
      return Container(
        key: ValueKey('challenge-hero-${challenge.key}'),
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.all(narrow ? 16 : 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.surface,
          border: Border.all(color: LuxeColors.hair),
          gradient: RadialGradient(
            center: AlignmentDirectional.topStart
                .resolve(Directionality.of(context)),
            radius: 1.4,
            colors: [
              LuxeColors.accent.withValues(alpha: .07),
              LuxeColors.accent.withValues(alpha: .02),
              AppColors.surface.withValues(alpha: 0),
            ],
            stops: const [0, .45, 1],
          ),
        ),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ring, const SizedBox(height: 12), body],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ring,
                  const SizedBox(width: 20),
                  Expanded(child: body),
                ],
              ),
      );
    });
  }
}

/// One challenge in a list: ring, title, posters and the button, divided
/// from the next by a hairline. The button drops under the text when narrow.
class ChallengeRow extends StatelessWidget {
  const ChallengeRow({
    super.key,
    required this.challenge,
    required this.equipped,
    required this.actions,
    this.avatarUrl,
    this.initial = '',
    this.showRecentJoins = false,
  });

  final WatchChallenge challenge;
  final bool equipped;
  final ChallengeActions actions;
  final String? avatarUrl;
  final String initial;

  /// Show "N joined this week" (the Trending filter) instead of the total.
  final bool showRecentJoins;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final narrow = box.maxWidth < 560;
      final cta = ChallengeCta(
          challenge: challenge, equipped: equipped, actions: actions);
      final details = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TitleBlock(challenge: challenge, onOpen: actions.onOpen, big: false),
          const SizedBox(height: 6),
          ChallengeCountLine(challenge: challenge),
          const SizedBox(height: 8),
          ChallengePosterStrip(
            challenge: challenge,
            posterWidth: 34,
            onToggle: actions.onToggleFilm,
          ),
          const SizedBox(height: 8),
          ChallengeJoinedLine(challenge: challenge, recent: showRecentJoins),
          if (narrow) ...[const SizedBox(height: 12), cta],
        ],
      );
      return Container(
        key: ValueKey('challenge-row-${challenge.key}'),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom:
                BorderSide(color: AppColors.textPrimary.withValues(alpha: .08)),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChallengeProgressRing(
              challenge: challenge,
              size: narrow ? 48 : 56,
              avatarUrl: avatarUrl,
              initial: initial,
            ),
            SizedBox(width: narrow ? 14 : 18),
            Expanded(child: details),
            if (!narrow) ...[
              const SizedBox(width: 16),
              Padding(padding: const EdgeInsets.only(top: 4), child: cta),
            ],
          ],
        ),
      );
    });
  }
}
