import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart';
import '../../../home/views/widgets/take_summary_card.dart'
    show relativeTakeTime;
import '../../data/challenge_repository.dart';
import 'challenge_track.dart';
import 'watch_challenge_card.dart' show challengeCopy;

/// What a challenge is called: its maker's name for it, or the app's for a
/// curated one.
String challengeName(AppLocalizations l10n, WatchChallenge challenge) =>
    challenge.name ?? challengeCopy(l10n, challenge.key).title;

/// A challenge on the page: its films in a row, the ones you still have to
/// watch in grey once you take part, who is in it and how far you are.
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.challenge,
    this.onTap,
    this.beside = false,
  });

  final WatchChallenge challenge;

  /// Null for a preview.
  final VoidCallback? onTap;

  /// The words beside the films, for a card with the width to itself.
  final bool beside;

  static const _posters = 5;

  /// A poster and the gap after it, beside the words.
  static const _wide = 72.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = challenge;
    // Beside the words the row ends with its last film.
    final shown = beside ? c.films.length.clamp(1, _posters) : _posters;
    final active = c.joined || c.watched > 0;
    final quiet = HomeLook.text(14, color: HomeLook.muted, height: 1.35);
    final owner = c.owner;
    final next = c.nextFilm;
    // One line under the name: why a search found it, what comes next, or
    // what it is.
    final line = switch (c) {
      WatchChallenge(:final match?) => l10n.challengeIncludes(match),
      _ when c.completed => l10n.challengeCompleted,
      _ when active && next != null => l10n.challengeNext(next.title),
      _ when c.isCurated =>
        l10n.challengeWins(challengeCopy(l10n, c.key).reward),
      _ => c.description,
    };
    return CalmTap(
      onTap: onTap,
      radius: 12,
      builder: (context, hovered) {
        final posters = CalmLift(
          lifted: hovered,
          child: Row(
            children: [
              for (var i = 0; i < shown; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: _poster(i, active: active),
                  ),
                ),
              ],
            ],
          ),
        );
        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              challengeName(l10n, c),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(19,
                      weight: FontWeight.w600,
                      color: HomeLook.ink,
                      height: 1.2,
                      tracking: -.015)
                  .copyWith(
                      decoration: hovered ? TextDecoration.underline : null),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                if (c.isPrivate) ...[
                  Icon(BootstrapIcons.lock_fill,
                      size: 12,
                      color: HomeLook.muted,
                      semanticLabel: l10n.challengePrivate),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    owner == null
                        ? l10n.listFilmCount(c.total)
                        : '${l10n.listBy(owner.username)}, '
                            '${l10n.listFilmCount(c.total)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: quiet,
                  ),
                ),
              ],
            ),
            if (line.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(14, color: HomeLook.body, height: 1.35),
              ),
            ],
            const SizedBox(height: 10),
            if (active) ...[
              ChallengeProgress(watched: c.watched, total: c.total),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                if (c.faces.isNotEmpty) ...[
                  ChallengeFaces(users: c.faces),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    [
                      if (active) l10n.challengeProgress(c.watched, c.total),
                      if (c.participants > 0)
                        l10n.challengesJoinedCount(c.participants),
                    ].join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: quiet,
                  ),
                ),
              ],
            ),
          ],
        );
        return beside
            ? Row(
                children: [
                  SizedBox(width: _wide * shown - 5, child: posters),
                  const SizedBox(width: 28),
                  Expanded(child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [posters, const SizedBox(height: 12), details],
              );
      },
    );
  }

  Widget _poster(int index, {required bool active}) {
    final film = challenge.films.elementAtOrNull(index);
    if (film == null) {
      // A preview shows where the films will be.
      if (onTap != null) return const SizedBox.shrink();
      return DecoratedBox(
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }
    final rest = challenge.films.length - _posters;
    final poster =
        CalmPoster(title: film.title, url: film.posterUrl, radius: 8);
    return Stack(
      fit: StackFit.expand,
      children: [
        active && !film.watched ? Unwatched(child: poster) : poster,
        if (index == _posters - 1 && rest > 0)
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x99000000),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '+$rest',
                style: HomeLook.text(16,
                    weight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}

/// A poster without its colour: a film still to watch.
class Unwatched extends StatelessWidget {
  const Unwatched({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: .6,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            .2126, .7152, .0722, 0, 0, //
            .2126, .7152, .0722, 0, 0, //
            .2126, .7152, .0722, 0, 0, //
            0, 0, 0, 1, 0,
          ]),
          child: child,
        ),
      );
}

/// How far you are, one piece for each film.
class ChallengeProgress extends StatelessWidget {
  const ChallengeProgress({
    super.key,
    required this.watched,
    required this.total,
  });

  final int watched;
  final int total;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Expanded(
                child: AnimatedContainer(
                  duration: calmMotion(HomeLook.open),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i < watched ? HomeLook.accent : HomeLook.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

/// What people did, newest first; each opens what it is about.
class ChallengeActivity extends StatelessWidget {
  const ChallengeActivity({
    super.key,
    required this.events,
    required this.onOpen,
    this.named = false,
  });

  final List<ChallengeEvent> events;
  final ValueChanged<ChallengeEvent> onOpen;

  /// Says which challenge each belongs to.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final event in events)
          CalmTap(
            onTap: () => onOpen(event),
            radius: 10,
            builder: (context, hovered) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChallengeFace(user: event.user, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _says(l10n, event),
                          style: HomeLook.text(15,
                              weight: FontWeight.w500,
                              color: HomeLook.ink,
                              height: 1.35),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          [
                            if (named)
                              event.challengeName ??
                                  challengeCopy(l10n, event.challenge).title,
                            if (event.at case final at?)
                              relativeTakeTime(context, at),
                          ].join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(13,
                              color: HomeLook.muted, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static String _says(AppLocalizations l10n, ChallengeEvent event) {
    final name = event.user.username;
    final film = event.film ?? '';
    return switch (event.kind) {
      ChallengeEventKind.joined =>
        event.isMe ? l10n.challengeYouJoined : l10n.challengeEventJoined(name),
      ChallengeEventKind.watched => event.isMe
          ? l10n.challengeYouWatched(film)
          : l10n.challengeEventWatched(name, film),
      ChallengeEventKind.finished => event.isMe
          ? l10n.challengeYouFinished
          : l10n.challengeEventFinished(name),
    };
  }
}
