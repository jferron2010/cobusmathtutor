// Typed answer tests: exact rational parsing, every typed
// format and its accepted variants, the hybrid topic
// classification, and a sweep proving every typed exercise
// accepts its own canonical answer.

import 'package:cobus_math_tutor/answer_check.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/answer_panel.dart';
import 'package:flutter_test/flutter_test.dart';

MathExercise _exercise(String id) =>
    allExercises.firstWhere((e) => e.id == id);

AnswerVerdict _check(String id, String input) =>
    checkTypedAnswer(_exercise(id), input);

void main() {
  group('rational parsing', () {
    test('integers and decimals compare by exact value', () {
      expect(Rational.parse('2.50'), Rational.parse('2.5'));
      expect(Rational.parse('9'), Rational.parse('9.0'));
      expect(Rational.parse('0.1')! + Rational.parse('0.2')!,
          Rational.parse('0.3'));
      expect(Rational.parse('-4'), Rational.parse('-4.00'));
      expect(Rational.parse('.5'), Rational.parse('0.5'));
    });

    test('fractions and mixed numbers reduce to the same value', () {
      expect(Rational.parse('6/8'), Rational.parse('3/4'));
      expect(Rational.parse('1 1/2'), Rational.parse('3/2'));
      expect(Rational.parse('1 1/2'), Rational.parse('1.5'));
      expect(Rational.parse('-1 1/2'), Rational.parse('-3/2'));
      expect(Rational.parse('10/12'), Rational.parse('5/6'));
    });

    test('unreadable text parses to null', () {
      expect(Rational.parse(''), isNull);
      expect(Rational.parse('abc'), isNull);
      expect(Rational.parse('1/0'), isNull);
      expect(Rational.parse('1.2.3'), isNull);
      expect(Rational.parse('12a'), isNull);
    });
  });

  group('typed checking by format', () {
    test('whole number operations', () {
      // 3456 + 2781 = 6237.
      expect(_check('g5add1', '6237'), AnswerVerdict.correct);
      expect(_check('g5add1', '6,237'), AnswerVerdict.correct);
      expect(_check('g5add1', ' 6237 '), AnswerVerdict.correct);
      expect(_check('g5add1', '6247'), AnswerVerdict.wrong);
      // 7 x 8 = 56.
      expect(_check('g5mul1', '56'), AnswerVerdict.correct);
      expect(_check('g5mul1', '56.0'), AnswerVerdict.correct);
    });

    test('decimals compare by value, trailing zeros aside', () {
      // 4.25 + 1.6 = 5.85.
      expect(_check('g5dec1', '5.85'), AnswerVerdict.correct);
      expect(_check('g5dec1', '5.850'), AnswerVerdict.correct);
      expect(_check('g5dec1', '5.8'), AnswerVerdict.wrong);
    });

    test('money ignores the dollar sign', () {
      // A pack of 4 pens costs $8: one pen is $2.
      expect(_check('g5val1', '2'), AnswerVerdict.correct);
      expect(_check('g5val1', '\$2'), AnswerVerdict.correct);
      expect(_check('g5val1', '\$2.00'), AnswerVerdict.correct);
      expect(_check('g5val1', '3'), AnswerVerdict.wrong);
    });

    test('percents compare the number, sign optional', () {
      // Probability as a percent: 4 red of 10 marbles is 40%.
      expect(_check('g6pf21', '40'), AnswerVerdict.correct);
      expect(_check('g6pf21', '40%'), AnswerVerdict.correct);
      expect(_check('g6pf21', '0.4'), AnswerVerdict.wrong);
    });

    test('negatives accept hyphen and unicode minus', () {
      // -7 + 3 = -4 (unicode minus in the canonical answer).
      expect(_check('g6ia2', '-4'), AnswerVerdict.correct);
      expect(_check('g6ia2', '−4'), AnswerVerdict.correct);
      expect(_check('g6ia2', '4'), AnswerVerdict.wrong);
    });

    test('measurements accept the unit or leave it off', () {
      // Third angle of the triangle is 50 degrees.
      expect(_check('g5tri1', '50'), AnswerVerdict.correct);
      expect(_check('g5tri1', '50°'), AnswerVerdict.correct);
      expect(_check('g5tri1', '50 degrees'), AnswerVerdict.correct);
      // Enlargement is 18 cm wide.
      expect(_check('g7dil1', '18'), AnswerVerdict.correct);
      expect(_check('g7dil1', '18 cm'), AnswerVerdict.correct);
      expect(_check('g7dil1', '18cm'), AnswerVerdict.correct);
      // Temperature drops to -12 degrees Celsius.
      expect(_check('w7h', '-12'), AnswerVerdict.correct);
      expect(_check('w7h', '-12°C'), AnswerVerdict.correct);
      expect(_check('w7h', '−12°C'), AnswerVerdict.correct);
    });

    test('remainder answers accept every written form', () {
      // 8355 / 68 = 122 remainder 59.
      expect(_check('g6ld4', '122 remainder 59'), AnswerVerdict.correct);
      expect(_check('g6ld4', '122 r 59'), AnswerVerdict.correct);
      expect(_check('g6ld4', '122 R59'), AnswerVerdict.correct);
      expect(_check('g6ld4', '122r59'), AnswerVerdict.correct);
      expect(_check('g6ld4', '122'), AnswerVerdict.wrong);
      expect(_check('g6ld4', '122 r 58'), AnswerVerdict.wrong);
      // 5472 / 36 = 152 exactly; a zero remainder form also counts.
      expect(_check('g6ld1', '152'), AnswerVerdict.correct);
      expect(_check('g6ld1', '152 r 0'), AnswerVerdict.correct);
    });

    test('ratios accept any equivalent ratio', () {
      // A ratio equal to 2:3; canonical answer 4:6.
      expect(_check('g5er1', '4:6'), AnswerVerdict.correct);
      expect(_check('g5er1', '2:3'), AnswerVerdict.correct);
      expect(_check('g5er1', '6:9'), AnswerVerdict.correct);
      expect(_check('g5er1', '4 : 6'), AnswerVerdict.correct);
      expect(_check('g5er1', '3:2'), AnswerVerdict.wrong);
      expect(_check('g5er1', '4'), AnswerVerdict.wrong);
    });

    test('inequalities accept any value that makes them true', () {
      // x + 5 < 12: 6 works, and so does 5.
      expect(_check('g5ineq1', '6'), AnswerVerdict.correct);
      expect(_check('g5ineq1', '5'), AnswerVerdict.correct);
      expect(_check('g5ineq1', '6.5'), AnswerVerdict.correct);
      expect(_check('g5ineq1', '7'), AnswerVerdict.wrong);
      // 2x + 3 < 11: 3 works, 4 does not.
      expect(_check('g6in1', '3'), AnswerVerdict.correct);
      expect(_check('g6in1', '4'), AnswerVerdict.wrong);
    });

    test('divisibility accepts any positive multiple', () {
      // Which number is divisible by 3? Canonical answer 123.
      expect(_check('g6dv1', '123'), AnswerVerdict.correct);
      expect(_check('g6dv1', '126'), AnswerVerdict.correct);
      expect(_check('g6dv1', '3'), AnswerVerdict.correct);
      expect(_check('g6dv1', '124'), AnswerVerdict.wrong);
      expect(_check('g6dv1', '0'), AnswerVerdict.wrong);
    });

    test('empty or unreadable input is not an attempt', () {
      expect(_check('g5mul1', ''), AnswerVerdict.notAnAttempt);
      expect(_check('g5mul1', '   '), AnswerVerdict.notAnAttempt);
      expect(_check('g5mul1', 'abc'), AnswerVerdict.notAnAttempt);
      expect(_check('g6ld4', 'r 59'), AnswerVerdict.notAnAttempt);
    });
  });

  group('hybrid classification', () {
    test('fractions topics keep multiple choice', () {
      for (final id in [
        'g5fr1', // Fractions with like denominators
        'g5ef1', // Equivalent fractions
        'g5cf1', // Comparing fractions
        'g5prob1', // Probability
        'g5fs1', // Fractions of a set
        'g6fu1', // Fractions with unlike denominators
        'g6df1', // Dividing by a fraction
        'g6fn1', // Fraction of a whole number
        'g6mf1', // Multiplying fractions by a whole number
        'g6ie1', // Independent events
        'g7mf1', // Multiplying fractions
        'g7df1', // Dividing fractions
        'g7de1', // Dependent events
        'g7nb1', // Numbers between two amounts
      ]) {
        expect(answerModeFor(_exercise(id)), AnswerMode.multipleChoice,
            reason: id);
      }
    });

    test('conceptual topics keep multiple choice', () {
      for (final id in [
        'g5cg1', // Coordinate grid
        'g5tr1', // Slides, flips, and turns
        'g6qu1', // Quadrilaterals
        'g6pf1', // Prime factorization
        'g6lt1', // Combining like terms
        'g7tr1', // Transformations on a coordinate grid
      ]) {
        expect(answerModeFor(_exercise(id)), AnswerMode.multipleChoice,
            reason: id);
      }
    });

    test('computation topics take typed answers', () {
      for (final id in [
        'g5add1', // Adding 4 digit numbers
        'g5mul1', // Multiplication facts
        'g5d35', // Dividing 3 digit numbers, remainder answer
        'g5er1', // Equivalent ratios and rates
        'g5ineq1', // Inequalities
        'g6ld4', // Long division
        'g6dv1', // Divisibility rules
        'g6m31', // Multiplying 3 digit numbers
        'g7m41', // Multiplying 4 digit numbers
        'g7oo1', // Order of operations
        'w5a', // Multi step story
        'w7g', // Multiplying fractions in a story, decimal answer
      ]) {
        expect(answerModeFor(_exercise(id)), AnswerMode.typed, reason: id);
      }
    });

    test('every topic is classified and the split adds up', () {
      final topicKeys = <String>{};
      final mcKeys = <String>{};
      final typedKeys = <String>{};
      for (final e in allExercises) {
        final key = '${e.grade.number}|${e.topic}';
        topicKeys.add(key);
        if (answerModeFor(e) == AnswerMode.multipleChoice) {
          mcKeys.add(key);
        } else {
          typedKeys.add(key);
        }
      }
      expect(topicKeys.length, 141);
      expect(mcKeys.length, 28);
      expect(typedKeys.length, 113);
      expect(mcKeys.intersection(typedKeys), isEmpty);
      // The recorded multiple choice set matches reality exactly.
      expect(mcKeys, multipleChoiceTopicKeys);
    });

    test('no typed topic has a fraction or categorical answer', () {
      for (final e in allExercises) {
        if (answerModeFor(e) != AnswerMode.typed) continue;
        final answer = e.answer.trim();
        expect(RegExp(r'^-?\d+/\d+$').hasMatch(answer.replaceAll(minus, '-')),
            isFalse,
            reason: '${e.id} fraction answer in a typed topic');
        expect(answer.startsWith('('), isFalse, reason: e.id);
        expect(answer.contains('×'), isFalse, reason: e.id);
        // Every typed answer parses into an expectation.
        expect(expectedAnswerFor(e), isNotNull, reason: e.id);
      }
    });

    test('quick keys follow the topic, not the single question', () {
      // Long division mixes exact and remainder questions; the
      // r key shows for all of them.
      expect(quickKeysFor(_exercise('g6ld1')), ['r']);
      expect(quickKeysFor(_exercise('g6ld4')), ['r']);
      expect(quickKeysFor(_exercise('g5d31')), ['r']);
      expect(quickKeysFor(_exercise('g5er1')), [':']);
      expect(quickKeysFor(_exercise('g5mul1')), isEmpty);
      expect(quickKeysFor(_exercise('w5a')), isEmpty);
    });
  });

  group('canonical answer sweep', () {
    test('every typed exercise accepts its own canonical answer', () {
      var checked = 0;
      for (final e in allExercises) {
        if (answerModeFor(e) != AnswerMode.typed) continue;
        checked++;
        expect(
          checkTypedAnswer(e, e.answer),
          AnswerVerdict.correct,
          reason: '${e.id} (${e.topic}) canonical answer "${e.answer}"',
        );
      }
      expect(checked, greaterThan(700));
    });

    test('every multiple choice exercise keeps its answer in options', () {
      for (final e in allExercises) {
        if (answerModeFor(e) != AnswerMode.multipleChoice) continue;
        expect(e.options, contains(e.answer), reason: e.id);
      }
    });
  });

  group('new user facing strings carry no dashes', () {
    test('answer panel strings', () {
      final strings = <String>[
        answerFieldLabel,
        answerFieldHint,
        checkButtonLabel,
        emptyAnswerPrompt,
        unreadableAnswerPrompt,
        retryPrompt,
        remainderKeyCaption,
        ratioKeyCaption,
        showHintLabel,
        hideHintLabel,
        correctFeedback(_exercise('g5mul1'), showAnswer: false),
        correctFeedback(_exercise('w5a'), showAnswer: true),
        revealedFeedback(_exercise('g5mul1'), showAnswer: false),
        revealedFeedback(_exercise('w5a'), showAnswer: true),
      ];
      for (final s in strings) {
        expect(s.contains('\u2014'), isFalse, reason: 'em dash in: $s');
        expect(s.contains('\u2013'), isFalse, reason: 'en dash in: $s');
        expect(s.contains(' - '), isFalse, reason: 'spaced hyphen in: $s');
      }
    });
  });
}
