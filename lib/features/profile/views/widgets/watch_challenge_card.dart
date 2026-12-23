import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../../core/widgets/game_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/home_navigation.dart' show filmPage;
import '../../data/challenge_repository.dart';
import 'challenge_theme.dart';

/// Shadow that keeps light text legible over painted backdrops.
List<Shadow> _legible(ChallengeTheme t) => [
      Shadow(color: t.base.withValues(alpha: 0.85), blurRadius: 10),
      Shadow(color: t.base.withValues(alpha: 0.6), blurRadius: 2),
    ];

/// Watch challenges on the Rewards tab. Shows nothing until loaded, and
/// nothing at all if the server has none or can't be reached.
class WatchChallengesSection extends StatefulWidget {
  const WatchChallengesSection({
    super.key,
    required this.initial,
    required this.equippedFrame,
    required this.onEquip,
    this.avatarUrl,
    this.onProgressChanged,
    this.repository,
  });

  final String initial;
  final String? avatarUrl;
  final String equippedFrame;
  final ValueChanged<String> onEquip;

  /// Called after joining or returning from a film, so the profile can
  /// refresh its frame list.
  final VoidCallback? onProgressChanged;
  final ChallengeRepository? repository;

  @override
  State<WatchChallengesSection> createState() => _WatchChallengesSectionState();
}

class _WatchChallengesSectionState extends State<WatchChallengesSection> {
  late final ChallengeRepository _repository =
      widget.repository ?? ChallengeRepository();
  List<WatchChallenge>? _challenges;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final challenges = await _repository.fetchAll();
      if (mounted) setState(() => _challenges = challenges);
    } catch (_) {
      if (mounted) setState(() => _challenges = const []);
    }
  }

  void _replace(WatchChallenge updated) {
    final list = _challenges;
    if (list == null || !mounted) return;
    setState(() {
      _challenges = [
        for (final c in list) c.key == updated.key ? updated : c,
      ];
    });
    widget.onProgressChanged?.call();
  }

  Future<void> _open(WatchChallenge challenge) => showWatchChallengeSheet(
        context,
        challenge: challenge,
        repository: _repository,
        initial: widget.initial,
        avatarUrl: widget.avatarUrl,
        equippedFrame: widget.equippedFrame,
        onEquip: widget.onEquip,
        onChanged: _replace,
      );

  Future<void> _join(WatchChallenge challenge) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final updated = await _repository.join(challenge.key);
      _replace(updated);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.challengeJoined(challenge.toQueue))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.challengeJoinFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final challenges = _challenges;
    if (challenges == null || challenges.isEmpty) {
      return const SizedBox.shrink();
    }
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Column(
      key: const Key('profile-challenges'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: tokens.spaceXl, bottom: tokens.spaceMd),
          child: Text(
            context.l10n.challengesTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        for (final challenge in challenges)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spaceMd),
            child: WatchChallengeCard(
              challenge: challenge,
              initial: widget.initial,
              avatarUrl: widget.avatarUrl,
              equipped: widget.equippedFrame == challenge.frame,
              onOpen: () => _open(challenge),
              onJoin: () => _join(challenge),
              onEquip: () => widget.onEquip(challenge.frame),
            ),
          ),
      ],
    );
  }
}

/// Opens a challenge's detail sheet: its films, progress and the frame.
Future<void> showWatchChallengeSheet(
  BuildContext context, {
  required WatchChallenge challenge,
  required ChallengeRepository repository,
  required String initial,
  required String equippedFrame,
  required ValueChanged<String> onEquip,
  required ValueChanged<WatchChallenge> onChanged,
  String? avatarUrl,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (_) => _ChallengeSheet(
      challenge: challenge,
      repository: repository,
      initial: initial,
      avatarUrl: avatarUrl,
      equippedFrame: equippedFrame,
      onEquip: onEquip,
      onChanged: onChanged,
    ),
  );
}

/// Localised title, blurb and reward name for a challenge key.
({String title, String blurb, String reward}) challengeCopy(
  AppLocalizations l10n,
  String key,
) =>
    _copy(l10n, key);

/// Copy for a challenge key; the server stays language-neutral.
({String title, String blurb, String reward}) _copy(
  AppLocalizations l10n,
  String key,
) {
  return switch (key) {
    'batman' => (
        title: l10n.challengeBatmanTitle,
        blurb: l10n.challengeBatmanBlurb,
        reward: l10n.frameGothamTitle,
      ),
    'wizarding' => (
        title: l10n.challengeWizardingTitle,
        blurb: l10n.challengeWizardingBlurb,
        reward: l10n.frameWizardingTitle,
      ),
    'hunger_games' => (
        title: l10n.challengeHungerGamesTitle,
        blurb: l10n.challengeHungerGamesBlurb,
        reward: l10n.frameTributeTitle,
      ),
    _ => (title: key, blurb: '', reward: key),
  };
}

