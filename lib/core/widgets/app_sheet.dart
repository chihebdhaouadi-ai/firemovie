import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../ios_motion.dart';
import '../layout/window_size.dart';
import '../motion.dart';
import '../theme/home_look.dart';
import 'ios_glass.dart';
import 'luxe_palette.dart';

/// Choices and small tasks over a page. Phones get a bottom sheet, as with
/// [showModalBottomSheet]; wide windows a panel in the middle, or with
/// [menu] a small one right where the person clicked, since the bottom edge
/// of a big window is far from everything.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  ShapeBorder? shape,
  BoxConstraints? constraints,
  bool isScrollControlled = false,
  bool? showDragHandle,
  bool useSafeArea = false,
  bool menu = false,
}) {
  if (!WindowSizeClass.of(context).hasSideNav) {
    return showModalBottomSheet<T>(
      context: context,
      builder: builder,
      backgroundColor: backgroundColor,
      shape: shape,
      constraints: constraints,
      isScrollControlled: isScrollControlled,
      showDragHandle: showDragHandle,
      useSafeArea: useSafeArea,
      sheetAnimationStyle: iosSheetMotion(context),
    );
  }
  final at = menu ? LastClick.position : null;
  // A sheet that draws its own card stays bare.
  final bare = backgroundColor?.a == 0;
  final glass = isGlassLook(context);
  final corner = glass ? (menu ? 20.0 : 30.0) : (menu ? 16.0 : 24.0);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: at == null
        ? Color(glass ? 0x8C000000 : 0x73000000)
        : const Color(0x00000000),
    transitionDuration:
        calmMotion(glass ? const Duration(milliseconds: 340) : HomeLook.hover),
    pageBuilder: (context, _, __) {
      final window = MediaQuery.sizeOf(context);
      final panel = ConstrainedBox(
        key: const ValueKey('app-panel'),
        constraints: BoxConstraints(
          maxWidth: menu
              ? (glass ? 300 : 280)
              : math.min(constraints?.maxWidth ?? 480, window.width - 48),
          maxHeight: window.height * .86,
        ),
        child: Material(
          color: bare
              ? const Color(0x00000000)
              // One ground for all of them, a step over the page.
              : glass
                  ? (menu ? HomeLook.raised : HomeLook.sheet)
                  : backgroundColor ?? LuxeColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(corner),
            side: bare
                ? BorderSide.none
                : BorderSide(color: glass ? HomeLook.line : LuxeColors.hair),
          ),
          elevation: bare ? 0 : (glass ? 24 : 12),
          shadowColor: Color(glass ? 0x80000000 : 0x40000000),
          surfaceTintColor: const Color(0x00000000),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.only(top: bare ? 0 : (menu ? 6 : 12)),
            child: OnSheet(child: Builder(builder: builder)),
          ),
        ),
      );
      return at == null
          ? Center(child: panel)
          : CustomSingleChildLayout(delegate: _AtClick(at), child: panel);
    },
    transitionBuilder: (context, animation, _, child) {
      final shown = FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: glass
              ? const Interval(0, .6, curve: Curves.easeOut)
              : Curves.easeOut,
        ),
        child: child,
      );
      if (!glass) return shown;
      // It grows a little into place: a menu out of the click it answers.
      final window = MediaQuery.sizeOf(context);
      return ScaleTransition(
        alignment: at == null
            ? Alignment.center
            : Alignment(
                at.dx / window.width * 2 - 1, at.dy / window.height * 2 - 1),
        scale: Tween<double>(begin: at == null ? .95 : .86, end: 1).animate(
          CurvedAnimation(
            parent: animation,
            curve: IosMotion.spring,
            reverseCurve: Curves.easeInCubic,
          ),
        ),
        child: shown,
      );
    },
  );
}

/// Marks what is on a sheet or a panel over a page, whose ground is lighter
/// than the page's: groups in it are drawn on their own fill.
class OnSheet extends InheritedWidget {
  const OnSheet({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnSheet>() != null;

  @override
  bool updateShouldNotify(OnSheet old) => false;
}

/// Puts a menu by the click, kept inside the window.
class _AtClick extends SingleChildLayoutDelegate {
  const _AtClick(this.click);

  final Offset click;
  static const _edge = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    // Opens towards the middle of the window, below the pointer when it fits.
    final left = click.dx > size.width / 2 ? click.dx - child.width : click.dx;
    final below = click.dy + 10;
    final top = below + child.height > size.height - _edge
        ? click.dy - child.height - 10
        : below;
    return Offset(
      left.clamp(_edge, math.max(_edge, size.width - child.width - _edge)),
      top.clamp(_edge, math.max(_edge, size.height - child.height - _edge)),
    );
  }

  @override
  bool shouldRelayout(_AtClick oldDelegate) => click != oldDelegate.click;
}

/// Where the last click or tap was, for menus that open beside it.
abstract final class LastClick {
  static Offset? _position;
  static DateTime _time = DateTime(0);
  static bool _listening = false;

  /// Starts listening; called once when the app starts.
  static void listen() {
    if (_listening) return;
    _listening = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute((event) {
      if (event is! PointerDownEvent) return;
      _position = event.position;
      _time = DateTime.now();
    });
  }

  /// Null when the menu was opened another way, from the keyboard.
  static Offset? get position =>
      DateTime.now().difference(_time) < const Duration(seconds: 1)
          ? _position
          : null;
}
