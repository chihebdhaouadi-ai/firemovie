import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../layout/window_size.dart';

/// Sets text a tenth smaller in windows with the side navigation, where it is
/// read beside a lot of other things. Phones keep the sizes as written.
///
/// Every size keeps its place in the scale of docs/brand.md, but nothing goes
/// under [least]. The person's own text size still applies on top.
class WideTextScaler extends TextScaler {
  const WideTextScaler(this.own);

  /// The device's scaler.
  final TextScaler own;

  static const factor = .9;
  static const least = 12.0;

  /// The scaler for a window [width] wide.
  static TextScaler forWidth(double width, TextScaler own) =>
      WindowSizeClass.forWidth(width).hasSideNav ? WideTextScaler(own) : own;

  @override
  double scale(double fontSize) =>
      own.scale(math.max(fontSize * factor, math.min(fontSize, least)));

  @override
  // The interface still asks for it.
  // ignore: deprecated_member_use
  double get textScaleFactor => own.textScaleFactor * factor;

  @override
  bool operator ==(Object other) => other is WideTextScaler && other.own == own;

  @override
  int get hashCode => Object.hash(WideTextScaler, own);
}

/// Sets the iPhone app's text a little smaller: IBM Plex Sans is drawn wider
/// and taller than the system's font, so the same size reads larger beside
/// iOS's own words. Small text stays as it is, and the person's own text size
/// still applies on top.
class IosTextScaler extends TextScaler {
  const IosTextScaler(this.own);

  final TextScaler own;

  static const factor = .94;
  static const least = 12.0;

  @override
  double scale(double fontSize) =>
      own.scale(math.max(fontSize * factor, math.min(fontSize, least)));

  @override
  // The interface still asks for it.
  // ignore: deprecated_member_use
  double get textScaleFactor => own.textScaleFactor * factor;

  @override
  bool operator ==(Object other) => other is IosTextScaler && other.own == own;

  @override
  int get hashCode => Object.hash(IosTextScaler, own);
}

/// The person's own scaler, without what the page adds to it.
TextScaler asWritten(TextScaler scaler) => switch (scaler) {
      LargerTextScaler(:final page) => asWritten(page),
      WideTextScaler(:final own) => own,
      _ => scaler,
    };

/// Sets the text of Explore a little larger than on the other wide pages: it
/// is the one people read the longest.
class LargerTextScaler extends TextScaler {
  const LargerTextScaler(this.page);

  /// The scaler of the pages around it.
  final TextScaler page;

  static const factor = 1.09;

  @override
  double scale(double fontSize) => page.scale(fontSize) * factor;

  @override
  // The interface still asks for it.
  // ignore: deprecated_member_use
  double get textScaleFactor => page.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is LargerTextScaler && other.page == page;

  @override
  int get hashCode => Object.hash(LargerTextScaler, page);
}

/// How wide [text] is drawn on one line here.
double widthOf(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
