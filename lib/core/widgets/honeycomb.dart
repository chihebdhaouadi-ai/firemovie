import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Where the cells of a honeycomb stand: points up, every other row half a
/// cell further along, with walls of the same thickness all around.
class CombLayout {
  CombLayout({
    required this.count,
    required this.across,
    required this.width,
    double widest = double.infinity,
    this.wall = 5,
  }) : pitch = math.min(width / (across + .5), widest);

  /// As many cells next to each other as can be read in [width]; more if
  /// there is nothing to read in them ([named]). [text] is how much larger
  /// than usual words are.
  factory CombLayout.fit(
    double width, {
    int count = 12,
    double text = 1,
    bool named = true,
  }) {
    final roomy = width >= 620
        ? 6
        : width >= 390
            ? 4
            : width >= 266 || !named
                ? 3
                : 2;
    final across =
        text <= 1.2 || !named ? roomy : math.max(2, roomy - (roomy / 3).ceil());
    return CombLayout(
      count: count,
      across: across,
      width: width,
      widest: across == 2 ? 150 : 116,
    );
  }

  final int count;
  final int across;
  final double width;

  /// Between the thickest points of two cells.
  final double wall;

  /// From the middle of a cell to the middle of any cell beside it.
  final double pitch;

  static final _root = math.sqrt(3);

  Size get cell => Size(pitch - wall, (pitch - wall) * 2 / _root);

  int get rows => (count / across).ceil();

  double get _step => pitch * _root / 2;

  double get height => _step * (rows - 1) + cell.height;

  /// The free half cell at the end of the first row.
  double get notch => pitch / 2;

  /// The comb is in the middle when it does not need the whole width.
  double get _start => (width - pitch * (across + .5) + wall) / 2;

  Offset topLeft(int index, TextDirection direction) {
    final row = index ~/ across;
    final x = _start + pitch * (index % across + (row.isOdd ? .5 : 0));
    return Offset(
      direction == TextDirection.ltr ? x : width - x - cell.width,
      _step * row,
    );
  }

  Offset center(int index, TextDirection direction) =>
      topLeft(index, direction) + cell.center(Offset.zero);

  @override
  bool operator ==(Object other) =>
      other is CombLayout &&
      other.count == count &&
      other.across == across &&
      other.width == width &&
      other.pitch == pitch &&
      other.wall == wall;

  @override
  int get hashCode => Object.hash(count, across, width, pitch, wall);
}

/// A cell of the comb in [size], its corners round.
Path hexagon(Size size, {double? corner}) {
  final Size(width: w, height: h) = size;
  final radius = corner ?? w * .17;
  // How far along the sides a corner begins.
  final cut = radius / math.sqrt(3);
  final points = [
    Offset(w / 2, 0),
    Offset(w, h / 4),
    Offset(w, h * 3 / 4),
    Offset(w / 2, h),
    Offset(0, h * 3 / 4),
    Offset(0, h / 4),
  ];
  Offset towards(Offset from, Offset to) =>
      from + (to - from) / (to - from).distance * cut;
  final path = Path();
  for (final (i, point) in points.indexed) {
    final before = points[(i + 5) % 6];
    final after = points[(i + 1) % 6];
    final start = towards(point, before);
    final end = towards(point, after);
    i == 0 ? path.moveTo(start.dx, start.dy) : path.lineTo(start.dx, start.dy);
    path.arcToPoint(end, radius: Radius.circular(radius));
  }
  return path..close();
}

/// Takes taps and the mouse in the cell only, not in the corners around it,
/// where the cells of the next row are.
class HexClipper extends CustomClipper<Path> {
  const HexClipper();

  @override
  Path getClip(Size size) => hexagon(size);

  @override
  bool shouldReclip(HexClipper old) => false;
}
