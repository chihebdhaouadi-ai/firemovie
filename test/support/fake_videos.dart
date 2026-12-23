import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Stands in for the device's video player: every video is 65 seconds long
/// and wide, unless [broken].
class FakeVideos extends VideoPlayerPlatform {
  static FakeVideos install() {
    final before = VideoPlayerPlatform.instance;
    final fake = FakeVideos();
    VideoPlayerPlatform.instance = fake;
    addTearDown(() => VideoPlayerPlatform.instance = before);
    return fake;
  }

  bool broken = false;
  Size size = const Size(1920, 1080);

  /// What was asked, such as `play 0`.
  final calls = <String>[];
  final opened = <String?>[];
  final _events = <int, StreamController<VideoEvent>>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = _events.length;
    opened.add(options.dataSource.uri);
    final events = StreamController<VideoEvent>();
    _events[id] = events;
    if (broken) {
      events.addError(PlatformException(code: 'error', message: 'cannot play'));
    } else {
      events.add(VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 65),
        size: size,
      ));
    }
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async => calls.add('dispose $playerId');

  @override
  Future<void> play(int playerId) async => calls.add('play $playerId');

  @override
  Future<void> pause(int playerId) async => calls.add('pause $playerId');

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async =>
      calls.add('volume $playerId $volume');

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async =>
      calls.add('seek $playerId ${position.inSeconds}');

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}
