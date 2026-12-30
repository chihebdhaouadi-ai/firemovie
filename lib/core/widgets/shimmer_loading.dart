import 'package:flutter/material.dart';

import '../theme/post_look.dart';
import '../l10n_context.dart';
import '../theme/app_palette.dart';
import 'brand.dart' show BrandMotion;

/// What is on its way, which the shimmer takes the shape of.
enum LoadingShape {
  /// Posts one under another: who, the poster and a few lines.
  posts,

  /// Covers side by side with their names.
  posters,

  /// People, chats or results: a picture and two lines each.
  rows,

  /// A page of its own: a heading, a line and covers.
  page,

  /// Someone's page: the cover, the photo and the name.
  profile,

  /// Messages from both sides.
  chat,

  /// The feelings of a film.
  feelings,

  /// A few lines of text.
  lines,
}

/// Grey shapes of what is coming, with a light that runs over them.
class ShimmerLoading extends StatelessWidget {
  const ShimmerLoading(this.shape, {super.key, this.count});

  final LoadingShape shape;

  /// How many posts, rows of covers, or people; a fitting number when left
  /// out.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Semantics(
      label: context.l10n.overviewLoading,
      child: ExcludeSemantics(
        // Taller than the room there is, it is cut off rather than squeezed.
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          primary: false,
          child: ShimmerLight(
            child: SizedBox(
              width: double.infinity,
              child: switch (shape) {
                LoadingShape.posts => _posts(count ?? 3),
                LoadingShape.posters => _posters(count ?? 2, wide),
                LoadingShape.rows => _rows(count ?? 5),
                LoadingShape.page => _page(wide),
                LoadingShape.profile => _profile(wide),
                LoadingShape.chat => _chat(),
                LoadingShape.feelings => _feelings(wide),
                LoadingShape.lines => _lines(count ?? 3),
              },
            ),
          ),
        ),
      ),
    );
  }

  static Widget _stack(List<Widget> children, {double gap = 0}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) SizedBox(height: gap),
            child,
          ],
        ],
      );

  /// A line of text taking [share] of the width.
  static Widget _line(double share, {double height = 14}) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: share,
          child: ShimmerBox(height: height, radius: height / 2),
        ),
      );

  static Widget _who() => Row(
        children: [
          const ShimmerBox(width: 40, height: 40, radius: 20),
          const SizedBox(width: 12),
          Expanded(child: _line(.34)),
        ],
      );

  static Widget _posts(int count) => _stack(gap: 48, [
        for (var i = 0; i < count; i++)
          _stack(gap: 18, [
            _who(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(
                    width: PostLook.posterWidth,
                    height: PostLook.posterHeight,
                    radius: PostLook.posterRadius),
                const SizedBox(width: PostLook.posterGap),
                Expanded(
                  child: _stack(gap: 12, [
                    const SizedBox(height: 4),
                    _line(.55, height: 17),
                    const SizedBox(height: 4),
                    _line(.95),
                    _line(.88),
                    _line(.6),
                  ]),
                ),
              ],
            ),
            const Row(
              children: [
                ShimmerBox(width: 48, height: 44, radius: 22),
                SizedBox(width: 8),
                ShimmerBox(width: 88, height: 44, radius: 22),
                SizedBox(width: 8),
                ShimmerBox(width: 48, height: 44, radius: 22),
              ],
            ),
          ]),
      ]);

  static Widget _posters(int rows, bool wide) => _stack(gap: 24, [
        for (var i = 0; i < rows; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var k = 0; k < (wide ? 6 : 3); k++) ...[
                if (k > 0) const SizedBox(width: 14),
                Expanded(
                  child: _stack(gap: 10, [
                    const AspectRatio(
                        aspectRatio: 2 / 3, child: ShimmerBox(radius: 12)),
                    _line(k.isEven ? .8 : .6, height: 12),
                  ]),
                ),
              ],
            ],
          ),
      ]);

  static Widget _rows(int count) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: _stack(gap: 20, [
          for (var i = 0; i < count; i++)
            Row(
              children: [
                const SizedBox(width: 8),
                const ShimmerBox(width: 46, height: 46, radius: 23),
                const SizedBox(width: 14),
                Expanded(
                  child: _stack(gap: 9, [
                    _line(i.isEven ? .42 : .56),
                    _line(i.isEven ? .78 : .64, height: 12),
                  ]),
                ),
                const SizedBox(width: 8),
              ],
            ),
        ]),
      );

  static Widget _page(bool wide) => Padding(
        padding: const EdgeInsets.all(20),
        child: _stack(gap: 18, [
          _line(.46, height: 30),
          _line(.7),
          const SizedBox(height: 14),
          _posters(1, wide),
          _line(.9),
          _line(.8),
        ]),
      );

  static Widget _profile(bool wide) => _stack([
        ShimmerBox(height: wide ? 220 : 130, radius: wide ? 18 : 0),
        Padding(
          padding: const EdgeInsets.all(20),
          child: _stack(gap: 16, [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShimmerBox(width: 104, height: 104, radius: 52),
            ),
            _line(.32, height: 24),
            _line(.5),
            const SizedBox(height: 10),
            _posters(1, wide),
          ]),
        ),
      ]);

  static Widget _chat() => Padding(
        padding: const EdgeInsets.fromLTRB(14, 96, 14, 14),
        child: _stack(gap: 12, [
          for (final (mine, width) in const [
            (false, 190.0),
            (false, 250.0),
            (true, 170.0),
            (false, 220.0),
            (true, 240.0),
            (true, 130.0),
          ])
            Align(
              alignment: mine
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: ShimmerBox(width: width, height: 40, radius: 18),
            ),
        ]),
      );

  static Widget _feelings(bool wide) {
    final across = wide ? 3 : 2;
    return _stack(gap: 10, [
      for (var i = 0; i < 12 ~/ across; i++)
        Row(
          children: [
            for (var k = 0; k < across; k++) ...[
              if (k > 0) const SizedBox(width: 10),
              const Expanded(child: ShimmerBox(height: 52, radius: 14)),
            ],
          ],
        ),
    ]);
  }

  static Widget _lines(int count) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: _stack(gap: 12, [
          for (var i = 0; i < count; i++) _line(i == count - 1 ? .55 : .92),
        ]),
      );
}

