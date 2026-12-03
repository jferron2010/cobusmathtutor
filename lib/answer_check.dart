// Typed answer checking with exact rational arithmetic, and the
// hybrid answering rule: computation topics take a typed answer,
// fractions topics and conceptual topics keep multiple choice.
//
// Justin's rule (Dec 2, 2026): typed answers for problem solving
// questions like multiplication and division, multiple choice
// kept for fractions. The classification below follows it:
// a topic is typed when its answers are numeric values (integer,
// decimal, money, percent, measurement, remainder division,
// negative number, ratio) and it is not a fractions topic.
// Everything else stays multiple choice.

import 'content/all.dart';
import 'models.dart';

enum AnswerMode { typed, multipleChoice }

/// Topics that keep multiple choice, keyed by grade number and
/// topic name. Three groups:
///
/// Fractions topics: answers are fractions or mixed numbers, or
/// the topic is fraction work whose answers happen to be whole
/// numbers (Fractions of a set, Fraction of a whole number,
/// Dividing by a fraction).
///
/// Probability topics with fraction answers: Probability,
/// Independent events, Dependent events.
///
/// Conceptual or categorical topics where typing makes no sense:
/// coordinate pairs, naming shapes, algebraic expressions, and
/// prime factorization products.
const Set<String> _multipleChoiceTopics = {
  // Grade 5
  '5|Comparing fractions',
  '5|Coordinate grid',
  '5|Equivalent fractions',
  '5|Fractions of a set',
  '5|Fractions with like denominators',
  '5|Multiplying and dividing by unit fractions',
  '5|Probability',
  '5|Slides, flips, and turns',
  // Grade 6
  '6|Combining like terms',
  '6|Comparing integers, decimals, and fractions',
  '6|Coordinate grid in four quadrants',
  '6|Dividing by a fraction',
  '6|Fraction of a whole number',
  '6|Fractions with unlike denominators',
  '6|Independent events',
  '6|Multiplying fractions by a whole number',
  '6|Prime factorization',
  '6|Quadrilaterals',
  '6|Transformations',
  // Grade 7
  '7|Combining like terms',
  '7|Dependent events',
  '7|Dividing fractions',
  '7|Fractions with unlike denominators',
  '7|Fractions, decimals, and percents',
  '7|Independent events',
  '7|Multiplying fractions',
  '7|Numbers between two amounts',
  '7|Transformations on a coordinate grid',
};

String _topicKey(MathExercise e) => '${e.grade.number}|${e.topic}';

/// Whether this exercise takes a typed answer or keeps the
/// multiple choice options.
AnswerMode answerModeFor(MathExercise e) {
  return _multipleChoiceTopics.contains(_topicKey(e))
      ? AnswerMode.multipleChoice
      : AnswerMode.typed;
}

/// Every topic key that keeps multiple choice, for tests and
/// reporting.
Set<String> get multipleChoiceTopicKeys => _multipleChoiceTopics;

/// An exact rational number, always stored reduced with a
/// positive denominator. Comparisons never touch floating
/// point, so 2.50 and 2.5 are the same value and 6/8 equals 3/4.
class Rational implements Comparable<Rational> {
  final BigInt numerator;
  final BigInt denominator;

  Rational._(this.numerator, this.denominator);

  factory Rational(BigInt numerator, BigInt denominator) {
    var n = numerator;
    var d = denominator;
    if (d < BigInt.zero) {
      n = -n;
      d = -d;
    }
    final g = n.abs().gcd(d);
    if (g > BigInt.one) {
      n ~/= g;
      d ~/= g;
    }
    return Rational._(n, d);
  }

  factory Rational.fromInt(int value) =>
      Rational._(BigInt.from(value), BigInt.one);

  bool get isInteger => denominator == BigInt.one;
  bool get isZero => numerator == BigInt.zero;

  Rational operator *(Rational other) =>
      Rational(numerator * other.numerator, denominator * other.denominator);

  Rational operator +(Rational other) => Rational(
        numerator * other.denominator + other.numerator * denominator,
        denominator * other.denominator,
      );

