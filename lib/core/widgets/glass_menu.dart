import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../ios_motion.dart';
import '../layout/window_size.dart';
import '../motion.dart';
import '../theme/home_look.dart';
import '../theme/ios_icons.dart';
import 'app_sheet.dart';
import 'ios_glass.dart';

/// One thing a menu offers.
class MenuChoice<T> {
  const MenuChoice(
    this.value,
    this.icon,
    this.label, {
    this.key,
    this.harm = false,
  });

  final T value;
  final IconData icon;
  final String label;
  final Key? key;

  /// Cannot be taken back: red, and apart from the others.
  final bool harm;
}

/// What can be done with something on the page, as the system shows it: on
/// phones [held] comes forward from where it stands while the page behind it
/// goes out of focus, and the choices stand beside it; without [held] they come
/// out of the button that was pressed. Wide windows get a small menu at the
/// mouse.
///
/// [atEnd] puts them at the end of [held], for a button that stands there.
Future<T?> showGlassMenu<T>(
  BuildContext context, {
  required List<MenuChoice<T>> choices,
  Widget? held,
  bool atEnd = false,
}) {
  if (WindowSizeClass.of(context).hasSideNav) {
    return showAppSheet<T>(
      context: context,
      menu: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: _Choices<T>(
          choices: choices,
          onChosen: (value) => Navigator.of(context).pop(value),
        ),
      ),
    );
  }
  final box = context.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(context, rootNavigator: true);
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  return navigator.push<T>(_MenuRoute<T>(
    choices: choices,
    held: held,
    atEnd: atEnd || held == null,
    from: box.localToGlobal(Offset.zero, ancestor: overlay) & box.size,
    label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    moves: motionEnabled(context),
  ));
}

class _MenuRoute<T> extends PopupRoute<T> {
  _MenuRoute({
    required this.choices,
    required this.held,
    required this.atEnd,
    required this.from,
    required this.label,
    required this.themes,
    required this.moves,
  });

  final List<MenuChoice<T>> choices;
  final Widget? held;
  final bool atEnd;
  final Rect from;
  final String label;
  final CapturedThemes themes;
  final bool moves;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => label;

  @override
  Duration get transitionDuration =>
      moves ? const Duration(milliseconds: 460) : Duration.zero;

  @override
  Duration get reverseTransitionDuration =>
      moves ? const Duration(milliseconds: 220) : Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final shown = CurvedAnimation(
      parent: animation,
      curve: IosMotion.spring,
      reverseCurve: Curves.easeInCubic,
    );
    final soft = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, .6, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final held = this.held;
    return themes.wrap(AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = shown.value;
        final seen = soft.value.clamp(0.0, 1.0);
        return Stack(
          children: [
            // Only what is out of focus: a tap on it goes through to the
            // barrier, which closes the menu.
            Positioned.fill(
              child: IgnorePointer(
                child: held == null
                    ? const SizedBox.shrink()
                    : BackdropFilter(
                        filter: ImageFilter.blur(
                            sigmaX: 16 * seen, sigmaY: 16 * seen),
                        child: ColoredBox(
                            color: Color.fromRGBO(
                                0, 0, 0, (dark ? .3 : .16) * seen)),
                      ),
              ),
            ),
            CustomMultiChildLayout(
              delegate: _Beside(
                from: from,
                safe: MediaQuery.paddingOf(context),
                t: t,
                atRight: atEnd != rtl,
                held: held != null,
              ),
              children: [
                if (held != null)
                  LayoutId(
                    id: _Part.held,
                    child: IgnorePointer(
                      child: Transform.scale(
                        scale: 1 + .015 * t,
                        child: _Held(shown: seen, child: held),
                      ),
                    ),
                  ),
                LayoutId(
                  id: _Part.menu,
                  child: Opacity(
                    opacity: seen,
                    child: Transform.scale(
                      scale: lerpDouble(.5, 1, t),
                      alignment:
                          atEnd != rtl ? Alignment.topRight : Alignment.topLeft,
                      child: GlassSurface(
                        radius: 22,
                        dense: true,
                        child: Material(
                          type: MaterialType.transparency,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: _Choices<T>(
                              choices: choices,
                              onChosen: (value) =>
                                  Navigator.of(context).pop(value),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ));
  }
}

/// What was held, on a card of its own.
class _Held extends StatelessWidget {
  const _Held({required this.shown, required this.child});

  final double shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: HomeLook.line),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, .36 * shown),
              blurRadius: 40,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: child,
            ),
          ),
        ),
      );
}

enum _Part { held, menu }

/// The held thing where it was, or as far up as the menu under it needs; the
/// menu under it, or by the button.
class _Beside extends MultiChildLayoutDelegate {
  _Beside({
    required this.from,
    required this.safe,
    required this.t,
    required this.atRight,
    required this.held,
  });

  final Rect from;
  final EdgeInsets safe;
  final double t;

  /// On the right edge of what it belongs to.
  final bool atRight;
  final bool held;

  static const _edge = 12.0;
  static const _gap = 10.0;

  @override
  void performLayout(Size size) {
    final top = safe.top + _edge;
    final bottom = size.height - safe.bottom - _edge;
    final menu = layoutChild(
      _Part.menu,
      BoxConstraints(maxWidth: math.min(270, size.width - 2 * _edge)),
    );
    final left = (atRight ? from.right - menu.width : from.left)
        .clamp(_edge, math.max(_edge, size.width - menu.width - _edge))
        .toDouble();
    if (!held) {
      // By the button, its corner on the button's.
      final below = from.bottom + 6;
      positionChild(
        _Part.menu,
        Offset(
          left,
          below + menu.height > bottom
              ? math.max(top, from.top - 6 - menu.height)
              : below,
        ),
      );
      return;
    }
    final card = layoutChild(
      _Part.held,
      BoxConstraints(
        minWidth: from.width,
        maxWidth: from.width,
        maxHeight: math.max(60, bottom - top - menu.height - _gap),
      ),
    );
    final lowest = bottom - menu.height - _gap - card.height;
    final to = from.top.clamp(top, math.max(top, lowest)).toDouble();
    final at = lerpDouble(from.top, to, t)!;
    positionChild(_Part.held, Offset(from.left, at));
    positionChild(_Part.menu, Offset(left, at + card.height + _gap));
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.t != t ||
      old.from != from ||
      old.safe != safe ||
      old.atRight != atRight;
}

/// The choices themselves, the same in every menu.
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.choices, required this.onChosen});

  final List<MenuChoice<T>> choices;
  final ValueChanged<T> onChosen;

  @override
  Widget build(BuildContext context) => IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, choice) in choices.indexed) ...[
              if (choice.harm && index > 0)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  child: Divider(height: 1, thickness: 1, color: HomeLook.line),
                ),
              _row(choice),
            ],
          ],
        ),
      );

  Widget _row(MenuChoice<T> choice) {
    final color = choice.harm ? HomeLook.danger : HomeLook.ink;
    return CalmTap(
      key: choice.key,
      onTap: () {
        HapticFeedback.selectionClick();
        onChosen(choice.value);
      },
      radius: 14,
      sinks: false,
      builder: (context, hovered) => Container(
        constraints: const BoxConstraints(minHeight: 46, minWidth: 200),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 18, 8),
        decoration: BoxDecoration(
          color: hovered ? HomeLook.fill : HomeLook.fill.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Icon(platformIcon(context, choice.icon),
                  size: 20, color: color),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(choice.label,
                  style: HomeLook.text(16, color: color, height: 1.25)),
            ),
          ],
        ),
      ),
    );
  }
}
