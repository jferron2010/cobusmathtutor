// Content tests: every exercise is solvable, the answer is in
// the options, the worked solution ends at the answer, coverage
// for every grade and strand, and no user facing string may
// contain a dash.

import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('no dashes anywhere in user facing content', () {
    test('no em dash, en dash, or spaced hyphen', () {
      for (final s in allContentStrings()) {
        expect(s.contains('\u2014'), isFalse, reason: 'em dash in: $s');
        expect(s.contains('\u2013'), isFalse, reason: 'en dash in: $s');
        expect(s.contains(' - '), isFalse, reason: 'spaced hyphen in: $s');
      }
    });
  });

  group('content integrity', () {
    test('unique ids', () {
      final ids = allExercises.map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('drills have four unique options including the answer', () {
      for (final e in allExercises.where((e) => e.isDrill)) {
        expect(e.options.length, 4, reason: e.id);
        expect(e.options.toSet().length, 4, reason: e.id);
        expect(e.options, contains(e.answer), reason: e.id);
      }
    });

    test('word problems take a typed answer, not options', () {
      for (final e in allExercises.where(
        (e) => e.kind == ExerciseKind.wordProblem,
      )) {
        expect(e.options, isEmpty, reason: e.id);
      }
    });

    test('every worked solution ends at the answer', () {
      for (final e in allExercises) {
        expect(e.steps, isNotEmpty, reason: e.id);
        expect(
          e.steps.last.contains(e.answer),
          isTrue,
          reason: '${e.id}: last step "${e.steps.last}" does not state "${e.answer}"',
        );
        expect(e.hint, isNotEmpty, reason: e.id);
      }
    });

    test('word problem answers parse to their numeric value', () {
      for (final e in allExercises.where(
        (e) => e.kind == ExerciseKind.wordProblem,
      )) {
        final cleaned = e.answer.replaceAll(minus, '-').replaceAll('\$', '');
        final match = RegExp(r'[0-9]+(\.[0-9]+)?').firstMatch(cleaned);
        expect(match, isNotNull, reason: 'no number in answer: ${e.answer}');
        expect(
          double.parse(match!.group(0)!),
          closeTo(e.answerValue, 0.001),
          reason: e.id,
        );
      }
    });

    test('every grade has 60 drills and 4 word problems', () {
      for (final grade in GradeLevel.values) {
        expect(
          allExercises.where((e) => e.grade == grade && e.isDrill).length,
          60,
          reason: grade.label,
        );
        expect(wordProblemsFor(grade).length, 4, reason: grade.label);
      }
    });

    test('every grade and strand has at least 8 drills', () {
      for (final grade in GradeLevel.values) {
        for (final strand in Strand.values) {
          expect(
            exercisesFor(grade, strand).where((e) => e.isDrill).length,
            greaterThanOrEqualTo(8),
            reason: '${grade.label} ${strand.label}',
          );
        }
      }
    });

    test('total exercise count', () {
      expect(allExercises.length, 192);
    });
  });

  group('number formatting', () {
    test('fmtNum and parseAnswer round trip', () {
      for (final value in [0.0, 5.0, -4.0, 3.5, 0.25, 282.6, 100.0, -11.0]) {
        expect(parseAnswer(fmtNum(value)), value);
      }
      expect(parseAnswer('\$2'), 2.0);
      expect(parseAnswer('−5'), -5.0);
      expect(parseAnswer('-5'), -5.0);
      expect(parseAnswer(''), isNull);
      expect(parseAnswer('abc'), isNull);
      expect(parseAnswer('1,000'), 1000.0);
    });

    test('fmtNum writes whole numbers without a decimal point', () {
      expect(fmtNum(9.0), '9');
      expect(fmtNum(3.5), '3.5');
      expect(fmtNum(0.25), '0.25');
      expect(fmtNum(-4.0), '−4');
    });
  });
}
