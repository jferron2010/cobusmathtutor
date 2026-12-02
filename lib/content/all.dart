// All exercises in one list, plus every user facing string for
// the no dash test.

import '../animation/builders.dart';
import '../models.dart';
import 'drills5.dart';
import 'drills6.dart';
import 'drills7.dart';
import 'lessons.dart';
import 'videos.dart';
import 'word_problems.dart';

List<MathExercise> get allExercises => [
      ...grade5Drills,
      ...grade6Drills,
      ...grade7Drills,
      ...wordProblems,
    ];

List<MathExercise> exercisesFor(GradeLevel grade, Strand strand) {
  return allExercises
      .where((e) => e.grade == grade && e.strand == strand)
      .toList();
}

List<MathExercise> wordProblemsFor(GradeLevel grade) {
  return wordProblems.where((e) => e.grade == grade).toList();
}

/// Topics for a grade and strand, in first appearance order, with
/// the number of drills in each, for the topic picker.
List<({String topic, int count})> topicsFor(
  GradeLevel grade,
  Strand strand,
) {
  final seen = <String, int>{};
  final order = <String>[];
  for (final e in exercisesFor(grade, strand).where((e) => e.isDrill)) {
    if (seen.containsKey(e.topic)) {
      seen[e.topic] = seen[e.topic]! + 1;
    } else {
      seen[e.topic] = 1;
      order.add(e.topic);
    }
  }
  return [for (final t in order) (topic: t, count: seen[t]!)];
}

/// The worked example for a lesson: the first drill of its topic.
/// Its steps come from the same builders as the drills, so the
/// working is always correct.
MathExercise lessonExample(Lesson lesson) {
  return allExercises.firstWhere(
    (e) =>
        e.isDrill && e.grade == lesson.grade && e.topic == lesson.topic,
  );
}

/// Every user facing string in the content, for the no dash test.
List<String> allContentStrings() {
  final out = <String>[];
  for (final e in allExercises) {
    out.add(e.topic);
    out.add(e.question);
    out.add(e.answer);
    out.addAll(e.options);
    out.addAll(e.steps);
    out.add(e.hint);
  }
  out.addAll(allLessonStrings());
  out.addAll(allAnimationStrings(allLessons, lessonExample));
  out.addAll(allVideoStrings());
  return out;
}
