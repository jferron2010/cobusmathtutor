// Video tests: every lesson topic resolves to exactly one
// curated video, every video id is well formed, the lesson
// screen shows the Watch a video button, the video screen
// shows the right title and channel, and the offline branch
// offers another try. The player itself is stubbed so tests
// never touch the network.

import 'package:cobus_math_tutor/content/lessons.dart';
import 'package:cobus_math_tutor/content/videos.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/lesson.dart';
import 'package:cobus_math_tutor/screens/video.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressService> _service() async {
  SharedPreferences.setMockInitialValues({
    'hasProfile': true,
    'name': 'Cobus',
    'grade': 6,
  });
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs);
}

/// Dismiss any sprite celebration dialogs now showing. The
/// dialog sprite animates, so frames are pumped by hand
/// instead of settling while it is up.
Future<void> _dismissSprites(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  while (find.text('Keep going').evaluate().isNotEmpty) {
    await tester.tap(find.text('Keep going'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
  await _pumpFrames(tester);
}

/// A stub player that reports ready at once and shows a marker.
Widget _readyStub({
  Key? key,
  required TopicVideo video,
  required VoidCallback onReady,
  required VoidCallback onError,
}) {
  return _StubPlayer(key: key, onReady: onReady, onError: onError, fail: false);
}

/// A stub player that reports an error at once.
Widget _errorStub({
  Key? key,
  required TopicVideo video,
  required VoidCallback onReady,
  required VoidCallback onError,
}) {
  return _StubPlayer(key: key, onReady: onReady, onError: onError, fail: true);
}

class _StubPlayer extends StatefulWidget {
  final VoidCallback onReady;
  final VoidCallback onError;
  final bool fail;

  const _StubPlayer({
    super.key,
    required this.onReady,
    required this.onError,
    required this.fail,
  });

  @override
  State<_StubPlayer> createState() => _StubPlayerState();
}

class _StubPlayerState extends State<_StubPlayer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.fail) {
        widget.onError();
      } else {
        widget.onReady();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: Text('stub player')),
    );
  }
}