/// The animated night card: looping Gotham frame around your avatar, a
/// drifting moon glow, a progress bar that fills in, and a poster strip.
class WatchChallengeCard extends StatefulWidget {
  const WatchChallengeCard({
    super.key,
    required this.challenge,
    required this.initial,
    required this.onOpen,
    required this.onJoin,
    required this.onEquip,
    this.avatarUrl,
    this.equipped = false,
  });

  final WatchChallenge challenge;
  final String initial;
  final String? avatarUrl;
  final bool equipped;
  final VoidCallback onOpen;
  final VoidCallback onJoin;
  final VoidCallback onEquip;

  @override
  State<WatchChallengeCard> createState() => _WatchChallengeCardState();
}

class _WatchChallengeCardState extends State<WatchChallengeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Honour reduce-motion: keep the glow still.
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.stop();
    } else if (!_glow.isAnimating) {
      _glow.repeat();
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = widget.challenge;
    final copy = _copy(l10n, c.key);
    final look = challengeTheme(c.key);

    return ChallengeThemeScope(
      theme: look,
      child: Semantics(
        button: true,
        label: '${copy.title}. ${l10n.challengeProgress(c.watched, c.total)}',
        child: Material(
          color: look.base,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: look.glow.withValues(alpha: 0.45)),
          ),
          child: InkWell(
            onTap: widget.onOpen,
            child: Stack(
              children: [
                Positioned.fill(child: _ChallengeBackdrop(animation: _glow)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 92,
                            height: 92,
                            child: Center(
                              child: AvatarFrame(
                                size: 62,
                                frame: c.frame,
                                framed: true,
                                avatarUrl: widget.avatarUrl,
                                initial: widget.initial,
                                backgroundColor: look.surface,
                                ringColor: look.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _RewardTag(
                                  label:
                                      '${l10n.challengeReward} · ${copy.reward}',
                                  unlocked: c.completed,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  copy.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: look.onSurface,
                                    fontWeight: FontWeight.w700,
                                    shadows: _legible(look),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  copy.blurb,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: look.onSurfaceMuted,
                                    height: 1.35,
                                    shadows: _legible(look),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ProgressLine(challenge: c),
                      const SizedBox(height: 12),
                      _PosterStrip(films: c.films),
                      const SizedBox(height: 14),
                      _ChallengeAction(
                        challenge: c,
                        equipped: widget.equipped,
                        onJoin: widget.onJoin,
                        onOpen: widget.onOpen,
                        onEquip: widget.onEquip,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The challenge's scene: painted art (if any), a slow drifting glow, the
/// ambient Lottie loop, then scrims that keep the text side and the bottom
/// controls readable. [centered] evens the scrim out for centred layouts.
class _ChallengeBackdrop extends StatelessWidget {
  const _ChallengeBackdrop({required this.animation, this.centered = false});

  final Animation<double> animation;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final look = ChallengeThemeScope.of(context);
    final art = look.backgroundAsset;
    final lottie = look.ambientLottie;
    final reduce = MediaQuery.disableAnimationsOf(context);
    double shade(double alpha) => (alpha * look.scrim).clamp(0.0, 0.95);

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: look.base),
        if (art != null)
          Image.asset(
            art,
            fit: BoxFit.cover,
            alignment: look.backgroundAlignment,
            cacheWidth: 1100,
            excludeFromSemantics: true,
          ),
        AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = animation.value * 2 * math.pi;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(
                    0.7 + 0.25 * math.cos(t),
                    -0.9 + 0.2 * math.sin(t),
                  ),
                  radius: 1.1,
                  // Over art the glow only tints; on its own it is the sky.
                  colors: art != null
                      ? [
                          look.glow
                              .withValues(alpha: 0.16 + 0.06 * math.sin(t)),
                          look.glow.withValues(alpha: 0),
                        ]
                      : [
                          look.glow
                              .withValues(alpha: 0.30 + 0.08 * math.sin(t)),
                          look.surface.withValues(alpha: 0.85),
                          look.base,
                        ],
                  stops: art != null ? const [0, 0.6] : const [0, 0.45, 1],
                ),
              ),
            );
          },
        ),
        if (lottie != null)
          RepaintBoundary(
            child: Opacity(
              opacity: look.ambientOpacity,
              child: Lottie.asset(
                lottie,
                fit: BoxFit.cover,
                animate: !reduce,
                repeat: true,
              ),
            ),
          ),
        // Readability: darken where the text sits...
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: centered
                ? LinearGradient(
                    colors: [
                      look.base.withValues(alpha: shade(0.35)),
                      look.base.withValues(alpha: shade(0.55)),
                    ],
                  )
                : LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      look.base.withValues(alpha: shade(0.82)),
                      look.base.withValues(alpha: shade(0.6)),
                      look.base.withValues(alpha: shade(0.12)),
                    ],
                    stops: const [0, 0.6, 1],
                  ),
          ),
        ),
        // ...and under the progress, posters and button.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                look.base.withValues(alpha: 0),
                look.base.withValues(alpha: 0),
                look.base.withValues(alpha: shade(0.9)),
              ],
              stops: const [0, 0.4, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _RewardTag extends StatelessWidget {
  const _RewardTag({required this.label, required this.unlocked});

  final String label;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final look = ChallengeThemeScope.of(context);
    final accent = look.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: unlocked ? accent : look.base.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unlocked ? BootstrapIcons.unlock_fill : BootstrapIcons.lock_fill,
            size: 10,
            color: unlocked ? look.base : accent,
          ),
          const SizedBox(width: 4),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: unlocked ? look.base : accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// "3 of 8 watched" plus a bar that fills from empty when it appears.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.challenge});

  final WatchChallenge challenge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final look = ChallengeThemeScope.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          challenge.completed
              ? l10n.challengeCompleted
              : l10n.challengeProgress(challenge.watched, challenge.total),
          style: TextStyle(
            color: look.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            shadows: _legible(look),
          ),
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: challenge.fraction),
          duration: reduce ? Duration.zero : const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Container(color: look.onSurface.withValues(alpha: 0.16)),
                  FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.lerp(look.accent, look.base, 0.35)!,
                            look.accent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small overlapping posters; watched ones are bright with a tick.
