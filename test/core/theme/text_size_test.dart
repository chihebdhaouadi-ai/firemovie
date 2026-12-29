import 'package:film_wise_mobile/core/theme/text_size.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const none = TextScaler.noScaling;

  test('a tenth smaller beside the side bar, never under 12', () {
    final wide = WideTextScaler.forWidth(1440, none);
    expect(wide.scale(20), 18);
    expect(wide.scale(15), 13.5);
    expect(wide.scale(13), 12);
    expect(wide.scale(12), 12);
    // What is smaller than that already stays as it is.
    expect(wide.scale(10), 10);
  });

  test('Explore is 9 % larger than the pages around it', () {
    final wide = WideTextScaler.forWidth(1440, none);
    final explore = LargerTextScaler(wide);
    for (final size in [12.0, 13.0, 15.0, 24.0]) {
      expect(explore.scale(size), closeTo(wide.scale(size) * 1.09, .001));
    }
    expect(explore, LargerTextScaler(WideTextScaler.forWidth(1200, none)));
  });

  test('phones keep their sizes', () {
    expect(WideTextScaler.forWidth(390, none), none);
  });

  test("the person's own text size still counts", () {
    final large = WideTextScaler.forWidth(1440, const TextScaler.linear(2));
    expect(large.scale(20), 36);
    expect(large, WideTextScaler.forWidth(1200, const TextScaler.linear(2)));
  });
}
