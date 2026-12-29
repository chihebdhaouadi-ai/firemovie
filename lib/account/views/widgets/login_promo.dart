import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/theme/home_look.dart';
import '../../../l10n/app_localizations.dart';
import 'promo_stage.dart';

const _ink = Color(0xFFF5F4F1);
const _soft = Color(0xFFC4C1B9);

/// The moving banner of the sign-in page: film strips run past a violet light,
/// and out of it come the logo and what people do on BFilm, scene by scene.
/// Always dark, like a cinema, in both themes.
///
/// [wide] fills its box with the picture and sets the words between the strips;
/// on phones the words stand under a lower picture.
class LoginPromo extends StatefulWidget {
  const LoginPromo({super.key, required this.wide});

  final bool wide;

  @override
  State<LoginPromo> createState() => _LoginPromoState();
}

class _LoginPromoState extends State<LoginPromo> {
  final _player = PromoPlayer();

  /// Room for the words at the foot of the wide picture.
  static const _wordsHeight = 224.0;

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
              ? LayoutBuilder(
                  builder: (context, box) => SizedBox.fromSize(
                    size: box.biggest,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned.fill(
                          child: PromoStage(
                              player: _player, wordsHeight: _wordsHeight),
                        ),
                        SizedBox(
                          width: _between(box.biggest) - 32,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: words,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: math.min(size.height * .32, 340),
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
                            stops: [0, .06, .86, 1],
                          ),
                        ),
                        child: PromoStage(player: _player),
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

  /// The free width between the strips; `free` in `web/promo/promo.js`.
  static double _between(Size box) {
    final unit = box.height / 8;
    return 2 * unit * (box.width / unit / 2 * .53).clamp(1.75, 3.1);
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.player, required this.wide});

  final PromoPlayer player;
  final bool wide;

  static (String, String) _of(PromoScene scene, AppLocalizations l10n) =>
      switch (scene) {
        PromoScene.opening => (l10n.guideTitle, l10n.authCreateAccountSubtitle),
        PromoScene.take => (l10n.authPromoTake, l10n.authPromoTakeBody),
        PromoScene.topFive => (l10n.authPromoTop5, l10n.authPromoTop5Body),
        PromoScene.collections => (
            l10n.authPromoCollections,
            l10n.authPromoCollectionsBody
          ),
        PromoScene.challenge => (
            l10n.authPromoChallenge,
            l10n.authPromoChallengeBody
          ),
        PromoScene.chat => (l10n.authPromoChat, l10n.authPromoChatBody),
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
            alignment: wide ? Alignment.bottomCenter : Alignment.topCenter,
            children: [
              for (final scene in PromoScene.values)
                _IntoFocus(
                  on: scene == player.scene,
                  // The logo has the first moments for itself.
                  after: scene == PromoScene.opening ? 1400 : 650,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Title(_of(scene, l10n).$1, wide: wide),
                      SizedBox(height: wide ? 12 : 6),
                      _Balanced(
                        _of(scene, l10n).$2,
                        style: HomeLook.text(wide ? 17 : 15,
                            color: _soft, height: 1.45),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: wide ? 10 : 0),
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

/// A line of the opening titles, lit from above like the logo.
class _Title extends StatelessWidget {
  const _Title(this.text, {required this.wide});

  final String text;
  final bool wide;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0xFFC9B8FF)],
          stops: [0, .45, 1],
        ).createShader(bounds),
        child: _Balanced(
          text,
          style: HomeLook.text(wide ? 32 : 20,
              weight: FontWeight.w600,
              color: _ink,
              height: 1.14,
              tracking: -.025),
        ),
      );
}

/// Centred text that breaks between its two sentences, or else into lines of
/// about the same length, so no word stands alone.
class _Balanced extends StatelessWidget {
  const _Balanced(this.text, {required this.style});

  final String text;
  final TextStyle style;

  static final _sentences = RegExp(r'[^.?!؟。？！]+[.?!؟。？！\s]*');

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final painter = TextPainter(
            text: TextSpan(
                text: text,
                style: DefaultTextStyle.of(context).style.merge(style)),
            textAlign: TextAlign.center,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.localeOf(context),
          )..layout(maxWidth: box.maxWidth);
          final height = painter.height;
          // The narrowest width that needs no further line.
          var low = box.maxWidth / 2, high = box.maxWidth;
          while (high - low > 4) {
            final width = (low + high) / 2;
            painter.layout(maxWidth: width);
            painter.height > height ? low = width : high = width;
          }
          final parts = _sentences.allMatches(text).toList();
          if (parts.length == 2 && painter.computeLineMetrics().length == 2) {
            final longest = parts.map((part) {
              painter
                ..text =
                    TextSpan(text: part[0]!.trim(), style: painter.text!.style)
                ..layout();
              return painter.width;
            }).reduce(math.max);
            if (longest + 1 <= box.maxWidth) high = longest + 1;
          }
          painter.dispose();
          return ConstrainedBox(
            constraints: BoxConstraints(maxWidth: high),
            child: Text(text, textAlign: TextAlign.center, style: style),
          );
        },
      );
}

/// Brings its words into focus each time they come [on].
class _IntoFocus extends StatefulWidget {
  const _IntoFocus(
      {required this.on, required this.after, required this.child});

  final bool on;

  /// Milliseconds in the dark first, while the picture changes.
  final int after;
  final Widget child;

  @override
  State<_IntoFocus> createState() => _IntoFocusState();
}

class _IntoFocusState extends State<_IntoFocus>
    with SingleTickerProviderStateMixin {
  static const _length = 1100;
  late final _time = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.after + _length),
    // Animations are off for the whole web app; this one follows the device.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _focus = CurvedAnimation(
    parent: _time,
    curve: Interval(widget.after / (widget.after + _length), 1,
        curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    if (widget.on) _play();
  }

  @override
  void didUpdateWidget(_IntoFocus old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on) _play();
  }

  void _play() {
    if (promoHoldsStill) {
      _time.value = 1;
    } else {
      _time.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _focus,
        child: widget.child,
        builder: (context, words) {
          final blur = 10 * (1 - _focus.value);
          return Opacity(
            opacity: _focus.value,
            // Read out from the start, also before it can be seen.
            alwaysIncludeSemantics: true,
            child: Transform.scale(
              scale: 1 + .07 * (1 - _focus.value),
              child: ImageFiltered(
                enabled: blur > .05,
                imageFilter: ImageFilter.blur(
                    sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal),
                child: words,
              ),
            ),
          );
        },
      );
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