class _PosterStrip extends StatelessWidget {
  const _PosterStrip({required this.films});

  final List<ChallengeFilm> films;

  @override
  Widget build(BuildContext context) {
    if (films.isEmpty) return const SizedBox.shrink();
    const width = 34.0;
    const step = 28.0;

    return SizedBox(
      height: 50,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fit = math.max(
            1,
            ((constraints.maxWidth - width) / step).floor() + 1,
          );
          final shown = films.take(fit).toList();
          return Stack(
            children: [
              for (var i = 0; i < shown.length; i++)
                PositionedDirectional(
                  start: i * step,
                  top: 0,
                  child: _MiniPoster(film: shown[i], width: width),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniPoster extends StatelessWidget {
  const _MiniPoster({required this.film, required this.width});

  final ChallengeFilm film;
  final double width;

  @override
  Widget build(BuildContext context) {
    final look = ChallengeThemeScope.of(context);
    final poster = _Poster(url: film.posterUrl, width: width, height: 50);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: look.base, width: 1.5),
      ),
      child: Stack(
        children: [
          Opacity(opacity: film.watched ? 1 : 0.38, child: poster),
          if (film.watched)
            PositionedDirectional(
              end: 2,
              bottom: 2,
              child: CircleAvatar(
                radius: 7,
                backgroundColor: look.accent,
                child: Icon(
                  BootstrapIcons.check_lg,
                  size: 12,
                  color: look.base,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.url, required this.width, required this.height});

  final String? url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final look = ChallengeThemeScope.of(context);
    final placeholder = Container(
      width: width,
      height: height,
      color: look.surface,
      alignment: Alignment.center,
      child: Icon(BootstrapIcons.film, size: 14, color: look.onSurfaceMuted),
    );
    final link = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: link == null || link.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: link,
              width: width,
              height: height,
              fit: BoxFit.cover,
              memCacheWidth: (width * 3).round(),
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) => placeholder,
            ),
    );
  }
}

/// Start → Keep watching → Equip → Equipped.
class _ChallengeAction extends StatelessWidget {
  const _ChallengeAction({
    required this.challenge,
    required this.equipped,
    required this.onJoin,
    required this.onOpen,
    required this.onEquip,
  });

  final WatchChallenge challenge;
  final bool equipped;
  final VoidCallback onJoin;
  final VoidCallback onOpen;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, icon, onPressed) = switch (challenge) {
      WatchChallenge(completed: true) when equipped => (
          l10n.challengeEquipped,
          BootstrapIcons.check2_circle,
          null,
        ),
      WatchChallenge(completed: true) => (
          l10n.challengeEquip,
          BootstrapIcons.stars,
          onEquip,
        ),
      WatchChallenge(joined: true) => (
          l10n.challengeKeepGoing,
          BootstrapIcons.play_circle,
          onOpen,
        ),
      _ => (l10n.challengeStart, BootstrapIcons.camera_reels, onJoin),
    };

    return SizedBox(
      width: double.infinity,
      child: GameButton(
        label: label,
        icon: icon,
        style: GameButtonStyle.blue,
        onPressed: onPressed,
      ),
    );
  }
}

/// Full challenge: big animated frame, progress, action, and every film.
class _ChallengeSheet extends StatefulWidget {
  const _ChallengeSheet({
    required this.challenge,
    required this.repository,
    required this.initial,
    required this.equippedFrame,
    required this.onEquip,
    required this.onChanged,
    this.avatarUrl,
  });

  final WatchChallenge challenge;
  final ChallengeRepository repository;
  final String initial;
  final String? avatarUrl;
  final String equippedFrame;
  final ValueChanged<String> onEquip;
  final ValueChanged<WatchChallenge> onChanged;

  @override
  State<_ChallengeSheet> createState() => _ChallengeSheetState();
}

class _ChallengeSheetState extends State<_ChallengeSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  late WatchChallenge _challenge = widget.challenge;
  late String _equipped = widget.equippedFrame;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.stop();
    } else if (!_glow.isAnimating) {
      _glow.repeat();
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  void _update(WatchChallenge next) {
    if (!mounted) return;
    setState(() => _challenge = next);
    widget.onChanged(next);
  }

  Future<void> _refresh() async {
    try {
      _update(await widget.repository.fetch(_challenge.key));
    } catch (_) {
      // Keep what we have; the card refreshes next time the tab loads.
    }
  }

  Future<void> _join() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final queued = _challenge.toQueue;
    setState(() => _busy = true);
    try {
      _update(await widget.repository.join(_challenge.key));
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.challengeJoined(queued))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.challengeJoinFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _equip() {
    widget.onEquip(_challenge.frame);
    setState(() => _equipped = _challenge.frame);
  }

  Future<void> _openFilm(ChallengeFilm film) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => filmPage(
          Film(
            imdbId: film.filmId,
            title: film.title,
            posterUrl: film.posterUrl,
          ),
        ),
      ),
    );
    // They may have marked it watched there.
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = _challenge;
    final copy = _copy(l10n, c.key);
    final look = challengeTheme(c.key);

    return ChallengeThemeScope(
      theme: look,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scroll) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: ColoredBox(
            color: AppColors.background,
            child: ListView(
              controller: scroll,
              padding: EdgeInsets.zero,
              children: [
                // Themed header with the large looping frame.
                Stack(
                  children: [
                    Positioned.fill(
                      child: _ChallengeBackdrop(
                        animation: _glow,
                        centered: true,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: look.onSurfaceMuted.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 170,
                            child: Center(
                              child: AvatarFrame(
                                size: 112,
                                frame: c.frame,
                                framed: true,
                                avatarUrl: widget.avatarUrl,
                                initial: widget.initial,
                                backgroundColor: look.surface,
                                ringColor: look.accent,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _RewardTag(
                            label: '${l10n.challengeReward} · ${copy.reward}',
                            unlocked: c.completed,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            copy.title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: look.onSurface,
                              fontWeight: FontWeight.w700,
                              shadows: _legible(look),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            copy.blurb,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: look.onSurfaceMuted,
                              shadows: _legible(look),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _ProgressLine(challenge: c),
                          const SizedBox(height: 16),
                          AbsorbPointer(
                            absorbing: _busy,
                            child: _ChallengeAction(
                              challenge: c,
                              equipped: _equipped == c.frame,
                              onJoin: _join,
                              // Jump to the next film still to watch.
                              onOpen: () {
                                for (final film in c.films) {
                                  if (!film.watched) {
                                    _openFilm(film);
                                    return;
                                  }
                                }
                              },
                              onEquip: _equip,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Column(
                    children: [
                      for (final film in c.films)
                        _FilmRow(film: film, onTap: () => _openFilm(film)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilmRow extends StatelessWidget {
  const _FilmRow({required this.film, required this.onTap});

  final ChallengeFilm film;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (status, color, icon) = film.watched
        ? (
            l10n.challengeWatched,
            AppColors.accentGlow,
            BootstrapIcons.check_circle_fill
          )
        : film.inWatchlist
            ? (
                l10n.challengeQueued,
                AppColors.textSecondary,
                BootstrapIcons.bookmark_fill
              )
            : (l10n.challengeTodo, AppColors.textMuted, BootstrapIcons.circle);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            _Poster(url: film.posterUrl, width: 46, height: 68),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    film.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (film.year != null)
                    Text(
                      '${film.year}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(icon, size: 13, color: color),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          status,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              BootstrapIcons.chevron_right,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
