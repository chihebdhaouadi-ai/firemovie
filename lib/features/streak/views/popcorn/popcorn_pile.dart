import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// One piece of popcorn.
class Kernel {
  Kernel(
    this.x,
    this.y, {
    required this.shape,
    required this.tone,
    required this.size,
    this.turn = 0,
  })  : wasX = x,
        wasY = y;

  double x, y;

  /// Where it was a step ago; the way from there is its speed.
  double wasX, wasY;

  /// How far it has rolled, in radians.
  double turn;

  /// Which of the drawn shapes it has, and how buttery it is.
  final int shape;
  final int tone;

  /// 1 for the usual one.
  final double size;

  /// It touched something on its way down.
  bool landed = false;

  /// It is not in the bucket any more.
  bool out = false;

  /// How far in front of the bucket it comes to lie, from 0 to 1: a floor has
  /// depth, the glass has none.
  double get depth => shape % 97 / 96;

  Kernel copy() =>
      Kernel(x, y, shape: shape, tone: tone, size: size, turn: turn)
        ..landed = true;
}

/// The popcorn in a bucket and how it moves: pieces fall, pile up, slide when
/// the bucket leans and run out when it tips over.
///
/// Lengths are in heights of the bucket, so one pile fits every size. The
/// bucket stands with the middle of its foot at 0,0; up is negative.
class PopcornPile extends ChangeNotifier {
  PopcornPile({
    this.small = false,
    this.floor = 0,
    int seed = 5,
  }) : _random = math.Random(seed);

  /// Fewer and larger pieces, for a bucket as small as an icon.
  final bool small;

  /// Where popcorn that fell out comes to lie. Null for nowhere: then it falls
  /// on, out of sight.
  final double? floor;

  /// Half as wide as the bucket is at its rim and at its foot.
  static const rim = .46, foot = .29;

  /// How thick it is.
  static const wall = .032;

  /// Full on the seventh day.
  static const full = 7;

  static const _pieces = [0, 8, 17, 27, 37, 48, 60, 82];
  static const _smallPieces = [0, 3, 5, 8, 11, 13, 15, 22];

  /// How many pieces there are on day [level].
  static int pieces(int level, {bool small = false}) =>
      (small ? _smallPieces : _pieces)[level.clamp(0, full)];

  /// Half the room one piece takes. It is drawn larger, so they overlap.
  double get radius => small ? .098 : .051;

  final math.Random _random;
  final List<Kernel> kernels = [];

  /// On their way, one after the other.
  final List<Kernel> _coming = [];
  double _nextIn = 0;

  /// How far the bucket leans to the right, in radians, over that edge of its
  /// foot.
  double lean = 0;
  double _leanSpeed = 0;

  /// Where a hand wants it to lean.
  double pull = 0;

  /// It rocks: the popcorn is about to spill.
  bool shaky = false;

  /// It gives way under what lands in it: 0 at rest.
  double squash = 0;
  double _squashSpeed = 0;

  bool _tipping = false;
  double _wait = 0;
  double _time = 0;
  double _left = 0;
  int _still = 0;

  /// Called for each piece that lands.
  VoidCallback? onLand;

  /// How high the popcorn is heaped over the rim of a full bucket.
  static const _heap = .34;

  /// How much lower than the bucket's foot the front of the floor is.
  static const _deep = .11;

  /// Lying on its side.
  static final lying = math.pi / 2 - math.atan(rim - foot);

  bool get tipped => _tipping;

  /// The stage follows a bucket that falls, so that all of it stays in sight
  /// and what runs out of it too.
  double get drift => _tipping ? -.98 * (lean / lying).clamp(0.0, 1.0) : 0;

  /// Nothing moves any more.
  bool get resting =>
      _coming.isEmpty && _still > 24 && !shaky && (!_tipping || lean >= lying);

  static const _step = 1 / 120;
  static const _gravity = 15.0 * _step * _step;
  static const _fastest = .046;

  /// What a piece keeps of its speed.
  double _free = .993;

  /// Fills it at once, as after [level] days, with everything lying still.
  void fill(int level) {
    _coming.clear();
    kernels
      ..clear()
      ..addAll(_settled(level, small).map((kernel) => kernel.copy()));
    lean = _leanSpeed = squash = _squashSpeed = 0;
    _tipping = false;
    _still = 99;
    notifyListeners();
  }

  /// Drops [count] more in, from [height] over its foot.
  void pour(int count, {double height = 1.9, double wait = 0}) {
    for (var i = 0; i < count; i++) {
      _coming.add(_piece((_random.nextDouble() - .5) * .22, -height));
    }
    _nextIn = math.max(_nextIn, wait);
    _still = 0;
  }

