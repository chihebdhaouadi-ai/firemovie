import 'package:flutter/widgets.dart';

/// Logical size of an iPhone 16 screen. `web/index.html` draws the web build
/// inside a phone frame of exactly this size on wide screens.
const Size iPhone16ScreenSize = Size(393, 852);

/// iPhone 16 safe-area insets in portrait (status bar with the Dynamic Island
/// on top, home indicator at the bottom).
const EdgeInsets iPhone16SafeArea = EdgeInsets.only(top: 59, bottom: 34);

/// Whether a web view of [size] is the iPhone 16 frame from `web/index.html`.
///
/// The browser reports no safe-area insets to Flutter, so inside the frame the
/// app would draw under the fake Dynamic Island and home indicator.
bool isInWebPhoneFrame({required bool isWeb, required Size size}) =>
    isWeb &&
    (size.width - iPhone16ScreenSize.width).abs() < 1 &&
    (size.height - iPhone16ScreenSize.height).abs() < 1;

/// Adds the iPhone 16 safe area to [data] when the app runs inside the web
/// phone frame; returns [data] unchanged everywhere else.
MediaQueryData withWebPhoneFrameInsets(MediaQueryData data,
    {required bool isWeb}) {
  if (!isInWebPhoneFrame(isWeb: isWeb, size: data.size)) return data;
  return data.copyWith(
    padding: iPhone16SafeArea,
    viewPadding: iPhone16SafeArea,
  );
}
