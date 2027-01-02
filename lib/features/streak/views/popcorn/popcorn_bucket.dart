import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../core/motion.dart';
import 'popcorn_painter.dart';
import 'popcorn_pile.dart';

/// How a bucket stands.
enum BucketMood {
  calm,

  /// It rocks: nothing was done yet, and the day is nearly over.
  shaky,

  /// It lies on its side, with the popcorn all over the floor.
  spilled,
}

/// A popcorn bucket as full as after [level] days, standing in the middle of
/// the bottom of its box.
///
/// It answers what changes: a higher [level] drops the new popcorn in, and a
/// bucket that becomes [BucketMood.spilled] tips over. With [playful] it also
/// answers the hand: a tap makes the popcorn jump, a pull leans the bucket.
class PopcornBucket extends StatefulWidget {
  const PopcornBucket({
    super.key,
    required this.level,
    required this.height,
    required this.size,
    this.mood = BucketMood.calm,
    this.from,
    this.waiting = false,
    this.playful = false,
    this.small = false,
    this.grounded = true,
    this.faint = false,
    this.bottomless = false,
    this.margin = 0,
    this.delay = Duration.zero,
    this.onLanded,
  });

  /// 0 for empty, 7 for full.
  final int level;

  /// Of the bucket itself, from its foot to its rim.
  final double height;

  /// The box it stands in. Popcorn may fly out of it.
  final Size size;
  final BucketMood mood;

  /// What it holds at first when it is to fill up, or spill, as soon as it is
  /// shown.
  final int? from;

  /// Today's piece hovers over it.
  final bool waiting;
  final bool playful;

  /// As small as an icon: fewer and larger pieces, plainer lines.
  final bool small;
  final bool grounded;

  /// A day that is still to come.
  final bool faint;

  /// Nothing is under it: popcorn that falls out keeps falling.
  final bool bottomless;

  /// From the bottom of the box to the bucket's foot.
  final double margin;

  /// Before anything happens, from the moment it is first shown.
  final Duration delay;

  /// The new popcorn is in.
  final VoidCallback? onLanded;

  @override
  State<PopcornBucket> createState() => PopcornBucketState();
}

class PopcornBucketState extends State<PopcornBucket>
    with TickerProviderStateMixin {
  late final _pile =
      PopcornPile(small: widget.small, floor: widget.bottomless ? null : 0);
  late final Ticker _ticker = createTicker(_tick);
  late final _hover = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  Duration _before = Duration.zero;
  Timer? _later;
  bool _ready = false;
  int _due = 0;

  bool get _moves => motionEnabled(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _pile.onLand = _landed;
    final from = widget.from;
    if (from == null || !_moves) {
      _show(widget.level);
    } else {
      _pile.fill(from);
      _later = Timer(widget.delay, () {
        if (mounted) _change(from);
      });
    }
    _hovering();
  }

  @override
  void didUpdateWidget(PopcornBucket old) {
    super.didUpdateWidget(old);
    if (old.level != widget.level || old.mood != widget.mood) {
      _later?.cancel();
      _moves ? _change(old.level, old.mood) : _show(widget.level);
    }
    if (old.waiting != widget.waiting) _hovering();
  }

  /// At once, as it is in the end.
  void _show(int level) {
    _due = 0;
    if (widget.mood == BucketMood.spilled) {
      _pile.spill(widget.from ?? level);
    } else {
      _pile.fill(level);
      if (widget.mood == BucketMood.shaky && _moves) _rock();
    }
  }

  /// Rocks for a while, then stands still for as long: nobody looks at it all
  /// evening, and a battery would notice.
  void _rock() {
    _pile.shaky = true;
    _wake();
    _later = Timer(const Duration(milliseconds: 4600), () {
      _pile.shaky = false;
      _later = Timer(const Duration(milliseconds: 4200), () {
        if (mounted) _rock();
      });
    });
  }

  /// From what it was to what it is.
  void _change(int level, [BucketMood mood = BucketMood.calm]) {
    if (widget.mood == BucketMood.spilled) {
      _pile.tip();
      HapticFeedback.heavyImpact();
      return _wake();
    }
    // Stood up again, and whatever was on the floor swept away.
    if (mood == BucketMood.spilled || widget.level < level) {
      _pile.fill(math.min(level, widget.level - 1).clamp(0, 7));
      level = math.min(level, widget.level - 1).clamp(0, 7);
      if (mood == BucketMood.spilled) _pile.fill(level = 0);
    }
    _pile
      ..shaky = false
      ..pull = 0;
    if (widget.mood == BucketMood.shaky) _rock();
    final more = PopcornPile.pieces(widget.level, small: widget.small) -
        PopcornPile.pieces(level, small: widget.small);
    if (more > 0) {
      _due = more;
      _pile.pour(more);
    }
    _wake();
  }

  /// One more handful into a bucket that is full already.
  void topUp([int count = 6]) {
    if (!_moves) return;
    _due = count;
    _pile.pour(count);
    _wake();
  }

  void _landed() {
    if (_due == 0) return;
    if (_due-- % 3 == 0) HapticFeedback.lightImpact();
    if (_due == 0) widget.onLanded?.call();
  }

  void _hovering() {
    if (widget.waiting && _moves) {
      _hover.repeat(reverse: true);
    } else {
      _hover.stop();
    }
  }

  void _wake() {
    _pile.stir();
    if (!_ticker.isActive) {
      _before = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final seconds = (now - _before).inMicroseconds / 1e6;
    _before = now;
    _pile.advance(seconds);
    if (_pile.resting && _pile.pull == 0) _ticker.stop();
  }

  @override
  void dispose() {
    _later?.cancel();
    _ticker.dispose();
    _hover.dispose();
    _pile.dispose();
    super.dispose();
  }

  /// A tap from below.
  void knock([double force = 1]) {
    if (!_moves || _pile.tipped) return;
    HapticFeedback.lightImpact();
    _pile.knock(force);
    _wake();
  }

  void _pull(DragUpdateDetails drag) {
    if (!_moves || _pile.tipped) return;
    _pile.pull =
        (_pile.pull + drag.delta.dx / widget.height * .7).clamp(-.34, .34);
    _wake();
  }

  void _letGo() {
    _pile.pull = 0;
    _pile.stir();
  }

  @override
  Widget build(BuildContext context) {
    // It moves by itself: the page around it is not drawn again.
    final paint = RepaintBoundary(
        child: CustomPaint(
      size: widget.size,
      painter: PopcornPainter(
        pile: _pile,
        height: widget.height,
        foot: Offset(widget.size.width / 2, widget.size.height - widget.margin),
        dark: Theme.of(context).brightness == Brightness.dark,
        waiting: widget.waiting ? _hover : null,
        grounded: widget.grounded,
        faint: widget.faint,
      ),
    ));
    if (!widget.playful) return paint;
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: knock,
        onHorizontalDragUpdate: _pull,
        onHorizontalDragEnd: (_) => _letGo(),
        onHorizontalDragCancel: _letGo,
        child: paint,
      ),
    );
  }
}
