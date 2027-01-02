import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/motion.dart';

/// Rings what is in it each time [count] goes up: it swings from its top, as a
/// bell does, and comes to rest.
class BellSwing extends StatefulWidget {
  const BellSwing({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<BellSwing> createState() => _BellSwingState();
}

class _BellSwingState extends State<BellSwing>
    with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100), value: 1);

  @override
  void didUpdateWidget(BellSwing old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count && motionEnabled(context)) {
      _ring.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _ring,
        builder: (context, child) {
          final t = _ring.value;
          return Transform.rotate(
            angle: .34 * math.sin(t * math.pi * 6) * math.pow(1 - t, 1.6),
            alignment: const Alignment(0, -.9),
            child: child,
          );
        },
        child: widget.child,
      );
}
