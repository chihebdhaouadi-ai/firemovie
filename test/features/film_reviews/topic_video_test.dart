import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/topic_video.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_videos.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _pump(WidgetTester tester, List<Widget> videos) async {
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(width: 640, child: Column(children: videos)),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late FakeVideos videos;
  setUp(() => videos = FakeVideos.install());

  test('time reads like a clock', () {
    expect(videoTime(const Duration(seconds: 5)), '0:05');
    expect(videoTime(const Duration(minutes: 61, seconds: 9)), '1:01:09');
  });

  testWidgets('waits with its length, then plays with controls',
      (tester) async {
    await _pump(tester, const [TopicVideo(url: '/media/a.mp4')]);
    // Files from our own server get its address.
    expect(videos.opened.single, startsWith('http'));
    expect(videos.opened.single, endsWith('/media/a.mp4'));
    expect(find.text('1:05'), findsOneWidget);
    expect(videos.calls.where((call) => call.startsWith('play')), isEmpty);
    expect(tester.getSize(find.byType(TopicVideo)), const Size(640, 360));

    await tester.tap(_key('topic-video-play'));
    await tester.pump();
    expect(videos.calls, contains('play 0'));
    // Along the bottom edge.
    expect(tester.getCenter(_key('topic-video-seek')).dy, greaterThan(320));

    await tester.tap(_key('topic-video-mute'));
    await tester.pump();
    expect(videos.calls.last, 'volume 0 0.0');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(videos.calls.last, 'pause 0');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('starting one pauses the other', (tester) async {
    await _pump(tester, const [
      TopicVideo(url: 'https://x.test/a.mp4'),
      TopicVideo(url: 'https://x.test/b.mp4'),
    ]);
    await tester.tap(_key('topic-video-play').first);
    await tester.pump();
    await tester.ensureVisible(_key('topic-video-play'));
    await tester.pump();
    await tester.tap(_key('topic-video-play'));
    await tester.pump();
    expect(videos.calls, containsAllInOrder(['play 0', 'pause 0', 'play 1']));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('another page on top pauses it; full screen does not',
      (tester) async {
    await _pump(tester, const [TopicVideo(url: 'https://x.test/a.mp4')]);
    await tester.tap(_key('topic-video-play'));
    await tester.pump();
    videos.calls.clear();
    await tester.tap(_key('topic-video-full'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(videos.calls, isNot(contains('pause 0')));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(videos.calls, isNot(contains('pause 0')));

    Navigator.of(tester.element(find.byType(TopicVideo)))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()))
        .ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(videos.calls, contains('pause 0'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tall video stops at its largest height', (tester) async {
    videos.size = const Size(1080, 1920);
    await _pump(tester, const [
      TopicVideo(url: 'https://x.test/a.mp4', maxHeight: 400),
    ]);
    expect(tester.getSize(find.byType(TopicVideo)), const Size(640, 400));
  });

  testWidgets('a video that fails says so and can be tried again',
      (tester) async {
    videos.broken = true;
    await _pump(tester, const [TopicVideo(url: 'https://x.test/a.mp4')]);
    expect(_key('topic-video-play'), findsNothing);
    videos.broken = false;
    await tester.tap(find.byType(TextButton));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_key('topic-video-play'), findsOneWidget);
  });
}
