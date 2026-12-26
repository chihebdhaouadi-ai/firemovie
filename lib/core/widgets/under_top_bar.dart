import 'package:flutter/widgets.dart';

/// Tells the pages of the shell how tall the see-through bar above them is.
class TopBarScope extends InheritedWidget {
  const TopBarScope({super.key, required this.height, required super.child});

  final double height;

  /// 0 where a page has no such bar, as on pages over the whole window.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TopBarScope>()?.height ?? 0;

  @override
  bool updateShouldNotify(TopBarScope old) => old.height != height;
}

/// Lets a scrolling page run on under the shell's top bar, which blurs what
/// passes. The shell places pages below the bar; this one reaches up behind
/// it and starts its content [builder]'s `inset` lower.
class UnderTopBar extends StatelessWidget {
  const UnderTopBar({super.key, required this.builder});

  final Widget Function(BuildContext context, double inset) builder;

  @override
  Widget build(BuildContext context) {
    final inset = TopBarScope.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(top: -inset, child: builder(context, inset)),
      ],
    );
  }
}
