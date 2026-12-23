import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'motion.dart';
import 'theme/home_look.dart';

/// Scrolls the page shown by [navigator] for the keys people use in a
/// browser: Page Up and Down, Space, Home, End and (on the web) the arrows. Flutter only
/// does this once something inside the list has the focus. True when the key
/// was used.
bool scrollPageByKey(KeyEvent event, NavigatorState navigator) {
  if (event is KeyUpEvent) return false;
  final keyboard = HardwareKeyboard.instance;
  if (keyboard.isControlPressed ||
      keyboard.isMetaPressed ||
      keyboard.isAltPressed) {
    return false;
  }
  final key = event.logicalKey;
  final shift = keyboard.isShiftPressed;
  final paging =
      key == LogicalKeyboardKey.pageDown || key == LogicalKeyboardKey.pageUp;

  // Only a browser scrolls with the arrows; elsewhere they move the focus.
  final arrow =
      key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.arrowUp;
  if (arrow && !kIsWeb) return false;

  final focus = FocusManager.instance.primaryFocus;
  final field = _textField(focus?.context);
  if (field != null) {
    // Page keys mean nothing in a one-line field, such as search.
    if (!paging || field.maxLines != 1) return false;
  } else if (!paging && focus is! FocusScopeNode && focus != null) {
    // A button takes Space, and arrows move between or inside controls.
    if (key != LogicalKeyboardKey.home && key != LogicalKeyboardKey.end) {
      return false;
    }
  }

  // A menu or dialog open on the page keeps the keys.
  Route<dynamic>? top;
  navigator.popUntil((route) {
    top = route;
    return true;
  });
  final page = top;
  if (page is! PageRoute) return false;

  final position = _mainScroll(page.subtreeContext);
  if (position == null) return false;
  final screen = position.viewportDimension * .85;
  final target = switch (key) {
    LogicalKeyboardKey.pageDown => position.pixels + screen,
    LogicalKeyboardKey.pageUp => position.pixels - screen,
    LogicalKeyboardKey.space => position.pixels + (shift ? -screen : screen),
    LogicalKeyboardKey.arrowDown => position.pixels + 80,
    LogicalKeyboardKey.arrowUp => position.pixels - 80,
    LogicalKeyboardKey.home => position.minScrollExtent,
    LogicalKeyboardKey.end => position.maxScrollExtent,
    _ => null,
  };
  if (target == null) return false;
  final to = target.clamp(position.minScrollExtent, position.maxScrollExtent);
  final time = calmMotion(HomeLook.hover);
  // A held key moves at once, so it does not lag behind.
  if (event is KeyRepeatEvent || time == Duration.zero) {
    position.jumpTo(to);
  } else {
    position.animateTo(to, duration: time, curve: Curves.easeOut);
  }
  return true;
}

EditableText? _textField(BuildContext? context) {
  if (context == null) return null;
  final widget = context.widget;
  return widget is EditableText
      ? widget
      : context.findAncestorWidgetOfExactType<EditableText>();
}

/// The largest vertical scroll area showing under [context].
ScrollPosition? _mainScroll(BuildContext? context) {
  ScrollPosition? best;
  var bestArea = 0.0;
  void visit(Element element) {
    final widget = element.widget;
    if (widget is Offstage && widget.offstage) return;
    if (element is StatefulElement && element.state is ScrollableState) {
      final state = element.state as ScrollableState;
      final size = element.size;
      if (axisDirectionToAxis(state.axisDirection) == Axis.vertical &&
          state.position.hasContentDimensions &&
          state.position.maxScrollExtent > state.position.minScrollExtent &&
          size != null &&
          size.width * size.height > bestArea) {
        best = state.position;
        bestArea = size.width * size.height;
        return;
      }
    }
    element.visitChildren(visit);
  }

  context?.visitChildElements(visit);
  return best;
}