/// Over a picture or video that is being sent or fetched: only the light,
/// filling the place it is given.
class ShimmerVeil extends StatelessWidget {
  const ShimmerVeil({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.overviewLoading,
        child: const ShimmerLight(
          base: Color(0x24FFFFFF),
          light: Color(0x66FFFFFF),
          child: SizedBox.expand(child: ColoredBox(color: Colors.white)),
        ),
      );
}

/// One grey shape. Without a size it fills its place.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, this.width, this.height, this.radius = 8});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            // The light gives it its colour.
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      );
}

/// Colours the shapes in [child] and runs a light over all of them together.
/// Stands still when the device asks for less motion.
class ShimmerLight extends StatefulWidget {
  const ShimmerLight({super.key, required this.child, this.base, this.light});

  final Widget child;
  final Color? base;
  final Color? light;

  @override
  State<ShimmerLight> createState() => _ShimmerLightState();
}

class _ShimmerLightState extends State<ShimmerLight>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    if (BrandMotion.on) _run.repeat();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base =
        widget.base ?? themed(const Color(0xFF1C1C1A), const Color(0xFFEDEAE3));
    final light = widget.light ??
        themed(const Color(0xFF33332F), const Color(0xFFFAF8F3));
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _run,
        child: widget.child,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: const Alignment(-1, -.25),
            end: const Alignment(1, .25),
            colors: [base, light, base],
            stops: const [.32, .5, .68],
            transform: _Slide(_run.isAnimating ? _run.value * 2 - 1 : -1),
          ).createShader(bounds),
          child: child,
        ),
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.by);

  /// From one width before the shapes (-1) to one after (1).
  final double by;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * by, 0, 0);
}
