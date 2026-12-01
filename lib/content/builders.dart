// Shared builders for maths exercises. Answers are computed from
// the operands, never typed twice, so an exercise cannot have a
// wrong answer baked in. Options are shuffled deterministically
// from the exercise id, so the same exercise always shows the
// same order. All user facing text avoids dashes.

import 'dart:math';

import '../models.dart';

/// Four multiple choice options from a numeric answer and a list of
/// deltas. Duplicates are dropped and filled with larger steps.
List<String> numOptions(double answer, List<double> deltas, String id) {
  final seen = <String>{fmtNum(answer)};
  final opts = <String>[fmtNum(answer)];
  for (final d in deltas) {
    final text = fmtNum(answer + d);
    if (seen.add(text)) opts.add(text);
    if (opts.length == 4) break;
  }
  var step = 10.0;
  while (opts.length < 4) {
    final text = fmtNum(answer + step);
    if (seen.add(text)) opts.add(text);
    step += 10;
  }
  opts.shuffle(Random(id.hashCode));
  return opts;
}

/// Four multiple choice options from string answers, for fractions
/// and percents where the display form matters.
List<String> strOptions(String answer, List<String> distractors, String id) {
  final seen = <String>{answer};
  final opts = <String>[answer];
  for (final d in distractors) {
    if (seen.add(d)) opts.add(d);
    if (opts.length == 4) break;
  }
  opts.shuffle(Random(id.hashCode));
  return opts;
}

MathExercise drill({
  required String id,
  required GradeLevel grade,
  required Strand strand,
  required String topic,
  required String question,
  required double answerValue,
  String? answerText,
  required List<String> options,
  required List<String> steps,
  required String hint,
}) {
  return MathExercise(
    id: id,
    grade: grade,
    strand: strand,
    kind: ExerciseKind.drill,
    topic: topic,
    question: question,
    options: options,
    answer: answerText ?? fmtNum(answerValue),
    answerValue: answerValue,
    steps: steps,
    hint: hint,
  );
}

MathExercise wordProblem({
  required String id,
  required GradeLevel grade,
  required Strand strand,
  required String topic,
  required String question,
  required double answerValue,
  String? answerText,
  required List<String> steps,
  required String hint,
}) {
  return MathExercise(
    id: id,
    grade: grade,
    strand: strand,
    kind: ExerciseKind.wordProblem,
    topic: topic,
    question: question,
    options: const [],
    answer: answerText ?? fmtNum(answerValue),
    answerValue: answerValue,
    steps: steps,
    hint: hint,
  );
}

const List<String> _placeNames = ['ones', 'tens', 'hundreds', 'thousands'];

/// Column by column addition steps with carries, computed from a
/// and b. The last step states the answer.
List<String> addSteps(int a, int b) {
  final digitsA = [a % 10, (a ~/ 10) % 10, (a ~/ 100) % 10, (a ~/ 1000) % 10];
  final digitsB = [b % 10, (b ~/ 10) % 10, (b ~/ 100) % 10, (b ~/ 1000) % 10];
  final steps = <String>['Line the numbers up by place value.'];
  var carry = 0;
  for (var i = 0; i < 4; i++) {
    final sum = digitsA[i] + digitsB[i] + carry;
    final carried = carry == 1 ? ' + 1 carried' : '';
    if (sum >= 10) {
      steps.add(
        'Add the ${_placeNames[i]}: ${digitsA[i]} + ${digitsB[i]}$carried = $sum. Write ${sum % 10} and carry 1.',
      );
      carry = 1;
    } else {
      steps.add(
        'Add the ${_placeNames[i]}: ${digitsA[i]} + ${digitsB[i]}$carried = $sum.',
      );
      carry = 0;
    }
  }
  steps.add('$a + $b = ${a + b}.');
  return steps;
}

/// Column by column subtraction steps with borrowing, computed
/// from a and b. The last step states the answer.
List<String> subSteps(int a, int b) {
  final digitsA = [a % 10, (a ~/ 10) % 10, (a ~/ 100) % 10, (a ~/ 1000) % 10];
  final digitsB = [b % 10, (b ~/ 10) % 10, (b ~/ 100) % 10, (b ~/ 1000) % 10];
  final steps = <String>['Line the numbers up by place value.'];
  var borrow = 0;
  for (var i = 0; i < 4; i++) {
    final raw = digitsA[i] - borrow;
    final bottom = digitsB[i];
    if (raw < bottom) {
      final top = raw + 10;
      if (raw < 0) {
        steps.add(
          'The ${_placeNames[i]}: ${digitsA[i]} already lent 1, so borrow 1 more from the next place. $top $minus $bottom = ${top - bottom}.',
        );
      } else {
        steps.add(
          'The ${_placeNames[i]}: $raw is less than $bottom, so borrow 1 from the next place. $top $minus $bottom = ${top - bottom}.',
        );
      }
      borrow = 1;
    } else {
      steps.add(
        'The ${_placeNames[i]}: $raw $minus $bottom = ${raw - bottom}.',
      );
      borrow = 0;
    }
  }
  steps.add('$a $minus $b = ${a - b}.');
  return steps;
}