  @override
  int compareTo(Rational other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  @override
  bool operator ==(Object other) =>
      other is Rational &&
      numerator == other.numerator &&
      denominator == other.denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  @override
  String toString() =>
      isInteger ? '$numerator' : '$numerator/$denominator';

  /// Parse an integer, a decimal, a fraction like 3/4, or a
  /// mixed number like 1 1/2. The text must already be cleaned:
  /// no commas, no currency or percent signs, and a plain hyphen
  /// for negatives. Returns null when the text is not a number
  /// in one of those forms.
  static Rational? parse(String text) {
    final s = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (s.isEmpty) return null;

    // Mixed number: whole part, then a proper fraction part.
    final mixed = RegExp(r'^(-?\d+) (\d+)/(\d+)$').firstMatch(s);
    if (mixed != null) {
      final whole = BigInt.parse(mixed.group(1)!);
      final top = BigInt.parse(mixed.group(2)!);
      final bottom = BigInt.parse(mixed.group(3)!);
      if (bottom == BigInt.zero) return null;
      final sign = whole < BigInt.zero ? BigInt.from(-1) : BigInt.one;
      return Rational(sign * (whole.abs() * bottom + top), bottom);
    }

    // Fraction.
    final frac = RegExp(r'^(-?\d+)/(-?\d+)$').firstMatch(s);
    if (frac != null) {
      final bottom = BigInt.parse(frac.group(2)!);
      if (bottom == BigInt.zero) return null;
      return Rational(BigInt.parse(frac.group(1)!), bottom);
    }

    // Decimal, converted exactly: 2.50 is 250/100, reduced.
    final dec = RegExp(r'^(-?)(\d*)\.(\d*)$').firstMatch(s);
    if (dec != null) {
      final whole = dec.group(2)!;
      final part = dec.group(3)!;
      if (whole.isEmpty && part.isEmpty) return null;
      final scale = BigInt.from(10).pow(part.length);
      var value = BigInt.parse(whole.isEmpty ? '0' : whole) * scale;
      if (part.isNotEmpty) value += BigInt.parse(part);
      if (dec.group(1) == '-') value = -value;
      return Rational(value, scale);
    }

    // Integer.
    if (RegExp(r'^-?\d+$').hasMatch(s)) {
      return Rational._(BigInt.parse(s), BigInt.one);
    }
    return null;
  }
}

/// What a typed answer is checked against.
sealed class ExpectedAnswer {
  const ExpectedAnswer();
}

/// A plain numeric value, possibly money, a percent, or a
/// measurement with a unit that may be typed or left off.
class ValueAnswer extends ExpectedAnswer {
  final Rational value;
  final String? unit;
  final bool money;
  final bool percent;

  const ValueAnswer(
    this.value, {
    this.unit,
    this.money = false,
    this.percent = false,
  });
}

/// Division with a remainder, such as 122 remainder 59.
class RemainderAnswer extends ExpectedAnswer {
  final BigInt quotient;
  final BigInt remainder;

  const RemainderAnswer(this.quotient, this.remainder);
}

/// A ratio such as 4:6. Any equivalent ratio counts.
class RatioAnswer extends ExpectedAnswer {
  final Rational first;
  final Rational second;

  const RatioAnswer(this.first, this.second);
}

/// "Which number makes 2x + 3 < 11 true?" Any value that makes
/// the statement true counts.
class InequalityAnswer extends ExpectedAnswer {
  final Rational coefficient;
  final Rational addend;
  final String op;
  final Rational rhs;

  const InequalityAnswer(this.coefficient, this.addend, this.op, this.rhs);

  bool accepts(Rational value) {
    final left = coefficient * value + addend;
    final cmp = left.compareTo(rhs);
    return switch (op) {
      '<' => cmp < 0,
      '>' => cmp > 0,
      '<=' => cmp <= 0,
      '>=' => cmp >= 0,
      _ => false,
    };
  }
}

/// "Which number is divisible by 3?" Any positive multiple
/// counts.
class DivisibilityAnswer extends ExpectedAnswer {
  final int divisor;

  const DivisibilityAnswer(this.divisor);