  /// A knock from below: everything jumps, the top most of all.
  void knock([double force = 1]) {
    for (final kernel in kernels) {
      if (kernel.out) continue;
      final up = .006 + .016 * (-kernel.y).clamp(0.0, 1.2);
      kernel.wasY = kernel.y + up * force * (.6 + .8 * _random.nextDouble());
      kernel.wasX = kernel.x - (_random.nextDouble() - .5) * .016 * force;
    }
    _squashSpeed += 1.7 * force;
    _still = 0;
  }

  /// Lets go of its balance: it leans back for a moment, then falls over.
  void tip() {
    if (_tipping) return;
    _tipping = true;
    shaky = false;
    _wait = .42;
    _still = 0;
  }

  /// Everything as it is once it has fallen and come to rest.
  void spill(int level) {
    fill(level);
    tip();
    for (var i = 0; i < 700 && !resting; i++) {
      _advance();
    }
    _still = 99;
    notifyListeners();
  }

  /// Wakes it up after something changed from outside.
  void stir() => _still = 0;

  /// Moves everything on by [seconds].
  void advance(double seconds) {
    // After a long pause it goes on where it was.
    _left += math.min(seconds, .05);
    while (_left >= _step) {
      _left -= _step;
      _advance();
    }
    notifyListeners();
  }

  Kernel _piece(double x, double y) => Kernel(
        x,
        y,
        shape: _random.nextInt(1 << 16),
        tone: _random.nextInt(1 << 16),
        size: .9 + _random.nextDouble() * .24,
        turn: _random.nextDouble() * math.pi * 2,
      );

  double _cos = 1, _sin = 0;

  void _advance() {
    _time += _step;
    if (_coming.isNotEmpty) {
      _nextIn -= _step;
      if (_nextIn <= 0) {
        // Fast enough to be out of the way of the next one.
        kernels.add(_coming.removeAt(0)..wasY -= .026);
        _nextIn = small ? .07 : .038;
      }
    }
    _balance();
    _cos = math.cos(lean);
    _sin = math.sin(lean);
    final heaped = !_tipping || lean <= .2;
    for (final kernel in kernels) {
      // Popcorn in a heap rubs against its neighbours.
      final free =
          kernel.landed && !kernel.out && kernel.y < -1 ? _free * .95 : _free;
      final x = ((kernel.x - kernel.wasX) * free).clamp(-_fastest, _fastest);
      final y = ((kernel.y - kernel.wasY) * free + _gravity)
          .clamp(-_fastest, _fastest);
      kernel
        ..wasX = kernel.x
        ..wasY = kernel.y
        ..x += x
        ..y += y;
      if (heaped && !kernel.out) _heapUp(kernel);
    }
    for (var i = 0; i < 6; i++) {
      _apart();
      for (final kernel in kernels) {
        kernel.out ? _holdOut(kernel) : _holdIn(kernel);
      }
    }
    var fastest = 0.0;
    for (final kernel in kernels) {
      final x = kernel.x - kernel.wasX, y = kernel.y - kernel.wasY;
      final speed = x.abs() + y.abs();
      if (speed < .0003) {
        // What nearly lies still does.
        kernel
          ..wasX = kernel.x
          ..wasY = kernel.y;
      }
      kernel.turn += x * 7;
      fastest = math.max(fastest, speed);
    }
    // Out of sight.
    kernels.removeWhere((kernel) =>
        kernel.out && (kernel.y > 40 || kernel.x > 5 || kernel.x < -5));
    final calm = fastest < .0009 &&
        _leanSpeed.abs() < .01 &&
        squash.abs() < .002 &&
        _squashSpeed.abs() < .02;
    _still = calm ? _still + 1 : 0;
  }

  /// How the bucket itself moves.
  void _balance() {
    if (_tipping && _wait <= 0) {
      if (lean < lying || _leanSpeed < 0) {
        // Slowly at first, like anything that loses its balance.
        _leanSpeed += (1.9 + 17 * math.max(0, math.sin(lean))) * _step;
        lean += _leanSpeed * _step;
        if (lean >= lying) {
          lean = lying;
          _leanSpeed = _leanSpeed > 1 ? -_leanSpeed * .24 : 0;
        }
      }
    } else {
      final goal = _tipping
          ? -.07
          : shaky
              ? .1 * math.sin(_time * 2.7) * (.72 + .28 * math.sin(_time * .9))
              : pull;
      _wait -= _step;
      _leanSpeed += ((goal - lean) * 170 - _leanSpeed * 15) * _step;
      lean += _leanSpeed * _step;
    }
    _squashSpeed += (-squash * 420 - _squashSpeed * 19) * _step;
    squash += _squashSpeed * _step;
  }

  void _land(Kernel kernel) {
    if (kernel.landed) return;
    kernel.landed = true;
    _squashSpeed += small ? .5 : .22;
    onLand?.call();
  }

