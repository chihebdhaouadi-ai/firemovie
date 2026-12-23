import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/widgets/brand.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;

/// A topic's video: its first frame with a large play button and its length,
/// then the video itself with quiet controls that step aside while it plays.
///
/// Nothing plays by itself. Starting one video pauses any other, and so does
/// leaving the page. With the keyboard: Space plays and pauses, the arrows
/// skip five seconds, M mutes and F fills the screen.
class TopicVideo extends StatefulWidget {
  const TopicVideo({
    super.key,
    required this.url,
    this.maxHeight = 520,
    this.onReady,
    this.onFailed,
  });

  /// A server path, a full address or a file just picked.
  final String url;

  /// Tall phone videos stop here and sit in the middle of the frame.
  final double maxHeight;

  /// Told once whether this device can play it.
  final ValueChanged<Duration>? onReady;
  final VoidCallback? onFailed;

  @override
  State<TopicVideo> createState() => _TopicVideoState();
}

class _TopicVideoState extends State<TopicVideo> {
  /// The one playing, if any.
  static VideoPlayerController? _playing;

  VideoPlayerController? _controller;
  bool _failed = false;
  bool _started = false;
  bool _fullScreen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(TopicVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The server signs addresses anew each time; the file is the same.
    if (_file(oldWidget.url) != _file(widget.url)) {
      _drop();
      _failed = false;
      _started = false;
      unawaited(_load());
    }
  }

  static String _file(String url) => url.split('?').first;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another page covers this one, or its tab is hidden.
    final seen = (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    if (!seen && !_fullScreen) unawaited(_controller?.pause());
  }

  @override
  void dispose() {
    _drop();
    super.dispose();
  }

  void _drop() {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;
    if (_playing == controller) _playing = null;
    controller.removeListener(_onlyOne);
    unawaited(controller.dispose());
  }

  void _onlyOne() {
    final controller = _controller;
    if (controller == null || !controller.value.isPlaying) return;
    if (_playing != controller) {
      unawaited(_playing?.pause());
      _playing = controller;
    }
  }

  Future<void> _load() async {
    var address = Uri.parse(widget.url);
    if (!address.hasScheme) {
      address = Uri.parse(absoluteApiUrl(widget.url) ?? widget.url);
    }
    // Some browsers draw no first frame unless asked for a moment in it.
    if (kIsWeb && !address.hasFragment) {
      address = address.replace(fragment: 't=0.1');
    }
    final controller = VideoPlayerController.networkUrl(address);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      controller.addListener(_onlyOne);
      setState(() {});
      widget.onReady?.call(controller.value.duration);
    } catch (_) {
      if (!mounted || _controller != controller) return;
      _drop();
      setState(() => _failed = true);
      widget.onFailed?.call();
    }
  }

  void _start() {
    setState(() => _started = true);
    unawaited(_controller?.play());
  }

  Future<void> _fillScreen() async {
    final controller = _controller;
    if (controller == null) return;
    _fullScreen = true;
    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        pageBuilder: (context, _, __) => _FullScreen(controller: controller),
      ),
    );
    _fullScreen = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    final ratio = ready ? controller.value.aspectRatio : 16 / 9;
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = math.min(width / ratio, widget.maxHeight);
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: calmVideoMotion,
          curve: Curves.easeOut,
          height: height,
          color: Colors.black,
          child: _failed
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.topicVideoFailed,
                          textAlign: TextAlign.center,
                          style: HomeLook.text(15, color: Colors.white)),
                      TextButton(
                        onPressed: () {
                          setState(() => _failed = false);
                          unawaited(_load());
                        },
                        child: Text(l10n.homeSectionErrorRetry,
                            style: HomeLook.text(15,
                                weight: FontWeight.w600, color: Colors.white)),
                      ),
                    ],
                  ),
                )
              : !ready
                  ? const Center(
                      child: BeeLoader(size: 72, dark: true),
                    )
                  : _started
                      ? VideoStage(
                          controller: controller, onFullScreen: _fillScreen)
                      : _Cover(controller: controller, onPlay: _start),
        ),
      );
    });
  }
}

const calmVideoMotion = Duration(milliseconds: 180);

String videoTime(Duration time) {
  final hours = time.inHours;
  final minutes = time.inMinutes % 60;
  final seconds = '${time.inSeconds % 60}'.padLeft(2, '0');
  return hours > 0
      ? '$hours:${'$minutes'.padLeft(2, '0')}:$seconds'
      : '$minutes:$seconds';
}

class _Picture extends StatelessWidget {
  const _Picture({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) => Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      );
}

/// Before playing: the first frame, a play button and how long it is.
class _Cover extends StatefulWidget {
  const _Cover({required this.controller, required this.onPlay});

  final VideoPlayerController controller;
  final VoidCallback onPlay;

  @override
  State<_Cover> createState() => _CoverState();
}

