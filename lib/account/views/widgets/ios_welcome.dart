import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/ios_scene.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_shell.dart';

const _ink = Color(0xFFF5F4F1);
const _soft = Color(0xFFB9B6AE);

enum _Scene {
  hello(Color(0xFFA9C9B4)),
  take(Color(0xFFFF5C7C)),
  shelf(Color(0xFF9A86F2)),
  race(Color(0xFFF4C65A)),
  chat(Color(0xFF7DB9F0));

  const _Scene(this.light);

  /// Glows behind the scene.
  final Color light;

  (String, String) words(AppLocalizations l10n) => switch (this) {
        hello => (l10n.guideTitle, l10n.authCreateAccountSubtitle),
        take => (l10n.authPromoTake, l10n.authPromoTakeBody),
        shelf => (l10n.authPromoTop5, l10n.authPromoTop5Body),
        race => (l10n.authPromoChallenge, l10n.authPromoChallengeBody),
        chat => (l10n.authPromoChat, l10n.authPromoChatBody),
      };
}

/// The first thing someone without an account sees on iPhone: what people do
/// here, scene by scene, and the two ways in. Always dark, like a cinema.
///
/// The scenes go on by themselves once, until they are touched.
class IosWelcome extends StatefulWidget {
  const IosWelcome({
    super.key,
    required this.onJoin,
    required this.onSignIn,
    this.onClose,
  });

  final VoidCallback onJoin;
  final VoidCallback onSignIn;

  /// To look around first.
  final VoidCallback? onClose;

  @override
  State<IosWelcome> createState() => _IosWelcomeState();
}

class _IosWelcomeState extends State<IosWelcome> {
  static const _stay = Duration(milliseconds: 5600);

  final _pages = PageController();
  Timer? _next;
  int _at = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Not for people who ask for less motion, nor while it is read aloud.
    if (IosMotion.on(context) &&
        BrandMotion.on &&
        !MediaQuery.accessibleNavigationOf(context)) {
      _next = Timer.periodic(_stay, (timer) {
        if (_at == _Scene.values.length - 1) return timer.cancel();
        _pages.animateToPage(_at + 1,
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic);
      });
    }
  }

  @override
  void dispose() {
    _next?.cancel();
    _pages.dispose();
    super.dispose();
  }

  double get _where => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page ?? _at.toDouble()
      : _at.toDouble();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _pages,
                  builder: (context, _) => _light(_where),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const BrandLogo(height: 23, dark: true),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (widget.onClose case final close?)
                                _Close(onTap: close)
                              else
                                const SizedBox(width: 44),
                              const LanguageMenu(onDark: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Listener(
                        onPointerDown: (_) => _next?.cancel(),
                        child: PageView.builder(
                          controller: _pages,
                          itemCount: _Scene.values.length,
                          onPageChanged: (page) => setState(() => _at = page),
                          itemBuilder: (context, index) => AnimatedBuilder(
                            animation: _pages,
                            builder: (context, _) =>
                                _page(l10n, index, _where - index),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ExcludeSemantics(child: _dots()),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          IosAppear(
                            index: 4,
                            child: _Way(
                              key: const ValueKey('welcome-join'),
                              text: l10n.authCreateAccount,
                              onTap: widget.onJoin,
                              filled: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          IosAppear(
                            index: 5,
                            child: _Way(
                              key: const ValueKey('welcome-sign-in'),
                              text: l10n.authSignIn,
                              onTap: widget.onSignIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The colour behind the scenes, on its way from one to the next.
  Widget _light(double where) {
    final from = _Scene.values[where.floor().clamp(0, 4)].light;
    final to = _Scene.values[where.ceil().clamp(0, 4)].light;
    final light = Color.lerp(from, to, where - where.floorToDouble())!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -.42),
          radius: .95,
          colors: [
            light.withValues(alpha: .26),
            light.withValues(alpha: .07),
            light.withValues(alpha: 0),
          ],
          stops: const [0, .55, 1],
        ),
      ),
    );
  }

  /// [away] is how far the page has gone: the scene lags behind the finger
  /// and the words run ahead of it.
  Widget _page(AppLocalizations l10n, int index, double away) {
    final moves = IosMotion.on(context);
    final off = moves ? away.clamp(-1.0, 1.0) : 0.0;
    final side = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final width = MediaQuery.sizeOf(context).width;
    final scene = _Scene.values[index];
    final (title, body) = scene.words(l10n);
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          Expanded(
            child: Opacity(
              opacity: (1 - off.abs() * 1.2).clamp(0, 1),
              child: Transform.translate(
                offset: Offset(side * off * width * .32, 0),
                child: Transform.scale(
                  scale: 1 - off.abs() * .14,
                  child: Center(child: _drawing(scene, index == _at)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Transform.translate(
            offset: Offset(-side * off * 70, 0),
            child: ConstrainedBox(
              // Very large text on a small phone: the scene gives way, then
              // the words scroll.
              constraints: BoxConstraints(maxHeight: box.maxHeight - 8),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    // The dots stay where they are whatever is said.
                    minHeight: MediaQuery.textScalerOf(context).scale(132),
                    maxWidth: 420,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        IosAppear(
                          index: 2,
                          play: index == 0,
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: HomeLook.text(28,
                                  weight: FontWeight.w600,
                                  color: _ink,
                                  height: 1.16,
                                  tracking: -.03),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        IosAppear(
                          index: 3,
                          play: index == 0,
                          child: Text(
                            body,
                            textAlign: TextAlign.center,
                            style:
                                HomeLook.text(16, color: _soft, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawing(_Scene scene, bool playing) => FittedBox(
        child: SizedBox(
          width: 390,
          height: 340,
          child: Stack(
            alignment: const Alignment(0, .01),
            children: [
              Positioned.fill(
                child: IosScene('ios_welcome_${scene.name}', playing: playing),
              ),
              // The bee itself, over what flies out from behind it.
              if (scene == _Scene.hello)
                const _Arrives(
                  child: BrandLogo(nameless: true, dark: true, height: 118),
                ),
            ],
          ),
        ),
      );

  Widget _dots() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _Scene.values.length; i++)
            AnimatedContainer(
              duration: motionDuration(context, IosMotion.move),
              curve: IosMotion.smooth,
              width: i == _at ? 22 : 7,
              height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 3.5),
              decoration: BoxDecoration(
                color: i == _at ? _ink : const Color(0x4DFFFFFF),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      );
}

/// Springs up from nothing when the page opens.
class _Arrives extends StatelessWidget {
  const _Arrives({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: IosMotion.on(context) ? 0 : 1, end: 1),
        duration: motionDuration(context, const Duration(milliseconds: 900)),
        curve: const SpringCurve(bounce: .35),
        builder: (context, size, child) =>
            Transform.scale(scale: size, child: child),
        child: child,
      );
}

class _Close extends StatelessWidget {
  const _Close({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        key: const ValueKey('auth-leave'),
        onTap: onTap,
        radius: 22,
        label: context.l10n.authClose,
        tooltip: context.l10n.authClose,
        builder: (context, _) => Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0x24FFFFFF),
          ),
          child: const Icon(CupertinoIcons.xmark, size: 18, color: _ink),
        ),
      );
}

class _Way extends StatelessWidget {
  const _Way({
    super.key,
    required this.text,
    required this.onTap,
    this.filled = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        radius: 25,
        builder: (context, _) => Container(
          constraints: const BoxConstraints(minHeight: 50),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: filled ? _ink : const Color(0x24FFFFFF),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: HomeLook.text(16,
                weight: FontWeight.w600,
                color: filled ? const Color(0xFF111110) : _ink),
          ),
        ),
      );
}