/// Pump frames by hand: the game theme animates forever.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  group('video map', () {
    test('there are 117 videos', () {
      expect(topicVideos.length, 117);
    });

    test('every lesson topic resolves to exactly one video', () {
      for (final lesson in allLessons) {
        final matches = topicVideos
            .where((v) => v.grade == lesson.grade && v.topic == lesson.topic)
            .toList();
        expect(matches.length, 1,
            reason: '${lesson.grade.label} ${lesson.topic}');
        expect(matches.single.strand, lesson.strand,
            reason: lesson.topic);
        expect(videoFor(lesson.grade, lesson.topic), matches.single);
      }
    });

    test('every video entry matches a lesson', () {
      for (final video in topicVideos) {
        final lesson = lessonFor(video.grade, video.topic);
        expect(lesson, isNotNull,
            reason: '${video.grade.label} ${video.topic}');
        expect(lesson!.strand, video.strand, reason: video.topic);
      }
    });

    test('every video id is 11 characters from the YouTube alphabet', () {
      final pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');
      for (final video in topicVideos) {
        expect(pattern.hasMatch(video.videoId), isTrue,
            reason: '${video.topic}: ${video.videoId}');
        expect(video.title.trim(), isNotEmpty, reason: video.topic);
        expect(video.channel.trim(), isNotEmpty, reason: video.topic);
      }
    });

    test('key topics carry their mapped videos', () {
      expect(videoFor(GradeLevel.six, 'Long division')!.videoId,
          'HdU_rf7eMTI');
      expect(
          videoFor(GradeLevel.seven, 'Multiplying 4 digit numbers')!.videoId,
          'RVYwunbpMHA');
      // The two foundational fallbacks ship as mapped.
      expect(
          videoFor(GradeLevel.seven, 'Exchange rates, Canadian to US')!
              .videoId,
          '-5x6j_P1OSI');
      expect(
          videoFor(GradeLevel.seven, 'Numbers between two amounts')!.videoId,
          '33_Gx-dof7I');
    });

    test('display strings carry no dashes', () {
      for (final s in allVideoStrings()) {
        expect(s.contains('\u2014'), isFalse, reason: 'em dash in: $s');
        expect(s.contains('\u2013'), isFalse, reason: 'en dash in: $s');
        expect(s.contains(' - '), isFalse, reason: 'spaced hyphen in: $s');
      }
      final longDivision = videoFor(GradeLevel.six, 'Long division')!;
      expect(longDivision.displayTitle,
          'Math Antics: Long Division with 2-Digit Divisors');
      expect(longDivision.displayChannel, 'Math Antics');
    });
  });

  group('video screens', () {
    Future<void> pumpLesson(
      WidgetTester tester,
      VideoPlayerBuilder builder,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final progress = await _service();
      final lesson = lessonFor(GradeLevel.six, 'Long division')!;
      await tester.pumpWidget(
        MaterialApp(
          home: LessonScreen(
            profile: const Profile(name: 'Cobus', grade: GradeLevel.six),
            progress: progress,
            strand: lesson.strand,
            lesson: lesson,
            videoPlayerBuilder: builder,
          ),
        ),
      );
      await _pumpFrames(tester);
    }

    testWidgets('lesson shows Watch a video and opens the video screen',
        (tester) async {
      await pumpLesson(tester, _readyStub);

      expect(find.text('Watch a video'), findsOneWidget);
      expect(
        find.text(
            'A video from Math Antics explains this topic another way.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Watch a video'));
      await _dismissSprites(tester);

      expect(find.text('stub player'), findsOneWidget);
      expect(
        find.text('Math Antics: Long Division with 2-Digit Divisors'),
        findsOneWidget,
      );
      expect(find.text('Math Antics on YouTube'), findsOneWidget);
      expect(
        find.text('This video plays from YouTube and needs internet.'),
        findsOneWidget,
      );

      // Back returns to the lesson.
      await tester.pageBack();
      await _pumpFrames(tester);
      expect(find.text('How it works'), findsOneWidget);
    });

    testWidgets('offline branch shows the message and Try again retries',
        (tester) async {
      var builds = 0;
      Widget countingErrorStub({
        Key? key,
        required TopicVideo video,
        required VoidCallback onReady,
        required VoidCallback onError,
      }) {
        builds++;
        return _errorStub(
          key: key,
          video: video,
          onReady: onReady,
          onError: onError,
        );
      }

      await pumpLesson(tester, countingErrorStub);
      await tester.tap(find.text('Watch a video'));
      await _dismissSprites(tester);

      expect(find.text('This video needs internet.'), findsOneWidget);
      expect(
        find.text('The lesson and the worked examples work without it.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(builds, 1);

      await tester.tap(find.text('Try again'));
      await _pumpFrames(tester);

      // The player was rebuilt for a fresh attempt.
      expect(builds, 2);
      expect(find.text('This video needs internet.'), findsOneWidget);
    });

    testWidgets('a player that never readies falls back after the timeout',
        (tester) async {
      Widget silentStub({
        Key? key,
        required TopicVideo video,
        required VoidCallback onReady,
        required VoidCallback onError,
      }) {
        return const ColoredBox(
          color: Colors.black,
          child: Center(child: Text('silent stub')),
        );
      }

      final lesson = lessonFor(GradeLevel.six, 'Long division')!;
      await tester.pumpWidget(
        MaterialApp(
          home: VideoScreen(
            lesson: lesson,
            video: videoFor(GradeLevel.six, 'Long division')!,
            playerBuilder: silentStub,
            loadTimeout: const Duration(seconds: 5),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('silent stub'), findsOneWidget);
      expect(find.text('Loading the video'), findsOneWidget);
      expect(find.text('This video needs internet.'), findsNothing);

      await tester.pump(const Duration(seconds: 6));
      expect(find.text('This video needs internet.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });
}
