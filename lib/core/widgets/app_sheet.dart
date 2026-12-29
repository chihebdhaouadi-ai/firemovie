import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../layout/window_size.dart';
import '../motion.dart';
import '../theme/home_look.dart';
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
    );
  }
  final at = menu ? LastClick.position : null;
  // A sheet that draws its own card stays bare.
  final bare = backgroundColor?.a == 0;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor:
        at == null ? const Color(0x73000000) : const Color(0x00000000),
    transitionDuration: calmMotion(HomeLook.hover),
    pageBuilder: (context, _, __) {
      final window = MediaQuery.sizeOf(context);
      final panel = ConstrainedBox(
        key: const ValueKey('app-panel'),
        constraints: BoxConstraints(
          maxWidth: menu
              ? 280
              : math.min(constraints?.maxWidth ?? 480, window.width - 48),
          maxHeight: window.height * .86,
        ),
        child: Material(
          color: bare
              ? const Color(0x00000000)
              : backgroundColor ?? LuxeColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(menu ? 16 : 24),
            side: bare ? BorderSide.none : BorderSide(color: LuxeColors.hair),
          ),
          elevation: bare ? 0 : 12,
          shadowColor: const Color(0x40000000),
          surfaceTintColor: const Color(0x00000000),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.only(top: bare ? 0 : (menu ? 6 : 12)),
            child: builder(context),
          ),
        ),
      );
      return at == null
          ? Center(child: panel)
          : CustomSingleChildLayout(delegate: _AtClick(at), child: panel);
    },
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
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
