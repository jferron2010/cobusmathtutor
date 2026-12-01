// All lessons, plus lookup by grade and topic.

import '../models.dart';
import 'lessons5.dart';
import 'lessons6.dart';
import 'lessons7.dart';

List<Lesson> get allLessons => [
      ...grade5Lessons,
      ...grade6Lessons,
      ...grade7Lessons,
    ];

/// The lesson for a grade and topic, or null when there is none.
/// Topic names are unique within a grade.
Lesson? lessonFor(GradeLevel grade, String topic) {
  for (final lesson in allLessons) {
    if (lesson.grade == grade && lesson.topic == topic) return lesson;
  }
  return null;
}

/// Every user facing string in the lessons, for the no dash test.
List<String> allLessonStrings() {
  final out = <String>[];
  for (final lesson in allLessons) {
    out.add(lesson.topic);
    out.add(lesson.explanation);
  }
  return out;
}
