import 'package:flutter/material.dart';

import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';

/// What a post lies on: a card in the glass look, the page itself on Android.
/// It lights up under the mouse, and a click anywhere on it opens the post;
/// its buttons keep their own.
class PostGround extends StatefulWidget {
  const PostGround({
    super.key,
    required this.onTap,
    required this.child,
    this.flush = false,
  });

  final VoidCallback onTap;
  final Widget child;

  /// The page around it has its sides already.
  final bool flush;

  /// Between the ground and the lines over and under it, without cards.
  static const above = 8.0;

  /// How far a ground reaches past the words, on each side, on phones and
  /// without cards.
  static const reach = 16.0;

  /// The same on this window: cards stand on the column's own edges where
  /// there is a mouse and room.
  static double reachOf(BuildContext context) =>
      isGlassLook(context) && WindowSizeClass.of(context).hasSideNav
          ? 0
          : reach;

  /// Between two cards.
  static double gapOf(BuildContext context) => reachOf(context) == 0 ? 16 : 12;

  @override
  State<PostGround> createState() => _PostGroundState();
}

class _PostGroundState extends State<PostGround> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Screen readers have the words and the replies for this.
          excludeFromSemantics: true,
          onTap: widget.onTap,
          child: isGlassLook(context) ? _card(context) : _open(),
        ),
      );

  /// A rounded card, so posts part without lines between them.
  Widget _card(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    return Padding(
      // As far out as the page's other rounded grounds.
      padding: EdgeInsets.symmetric(
          horizontal: wide || widget.flush ? 0 : PostGround.reach),
      child: AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        decoration: BoxDecoration(
          color: _hovered ? HomeLook.cardHover : HomeLook.card,
          borderRadius: BorderRadius.circular(wide ? 28 : 24),
          border: Border.all(color: HomeLook.line),
        ),
        padding: EdgeInsets.symmetric(horizontal: wide ? 26 : 15),
        child: widget.child,
      ),
    );
  }

  Widget _open() => Stack(
        children: [
          // A little inside the lines above and below it.
          Positioned.fill(
            top: PostGround.above,
            bottom: PostGround.above,
            child: AnimatedContainer(
              duration: calmMotion(HomeLook.hover),
              decoration: BoxDecoration(
                color: _hovered
                    ? HomeLook.hovered
                    : HomeLook.hovered.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PostGround.reach),
            child: widget.child,
          ),
        ],
      );
}
