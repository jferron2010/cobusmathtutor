// All exercises in one list, plus every user facing string for
// the no dash test.

import '../models.dart';
import 'drills5.dart';
import 'drills6.dart';
import 'drills7.dart';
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
  return out;
}
