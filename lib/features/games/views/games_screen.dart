import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/motion.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/page_bar.dart';

/// Challenges: the place for games with friends. There are none yet, so it is
/// the board they will be played on, in 3D, and one line saying so.
class GamesScreen extends StatelessWidget implements AddressedPage {
  const GamesScreen({super.key});

  @override
  String? get address => AppAddress.challenges;

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    // Beside the side bar there is nothing to go back to.
    final canPop = Navigator.of(context).canPop() && !wide;
    final ios = isGlassPhone(context);
    if (wide && isGlassLook(context)) {
      return Scaffold(
        backgroundColor: HomeLook.background,
        body: UnderTopBar(
          builder: (context, inset) {
            // The board goes on under the panel and the bar.
            final side = TopBarScope.sideOf(context);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  start: -side,
                  end: 0,
                  top: 0,
                  bottom: 0,
                  child: GameBoard(
                    child: Padding(
                      padding:
                          EdgeInsetsDirectional.only(start: side, top: inset),
                      child: _content(context,
                          wide: wide, ios: ios, canPop: canPop),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: SafeArea(
        bottom: false,
        child: GameBoard(
          child: _content(context, wide: wide, ios: ios, canPop: canPop),
        ),
      ),
    );
  }

  /// Very large text on a small phone scrolls.
  Widget _content(
    BuildContext context, {
    required bool wide,
    required bool ios,
    required bool canPop,
  }) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                  maxWidth: PageWidth.page + 40,
                  minHeight: constraints.maxHeight),
              padding: EdgeInsets.fromLTRB(
                  ios ? 12 : 20, wide ? 24 : (ios ? 6 : 8), 20, 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (canPop) ...[
                        if (ios)
                          GlassButton(
                            key: const ValueKey('games-back'),
                            icon: AppIcons.backFor(context),
                            label: l10n.overviewBack,
                            onTap: () => Navigator.maybePop(context),
                          )
                        else
                          const PageBack(key: ValueKey('games-back')),
                        SizedBox(width: ios ? 14 : 6),
                      ],
                      Expanded(
                        child: ios
                            ? IosTitle(l10n.navChallenges)
                            : CalmPageTitle(l10n.navChallenges),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Column(
                      children: [
                        Text(
                          l10n.gamesSoon,
                          textAlign: TextAlign.center,
                          style: HomeLook.text(
                              wide
                                  ? 52
                                  : ios
                                      ? 32
                                      : 24,
                              weight: FontWeight.w600,
                              color: HomeLook.ink,
                              height: 1.2,
                              tracking: -.03),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.gamesSoonBody,
                          textAlign: TextAlign.center,
                          style: HomeLook.text(17,
                              color: HomeLook.body, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The board itself: soft blocks that breathe and rise under the pointer.
/// Still for those who asked for less motion, and drawn 30 times a second at
/// most, only while it is on screen.
class GameBoard extends StatefulWidget {
  const GameBoard({super.key, required this.child});

  /// On the board; the hand is followed over it too.
  final Widget child;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  static const _shader = 'shaders/arcade.frag';
  static const _frame = Duration(milliseconds: 33);

  late final Ticker _ticker = createTicker(_tick);
  final _now = ValueNotifier<double>(8);
  ui.FragmentShader? _program;
  Duration _drawn = Duration.zero;

  /// Where the hand is, and where the light on its way there is; 0 to 1.
  Offset? _hand;
  Offset _light = const Offset(.5, .5);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final program = await ui.FragmentProgram.fromAsset(_shader);
      if (!mounted) return;
      setState(() => _program = program.fragmentShader());
      if (calmMotion(_frame) != Duration.zero) unawaited(_ticker.start());
    } catch (_) {
      // Without it the page is simply plain.
    }
  }

  void _tick(Duration elapsed) {
    final passed = elapsed - _drawn;
    if (passed < _frame) return;
    _drawn = elapsed;
    final seconds = passed.inMicroseconds / 1e6;
    // Left alone, the light wanders by itself.
    final to = _hand ??
        Offset(.5 + .28 * _wave(_now.value * .35),
            .5 + .2 * _wave(_now.value * .27 + 1));
    _light += (to - _light) * (seconds * 4).clamp(0, 1);
    _now.value += seconds.clamp(0, .1);
  }

  static double _wave(double x) {
    final turn = x / 3.14159265;
    final part = turn - turn.floorToDouble();
    final up = 4 * part * (1 - part);
    return turn.floor().isEven ? up : -up;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _now.dispose();
    _program?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final program = _program;
    if (program == null) return widget.child;
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      void at(Offset position) => _hand = Offset(
          (position.dx / size.width).clamp(0, 1),
          (position.dy / size.height).clamp(0, 1));
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerHover: (event) => at(event.localPosition),
        onPointerDown: (event) => at(event.localPosition),
        onPointerMove: (event) => at(event.localPosition),
        child: MouseRegion(
          onExit: (_) => _hand = null,
          child: RepaintBoundary(
            child: CustomPaint(
              key: const ValueKey('game-board'),
              painter: _BoardPainter(
                program,
                _now,
                () => _light,
                dark: Theme.of(context).brightness == Brightness.dark,
              ),
              child: SizedBox.expand(child: widget.child),
            ),
          ),
        ),
      );
    });
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.shader, this.time, this.light, {required this.dark})
      : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;
  final Offset Function() light;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    var i = 0;
    void put(double value) => shader.setFloat(i++, value);
    void colour(Color c) {
      put(c.r);
      put(c.g);
      put(c.b);
    }

    put(size.width);
    put(size.height);
    put(light().dx);
    put(light().dy);
    put(time.value);
    put(dark ? 1 : 0);
    colour(HomeLook.background);
    colour(dark ? const Color(0xFF34352F) : const Color(0xFFE9E5DB));
    colour(HomeLook.accent);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.dark != dark || old.shader != shader;
}
