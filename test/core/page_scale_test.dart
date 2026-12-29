import 'package:film_wise_mobile/core/page_scale/page_scale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double at(double w, double h, {double? browser, double dpr = 1}) => pageScale(
      window: Size(w, h), browserWidth: browser ?? w, devicePixelRatio: dpr);

  test('the same room across on both computers it was made for', () {
    // A Mac zoomed out to 90%, and a 1920 x 1080 screen.
    expect(at(2133, 1339, browser: 1920, dpr: 1.8), 1);
    expect(at(1917, 915), closeTo(.9, .001));
    expect(1917 / at(1917, 915), closeTo(2133, 4));
    // The Mac without its zoom.
    expect(at(1920, 1205, dpr: 2), closeTo(.9, .001));
  });

  test('larger screens show it larger', () {
    expect(at(2560, 1300), closeTo(1.2, .001));
    expect(at(3840, 2000), closeTo(1.8, .001));
    // Very wide ones only as far as the height goes.
    expect(at(3440, 1300), closeTo(1.278, .001));
  });

  test('small screens stay readable', () {
    expect(at(1366, 650), .9);
    expect(at(1536, 730, dpr: 1.25), closeTo(.72, .001));
    expect(at(1440, 790, dpr: 2), .68);
  });

  test('zooming in still enlarges it', () {
    // 1920 wide at 125% and 150%.
    expect(at(1536, 732, browser: 1920, dpr: 1.25), closeTo(.9, .001));
    expect(at(1280, 610, browser: 1920, dpr: 1.5), closeTo(.9, .001));
  });

  test('tablets and narrow windows keep their size, with no jump', () {
    expect(at(390, 844, dpr: 3), 1);
    expect(at(1000, 700), 1);
    var last = 0.0;
    for (var w = 900.0; w < 2600; w += 5) {
      final room = w / at(w, 1000, dpr: 2);
      expect(room, greaterThanOrEqualTo(last - .5), reason: '$w');
      last = room;
    }
  });
}
