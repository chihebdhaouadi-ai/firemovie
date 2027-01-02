import 'package:film_wise_mobile/features/streak/views/popcorn/popcorn_pile.dart';
import 'package:flutter_test/flutter_test.dart';

/// Plays [seconds] as an app does, sixty times a second.
void _play(PopcornPile pile, double seconds) {
  for (var i = 0; i < seconds * 60; i++) {
    pile.advance(1 / 60);
  }
}

/// The highest piece, in heights of the bucket.
double _top(PopcornPile pile) =>
    pile.kernels.fold(0, (top, one) => -one.y > top ? -one.y : top);

bool _within(PopcornPile pile) => pile.kernels
    .every((one) => one.x.abs() < PopcornPile.rim && one.y < 0 && !one.x.isNaN);

void main() {
  for (final small in [false, true]) {
    group(small ? 'a small bucket' : 'a large bucket', () {
      test('holds more every day, and is heaped up on the seventh', () {
        var before = -1.0;
        for (var day = 0; day <= PopcornPile.full; day++) {
          final pile = PopcornPile(small: small)..fill(day);
          expect(
              pile.kernels, hasLength(PopcornPile.pieces(day, small: small)));
          expect(_within(pile), isTrue, reason: 'day $day');
          expect(_top(pile), greaterThan(before), reason: 'day $day');
          before = _top(pile);
          if (day < PopcornPile.full) {
            expect(before, lessThan(1.06), reason: 'day $day');
          }
        }
        expect(before, greaterThan(1.1));
      });

      test('a new day falls in and comes to rest', () {
        final pile = PopcornPile(small: small)..fill(3);
        final more = PopcornPile.pieces(4, small: small) -
            PopcornPile.pieces(3, small: small);
        var landed = 0;
        pile
          ..onLand = (() => landed++)
          ..pour(more);
        expect(pile.resting, isFalse);
        _play(pile, 4);
        expect(landed, more);
        expect(pile.kernels, hasLength(PopcornPile.pieces(4, small: small)));
        expect(_within(pile), isTrue);
        expect(pile.resting, isTrue);
      });
    });
  }

  test('it is the same every time', () {
    final one = PopcornPile()..fill(5);
    final other = PopcornPile()..fill(5);
    for (final (i, kernel) in one.kernels.indexed) {
      expect(kernel.x, other.kernels[i].x);
      expect(kernel.y, other.kernels[i].y);
    }
  });

  test('a hand can lean it and knock it, and nothing is lost', () {
    final pile = PopcornPile()..fill(7);
    for (final pull in [.34, -.34, .34, 0.0]) {
      pile
        ..pull = pull
        ..knock(1.4);
      _play(pile, .7);
      expect(pile.kernels.any((one) => one.out), isFalse);
    }
    _play(pile, 4);
    expect(pile.lean.abs(), lessThan(.01));
    expect(_within(pile), isTrue);
    expect(pile.resting, isTrue);
  });

  test('rocking spills nothing and never rests', () {
    final pile = PopcornPile()
      ..fill(7)
      ..shaky = true;
    _play(pile, 5);
    expect(pile.kernels.any((one) => one.out), isFalse);
    expect(pile.resting, isFalse);
  });

  test('tipped over, it lies on its side and the popcorn runs out', () {
    final pile = PopcornPile()
      ..fill(7)
      ..tip();
    _play(pile, .3);
    expect(pile.lean, lessThan(0), reason: 'it leans back first');
    _play(pile, 5);
    expect(pile.lean, PopcornPile.lying);
    final out = pile.kernels.where((one) => one.out).length;
    expect(out, greaterThan(PopcornPile.pieces(7) ~/ 3));
    // All of it is on the floor.
    expect(pile.kernels.every((one) => one.y < .12), isTrue);
  });

  test('without a floor the popcorn falls out of sight', () {
    final pile = PopcornPile(floor: null)
      ..fill(4)
      ..tip();
    _play(pile, 6);
    expect(pile.kernels.length, lessThan(PopcornPile.pieces(4)));
  });

  test('a bucket found spilled lies there already', () {
    final pile = PopcornPile()..spill(5);
    expect(pile.lean, PopcornPile.lying);
    expect(pile.resting, isTrue);
    expect(pile.kernels.any((one) => one.out), isTrue);
  });
}
