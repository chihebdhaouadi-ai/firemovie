import 'package:film_wise_mobile/core/web_phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds the iPhone 16 safe area inside the web frame', () {
    const data = MediaQueryData(size: Size(393, 852));
    final result = withWebPhoneFrameInsets(data, isWeb: true);
    expect(result.padding, iPhone16SafeArea);
    expect(result.viewPadding, iPhone16SafeArea);
  });

  test('leaves other sizes and native platforms alone', () {
    const browser = MediaQueryData(size: Size(1280, 800));
    expect(
        withWebPhoneFrameInsets(browser, isWeb: true).padding, EdgeInsets.zero);

    const native = MediaQueryData(size: Size(393, 852));
    expect(
        withWebPhoneFrameInsets(native, isWeb: false).padding, EdgeInsets.zero);
  });
}