  bool accepts(Rational value) {
    if (!value.isInteger || value.numerator <= BigInt.zero) return false;
    return value.numerator % BigInt.from(divisor) == BigInt.zero;
  }
}

const List<String> _units = ['°C', '°', 'cm', 'km', 'mL', 'L'];

String _normalize(String raw) =>
    raw.trim().replaceAll(minus, '-').replaceAll(',', '');

/// The typed expectation for an exercise, parsed from its
/// canonical answer (and, for inequality and divisibility
/// questions, from the question itself). Only meaningful for
/// typed mode exercises.
ExpectedAnswer expectedAnswerFor(MathExercise e) {
  final inequality = _inequalityFromQuestion(e.question);
  if (inequality != null) return inequality;
  final divisibility = _divisibilityFromQuestion(e.question);
  if (divisibility != null) return divisibility;

  final answer = _normalize(e.answer);

  final remainder =
      RegExp(r'^(-?\d+) remainder (-?\d+)$').firstMatch(answer);
  if (remainder != null) {
    return RemainderAnswer(
      BigInt.parse(remainder.group(1)!),
      BigInt.parse(remainder.group(2)!),
    );
  }

  if (answer.contains(':')) {
    final parts = answer.split(':');
    final first = Rational.parse(parts[0]);
    final second = Rational.parse(parts[1]);
    if (first != null && second != null) return RatioAnswer(first, second);
  }

  var text = answer;
  var money = false;
  var percent = false;
  String? unit;
  if (text.startsWith('\$')) {
    money = true;
    text = text.substring(1).trim();
  }
  if (text.endsWith('%')) {
    percent = true;
    text = text.substring(0, text.length - 1).trim();
  }
  for (final u in _units) {
    if (text.endsWith(u)) {
      unit = u;
      text = text.substring(0, text.length - u.length).trim();
      break;
    }
  }
  final value = Rational.parse(text);
  // Typed mode exercises always parse; the sweep test proves it.
  return ValueAnswer(value!, unit: unit, money: money, percent: percent);
}

InequalityAnswer? _inequalityFromQuestion(String question) {
  final outer =
      RegExp(r'Which number makes (.+) true\?').firstMatch(question);
  if (outer == null) return null;
  final inner = outer.group(1)!.replaceAll(minus, '-').trim();
  final match = RegExp(
    r'^(-?\d*)\s*x\s*(?:([+-])\s*(\d+))?\s*(<=|>=|<|>)\s*(-?\d+)$',
  ).firstMatch(inner);
  if (match == null) return null;
  final coefText = match.group(1)!;
  final coefficient = coefText.isEmpty
      ? Rational.fromInt(1)
      : coefText == '-'
          ? Rational.fromInt(-1)
          : Rational.fromInt(int.parse(coefText));
  var addend = Rational.fromInt(0);
  if (match.group(2) != null) {
    final amount = int.parse(match.group(3)!);
    addend = Rational.fromInt(match.group(2) == '-' ? -amount : amount);
  }
  return InequalityAnswer(
    coefficient,
    addend,
    match.group(4)!,
    Rational.fromInt(int.parse(match.group(5)!)),
  );
}

DivisibilityAnswer? _divisibilityFromQuestion(String question) {
  final match =
      RegExp(r'Which number is divisible by (\d+)\?').firstMatch(question);
  if (match == null) return null;
  return DivisibilityAnswer(int.parse(match.group(1)!));
}

enum AnswerVerdict { correct, wrong, notAnAttempt }

/// Check a typed answer. Empty or unreadable input is not an
/// attempt, so a stray tap on Check never uses up a try.
AnswerVerdict checkTypedAnswer(MathExercise e, String rawInput) {
  final input = _normalize(rawInput);
  if (input.isEmpty) return AnswerVerdict.notAnAttempt;
  final expected = expectedAnswerFor(e);
  return switch (expected) {
    ValueAnswer() => _checkValue(expected, input),
    RemainderAnswer() => _checkRemainder(expected, input),
    RatioAnswer() => _checkRatio(expected, input),
    InequalityAnswer() => _checkPredicate(input, expected.accepts),
    DivisibilityAnswer() => _checkPredicate(input, expected.accepts),
  };
}

AnswerVerdict _checkPredicate(
  String input,
  bool Function(Rational) accepts,
) {
  final value = Rational.parse(input);
  if (value == null) return AnswerVerdict.notAnAttempt;
  return accepts(value) ? AnswerVerdict.correct : AnswerVerdict.wrong;
}

AnswerVerdict _checkValue(ValueAnswer expected, String input) {
  var text = input;
  if (expected.money) {
    if (text.startsWith('\$')) text = text.substring(1).trim();
    if (text.endsWith('\$')) {
      text = text.substring(0, text.length - 1).trim();
    }
  }
  if (expected.percent && text.endsWith('%')) {
    text = text.substring(0, text.length - 1).trim();
  }
  final unit = expected.unit;
  if (unit != null) {
    text = _stripUnit(text, unit);
  }
  final value = Rational.parse(text);
  if (value != null) {
    return value == expected.value
        ? AnswerVerdict.correct
        : AnswerVerdict.wrong;
  }
  // A whole number answer written with a zero remainder, such
  // as "152 r 0", is still the right value.
  final remainder = _parseRemainderForm(text);
  if (remainder != null) {
    final (q, r) = remainder;
    if (r == BigInt.zero &&
        expected.value.isInteger &&
        q == expected.value.numerator) {
      return AnswerVerdict.correct;
    }
    return AnswerVerdict.wrong;
  }
  return AnswerVerdict.notAnAttempt;
}

String _stripUnit(String text, String unit) {
  final variants = switch (unit) {
    '°C' => ['°C', '°c', 'C', 'c', '°', 'degrees', 'degree'],
    '°' => ['°', 'degrees', 'degree'],
    _ => [unit],
  };
  final lower = text.toLowerCase();
  for (final variant in variants) {
    if (lower.endsWith(variant.toLowerCase())) {
      return text.substring(0, text.length - variant.length).trim();
    }
  }
  return text;
}

/// Parse "122 r 59", "122 R59", "122 remainder 59", "122r59".
(BigInt, BigInt)? _parseRemainderForm(String text) {
  final match = RegExp(
    r'^(-?\d+)\s*(?:r|remainder)\s*(-?\d+)$',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) return null;
  return (BigInt.parse(match.group(1)!), BigInt.parse(match.group(2)!));
}

AnswerVerdict _checkRemainder(RemainderAnswer expected, String input) {
  final parsed = _parseRemainderForm(input);
  if (parsed != null) {
    final (q, r) = parsed;
    return q == expected.quotient && r == expected.remainder
        ? AnswerVerdict.correct
        : AnswerVerdict.wrong;
  }
  // A plain number is an attempt, just an incomplete one.
  if (Rational.parse(input) != null) return AnswerVerdict.wrong;
  return AnswerVerdict.notAnAttempt;
}

AnswerVerdict _checkRatio(RatioAnswer expected, String input) {
  if (!input.contains(':')) {
    return Rational.parse(input) != null
        ? AnswerVerdict.wrong
        : AnswerVerdict.notAnAttempt;
  }
  final parts = input.split(':');
  if (parts.length != 2) return AnswerVerdict.notAnAttempt;
  final first = Rational.parse(parts[0]);
  final second = Rational.parse(parts[1]);
  if (first == null || second == null || second.isZero) {
    return AnswerVerdict.notAnAttempt;
  }
  // Equivalent ratios: first/second == expected.first/expected.second.
  return first * expected.second == expected.first * second
      ? AnswerVerdict.correct
      : AnswerVerdict.wrong;
}

final Map<String, List<String>> _quickKeysCache = {};

/// Quick insert keys for the answer field, decided per topic so
/// the keys never give away whether this one question has a
/// remainder. Topics with remainder answers get an r key, ratio
/// topics get a colon key. Everything else is on the signed
/// decimal keyboard.
List<String> quickKeysFor(MathExercise e) {
  final key = _topicKey(e);
  return _quickKeysCache.putIfAbsent(key, () {
    final keys = <String>[];
    var hasRemainder = false;
    var hasRatio = false;
    for (final other in allExercises) {
      if (_topicKey(other) != key) continue;
      if (answerModeFor(other) != AnswerMode.typed) continue;
      final expected = expectedAnswerFor(other);
      if (expected is RemainderAnswer) hasRemainder = true;
      if (expected is RatioAnswer) hasRatio = true;
    }
    if (hasRemainder) keys.add('r');
    if (hasRatio) keys.add(':');
    return keys;
  });
}
