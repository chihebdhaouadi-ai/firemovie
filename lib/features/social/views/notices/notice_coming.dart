import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/shimmer_loading.dart';

/// The page before its cards are there: the capsules, the first heading and
/// the grounds of the cards, with grey shapes where the film, the words and
/// the button will be. All of it stands where the real thing will, so nothing
/// moves when that comes.
class NoticesComing extends StatelessWidget {
  const NoticesComing({super.key, required this.parts});

  /// The words on the first capsules above the cards, as many as fit.
  final List<String> parts;

  static Widget _line(double share, {double height = 14}) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: share,
          child: ShimmerBox(height: height, radius: height / 2),
        ),
      );

  /// As large as [text] and its number will be, however large the letters.
  static Widget _capsule(String text) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The real one sets its word in this style alone.
              DefaultTextStyle(
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: Colors.transparent),
                child: Text(text, maxLines: 1),
              ),
              const SizedBox(width: 6),
              Text('1',
                  style: HomeLook.text(13,
                      weight: FontWeight.w600, color: Colors.transparent)),
            ],
          ),
        ),
      );

  static Widget _heading(String text, double size) => Stack(
        children: [
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 5),
              child: ShimmerBox(radius: 10),
            ),
          ),
          Text(text,
              maxLines: 1,
              style: HomeLook.text(size,
                  weight: FontWeight.w600, color: Colors.transparent)),
        ],
      );

  /// As [IosChips] has them.
  Widget _capsules() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              for (final (i, part) in parts.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 34),
                  child: _capsule(part),
                ),
              ],
            ],
          ),
        ),
      );

  Widget _card(int i, {required bool roomy}) {
    final width = roomy ? 62.0 : 54.0;
    const button = ShimmerBox(width: 120, height: 40, radius: 20);
    return Stack(
      key: ValueKey('notice-coming-$i'),
      children: [
        const Positioned.fill(child: _Ground()),
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: roomy ? 20 : 14, vertical: roomy ? 18 : 14),
          child: ShimmerLight(
            child: Row(
              crossAxisAlignment:
                  roomy ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                    width: width, height: width * 1.5, radius: width * .17),
                SizedBox(width: roomy ? 24 : 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: roomy ? 0 : 3),
                      _line(i.isEven ? .82 : .66, height: 15),
                      const SizedBox(height: 10),
                      _line(i.isEven ? .5 : .74, height: 12),
                      if (!roomy) ...[
                        const SizedBox(height: 14),
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: button,
                        ),
                      ],
                    ],
                  ),
                ),
                if (roomy) ...[const SizedBox(width: 20), button],
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roomy = MediaQuery.sizeOf(context).width >= 640;
    return Semantics(
      label: l10n.overviewLoading,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShimmerLight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _capsules(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _heading(l10n.notificationsGroupNew,
                          isGlassPhone(context) ? 19 : 21),
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < 8; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _card(i, roomy: roomy),
              ),
          ],
        ),
      ),
    );
  }
}

class _Ground extends StatelessWidget {
  const _Ground();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: HomeLook.line),
        ),
      );
}

/// A card's first moment on the page. Right after loading it fades in on the
/// ground that stood there for it; otherwise it rises into place.
class NoticeLanding extends StatefulWidget {
  const NoticeLanding({
    super.key,
    required this.index,
    required this.play,
    required this.first,
    required this.lands,
    required this.child,
  });

  final int index;

  /// Read once: false for what was only scrolled to.
  final bool play;

  /// Asked once: whether the card was not on the page before.
  final bool Function() first;

  /// Read once: the page has just loaded.
  final bool lands;
  final Widget child;

  @override
  State<NoticeLanding> createState() => _NoticeLandingState();
}

class _NoticeLandingState extends State<NoticeLanding> {
  late final bool _play;
  late final bool _lands;

  @override
  void initState() {
    super.initState();
    _play = widget.first() && widget.play;
    _lands = _play && widget.lands;
  }

  @override
  Widget build(BuildContext context) {
    if (!_lands || !IosMotion.on(context)) {
      return IosAppear(index: widget.index, play: _play, child: widget.child);
    }
    return Stack(
      children: [
        // Under the card until that covers it.
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration:
                IosMotion.stagger * math.min(widget.index, 7) + IosMotion.enter,
            builder: (context, done, ground) =>
                done < 1 ? ground! : const SizedBox.shrink(),
            child: const _Ground(),
          ),
        ),
        IosAppear(index: widget.index, rise: 0, child: widget.child),
      ],
    );
  }
}