  /// No two in the same place.
  void _apart() {
    final count = kernels.length;
    for (var i = 0; i < count; i++) {
      final a = kernels[i];
      for (var j = i + 1; j < count; j++) {
        final b = kernels[j];
        // Popcorn on the floor lies behind and in front of other popcorn.
        if (a.out && b.out && (a.depth - b.depth).abs() > .4) continue;
        final reach = radius * (a.size + b.size);
        final x = b.x - a.x;
        if (x > reach || x < -reach) continue;
        final y = b.y - a.y;
        if (y > reach || y < -reach) continue;
        final square = x * x + y * y;
        if (square >= reach * reach || square == 0) continue;
        final distance = math.sqrt(square);
        final push = (reach - distance) / distance * .48;
        a
          ..x -= x * push
          ..y -= y * push;
        b
          ..x += x * push
          ..y += y * push;
        _land(a);
        _land(b);
      }
    }
  }

  /// The edge of the foot it stands on while it leans.
  double get _edge => lean >= 0 ? foot : -foot;

  double _inX(double x, double y) => _edge + (x - _edge) * _cos + y * _sin;
  double _inY(double x, double y) => -(x - _edge) * _sin + y * _cos;

  void _place(Kernel kernel, double x, double y) {
    kernel
      ..x = _edge + (x - _edge) * _cos - y * _sin
      ..y = (x - _edge) * _sin + y * _cos;
  }

  /// Keeps a piece inside the bucket, as long as it stands.
  void _holdIn(Kernel kernel) {
    final half = radius * kernel.size;
    var x = _inX(kernel.x, kernel.y);
    var y = _inY(kernel.x, kernel.y);
    final open = _tipping && lean > .2;
    if (open && y < -1 - half * .4) {
      kernel.out = true;
      return;
    }
    // Its foot is round, and deepest in the middle.
    final across = (x / foot).clamp(-1.0, 1.0);
    final bottom = -wall + .02 * (1 - across * across) - half;
    if (y > bottom) {
      y = bottom;
      _land(kernel);
    }
    if (y > -1) {
      final side = foot + (rim - foot) * -y - wall - half;
      _place(kernel, x.clamp(-side, side), y);
      return;
    }
    _place(kernel, x, y);
  }

  /// Over the rim nothing leaves the bucket while nothing tips it: what jumps
  /// comes down again, and what is heaped up is drawn to the middle until it is
  /// round as a dome.
  void _heapUp(Kernel kernel) {
    final x = _inX(kernel.x, kernel.y), y = _inY(kernel.x, kernel.y);
    if (y > -1) return;
    final half = radius * kernel.size;
    final up = (-1 - y) / _heap;
    if (up < 1) {
      final side = (rim - wall - half * .5) * math.sqrt(1 - up * up);
      final over = x.abs() - side;
      if (over > 0) _place(kernel, x - math.min(over, .0012) * x.sign, y);
      return;
    }
    final side = rim - wall - half;
    if (x.abs() <= side) return;
    _place(kernel, side * x.sign, y);
    kernel.wasX = kernel.x;
  }

  /// What fell out lies on the floor, beside the bucket.
  void _holdOut(Kernel kernel) {
    final half = radius * kernel.size;
    final x = _inX(kernel.x, kernel.y);
    final y = _inY(kernel.x, kernel.y);
    if (y > -1 && y < 0) {
      final deep = foot + (rim - foot) * -y + half - x.abs();
      if (deep > 0) {
        if (y + 1 < deep) {
          // Back through the mouth.
          kernel.out = false;
          return;
        }
        _place(kernel, x + deep * (x < 0 ? -1 : 1), y);
      }
    }
    final floor = this.floor;
    if (floor == null) return;
    final lowest = floor - half + _deep * kernel.depth;
    if (kernel.y > lowest) {
      kernel.y = lowest;
      // It rolls a little, then stays.
      kernel.wasX += (kernel.x - kernel.wasX) * .012;
    }
  }

  static final _known = <(int, bool), List<Kernel>>{};

  /// How they lie after [level] days: once found, always the same.
  static List<Kernel> _settled(int level, bool small) =>
      _known.putIfAbsent((level.clamp(0, full), small), () {
        final pile = PopcornPile(small: small, seed: 11);
        final count = pieces(level, small: small);
        final apart = pile.radius * 2.04;
        var y = -wall - pile.radius;
        while (pile.kernels.length < count) {
          final side = math.max(pile.radius, foot + (rim - foot) * -y - wall);
          final row = math.max(1, (side * 2 / apart).floor());
          for (var i = 0; i < row && pile.kernels.length < count; i++) {
            final shake = (pile._random.nextDouble() - .5) * .01;
            pile.kernels.add(
                pile._piece((i - (row - 1) / 2) * apart + shake, y + shake));
          }
          y -= apart;
        }
        // They sink into place as in honey, so none is thrown out.
        pile._free = .9;
        for (var i = 0; i < 420 && !pile.resting; i++) {
          pile._advance();
        }
        final found = pile.kernels;
        pile.dispose();
        return found;
      });
}
