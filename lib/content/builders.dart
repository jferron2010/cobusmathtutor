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

/// An ordinal word for a term number, such as 1st, 2nd, 3rd, 4th.
String ordinal(int n) {
  if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
  if (n % 10 == 1) return '${n}st';
  if (n % 10 == 2) return '${n}nd';
  if (n % 10 == 3) return '${n}rd';
  return '${n}th';
}

/// Greatest common divisor, for simplifying fractions.
int gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = x % y;
    x = y;
    y = t;
  }
  return x == 0 ? 1 : x;
}

/// A fraction written in lowest terms, such as 3/4. A whole number
/// is written without a bottom, such as 2.
String fracStr(int n, int d) {
  final g = gcd(n, d);
  final top = n ~/ g;
  final bottom = d ~/ g;
  if (bottom == 1) return '$top';
  return '$top/$bottom';
}

/// A mixed number in lowest terms, such as 1 1/2, for an improper
/// fraction. A proper fraction is written as a plain fraction.
String mixedStr(int n, int d) {
  if (n < d) return fracStr(n, d);
  final whole = n ~/ d;
  final rem = n % d;
  if (rem == 0) return '$whole';
  return '$whole ${fracStr(rem, d)}';
}

/// Steps for multiplying a 2 digit number by a 1 digit number,
/// splitting the 2 digit number into tens and ones. The last step
/// states the answer.
List<String> multSteps2x1(int a, int b) {
  final tens = (a ~/ 10) * 10;
  final ones = a % 10;
  return [
    'Split $a into $tens and $ones.',
    '$tens × $b = ${tens * b}.',
    '$ones × $b = ${ones * b}.',
    '${tens * b} + ${ones * b} = ${a * b}, so $a × $b = ${a * b}.',
  ];
}

/// Steps for multiplying a 2 digit number by a 2 digit number,
/// using partial products. The last step states the answer.
List<String> multSteps2x2(int a, int b) {
  final bOnes = b % 10;
  final bTens = (b ~/ 10) * 10;
  final part1 = a * bOnes;
  final part2 = a * bTens;
  return [
    'Multiply $a by the ones in $b: $a × $bOnes = $part1.',
    'Multiply $a by the tens in $b: $a × $bTens = $part2.',
    'Add the parts: $part1 + $part2 = ${a * b}, so $a × $b = ${a * b}.',
  ];
}

/// Steps for multiplying a big whole number by a 2 or 3 digit
/// number, using partial products: multiply by the ones, then
/// the tens, then the hundreds, and add the parts. A zero digit
/// in the second number is skipped, since its part is zero.
/// The last step states the answer.
List<String> multStepsBig(int a, int b) {
  const placeNames = ['ones', 'tens', 'hundreds'];
  final steps = <String>[];
  final parts = <int>[];
  var rest = b;
  var place = 1;
  var placeIndex = 0;
  while (rest > 0) {
    final digit = rest % 10;
    if (digit != 0) {
      final part = a * digit * place;
      parts.add(part);
      steps.add(
        'Multiply $a by the ${placeNames[placeIndex]} in $b: $a × ${digit * place} = $part.',
      );
    }
    rest ~/= 10;
    place *= 10;
    placeIndex++;
  }
  steps.add(
    'Add the parts: ${parts.join(' + ')} = ${a * b}, so $a × $b = ${a * b}.',
  );
  return steps;
}

/// Steps for long division: divide, multiply, subtract, bring
/// down, one quotient digit at a time. Works with or without a
/// remainder. The last step states the answer.
List<String> longDivSteps(int dividend, int divisor) {
  final q = dividend ~/ divisor;
  final r = dividend % divisor;
  final digits = dividend.toString().split('').map(int.parse).toList();
  final steps = <String>[];
  var partial = 0;
  var started = false;
  for (var i = 0; i < digits.length; i++) {
    partial = partial * 10 + digits[i];
    final isLast = i == digits.length - 1;
    if (!started && partial < divisor) {
      if (isLast) {
        steps.add(
          '$dividend is less than $divisor, so $dividend ÷ $divisor = 0 remainder $dividend.',
        );
      } else {
        steps.add(
          '$partial is less than $divisor, so look at the first ${i + 2} digits, ${partial * 10 + digits[i + 1]}.',
        );
      }
      continue;
    }
    started = true;
    final digitQ = partial ~/ divisor;
    final product = digitQ * divisor;
    final remainder = partial - product;
    if (digitQ == 0) {
      steps.add(
        '$divisor does not go into $partial, so write 0 in the answer.',
      );
    } else {
      steps.add(
        '$divisor goes into $partial $digitQ ${digitQ == 1 ? 'time' : 'times'}. $digitQ × $divisor = $product.',
      );
    }
    if (isLast) {
      if (r == 0) {
        steps.add(
          '$partial $minus $product = 0. $dividend ÷ $divisor = $q.',
        );
      } else if (digitQ == 0) {
        steps.add(
          '$partial is left over, and it is less than $divisor, so $dividend ÷ $divisor = $q remainder $r.',
        );
      } else {
        steps.add(
          '$partial $minus $product = $remainder. $dividend ÷ $divisor = $q remainder $r.',
        );
      }
    } else {
      steps.add(
        '$partial $minus $product = $remainder. Bring down the ${digits[i + 1]} to make ${remainder * 10 + digits[i + 1]}.',
      );
    }
    partial = remainder;
  }
  return steps;
}

/// Steps for dividing by chunking: take away big multiples of the
/// divisor first, then the rest. Works with or without a remainder.
/// The last step states the answer.
List<String> divSteps(int dividend, int divisor) {
  final q = dividend ~/ divisor;
  final r = dividend % divisor;
  final steps = <String>[];
  var left = dividend;
  var done = 0;
  // Take away a chunk of ten times the divisor when it fits.
  if (left >= divisor * 10) {
    steps.add(
      '$divisor × 10 = ${divisor * 10}. Take that away: $left $minus ${divisor * 10} = ${left - divisor * 10}.',
    );
    left -= divisor * 10;
    done += 10;
  }
  // Take away the rest in one more multiple when it fits exactly
  // or leaves a remainder smaller than the divisor.
  final rest = left ~/ divisor;
  if (rest > 0) {
    steps.add(
      '$divisor × $rest = ${divisor * rest}. Take that away: $left $minus ${divisor * rest} = ${left - divisor * rest}.',
    );
    done += rest;
    left -= divisor * rest;
  }
  if (r == 0) {
    steps.add(
      '$done in all, so $dividend ÷ $divisor = $q.',
    );
  } else {
    steps.add(
      '$left is left over, and it is less than $divisor, so $dividend ÷ $divisor = $q remainder $r.',
    );
  }
  return steps;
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
