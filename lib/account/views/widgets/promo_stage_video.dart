import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/widgets/bee_face.dart';
import 'promo_stage.dart' show PromoPlayer, PromoScene, promoHoldsStill;

/// The promo's picture in the phone and desktop apps: a silent recording of the
/// 3D page that loops. A still of the first scene stands in while it loads,
/// where video is not supported, and when it fails.
class PromoStage extends StatefulWidget {
  const PromoStage({
    super.key,
    required this.player,
    required this.eyes,
    this.wordsHeight = 0,
  });

  final PromoPlayer player;

  /// Only the live picture on the web can follow these.
  final BeeEyes eyes;

  /// Kept free at the bottom of the picture for the words drawn over it.
  final double wordsHeight;

  @override
  State<PromoStage> createState() => _PromoStageState();
}

class _PromoStageState extends State<PromoStage> {
  VideoPlayerController? _video;
  int _picks = 0;

  /// While a jump is on its way the old position says nothing.
  bool _seeking = false;

  @override
  void initState() {
    super.initState();
    _picks = widget.player.picks;
    widget.player.addListener(_sync);
    unawaited(_load());
  }

  @override
  void dispose() {
    widget.player.removeListener(_sync);
    unawaited(_video?.dispose());
    super.dispose();
  }

  Future<void> _load() async {
    final video = VideoPlayerController.asset(
      'assets/promo/login_promo.mp4',
      // Whatever the person is listening to goes on.
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await video.initialize();
      await video.setLooping(true);
      await video.setVolume(0);
    } on Object catch (error) {
      // Also an Error on platforms without a video player.
      debugPrint('The sign-in promo stays a picture: $error');
      unawaited(video.dispose().catchError((Object _) {}));
      return;
    }
    if (!mounted) return unawaited(video.dispose());
    video.addListener(_follow);
    setState(() => _video = video);
    if (promoHoldsStill || !widget.player.playing || widget.player.picks > 0) {
      await _show(widget.player.scene);
    }
    if (mounted && widget.player.playing) await video.play();
  }

  Duration get _sceneLength =>
      _video!.value.duration ~/ PromoScene.values.length;

  /// Tells which scene is on.
  void _follow() {
    final value = _video!.value;
    if (_seeking || !value.isPlaying || value.duration == Duration.zero) return;
    final index = value.position.inMilliseconds ~/ _sceneLength.inMilliseconds;
    widget.player.reached(
        PromoScene.values[index.clamp(0, PromoScene.values.length - 1)]);
  }

  /// Jumps to a scene: to its start while playing, else to where everything in
  /// it has arrived.
  Future<void> _show(PromoScene scene) async {
    _seeking = true;
    final start = _sceneLength * scene.index;
    await _video
        ?.seekTo(widget.player.playing ? start : start + _sceneLength * .7);
    _seeking = false;
  }

  void _sync() {
    final video = _video;
    if (video == null) return;
    final player = widget.player;
    if (player.picks != _picks) {
      _picks = player.picks;
      unawaited(_show(player.scene));
    }
    if (player.playing != video.value.isPlaying) {
      unawaited(player.playing ? video.play() : video.pause());
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    const aspect = 1200 / 656;
    return Padding(
      padding: EdgeInsets.only(bottom: widget.wordsHeight),
      child: LayoutBuilder(
        builder: (context, box) {
          // As tall as the space, its empty sides cut off or faded into black.
          final width = box.maxHeight * aspect;
          return ClipRect(
            child: OverflowBox(
              maxWidth: width,
              minWidth: width,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/promo/login_promo.jpg',
                      fit: BoxFit.cover, excludeFromSemantics: true),
                  if (video != null) VideoPlayer(video),
                  if (width < box.maxWidth)
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black,
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black,
                          ],
                          stops: [0, .12, .88, 1],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
