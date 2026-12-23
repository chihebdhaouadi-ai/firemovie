import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../core/widgets/brand.dart';
import '../../../l10n/app_localizations.dart';
import 'promo_stage.dart';

const _ink = Color(0xFFF5F4F1);
const _soft = Color(0xFFC4C1B9);

/// The moving banner of the sign-in page: the bee shows what people do on
/// BFilm, scene by scene. Always dark, like a cinema, in both themes.
///
/// [wide] fills its box with the picture and sets the words over its foot; on
/// phones the words stand under a lower picture.
class LoginPromo extends StatefulWidget {
  const LoginPromo({super.key, required this.eyes, required this.wide});

  final BeeEyes eyes;
  final bool wide;

  @override
  State<LoginPromo> createState() => _LoginPromoState();
}

class _LoginPromoState extends State<LoginPromo> {
  final _player = PromoPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _swipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed.abs() < 100) return;
    final forward =
        Directionality.of(context) == TextDirection.ltr ? speed < 0 : speed > 0;
    const scenes = PromoScene.values;
    _player.pick(
        scenes[(_player.scene.index + (forward ? 1 : -1)) % scenes.length]);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final words = _Words(player: _player, wide: widget.wide);
    return Semantics(
      container: true,
      label: context.l10n.authPromoLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: _swipe,
        child: ColoredBox(
          color: Colors.black,
          child: widget.wide
              ? Stack(
                  children: [
                    Positioned.fill(
                      child: PromoStage(
                        player: _player,
                        eyes: widget.eyes,
                        wordsHeight: 132,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x00000000),
                              Color(0xDD000000),
                              Color(0xFF000000),
                            ],
                            stops: [0, .3, 1],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 44, 32, 12),
                          child: words,
                        ),
                      ),
                    ),
                    const PositionedDirectional(
                      top: 28,
                      start: 32,
                      child: BrandLogo(
                        key: ValueKey('auth-wordmark'),
                        height: 38,
                        dark: true,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: math.min(size.height * .3, 340),
                      child: DecoratedBox(
                        // Fades into the black above and below it.
                        position: DecorationPosition.foreground,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF000000),
                              Color(0x00000000),
                              Color(0x00000000),
                              Color(0xFF000000),
                            ],
                            stops: [0, .05, .94, 1],
                          ),
                        ),
                        child: PromoStage(player: _player, eyes: widget.eyes),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 2),
                      child: words,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.player, required this.wide});

  final PromoPlayer player;
  final bool wide;

  static (String, String) _of(PromoScene scene, AppLocalizations l10n) =>
      switch (scene) {
        PromoScene.topFive => (l10n.authPromoTop5, l10n.authPromoTop5Body),
        PromoScene.collections => (
            l10n.authPromoCollections,
            l10n.authPromoCollectionsBody
          ),
        PromoScene.challenge => (
            l10n.authPromoChallenge,
            l10n.authPromoChallengeBody
          ),
        PromoScene.take => (l10n.authPromoTake, l10n.authPromoTakeBody),
        PromoScene.debate => (l10n.authPromoDebate, l10n.authPromoDebateBody),
        PromoScene.chat => (l10n.authPromoChat, l10n.authPromoChatBody),
        PromoScene.join => (l10n.authPromoJoin, l10n.authCreateAccountSubtitle),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // As tall as the longest one, so nothing below moves.
          IndexedStack(
            index: player.scene.index,
            alignment: Alignment.bottomCenter,
            children: [
              for (final scene in PromoScene.values)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _of(scene, l10n).$1,
                      textAlign: TextAlign.center,
                      style: HomeLook.text(wide ? 30 : 20,
                          weight: FontWeight.w700,
                          color: _ink,
                          height: 1.15,
                          tracking: -.025),
                    ),
                    SizedBox(height: wide ? 8 : 4),
                    Text(
                      _of(scene, l10n).$2,
                      textAlign: TextAlign.center,
                      style: HomeLook.text(wide ? 16 : 14,
                          color: _soft, height: 1.4),
                    ),
                  ],
                ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final scene in PromoScene.values)
                Flexible(
                  child: _Step(
                    label: _of(scene, l10n).$1,
                    on: scene == player.scene,
                    onTap: () => player.pick(scene),
                  ),
                ),
              if (!promoHoldsStill)
                IconButton(
                  key: const ValueKey('promo-pause'),
                  tooltip:
                      player.playing ? l10n.authPromoPause : l10n.authPromoPlay,
                  onPressed: player.toggle,
                  color: _ink,
                  constraints:
                      const BoxConstraints.tightFor(width: 44, height: 44),
                  icon: Icon(
                    player.playing
                        ? BootstrapIcons.pause_fill
                        : BootstrapIcons.play_fill,
                    size: 18,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One scene in the row under the words.
class _Step extends StatelessWidget {
  const _Step({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: on,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 34,
            height: 44,
            child: Center(
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: on ? _ink : const Color(0x59FFFFFF),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      );
}
