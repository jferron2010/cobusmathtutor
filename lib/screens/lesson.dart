// A lesson screen for one topic: a plain explanation, then an
// animated worked example that plays like a video, then the
// same working as text, then a button to practise the topic.

import 'package:flutter/material.dart';

import '../animation/builders.dart';
import '../animation/player.dart';
import '../content/all.dart';
import '../content/videos.dart';
import '../models.dart';
import '../services.dart';
import 'practice.dart';
import 'sprites.dart';
import 'video.dart';

class LessonScreen extends StatelessWidget {
  final Profile profile;
  final ProgressService progress;
  final Strand strand;
  final Lesson lesson;

  /// Test seam for the video player. Null means the real
  /// YouTube player.
  final VideoPlayerBuilder? videoPlayerBuilder;

  const LessonScreen({
    super.key,
    required this.profile,
    required this.progress,
    required this.strand,
    required this.lesson,
    this.videoPlayerBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final example = lessonExample(lesson);
    final animation = buildAnimation(example);
    final secondAnimation = buildSecondAnimation(example);
    final video = videoFor(lesson.grade, lesson.topic);
    final drillCount = exercisesFor(lesson.grade, lesson.strand)
        .where((e) => e.isDrill && e.topic == lesson.topic)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.topic),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'How it works',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                lesson.explanation,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 16),
          WorkedExamplePlayer(
            example: animation,
            question: example.question,
          ),
          const SizedBox(height: 16),
          WorkedExamplePlayer(
            example: secondAnimation,
            question: example.question,
            title: 'Another way to solve it',
          ),
          if (video != null) ...[
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () async {
                await progress.recordVideoOpened(lesson.grade, lesson.topic);
                if (!context.mounted) return;
                await drainSpriteCelebrations(context, progress);
                if (!context.mounted) return;
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => VideoScreen(
                      lesson: lesson,
                      video: video,
                      playerBuilder: videoPlayerBuilder,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Watch a video'),
            ),
            const SizedBox(height: 8),
            Text(
              'A video from ${video.displayChannel} explains this topic another way.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Worked example',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    example.question,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  for (final step in example.steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $step'),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Answer: ${example.answer}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () async {
              await progress.recordLessonFinished(lesson.grade, lesson.topic);
              if (!context.mounted) return;
              await drainSpriteCelebrations(context, progress);
              if (!context.mounted) return;
              await Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => DrillScreen(
                    // Drill the lesson grade, which can differ from
                    // the profile grade when a lesson is opened
                    // from search.
                    profile: profile.copyWith(grade: lesson.grade),
                    progress: progress,
                    strand: strand,
                    topic: lesson.topic,
                  ),
                ),
              );
            },
            child: Text('Practise this topic ($drillCount questions)'),
          ),
        ],
      ),
    );
  }
}