class _CoverState extends State<_Cover> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.chatPlayVideo,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (over) => setState(() => _over = over),
        onShowFocusHighlight: (over) => setState(() => _over = over),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPlay(),
          ),
        },
        child: GestureDetector(
          key: const ValueKey('topic-video-play'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPlay,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Picture(controller: widget.controller),
              const ColoredBox(color: Color(0x29000000)),
              Center(
                child: AnimatedScale(
                  scale: _over ? 1.06 : 1,
                  duration: calmVideoMotion,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: Color(0xF2FFFFFF),
                      shape: BoxShape.circle,
                    ),
                    // The triangle looks centred a little to the right.
                    padding: const EdgeInsets.only(left: 4),
                    child: const Icon(BootstrapIcons.play_fill,
                        size: 36, color: Colors.black),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 12,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xB3000000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    videoTime(widget.controller.value.duration),
                    style: HomeLook.text(13,
                        weight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The playing video. Controls show when the pointer moves, on a tap, and
/// whenever it is paused.
class VideoStage extends StatefulWidget {
  const VideoStage({
    super.key,
    required this.controller,
    required this.onFullScreen,
    this.filled = false,
  });

  final VideoPlayerController controller;

  /// Fills the screen, or leaves it when [filled].
  final VoidCallback onFullScreen;
  final bool filled;

  @override
  State<VideoStage> createState() => _VideoStageState();
}

class _VideoStageState extends State<VideoStage> {
  static const _linger = Duration(milliseconds: 2200);
  static const _skip = Duration(seconds: 5);

  final _focus = FocusNode();
  Timer? _hide;
  bool _shown = true;

  VideoPlayerController get _video => widget.controller;

  @override
  void initState() {
    super.initState();
    _show();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _show() {
    _hide?.cancel();
    if (!_shown) setState(() => _shown = true);
    _hide = Timer(_linger, () {
      if (mounted) setState(() => _shown = false);
    });
  }

  void _toggle() {
    _focus.requestFocus();
    final value = _video.value;
    if (value.isPlaying) {
      unawaited(_video.pause());
    } else {
      if (value.position >= value.duration) {
        unawaited(_video.seekTo(Duration.zero));
      }
      unawaited(_video.play());
    }
    _show();
  }

  void _mute() {
    unawaited(_video.setVolume(_video.value.volume > 0 ? 0 : 1));
    _show();
  }

  void _seek(Duration by) {
    final to = _video.value.position + by;
    unawaited(_video.seekTo(to < Duration.zero ? Duration.zero : to));
    _show();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.space:
        _toggle();
      case LogicalKeyboardKey.arrowLeft:
        _seek(-_skip);
      case LogicalKeyboardKey.arrowRight:
        _seek(_skip);
      case LogicalKeyboardKey.keyM:
        _mute();
      case LogicalKeyboardKey.keyF:
        widget.onFullScreen();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: MouseRegion(
        onHover: (_) => _show(),
        child: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: _video,
          builder: (context, value, _) {
            final visible = _shown || !value.isPlaying;
            return Stack(
              fit: StackFit.expand,
              children: [
                _Picture(controller: _video),
                Semantics(
                  button: true,
                  label: value.isPlaying
                      ? l10n.chatPauseVideo
                      : l10n.chatPlayVideo,
                  child: GestureDetector(
                    key: const ValueKey('topic-video-toggle'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggle,
                  ),
                ),
                if (value.isBuffering && value.isPlaying)
                  const IgnorePointer(
                    child: Center(
                      child: BeeLoader(size: 72, dark: true),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: IgnorePointer(
                    ignoring: !visible,
                    child: AnimatedOpacity(
                      opacity: visible ? 1 : 0,
                      duration: calmVideoMotion,
                      child: _bar(value),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bar(VideoPlayerValue value) {
    final l10n = context.l10n;
    final length = value.duration.inMilliseconds.toDouble();
    final at = value.position.inMilliseconds.toDouble().clamp(0.0, length);
    Widget button(
            String key, IconData icon, String label, VoidCallback onTap) =>
        IconButton(
          key: ValueKey('topic-video-$key'),
          tooltip: label,
          onPressed: onTap,
          icon: Icon(icon, size: 20, color: Colors.white),
        );
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xB3000000)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 28, 8, widget.filled ? 16 : 4),
        // Time runs left to right in every language.
        child: Directionality(
          textDirection: TextDirection.ltr,
          // The seek bar would take all the height there is.
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                button(
                  'button',
                  value.isPlaying
                      ? BootstrapIcons.pause_fill
                      : BootstrapIcons.play_fill,
                  value.isPlaying ? l10n.chatPauseVideo : l10n.chatPlayVideo,
                  _toggle,
                ),
                Text(
                  '${videoTime(value.position)} / ${videoTime(value.duration)}',
                  style: HomeLook.text(13,
                      weight: FontWeight.w500, color: Colors.white),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 4,
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: Colors.white,
                      overlayColor: Colors.white24,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 14),
                    ),
                    child: ExcludeFocus(
                      child: Slider(
                        key: const ValueKey('topic-video-seek'),
                        max: length <= 0 ? 1 : length,
                        value: length <= 0 ? 0 : at,
                        semanticFormatterCallback: (value) =>
                            videoTime(Duration(milliseconds: value.round())),
                        onChanged: (value) {
                          unawaited(_video
                              .seekTo(Duration(milliseconds: value.round())));
                          _show();
                        },
                      ),
                    ),
                  ),
                ),
                button(
                  'mute',
                  value.volume > 0
                      ? BootstrapIcons.volume_up_fill
                      : BootstrapIcons.volume_mute_fill,
                  value.volume > 0
                      ? l10n.topicVideoMute
                      : l10n.topicVideoUnmute,
                  _mute,
                ),
                button(
                  'full',
                  widget.filled
                      ? BootstrapIcons.fullscreen_exit
                      : BootstrapIcons.arrows_fullscreen,
                  widget.filled ? l10n.topicVideoExitFull : l10n.chatFullScreen,
                  widget.onFullScreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The same video over the whole window; it carries on where it was.
class _FullScreen extends StatelessWidget {
  const _FullScreen({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    void leave() => Navigator.of(context).pop();
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): leave},
      child: Material(
        color: Colors.black,
        child: SafeArea(
          child: VideoStage(
              controller: controller, onFullScreen: leave, filled: true),
        ),
      ),
    );
  }
}
