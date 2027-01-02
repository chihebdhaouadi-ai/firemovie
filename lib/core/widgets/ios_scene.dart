import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'brand.dart';

/// A drawing from `tool/lottie/make_ios_scenes.py`. It plays its first part
/// once; what follows the marker `loop` then goes round. Without that marker
/// it plays to its end and stays there.
///
/// It stands still, finished, for people who ask their device for less motion.
class IosScene extends StatefulWidget {
  const IosScene(
    this.name, {
    super.key,
    this.playing = true,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  /// The file in `assets/lottie/`, without its ending.
  final String name;

  /// Starts over each time this turns true.
  final bool playing;
  final double? width, height;
  final BoxFit fit;

  @override
  State<IosScene> createState() => _IosSceneState();
}

class _IosSceneState extends State<IosScene>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this);
  LottieComposition? _drawing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final drawing =
        await AssetLottie('assets/lottie/${widget.name}.json').load();
    if (!mounted) return;
    setState(() => _drawing = drawing);
    _time.duration = drawing.duration;
    if (widget.playing) _play();
  }

  /// Where the part that goes round starts, from 0 to 1.
  double? get _loop {
    final drawing = _drawing!;
    final marker = drawing.markers.where((m) => m.name == 'loop').firstOrNull;
    return marker == null ? null : marker.startFrame / drawing.endFrame;
  }

  Future<void> _play() async {
    final loop = _loop;
    if (!BrandMotion.on) {
      _time.value = loop ?? 1;
      return;
    }
    try {
      _time.value = 0;
      await _time.animateTo(loop ?? 1).orCancel;
      if (loop != null && mounted) {
        await _time
            .repeat(min: loop, max: 1, period: _time.duration! * (1 - loop))
            .orCancel;
      }
    } on TickerCanceled {
      // Another scene took over.
    }
  }

  @override
  void didUpdateWidget(IosScene old) {
    super.didUpdateWidget(old);
    if (_drawing == null || widget.playing == old.playing) return;
    if (widget.playing) {
      _play();
    } else {
      _time.stop();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: _drawing == null
              ? null
              : RepaintBoundary(
                  child: Lottie(
                    composition: _drawing,
                    controller: _time,
                    fit: widget.fit,
                  ),
                ),
        ),
      );
}
