import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'browser_width.dart'
    if (dart.library.js_interop) 'browser_width_web.dart';
import 'text_input_scale.dart';

/// The page as it was designed: this much room across.
const _designWidth = 2133.0;

/// The least room down it is worth filling on very wide screens.
const _designHeight = 1017.0;

/// Below this a window keeps its real size: tablets and windows beside others.
const _realSizeTo = 1000.0;

/// From this on it is scaled in full.
const _scaledFrom = 1280.0;

/// How large to draw the page so that it looks the same on every computer: a
/// smaller screen shows the same page smaller, not less of it.
///
/// [window] is the page's own size and [browserWidth] the browser window's,
/// which does not change when the person zooms. So zooming in still makes
/// everything larger.
double pageScale({
  required Size window,
  required double browserWidth,
  required double devicePixelRatio,
}) {
  if (window.width <= _realSizeTo || window.isEmpty) return 1;
  final across = math.max(window.width, browserWidth);
  var scale = across / _designWidth;
  if (scale > 1) {
    scale = math.min(scale, math.max(1, window.height / _designHeight));
  } else {
    // Small text needs pixels: ordinary screens stop at .9, sharp ones can go
    // further.
    final zoom = across / window.width;
    final density = devicePixelRatio / zoom;
    scale = math.max(scale, (.9 / density).clamp(.68, .9));
  }
  final part =
      ((window.width - _realSizeTo) / (_scaledFrom - _realSizeTo)).clamp(0, 1);
  return 1 + (scale - 1) * part;
}

/// The scale of [view] now. Only computers are scaled: fingers need the real
/// size.
double _scaleOf(FlutterView view) {
  final touch = defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
  if (!kIsWeb || touch) return 1;
  final window = view.physicalSize / view.devicePixelRatio;
  return pageScale(
    window: window,
    browserWidth: browserWidth() ?? window.width,
    devicePixelRatio: view.devicePixelRatio,
  );
}

/// Draws the whole app at [pageScale]. Everything in the app, pointers too,
/// sees the scaled window as the real one.
class PageScaleBinding extends WidgetsFlutterBinding {
  /// The browser's own text input is told where fields really are.
  @override
  BinaryMessenger createBinaryMessenger() =>
      PageScaleMessenger(super.createBinaryMessenger(), () {
        final view = platformDispatcher.implicitView;
        return view == null ? 1 : _scaleOf(view);
      });

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final real = super.createViewConfigurationFor(renderView);
    final scale = _scaleOf(renderView.flutterView);
    if (scale == 1) return real;
    return ViewConfiguration(
      physicalConstraints: real.physicalConstraints,
      logicalConstraints: real.logicalConstraints / scale,
      devicePixelRatio: real.devicePixelRatio * scale,
    );
  }

  @override
  void handlePointerEvent(PointerEvent event) {
    final view = platformDispatcher.view(id: event.viewId);
    final scale = view == null ? 1.0 : _scaleOf(view);
    super.handlePointerEvent(scale == 1
        ? event
        : event.copyWith(
            position: event.position / scale,
            delta: event.delta / scale,
          ));
  }
}

/// Tells the app the size of the scaled window. Goes round the whole app.
class PageScaleQuery extends StatelessWidget {
  const PageScaleQuery({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final real = MediaQuery.of(context);
    final scale = _scaleOf(View.of(context));
    if (scale == 1) return MediaQuery(data: real, child: child);
    return MediaQuery(
      data: real.copyWith(
        size: real.size / scale,
        devicePixelRatio: real.devicePixelRatio * scale,
        padding: real.padding / scale,
        viewPadding: real.viewPadding / scale,
        viewInsets: real.viewInsets / scale,
      ),
      child: child,
    );
  }
}
