// Grade 7 expansion drills, Ontario Mathematics 2020.
// These fill the gaps in v1.0.0: integers, fraction operations,
// exponents and square roots are in the existing file, and this
// file adds rational numbers, percent change, circle and cylinder
// measurement, dependent events, and the missing financial topics.
// Answers are computed from the operands, never typed twice.

import '../models.dart';
import 'builders.dart';

List<MathExercise> get grade7ExtraDrills => [
      ..._wholeNumbers1b(),
      ..._compareRationals7(),
      ..._numbersBetween(),
      ..._roundDecimals7(),
      ..._multIntegers(),
      ..._divIntegers(),
      ..._multFractions7(),
      ..._divFractions7(),
      ..._decimals7(),
      ..._percentChange(),
      ..._equivalents(),
      ..._orderOps(),
      ..._likeTerms7(),
      ..._inequalities7(),
      ..._patternsInt(),
      ..._meanChanges(),
      ..._dependentEvents(),
      ..._circumference(),
      ..._cylinderSA(),
      ..._volumeCapacity(),
      ..._transformations7(),
      ..._exchange7(),
      ..._budgets7(),
      ..._loanRates(),
      ..._intAddSubMore(),
      ..._fracAddUnlikeMore(),
      ..._factorsMore(),
      ..._exponentsMore(),
      ..._rationalOrderMore(),
      ..._equation3More(),
      ..._proportionMore(),
      ..._evaluateMore(),
      ..._circleGraphMore(),
      ..._probEventsMore(),
      ..._circleAreaMore(),
      ..._cylinderVolumeMore(),
      ..._dilationMore(),
      ..._exchangeMore(),
      ..._interestBorrowMore(),
      ..._mult4Digit(),
    ];

List<MathExercise> _wholeNumbers1b() {
  const items = [
    (5342000000, 5, 5000000000, 'billions'),
    (1200000000, 2, 200000000, 'hundred millions'),
    (750000000, 7, 700000000, 'hundred millions'),
    (38000000, 8, 8000000, 'millions'),
    (6400000000, 4, 400000000, 'hundred millions'),
    (910000000, 1, 100000000, 'hundred millions'),
    (25000000000, 5, 5000000000, 'billions'),
    (800000000, 8, 800000000, 'hundred millions'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7wv${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Whole numbers to 1 billion',
        question:
            'What is the value of the digit ${items[i].$2} in ${fmtInt(items[i].$1)}?',
        answerValue: items[i].$3.toDouble(),
        answerText: fmtInt(items[i].$3),
        options: strOptions(
          fmtInt(items[i].$3),
          [
            fmtInt(items[i].$3 * 10),
            fmtInt(items[i].$3 ~/ 10),
            fmtInt(items[i].$3 * 100),
          ],
          'g7wv${i + 1}',
        ),
        steps: [
          'The ${items[i].$2} is in the ${items[i].$4} place.',
          '${items[i].$2} ${items[i].$4} is ${fmtInt(items[i].$3)}.',
          'The value of the ${items[i].$2} is ${fmtInt(items[i].$3)}.',
        ],
        hint: 'Find which place the digit sits in.',
      ),
  ];
}

List<MathExercise> _compareRationals7() {
  const items = [
    (
      ['−0.5', '−1/4', '0.3', '−2'],
      '0.3',
      0.3,
      false,
      'Turn each one into a decimal: −0.5, −0.25, 0.3, and −2.',
      'The largest is 0.3.',
    ),
    (
      ['1.5', '2/3', '−0.25', '0'],
      '−0.25',
      -0.25,
      true,
      'Turn each one into a decimal: 1.5, 0.67, −0.25, and 0.',
      'The smallest is −0.25.',
    ),
    (
      ['−3/4', '−0.5', '0.2', '−1'],
      '0.2',
      0.2,
      false,
      'Turn each one into a decimal: −0.75, −0.5, 0.2, and −1.',
      'The largest is 0.2.',
    ),
    (
      ['0.75', '2/5', '−2', '1'],
      '−2',
      -2.0,
      true,
      'Turn each one into a decimal: 0.75, 0.4, −2, and 1.',
      'The smallest is −2.',
    ),
    (
      ['−1.2', '−1 1/2', '0', '−0.75'],
      '0',
      0.0,
      false,
      'Turn each one into a decimal: −1.2, −1.5, 0, and −0.75.',
      'The largest is 0.',
    ),
    (
      ['3/4', '0.8', '−0.1', '1/2'],
      '−0.1',
      -0.1,
      true,
      'Turn each one into a decimal: 0.75, 0.8, −0.1, and 0.5.',
      'The smallest is −0.1.',
    ),
    (
      ['−2.5', '−2 1/4', '−3', '−2'],
      '−2',
      -2.0,
      false,
      'Turn each one into a decimal: −2.5, −2.25, −3, and −2.',
      'The largest is −2.',
    ),
    (
      ['1.25', '1 1/3', '1.2', '1'],
      '1',
      1.0,
      true,
      'Turn each one into a decimal: 1.25, 1.33, 1.2, and 1.',
      'The smallest is 1.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7cr${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Comparing and ordering rational numbers',
        question: items[i].$4
            ? 'Which is the smallest? ${items[i].$1.join(', ')}'
            : 'Which is the largest? ${items[i].$1.join(', ')}',
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(
          items[i].$2,
          items[i].$1.where((s) => s != items[i].$2).toList(),
          'g7cr${i + 1}',
        ),
        steps: [
          items[i].$5,
          'Compare the decimals.',
          items[i].$6,
        ],
        hint: 'Turn the fractions into decimals first.',
      ),
  ];
}

List<MathExercise> _numbersBetween() {
  const items = [
    (
      '1/4',
      '1/2',
      '1/3',
      1 / 3,
      ['1/5', '2/3', '1/8'],
      'Turn them into decimals: 1/4 = 0.25 and 1/2 = 0.5.',
      '1/3 = 0.33, which sits between 0.25 and 0.5.',
    ),
    (
      '0.3',
      '0.4',
      '0.35',
      0.35,
      ['0.28', '0.45', '0.5'],
      '0.35 has 3 tenths and 5 hundredths.',
      '0.35 sits between 0.3 and 0.4.',
    ),
    (
      '1/3',
      '1/2',
      '2/5',
      0.4,
      ['1/4', '3/5', '1/6'],
      'Turn them into decimals: 1/3 = 0.33 and 1/2 = 0.5.',
      '2/5 = 0.4, which sits between 0.33 and 0.5.',
    ),
    (
      '0.6',
      '0.7',
      '2/3',
      2 / 3,
      ['0.5', '0.75', '0.55'],
      '2/3 = 0.67.',
      '0.67 sits between 0.6 and 0.7.',
    ),
    (
      '2/5',
      '3/5',
      '1/2',
      0.5,
      ['1/3', '2/3', '1/4'],
      'Turn them into decimals: 2/5 = 0.4 and 3/5 = 0.6.',
      '1/2 = 0.5, which sits between 0.4 and 0.6.',
    ),
    (
      '0.1',
      '0.2',
      '1/8',
      0.125,
      ['1/4', '1/3', '1/2'],
      '1/8 = 0.125.',
      '0.125 sits between 0.1 and 0.2.',
    ),
    (
      '3/4',
      '1',
      '7/8',
      0.875,
      ['2/3', '5/6', '1/2'],
      'Turn them into decimals: 3/4 = 0.75 and 1 = 1.',
      '7/8 = 0.875, which sits between 0.75 and 1.',
    ),
    (
      '0.45',
      '0.55',
      '1/2',
      0.5,
      ['0.4', '0.6', '1/3'],
      '1/2 = 0.5.',
      '0.5 sits between 0.45 and 0.55.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7nb${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Numbers between two amounts',
        question:
            'Which number is between ${items[i].$1} and ${items[i].$2}?',
        answerValue: items[i].$4,
        answerText: items[i].$3,
        options: strOptions(items[i].$3, items[i].$5, 'g7nb${i + 1}'),
        steps: [
          items[i].$6,
          items[i].$7,
          'A number between ${items[i].$1} and ${items[i].$2} is ${items[i].$3}.',
        ],
        hint: 'Turn the numbers into decimals to compare them.',
      ),
  ];
}

List<MathExercise> _roundDecimals7() {
  const items = [
    (4.73, 0, 5.0),
    (2.86, 1, 2.9),
    (7.245, 2, 7.25),
    (3.456, 1, 3.5),
    (8.674, 0, 9.0),
    (1.295, 1, 1.3),
    (5.678, 2, 5.68),
    (9.954, 0, 10.0),
  ];
  String placeName(int p) =>
      p == 0 ? 'whole number' : p == 1 ? 'tenth' : 'hundredth';
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7rd${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Rounding decimals',
        question:
            'Round ${fmtNum(items[i].$1)} to the nearest ${placeName(items[i].$2)}.',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          items[i].$2 == 0
              ? [1, -1, 2, -2, 10]
              : items[i].$2 == 1
                  ? [0.1, -0.1, 1, -1, 0.5]
                  : [0.01, -0.01, 0.1, -0.1, 1],
          'g7rd${i + 1}',
        ),
        steps: [
          'Look at the digit after the place you are rounding to.',
          'The digit decides whether to round up or down.',
          '${fmtNum(items[i].$1)} rounded to the nearest ${placeName(items[i].$2)} is ${fmtNum(items[i].$3)}.',
        ],
        hint: 'Look at the digit after the place you are rounding to.',
      ),
  ];
}

List<MathExercise> _multIntegers() {
  const items = [
    (-3, 4),
    (5, -6),
    (-7, -2),
    (-4, 8),
    (6, -9),
    (-5, -5),
    (-8, 3),
    (7, -7),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7mi${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Multiplying integers',
        question:
            'What is ${fmtNum(items[i].$1.toDouble())} × ${fmtNum(items[i].$2.toDouble())}?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [1, -1, 2, -2, 10],
          'g7mi${i + 1}',
        ),
        steps: [
          (items[i].$1 < 0) == (items[i].$2 < 0)
              ? 'Two numbers with the same sign give a positive answer.'
              : 'Two numbers with different signs give a negative answer.',
          '${items[i].$1.abs()} × ${items[i].$2.abs()} = ${items[i].$1.abs() * items[i].$2.abs()}, so ${fmtNum(items[i].$1.toDouble())} × ${fmtNum(items[i].$2.toDouble())} = ${fmtNum((items[i].$1 * items[i].$2).toDouble())}.',
        ],
        hint: 'Same signs give a positive answer. Different signs give a negative answer.',
      ),
  ];
}

List<MathExercise> _divIntegers() {
  const items = [
    (-12, 3),
    (20, -5),
    (-15, -3),
    (36, -6),
    (-28, 7),
    (45, -9),
    (-42, -7),
    (56, 8),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7di${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Dividing integers',
        question:
            'What is ${fmtNum(items[i].$1.toDouble())} ÷ ${fmtNum(items[i].$2.toDouble())}?',
        answerValue: (items[i].$1 ~/ items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 ~/ items[i].$2).toDouble(),
          [1, -1, 2, -2, 10],
          'g7di${i + 1}',
        ),
        steps: [
          (items[i].$1 < 0) == (items[i].$2 < 0)
              ? 'Two numbers with the same sign give a positive answer.'
              : 'Two numbers with different signs give a negative answer.',
          '${items[i].$1.abs()} ÷ ${items[i].$2.abs()} = ${items[i].$1.abs() ~/ items[i].$2.abs()}, so ${fmtNum(items[i].$1.toDouble())} ÷ ${fmtNum(items[i].$2.toDouble())} = ${fmtNum((items[i].$1 ~/ items[i].$2).toDouble())}.',
        ],
        hint: 'Same signs give a positive answer. Different signs give a negative answer.',
      ),
  ];
}

List<MathExercise> _multFractions7() {
  const items = [
    (2, 3, 3, 4),
    (1, 2, 2, 5),
    (3, 4, 1, 2),
    (2, 5, 5, 6),
    (3, 7, 7, 9),
    (4, 5, 2, 3),
    (1, 3, 3, 7),
    (5, 6, 1, 3),
    (2, 9, 3, 5),
    (7, 8, 4, 7),
    (3, 10, 5, 6),
    (1, 4, 8, 9),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7mf${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Multiplying fractions',
        question:
            'What is ${items[i].$1}/${items[i].$2} × ${items[i].$3}/${items[i].$4}?',
        answerValue:
            items[i].$1 * items[i].$3 / (items[i].$2 * items[i].$4),
        answerText: fracStr(
          items[i].$1 * items[i].$3,
          items[i].$2 * items[i].$4,
        ),
        options: strOptions(
          fracStr(items[i].$1 * items[i].$3, items[i].$2 * items[i].$4),
          [
            fracStr(
              items[i].$1 * items[i].$3 + 1,
              items[i].$2 * items[i].$4,
            ),
            fracStr(
              items[i].$1 * items[i].$3,
              items[i].$2 * items[i].$4 + 1,
            ),
            fracStr(
              items[i].$1 * items[i].$3,
              items[i].$2 * items[i].$4 - 1,
            ),
          ],
          'g7mf${i + 1}',
        ),
        steps: [
          'Multiply the tops: ${items[i].$1} × ${items[i].$3} = ${items[i].$1 * items[i].$3}.',
          'Multiply the bottoms: ${items[i].$2} × ${items[i].$4} = ${items[i].$2 * items[i].$4}.',
          gcd(items[i].$1 * items[i].$3, items[i].$2 * items[i].$4) > 1
              ? '${items[i].$1 * items[i].$3}/${items[i].$2 * items[i].$4} simplifies to ${fracStr(items[i].$1 * items[i].$3, items[i].$2 * items[i].$4)}.'
              : 'The answer is ${fracStr(items[i].$1 * items[i].$3, items[i].$2 * items[i].$4)}.',
        ],
        hint: 'Multiply the tops together and the bottoms together.',
      ),
  ];
}

List<MathExercise> _divFractions7() {
  const items = [
    (3, 4, 1, 2),
    (2, 3, 1, 3),
    (5, 6, 1, 3),
    (1, 2, 1, 4),
    (4, 5, 2, 5),
    (3, 8, 1, 4),
    (2, 7, 1, 7),
    (5, 9, 1, 3),
    (7, 10, 1, 5),
    (1, 6, 1, 2),
    (3, 5, 3, 10),
    (4, 9, 2, 9),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7df${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Dividing fractions',
        question:
            'What is ${items[i].$1}/${items[i].$2} ÷ ${items[i].$3}/${items[i].$4}?',
        answerValue:
            items[i].$1 * items[i].$4 / (items[i].$2 * items[i].$3),
        answerText: fracStr(
          items[i].$1 * items[i].$4,
          items[i].$2 * items[i].$3,
        ),
        options: strOptions(
          fracStr(items[i].$1 * items[i].$4, items[i].$2 * items[i].$3),
          [
            fracStr(
              items[i].$1 * items[i].$4 + 1,
              items[i].$2 * items[i].$3,
            ),
            fracStr(
              items[i].$1 * items[i].$4,
              items[i].$2 * items[i].$3 + 1,
            ),
            fracStr(
              items[i].$1 * items[i].$4,
              items[i].$2 * items[i].$3 - 1,
            ),
          ],
          'g7df${i + 1}',
        ),
        steps: [
          'Flip the second fraction and multiply: ${items[i].$1}/${items[i].$2} × ${items[i].$4}/${items[i].$3}.',
          '${items[i].$1} × ${items[i].$4} = ${items[i].$1 * items[i].$4} and ${items[i].$2} × ${items[i].$3} = ${items[i].$2 * items[i].$3}.',
          gcd(items[i].$1 * items[i].$4, items[i].$2 * items[i].$3) > 1
              ? '${items[i].$1 * items[i].$4}/${items[i].$2 * items[i].$3} simplifies to ${fracStr(items[i].$1 * items[i].$4, items[i].$2 * items[i].$3)}.'
              : 'The answer is ${fracStr(items[i].$1 * items[i].$4, items[i].$2 * items[i].$3)}.',
        ],
        hint: 'Flip the second fraction, then multiply.',
      ),
  ];
}

List<MathExercise> _decimals7() {
  const items = [
    (
      2.5,
      '×',
      4.0,
      10.0,
      'Multiply as if there is no decimal point: 25 × 4 = 100.',
      'Put the decimal point back. There is 1 decimal place, so the answer is 10.',
    ),
    (
      1.2,
      '×',
      3.0,
      3.6,
      'Multiply as if there is no decimal point: 12 × 3 = 36.',
      'Put the decimal point back. There is 1 decimal place, so the answer is 3.6.',
    ),
    (
      0.6,
      '×',
      0.7,
      0.42,
      'Multiply as if there is no decimal point: 6 × 7 = 42.',
      'Put the decimal point back. There are 2 decimal places, so the answer is 0.42.',
    ),
    (
      3.25,
      '×',
      2.0,
      6.5,
      'Multiply as if there is no decimal point: 325 × 2 = 650.',
      'Put the decimal point back. There are 2 decimal places, so the answer is 6.5.',
    ),
    (
      4.8,
      '÷',
      0.6,
      8.0,
      'Multiply both numbers by 10 to remove the decimal in the divisor.',
      '48 ÷ 6 = 8.',
    ),
    (
      3.6,
      '÷',
      0.4,
      9.0,
      'Multiply both numbers by 10 to remove the decimal in the divisor.',
      '36 ÷ 4 = 9.',
    ),
    (
      7.5,
      '÷',
      0.5,
      15.0,
      'Multiply both numbers by 10 to remove the decimal in the divisor.',
      '75 ÷ 5 = 15.',
    ),
    (
      6.3,
      '÷',
      0.7,
      9.0,
      'Multiply both numbers by 10 to remove the decimal in the divisor.',
      '63 ÷ 7 = 9.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7dc${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Multiplying and dividing decimals',
        question:
            'What is ${fmtNum(items[i].$1)} ${items[i].$2} ${fmtNum(items[i].$3)}?',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [0.1, -0.1, 1, -1, 0.5],
          'g7dc${i + 1}',
        ),
        steps: [
          items[i].$5,
          items[i].$6,
          '${fmtNum(items[i].$1)} ${items[i].$2} ${fmtNum(items[i].$3)} = ${fmtNum(items[i].$4)}.',
        ],
        hint: items[i].$2 == '×'
            ? 'Multiply the numbers, then place the decimal point.'
            : 'Remove the decimal from the divisor first.',
      ),
  ];
}

List<MathExercise> _percentChange() {
  const items = [
    (
      80,
      25,
      true,
      100,
      '25% of 80 is 20.',
      '80 + 20 = 100.',
      '80 increased by 25% is 100.',
    ),
    (
      60,
      10,
      true,
      66,
      '10% of 60 is 6.',
      '60 + 6 = 66.',
      '60 increased by 10% is 66.',
    ),
    (
      200,
      10,
      false,
      180,
      '10% of 200 is 20.',
      '200 − 20 = 180.',
      '200 decreased by 10% is 180.',
    ),
    (
      50,
      50,
      true,
      75,
      '50% of 50 is 25.',
      '50 + 25 = 75.',
      '50 increased by 50% is 75.',
    ),
    (
      120,
      25,
      false,
      90,
      '25% of 120 is 30.',
      '120 − 30 = 90.',
      '120 decreased by 25% is 90.',
    ),
    (
      40,
      100,
      true,
      80,
      '100% of 40 is 40.',
      '40 + 40 = 80.',
      '40 increased by 100% is 80.',
    ),
    (
      90,
      50,
      false,
      45,
      '50% of 90 is 45.',
      '90 − 45 = 45.',
      '90 decreased by 50% is 45.',
    ),
    (
      150,
      10,
      true,
      165,
      '10% of 150 is 15.',
      '150 + 15 = 165.',
      '150 increased by 10% is 165.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7pc${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Percent increase and decrease',
        question: items[i].$3
            ? 'Increase ${items[i].$1} by ${items[i].$2}%.'
            : 'Decrease ${items[i].$1} by ${items[i].$2}%.',
        answerValue: items[i].$4.toDouble(),
        options: numOptions(
          items[i].$4.toDouble(),
          [1, -1, 5, -5, 10],
          'g7pc${i + 1}',
        ),
        steps: [items[i].$5, items[i].$6, items[i].$7],
        hint: 'Find the percent of the number first, then add or subtract it.',
      ),
  ];
}

List<MathExercise> _equivalents() {
  const items = [
    ('3/4', '0.75', ['0.34', '0.7', '0.43']),
    ('1/5', '0.2', ['0.5', '0.15', '0.25']),
    ('2/5', '0.4', ['0.25', '0.5', '0.2']),
    ('7/10', '0.7', ['0.07', '0.17', '0.77']),
    ('1/8', '0.125', ['0.18', '0.15', '0.12']),
    ('3/8', '0.375', ['0.38', '0.35', '0.33']),
    ('4/5', '0.8', ['0.45', '0.85', '0.5']),
    ('9/10', '0.9', ['0.09', '0.19', '0.99']),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ce${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Common equivalents',
        question: 'Which decimal is equal to ${items[i].$1}?',
        answerValue: double.parse(items[i].$2),
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$3, 'g7ce${i + 1}'),
        steps: [
          '${items[i].$1} means ${items[i].$1.split('/')[0]} ÷ ${items[i].$1.split('/')[1]}.',
          '${items[i].$1.split('/')[0]} ÷ ${items[i].$1.split('/')[1]} = ${items[i].$2}.',
          '${items[i].$1} = ${items[i].$2}.',
        ],
        hint: 'A fraction means the top number divided by the bottom number.',
      ),
  ];
}

List<MathExercise> _orderOps() {
  const items = [
    (
      '3 + 4 × 2',
      11.0,
      'Multiply first: 4 × 2 = 8.',
      'Then add: 3 + 8 = 11.',
      '3 + 4 × 2 = 11.',
    ),
    (
      '10 − 2 × 3',
      4.0,
      'Multiply first: 2 × 3 = 6.',
      'Then subtract: 10 − 6 = 4.',
      '10 − 2 × 3 = 4.',
    ),
    (
      '2 × 5 + 3',
      13.0,
      'Multiply first: 2 × 5 = 10.',
      'Then add: 10 + 3 = 13.',
      '2 × 5 + 3 = 13.',
    ),
    (
      '12 ÷ 3 + 5',
      9.0,
      'Divide first: 12 ÷ 3 = 4.',
      'Then add: 4 + 5 = 9.',
      '12 ÷ 3 + 5 = 9.',
    ),
    (
      '6 + 8 ÷ 2',
      10.0,
      'Divide first: 8 ÷ 2 = 4.',
      'Then add: 6 + 4 = 10.',
      '6 + 8 ÷ 2 = 10.',
    ),
    (
      '5 × 3 − 4',
      11.0,
      'Multiply first: 5 × 3 = 15.',
      'Then subtract: 15 − 4 = 11.',
      '5 × 3 − 4 = 11.',
    ),
    (
      '18 − 6 ÷ 2',
      15.0,
      'Divide first: 6 ÷ 2 = 3.',
      'Then subtract: 18 − 3 = 15.',
      '18 − 6 ÷ 2 = 15.',
    ),
    (
      '4 × 3 + 2 × 5',
      22.0,
      'Multiply first: 4 × 3 = 12 and 2 × 5 = 10.',
      'Then add: 12 + 10 = 22.',
      '4 × 3 + 2 × 5 = 22.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7oo${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Order of operations',
        question: 'What is ${items[i].$1}?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g7oo${i + 1}',
        ),
        steps: [items[i].$3, items[i].$4, items[i].$5],
        hint: 'Do multiplication and division before addition and subtraction.',
      ),
  ];
}

List<MathExercise> _likeTerms7() {
  const items = [
    (
      '3x + 2y + 4x',
      '7x + 2y',
      ['5x + 2y', '7x + 4y', '9x + 2y'],
      'Group the x terms: 3x + 4x = 7x.',
      'The y term stays 2y.',
    ),
    (
      '5a + 3b − 2a',
      '3a + 3b',
      ['7a + 3b', '3a + 5b', '8a + 3b'],
      'Group the a terms: 5a − 2a = 3a.',
      'The b term stays 3b.',
    ),
    (
      '2m + 4n + 3m',
      '5m + 4n',
      ['9m + 4n', '5m + 7n', '5m + 4m'],
      'Group the m terms: 2m + 3m = 5m.',
      'The n term stays 4n.',
    ),
    (
      '6p − 2p + 3q',
      '4p + 3q',
      ['8p + 3q', '4p + 5q', '6p + 3q'],
      'Group the p terms: 6p − 2p = 4p.',
      'The q term stays 3q.',
    ),
    (
      '4x + 5 + 3x',
      '7x + 5',
      ['7x + 3', '9x + 5', '7x + 8'],
      'Group the x terms: 4x + 3x = 7x.',
      'The number 5 has no letter, so it stays 5.',
    ),
    (
      '2a + 7 − a',
      'a + 7',
      ['2a + 7', 'a + 5', '3a + 7'],
      'Group the a terms: 2a − a = a.',
      'The number 7 has no letter, so it stays 7.',
    ),
    (
      '8y − 3y + 2',
      '5y + 2',
      ['11y + 2', '5y + 5', '8y + 2'],
      'Group the y terms: 8y − 3y = 5y.',
      'The number 2 has no letter, so it stays 2.',
    ),
    (
      '3m + 2n − m',
      '2m + 2n',
      ['4m + 2n', '2m + 3n', '3m + 2n'],
      'Group the m terms: 3m − m = 2m.',
      'The n term stays 2n.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7lt${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Combining like terms',
        question: 'Simplify ${items[i].$1}.',
        answerValue: 0,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$3, 'g7lt${i + 1}'),
        steps: [
          items[i].$4,
          items[i].$5,
          'The answer is ${items[i].$2}.',
        ],
        hint: 'Only add or subtract terms with the same letter.',
      ),
  ];
}

List<MathExercise> _inequalities7() {
  const items = [
    (
      '2x + 3 < 13',
      '2 × 4 + 3 = 11, which is less than 13.',
      '2 × 5 + 3 = 13, which is not less than 13.',
      '4',
      ['4', '5', '6', '7'],
    ),
    (
      '3x − 2 > 10',
      '3 × 5 − 2 = 13, which is greater than 10.',
      '3 × 4 − 2 = 10, which is not greater than 10.',
      '5',
      ['5', '4', '6', '7'],
    ),
    (
      '2x + 5 < 19',
      '2 × 6 + 5 = 17, which is less than 19.',
      '2 × 7 + 5 = 19, which is not less than 19.',
      '6',
      ['6', '7', '8', '9'],
    ),
    (
      '4x − 3 > 17',
      '4 × 6 − 3 = 21, which is greater than 17.',
      '4 × 5 − 3 = 17, which is not greater than 17.',
      '6',
      ['6', '5', '7', '8'],
    ),
    (
      '3x + 1 < 16',
      '3 × 4 + 1 = 13, which is less than 16.',
      '3 × 5 + 1 = 16, which is not less than 16.',
      '4',
      ['4', '5', '6', '7'],
    ),
    (
      '5x − 4 > 16',
      '5 × 5 − 4 = 21, which is greater than 16.',
      '5 × 4 − 4 = 16, which is not greater than 16.',
      '5',
      ['5', '4', '6', '7'],
    ),
    (
      '2x − 1 < 11',
      '2 × 5 − 1 = 9, which is less than 11.',
      '2 × 6 − 1 = 11, which is not less than 11.',
      '5',
      ['5', '6', '7', '8'],
    ),
    (
      '4x + 2 > 22',
      '4 × 6 + 2 = 26, which is greater than 22.',
      '4 × 5 + 2 = 22, which is not greater than 22.',
      '6',
      ['6', '5', '7', '8'],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7in${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Inequalities',
        question: 'Which number makes ${items[i].$1} true?',
        answerValue: double.parse(items[i].$4),
        answerText: items[i].$4,
        options: strOptions(items[i].$4, items[i].$5.sublist(1), 'g7in${i + 1}'),
        steps: [
          'Try a number in place of x and check it.',
          items[i].$2,
          items[i].$3,
          '${items[i].$4} makes ${items[i].$1} true.',
        ],
        hint: 'Put a number in place of x and check.',
      ),
  ];
}

List<MathExercise> _patternsInt() {
  const items = [
    (-2, 5, 6),
    (3, -4, 5),
    (-5, 3, 8),
    (10, -6, 4),
    (-1, -2, 7),
    (0, 7, 6),
    (-8, 4, 9),
    (5, -3, 10),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7pi${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Patterns with integers',
        question:
            'A pattern starts at ${fmtNum(items[i].$1.toDouble())} and changes by ${fmtNum(items[i].$2.toDouble())} each time. What is the ${ordinal(items[i].$3)} term?',
        answerValue:
            (items[i].$1 + (items[i].$3 - 1) * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 + (items[i].$3 - 1) * items[i].$2).toDouble(),
          [1, -1, 2, -2, 5],
          'g7pi${i + 1}',
        ),
        steps: [
          'The nth term is ${fmtNum(items[i].$1.toDouble())} + (n − 1) × ${fmtNum(items[i].$2.toDouble())}.',
          'For the ${ordinal(items[i].$3)} term: ${fmtNum(items[i].$1.toDouble())} + ${items[i].$3 - 1} × ${fmtNum(items[i].$2.toDouble())} = ${fmtNum((items[i].$1 + (items[i].$3 - 1) * items[i].$2).toDouble())}.',
          'The ${ordinal(items[i].$3)} term is ${fmtNum((items[i].$1 + (items[i].$3 - 1) * items[i].$2).toDouble())}.',
        ],
        hint: 'Count how many steps there are from the first term.',
      ),
  ];
}

List<MathExercise> _meanChanges() {
  const items = [
    ('4, 6, 8, 10', 7.0, '20 is added to the set', '4, 6, 8, 10, 20', 48, 5, 9.6),
    ('2, 4, 6', 4.0, '12 is added to the set', '2, 4, 6, 12', 24, 4, 6.0),
    ('5, 10, 15', 10.0, '15 is removed from the set', '5, 10', 15, 2, 7.5),
    ('3, 3, 9', 5.0, '9 is added to the set', '3, 3, 9, 9', 24, 4, 6.0),
    ('10, 20, 30', 20.0, '30 is removed from the set', '10, 20', 30, 2, 15.0),
    ('1, 2, 3, 4', 2.5, '10 is added to the set', '1, 2, 3, 4, 10', 20, 5, 4.0),
    ('8, 8, 8', 8.0, '8 is added to the set', '8, 8, 8, 8', 32, 4, 8.0),
    ('6, 12, 18', 12.0, '6 is removed from the set', '12, 18', 30, 2, 15.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7mc${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.data,
        topic: 'Mean, median, and mode changes',
        question:
            'The mean of ${items[i].$1} is ${fmtNum(items[i].$2)}. What is the new mean if ${items[i].$3}?',
        answerValue: items[i].$7,
        options: numOptions(
          items[i].$7,
          [1, -1, 2, -2, 0.5],
          'g7mc${i + 1}',
        ),
        steps: [
          'The new set is ${items[i].$4}.',
          'Add them: ${items[i].$4.replaceAll(', ', ' + ')} = ${items[i].$5}. Divide by ${items[i].$6}: ${items[i].$5} ÷ ${items[i].$6} = ${fmtNum(items[i].$7)}.',
          'The new mean is ${fmtNum(items[i].$7)}.',
        ],
        hint: 'Work out the new set first, then find its mean.',
      ),
  ];
}

List<MathExercise> _dependentEvents() {
  const items = [
    (3, 2, 'red', 'red', 3, 5, 2, 4),
    (4, 1, 'red', 'red', 4, 5, 3, 4),
    (2, 3, 'red', 'blue', 2, 5, 3, 4),
    (5, 5, 'blue', 'blue', 5, 10, 4, 9),
    (3, 3, 'blue', 'blue', 3, 6, 2, 5),
    (2, 2, 'red', 'blue', 2, 4, 2, 3),
    (4, 2, 'red', 'red', 4, 6, 3, 5),
    (1, 4, 'blue', 'blue', 4, 5, 3, 4),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7de${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.data,
        topic: 'Dependent events',
        question:
            'A bag has ${items[i].$1} red marbles and ${items[i].$2} blue marbles. Two are drawn without replacement. What is the probability of drawing ${items[i].$3} first and ${items[i].$4} second?',
        answerValue: items[i].$5 * items[i].$7 / (items[i].$6 * items[i].$8),
        answerText: fracStr(items[i].$5 * items[i].$7, items[i].$6 * items[i].$8),
        options: strOptions(
          fracStr(items[i].$5 * items[i].$7, items[i].$6 * items[i].$8),
          ['1/2', '1/3', '1/4', '1/5', '1/6', '2/5', '3/5', '2/9', '3/10']
              .where(
                (s) =>
                    s !=
                    fracStr(items[i].$5 * items[i].$7, items[i].$6 * items[i].$8),
              )
              .take(3)
              .toList(),
          'g7de${i + 1}',
        ),
        steps: [
          'First draw: ${items[i].$5} ${items[i].$3} out of ${items[i].$6}.',
          'Second draw: ${items[i].$7} ${items[i].$4} out of ${items[i].$8} left.',
          fracStr(items[i].$5 * items[i].$7, items[i].$6 * items[i].$8) ==
                  '${items[i].$5 * items[i].$7}/${items[i].$6 * items[i].$8}'
              ? '${fracStr(items[i].$5, items[i].$6)} × ${fracStr(items[i].$7, items[i].$8)} = ${fracStr(items[i].$5 * items[i].$7, items[i].$6 * items[i].$8)}.'
              : '${fracStr(items[i].$5, items[i].$6)} × ${fracStr(items[i].$7, items[i].$8)} = ${items[i].$5 * items[i].$7}/${items[i].$6 * items[i].$8} = ${fracStr(items[i].$5 * items[i].$7, items[i].$6 * items[i].$8)}.',
        ],
        hint: 'The second draw has one fewer marble in the bag.',
      ),
  ];
}

List<MathExercise> _circumference() {
  const items = [
    (true, 5, 31.4),
    (false, 10, 31.4),
    (true, 3, 18.84),
    (false, 8, 25.12),
    (true, 7, 43.96),
    (false, 20, 62.8),
    (true, 2, 12.56),
    (false, 14, 43.96),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ci${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Circumference of a circle',
        question: items[i].$1
            ? 'A circle has a radius of ${items[i].$2} cm. What is its circumference? Use 3.14 for pi.'
            : 'A circle has a diameter of ${items[i].$2} cm. What is its circumference? Use 3.14 for pi.',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [0.1, -0.1, 1, -1, 10],
          'g7ci${i + 1}',
        ),
        steps: [
          if (items[i].$1)
            'The diameter is 2 × ${items[i].$2} = ${items[i].$2 * 2}.',
          'Circumference is pi times diameter: 3.14 × ${items[i].$2 * (items[i].$1 ? 2 : 1)} = ${fmtNum(items[i].$3)}.',
          'The circumference is ${fmtNum(items[i].$3)} cm.',
        ],
        hint: 'Circumference is pi times the diameter.',
      ),
  ];
}

List<MathExercise> _cylinderSA() {
  const items = [
    (3, 10),
    (2, 5),
    (5, 4),
    (4, 6),
    (1, 10),
    (2, 8),
    (3, 5),
    (5, 10),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7cs${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Surface area of a cylinder',
        question:
            'A cylinder has a radius of ${items[i].$1} cm and a height of ${items[i].$2} cm. What is its surface area? Use 3.14 for pi.',
        answerValue: 2 * 3.14 * items[i].$1 * items[i].$1 +
            2 * 3.14 * items[i].$1 * items[i].$2,
        options: numOptions(
          2 * 3.14 * items[i].$1 * items[i].$1 +
              2 * 3.14 * items[i].$1 * items[i].$2,
          [1, -1, 10, -10, 0.5],
          'g7cs${i + 1}',
        ),
        steps: [
          'The two circles: 2 × 3.14 × ${items[i].$1}² = ${fmtNum(2 * 3.14 * items[i].$1 * items[i].$1)}.',
          'The side: 2 × 3.14 × ${items[i].$1} × ${items[i].$2} = ${fmtNum(2 * 3.14 * items[i].$1 * items[i].$2)}.',
          '${fmtNum(2 * 3.14 * items[i].$1 * items[i].$1)} + ${fmtNum(2 * 3.14 * items[i].$1 * items[i].$2)} = ${fmtNum(2 * 3.14 * items[i].$1 * items[i].$1 + 2 * 3.14 * items[i].$1 * items[i].$2)} square centimetres.',
        ],
        hint: 'Add the two circles and the side of the cylinder.',
      ),
  ];
}

List<MathExercise> _volumeCapacity() {
  const items = [
    (
      'How many millilitres are in 2.5 litres?',
      '2500 mL',
      2500.0,
      ['250 mL', '25 mL', '25000 mL'],
      '1 litre = 1000 millilitres.',
      '2.5 × 1000 = 2500.',
      'There are 2500 mL in 2.5 litres.',
    ),
    (
      'How many millilitres are in 0.75 litres?',
      '750 mL',
      750.0,
      ['75 mL', '7500 mL', '7.5 mL'],
      '1 litre = 1000 millilitres.',
      '0.75 × 1000 = 750.',
      'There are 750 mL in 0.75 litres.',
    ),
    (
      'How many millilitres are in 3 litres?',
      '3000 mL',
      3000.0,
      ['300 mL', '30 mL', '30000 mL'],
      '1 litre = 1000 millilitres.',
      '3 × 1000 = 3000.',
      'There are 3000 mL in 3 litres.',
    ),
    (
      'How many millilitres are in 1.2 litres?',
      '1200 mL',
      1200.0,
      ['120 mL', '12 mL', '12000 mL'],
      '1 litre = 1000 millilitres.',
      '1.2 × 1000 = 1200.',
      'There are 1200 mL in 1.2 litres.',
    ),
    (
      'How many litres are in 500 millilitres?',
      '0.5 L',
      0.5,
      ['5 L', '50 L', '0.05 L'],
      '1000 millilitres = 1 litre.',
      '500 ÷ 1000 = 0.5.',
      'There are 0.5 L in 500 millilitres.',
    ),
    (
      'How many litres are in 250 millilitres?',
      '0.25 L',
      0.25,
      ['2.5 L', '25 L', '0.025 L'],
      '1000 millilitres = 1 litre.',
      '250 ÷ 1000 = 0.25.',
      'There are 0.25 L in 250 millilitres.',
    ),
    (
      'How many litres are in 1750 millilitres?',
      '1.75 L',
      1.75,
      ['17.5 L', '175 L', '0.175 L'],
      '1000 millilitres = 1 litre.',
      '1750 ÷ 1000 = 1.75.',
      'There are 1.75 L in 1750 millilitres.',
    ),
    (
      'How many millilitres are in 4.5 litres?',
      '4500 mL',
      4500.0,
      ['450 mL', '45 mL', '45000 mL'],
      '1 litre = 1000 millilitres.',
      '4.5 × 1000 = 4500.',
      'There are 4500 mL in 4.5 litres.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7vc${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Volume and capacity',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4, 'g7vc${i + 1}'),
        steps: [items[i].$5, items[i].$6, items[i].$7],
        hint: '1 litre = 1000 millilitres.',
      ),
  ];
}

List<MathExercise> _transformations7() {
  const items = [
    (
      'A point at (2, 3) is flipped over the y axis. Where does it land?',
      -2,
      3,
      [(2, -3), (-2, -3), (3, 2)],
      'A flip over the y axis changes the sign of x.',
      '2 becomes −2, and y stays 3.',
    ),
    (
      'A point at (5, −1) is flipped over the y axis. Where does it land?',
      -5,
      -1,
      [(5, 1), (-5, 1), (-1, 5)],
      'A flip over the y axis changes the sign of x.',
      '5 becomes −5, and y stays −1.',
    ),
    (
      'A point at (3, 4) is flipped over the x axis. Where does it land?',
      3,
      -4,
      [(-3, 4), (-3, -4), (4, 3)],
      'A flip over the x axis changes the sign of y.',
      '4 becomes −4, and x stays 3.',
    ),
    (
      'A point at (−2, 5) is flipped over the x axis. Where does it land?',
      -2,
      -5,
      [(2, 5), (2, -5), (5, -2)],
      'A flip over the x axis changes the sign of y.',
      '5 becomes −5, and x stays −2.',
    ),
    (
      'A point at (2, 3) is turned half a turn around the origin. Where does it land?',
      -2,
      -3,
      [(2, -3), (-2, 3), (3, 2)],
      'A half turn changes the sign of both x and y.',
      '2 becomes −2 and 3 becomes −3.',
    ),
    (
      'A point at (−4, 1) is turned half a turn around the origin. Where does it land?',
      4,
      -1,
      [(-4, -1), (4, 1), (1, -4)],
      'A half turn changes the sign of both x and y.',
      '−4 becomes 4 and 1 becomes −1.',
    ),
    (
      'A point at (1, 2) is slid 3 squares to the right and 2 squares up. Where does it land?',
      4,
      4,
      [(4, 2), (1, 4), (3, 3)],
      'Sliding right changes x and sliding up changes y.',
      '1 + 3 = 4 and 2 + 2 = 4.',
    ),
    (
      'A point at (−3, −1) is slid 2 squares to the left and 3 squares down. Where does it land?',
      -5,
      -4,
      [(-5, -1), (-3, -4), (-1, -4)],
      'Sliding left changes x and sliding down changes y.',
      '−3 − 2 = −5 and −1 − 3 = −4.',
    ),
  ];
  String point(int x, int y) =>
      '(${fmtNum(x.toDouble())}, ${fmtNum(y.toDouble())})';
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7tr${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Transformations on a coordinate grid',
        question: items[i].$1,
        answerValue: 0,
        answerText: point(items[i].$2, items[i].$3),
        options: strOptions(
          point(items[i].$2, items[i].$3),
          items[i].$4.map((p) => point(p.$1, p.$2)).toList(),
          'g7tr${i + 1}',
        ),
        steps: [
          items[i].$5,
          items[i].$6,
          'The point lands at ${point(items[i].$2, items[i].$3)}.',
        ],
        hint: 'A flip changes the sign of one number. A half turn changes both.',
      ),
  ];
}

List<MathExercise> _exchange7() {
  const items = [
    (67.5, 50.0),
    (27.0, 20.0),
    (135.0, 100.0),
    (13.5, 10.0),
    (40.5, 30.0),
    (81.0, 60.0),
    (6.75, 5.0),
    (108.0, 80.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ex${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Exchange rates, Canadian to US',
        question:
            '1 US dollar = 1.35 Canadian dollars. How many US dollars is \$${fmtNum(items[i].$1)} Canadian?',
        answerValue: items[i].$2,
        answerText: '\$${fmtNum(items[i].$2)}',
        options: strOptions(
          '\$${fmtNum(items[i].$2)}',
          [
            '\$${fmtNum(items[i].$2 * 0.5)}',
            '\$${fmtNum(items[i].$2 * 1.5)}',
            '\$${fmtNum(items[i].$2 * 2)}',
          ],
          'g7ex${i + 1}',
        ),
        steps: [
          'Divide by the rate.',
          '\$${fmtNum(items[i].$1)} ÷ 1.35 = ${fmtNum(items[i].$2)}.',
          '\$${fmtNum(items[i].$1)} Canadian is \$${fmtNum(items[i].$2)} in US dollars.',
        ],
        hint: 'Divide the Canadian amount by the exchange rate.',
      ),
  ];
}

List<MathExercise> _budgets7() {
  const items = [
    (120, 85, 10),
    (200, 150, 8),
    (90, 60, 12),
    (150, 110, 6),
    (80, 55, 20),
    (300, 240, 5),
    (75, 50, 16),
    (250, 200, 4),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7bu${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Budgets for savings goals',
        question:
            'Maya earns \$${items[i].$1} a week. She spends \$${items[i].$2} and saves the rest. How much does she save in ${items[i].$3} weeks?',
        answerValue: ((items[i].$1 - items[i].$2) * items[i].$3).toDouble(),
        answerText: '\$${(items[i].$1 - items[i].$2) * items[i].$3}',
        options: strOptions(
          '\$${(items[i].$1 - items[i].$2) * items[i].$3}',
          [
            '\$${(items[i].$1 - items[i].$2) * items[i].$3 - 50}',
            '\$${(items[i].$1 - items[i].$2) * items[i].$3 + 50}',
            '\$${(items[i].$1 - items[i].$2) * items[i].$3 + 100}',
          ],
          'g7bu${i + 1}',
        ),
        steps: [
          'Each week she saves \$${items[i].$1} − \$${items[i].$2} = \$${items[i].$1 - items[i].$2}.',
          'In ${items[i].$3} weeks: ${items[i].$3} × \$${items[i].$1 - items[i].$2} = \$${(items[i].$1 - items[i].$2) * items[i].$3}.',
          'She saves \$${(items[i].$1 - items[i].$2) * items[i].$3}.',
        ],
        hint: 'Find the weekly savings first, then multiply by the weeks.',
      ),
  ];
}

List<MathExercise> _loanRates() {
  const items = [
    (5, 6, 1000),
    (4, 7, 500),
    (3, 5, 2000),
    (6, 8, 800),
    (2, 5, 1200),
    (7, 9, 600),
    (4, 6, 1500),
    (5, 9, 400),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7lr${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Comparing loan rates',
        question:
            'Bank A charges ${items[i].$1}% interest on a \$${items[i].$3} loan. Bank B charges ${items[i].$2}% on a \$${items[i].$3} loan. How much less interest does Bank A charge?',
        answerValue:
            (items[i].$3 * (items[i].$2 - items[i].$1) / 100).toDouble(),
        answerText:
            '\$${items[i].$3 * (items[i].$2 - items[i].$1) ~/ 100}',
        options: strOptions(
          '\$${items[i].$3 * (items[i].$2 - items[i].$1) ~/ 100}',
          [
            '\$${items[i].$3 * (items[i].$2 - items[i].$1) ~/ 100 - 5}',
            '\$${items[i].$3 * (items[i].$2 - items[i].$1) ~/ 100 + 5}',
            '\$${items[i].$3 * (items[i].$2 - items[i].$1) ~/ 100 + 10}',
          ],
          'g7lr${i + 1}',
        ),
        steps: [
          'Bank A: \$${items[i].$3} × ${items[i].$1}% = \$${items[i].$3 * items[i].$1 ~/ 100}.',
          'Bank B: \$${items[i].$3} × ${items[i].$2}% = \$${items[i].$3 * items[i].$2 ~/ 100}.',
          'Bank A charges \$${items[i].$3 * (items[i].$2 - items[i].$1) ~/ 100} less.',
        ],
        hint: 'Work out the interest at each bank, then find the difference.',
      ),
  ];
}

// Extra drills for the v1.0.0 topics, taking each from 4 to 8,
// and fractions with unlike denominators to 12.

List<MathExercise> _intAddSubMore() {
  const items = [
    (
      'What is 8 $minus 12?',
      'Think of a number line.',
      'Start at 8 and move 12 steps to the left.',
      '8 $minus 12 = ${minus}4.',
      -4.0,
    ),
    (
      'What is ${minus}5 $minus 7?',
      'Think of a number line.',
      'Start at ${minus}5 and move 7 steps to the left.',
      '${minus}5 $minus 7 = ${minus}12.',
      -12.0,
    ),
    (
      'What is 12 $minus (${minus}3)?',
      'Subtracting a negative is the same as adding.',
      '12 $minus (${minus}3) = 12 + 3.',
      '12 + 3 = 15.',
      15.0,
    ),
    (
      'What is ${minus}10 + 6?',
      'Think of a number line.',
      'Start at ${minus}10 and move 6 steps to the right.',
      '${minus}10 + 6 = ${minus}4.',
      -4.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7int${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Adding and subtracting integers',
        question: items[i].$1,
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g7int${i + 5}',
        ),
        steps: [items[i].$2, items[i].$3, items[i].$4],
        hint: 'Subtracting a negative is the same as adding.',
      ),
  ];
}

List<MathExercise> _fracAddUnlikeMore() {
  const items = [
    (
      'What is 3/4 + 1/6?',
      '11/12',
      11 / 12,
      ['11/12', '4/10', '5/6', '1/2'],
      [
        'Find a common bottom. Quarters and sixths both fit in twelfths.',
        '3/4 = 9/12 and 1/6 = 2/12.',
        '9/12 + 2/12 = 11/12.',
      ],
    ),
    (
      'What is 3/4 $minus 1/8?',
      '5/8',
      0.625,
      ['5/8', '1/2', '3/4', '2/8'],
      [
        'Find a common bottom. Quarters and eighths both fit in eighths.',
        '3/4 = 6/8, so the question becomes 6/8 $minus 1/8.',
        '6/8 $minus 1/8 = 5/8.',
      ],
    ),
    (
      'What is 2/5 + 1/3?',
      '11/15',
      11 / 15,
      ['11/15', '3/8', '1/2', '8/15'],
      [
        'Find a common bottom. Fifths and thirds both fit in fifteenths.',
        '2/5 = 6/15 and 1/3 = 5/15.',
        '6/15 + 5/15 = 11/15.',
      ],
    ),
    (
      'What is 4/5 $minus 1/2?',
      '3/10',
      0.3,
      ['3/10', '3/7', '1/2', '2/5'],
      [
        'Find a common bottom. Fifths and halves both fit in tenths.',
        '4/5 = 8/10 and 1/2 = 5/10.',
        '8/10 $minus 5/10 = 3/10.',
      ],
    ),
    (
      'What is 1/6 + 1/3?',
      '1/2',
      0.5,
      ['1/2', '2/9', '1/3', '2/3'],
      [
        'Find a common bottom. Sixths and thirds both fit in sixths.',
        '1/3 = 2/6, so the question becomes 1/6 + 2/6.',
        '1/6 + 2/6 = 3/6, which simplifies to 1/2.',
      ],
    ),
    (
      'What is 5/6 + 1/4?',
      '13/12',
      13 / 12,
      ['13/12', '6/10', '1/2', '11/12'],
      [
        'Find a common bottom. Sixths and quarters both fit in twelfths.',
        '5/6 = 10/12 and 1/4 = 3/12.',
        '10/12 + 3/12 = 13/12.',
      ],
    ),
    (
      'What is 7/10 $minus 1/5?',
      '1/2',
      0.5,
      ['1/2', '2/3', '2/5', '3/10'],
      [
        'Find a common bottom. Tenths and fifths both fit in tenths.',
        '1/5 = 2/10, so the question becomes 7/10 $minus 2/10.',
        '7/10 $minus 2/10 = 5/10, which simplifies to 1/2.',
      ],
    ),
    (
      'What is 3/8 + 1/2?',
      '7/8',
      0.875,
      ['7/8', '4/10', '1/2', '5/8'],
      [
        'Find a common bottom. Eighths and halves both fit in eighths.',
        '1/2 = 4/8, so the question becomes 3/8 + 4/8.',
        '3/8 + 4/8 = 7/8.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7fr${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Fractions with unlike denominators',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7fr${i + 5}'),
        steps: items[i].$5,
        hint: 'Find a common bottom first.',
      ),
  ];
}

List<MathExercise> _factorsMore() {
  const items = [
    (
      'What is the greatest common factor of 15 and 25?',
      5.0,
      [
        'List the factors of 15: 1, 3, 5, 15.',
        'List the factors of 25: 1, 5, 25.',
        'The greatest factor they share is 5.',
      ],
    ),
    (
      'What is the greatest common factor of 20 and 30?',
      10.0,
      [
        'List the factors of 20: 1, 2, 4, 5, 10, 20.',
        'List the factors of 30: 1, 2, 3, 5, 6, 10, 15, 30.',
        'The greatest factor they share is 10.',
      ],
    ),
    (
      'What is the least common multiple of 3 and 8?',
      24.0,
      [
        'List multiples of 3: 3, 6, 9, 12, 15, 18, 21, 24.',
        'List multiples of 8: 8, 16, 24.',
        'The smallest multiple they share is 24.',
      ],
    ),
    (
      'What is the least common multiple of 5 and 7?',
      35.0,
      [
        'List multiples of 5: 5, 10, 15, 20, 25, 30, 35.',
        'List multiples of 7: 7, 14, 21, 28, 35.',
        'The smallest multiple they share is 35.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7fac${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Factors and multiples',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [2, -2, 3, -3, 6],
          'g7fac${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'List them out and look for the match.',
      ),
  ];
}

List<MathExercise> _exponentsMore() {
  const items = [
    (
      'What is 7²?',
      49.0,
      [
        '7² means 7 × 7.',
        '7 × 7 = 49.',
        '7² = 49.',
      ],
    ),
    (
      'What is 11²?',
      121.0,
      [
        '11² means 11 × 11.',
        '11 × 11 = 121.',
        '11² = 121.',
      ],
    ),
    (
      'What is 2³?',
      8.0,
      [
        '2³ means 2 × 2 × 2.',
        '2 × 2 = 4, and 4 × 2 = 8.',
        '2³ = 8.',
      ],
    ),
    (
      'What is the square root of 144?',
      12.0,
      [
        'The square root asks: what number times itself is 144?',
        '12 × 12 = 144.',
        'The square root of 144 is 12.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7exp${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Exponents and square roots',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [10, -10, 5, -5, 20],
          'g7exp${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'A square means the number times itself.',
      ),
  ];
}

List<MathExercise> _rationalOrderMore() {
  const items = [
    (
      'Write 2/5 as a decimal.',
      '0.4',
      0.4,
      ['0.4', '0.25', '0.5', '0.52'],
      [
        'A fraction means division.',
        '2 ÷ 5 = 0.4.',
        '2/5 = 0.4.',
      ],
    ),
    (
      'Write 0.25 as a percent.',
      '25%',
      25.0,
      ['25%', '2.5%', '0.25%', '250%'],
      [
        'Percent means out of 100.',
        '0.25 × 100 = 25.',
        '0.25 = 25%.',
      ],
    ),
    (
      'Write 60% as a decimal.',
      '0.6',
      0.6,
      ['0.6', '6', '0.06', '60'],
      [
        'Percent means out of 100.',
        '60 ÷ 100 = 0.6.',
        '60% = 0.6.',
      ],
    ),
    (
      'Write 30% as a fraction in lowest terms.',
      '3/10',
      0.3,
      ['3/10', '30/100', '1/3', '3/5'],
      [
        'Percent means out of 100, so 30% = 30/100.',
        'Divide the top and bottom by 10.',
        '30/100 simplifies to 3/10.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7rat${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Fractions, decimals, and percents',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7rat${i + 5}'),
        steps: items[i].$5,
        hint: 'Percent means out of 100.',
      ),
  ];
}

List<MathExercise> _equation3More() {
  const items = [
    (
      '6x $minus 2 = 4x + 8',
      [
        'Subtract 4x from both sides: 2x $minus 2 = 8.',
        'Add 2 to both sides: 2x = 10.',
        'Divide both sides by 2: x = 5.',
      ],
      5.0,
    ),
    (
      '2x + 9 = 5x $minus 3',
      [
        'Subtract 2x from both sides: 9 = 3x $minus 3.',
        'Add 3 to both sides: 12 = 3x.',
        'Divide both sides by 3: x = 4.',
      ],
      4.0,
    ),
    (
      '7x + 1 = 3x + 21',
      [
        'Subtract 3x from both sides: 4x + 1 = 21.',
        'Subtract 1 from both sides: 4x = 20.',
        'Divide both sides by 4: x = 5.',
      ],
      5.0,
    ),
    (
      '5x $minus 4 = 2x + 11',
      [
        'Subtract 2x from both sides: 3x $minus 4 = 11.',
        'Add 4 to both sides: 3x = 15.',
        'Divide both sides by 3: x = 5.',
      ],
      5.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7eq${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Equations with x on both sides',
        question: 'Solve for x. ${items[i].$1}',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [1, -1, 2, -2, 10],
          'g7eq${i + 5}',
        ),
        steps: items[i].$2,
        hint: 'Get all the x terms on one side first.',
      ),
  ];
}

List<MathExercise> _proportionMore() {
  const items = [
    (
      '4 notebooks cost \$16. How much do 9 notebooks cost?',
      '\$36',
      36.0,
      ['\$36', '\$32', '\$40', '\$28'],
      [
        'Find the cost of 1 notebook: \$16 ÷ 4 = \$4.',
        'Multiply by 9: 9 × \$4 = \$36.',
        '9 notebooks cost \$36.',
      ],
    ),
    (
      'A train travels 180 km in 2 hours. How far does it travel in 7 hours at the same speed?',
      '630 km',
      630.0,
      ['630 km', '600 km', '700 km', '540 km'],
      [
        'Find the speed: 180 ÷ 2 = 90 km per hour.',
        'Multiply by 7: 7 × 90 = 630.',
        'The train travels 630 km.',
      ],
    ),
    (
      '3 tickets cost \$45. How much do 5 tickets cost?',
      '\$75',
      75.0,
      ['\$75', '\$60', '\$90', '\$65'],
      [
        'Find the cost of 1 ticket: \$45 ÷ 3 = \$15.',
        'Multiply by 5: 5 × \$15 = \$75.',
        '5 tickets cost \$75.',
      ],
    ),
    (
      'A recipe uses 3 cups of sugar for 18 cookies. How many cups are needed for 30 cookies?',
      '5',
      5.0,
      ['5', '4', '6', '7.5'],
      [
        'Find the sugar per cookie: 3 ÷ 18 = 1/6 cup.',
        'Multiply by 30: 30 × 1/6 = 5.',
        '30 cookies need 5 cups.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7prop${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Proportional relationships',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7prop${i + 5}'),
        steps: items[i].$5,
        hint: 'Find the unit rate first.',
      ),
  ];
}

List<MathExercise> _evaluateMore() {
  const items = [
    (
      'Evaluate 4x + 2 when x = 6.',
      26.0,
      [
        'Replace x with 6: 4 × 6 + 2.',
        '24 + 2 = 26.',
        'The value is 26.',
      ],
    ),
    (
      'Evaluate 5a $minus 3b when a = 4 and b = 2.',
      14.0,
      [
        'Replace a with 4 and b with 2: 5 × 4 $minus 3 × 2.',
        '20 $minus 6 = 14.',
        'The value is 14.',
      ],
    ),
    (
      'Evaluate x² $minus 5 when x = 6.',
      31.0,
      [
        'Replace x with 6: 6² $minus 5.',
        '6² = 36, so 36 $minus 5 = 31.',
        'The value is 31.',
      ],
    ),
    (
      'Evaluate 2m + 3n when m = 7 and n = 3.',
      23.0,
      [
        'Replace m with 7 and n with 3: 2 × 7 + 3 × 3.',
        '14 + 9 = 23.',
        'The value is 23.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ev${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Evaluating expressions',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g7ev${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'Put the numbers in place of the letters first.',
      ),
  ];
}

List<MathExercise> _circleGraphMore() {
  const intro =
      'A circle graph shows how 200 students get to school: 50% by bus, 25% walk, 15% by car, and 10% by bike.';
  const items = [
    (
      'How many students ride a bike?',
      20.0,
      [
        '10% of 200 students ride a bike.',
        '10% of 200 is 200 × 0.10 = 20.',
        '20 students ride a bike.',
      ],
    ),
    (
      'How many students walk or ride in a car?',
      80.0,
      [
        '25% walk and 15% ride in a car, so 40% do one of those.',
        '40% of 200 is 80.',
        '80 students walk or ride in a car.',
      ],
    ),
    (
      'How many more students take the bus than walk?',
      50.0,
      [
        '50% take the bus and 25% walk.',
        '50% of 200 is 100 and 25% of 200 is 50.',
        '100 $minus 50 = 50 more students take the bus.',
      ],
    ),
    (
      'How many students take the bus or ride a bike?',
      120.0,
      [
        '50% take the bus and 10% ride a bike, so 60% do one of those.',
        '60% of 200 is 120.',
        '120 students take the bus or ride a bike.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7cg${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.data,
        topic: 'Reading a circle graph',
        question: '$intro ${items[i].$1}',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [10, -10, 25, -25, 50],
          'g7cg${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'Turn the percent into a part of the total.',
      ),
  ];
}

List<MathExercise> _probEventsMore() {
  const items = [
    (
      'A coin is flipped and a die is rolled. What is the probability of tails and a 2?',
      '1/12',
      1 / 12,
      ['1/12', '1/8', '1/6', '2/3'],
      [
        'The probability of tails is 1/2.',
        'The probability of a 2 is 1/6.',
        'Multiply: 1/2 × 1/6 = 1/12.',
      ],
    ),
    (
      'A die is rolled and a coin is flipped. What is the probability of an odd number and heads?',
      '1/4',
      0.25,
      ['1/4', '1/2', '1/3', '1/6'],
      [
        'The probability of an odd number is 3/6, or 1/2.',
        'The probability of heads is 1/2.',
        'Multiply: 1/2 × 1/2 = 1/4.',
      ],
    ),
    (
      'Two dice are rolled. What is the probability of rolling a 3 on both?',
      '1/36',
      1 / 36,
      ['1/36', '1/12', '1/6', '2/6'],
      [
        'Each roll has a probability of 1/6 for a 3.',
        'The rolls are independent, so multiply.',
        '1/6 × 1/6 = 1/36.',
      ],
    ),
    (
      'A coin is flipped four times. What is the probability of four heads?',
      '1/16',
      1 / 16,
      ['1/16', '1/8', '1/4', '4/16'],
      [
        'Each flip has a probability of 1/2 for heads.',
        'The flips are independent, so multiply.',
        '1/2 × 1/2 × 1/2 × 1/2 = 1/16.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7pe${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.data,
        topic: 'Independent events',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7pe${i + 5}'),
        steps: items[i].$5,
        hint: 'For independent events, multiply the probabilities.',
      ),
  ];
}

List<MathExercise> _circleAreaMore() {
  const items = [
    (4, 50.24),
    (6, 113.04),
    (7, 153.86),
    (8, 200.96),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ca${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Area of a circle',
        question:
            'A circle has a radius of ${items[i].$1} cm. Use pi = 3.14. What is its area in square centimetres?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 10, -10, 3.14],
          'g7ca${i + 5}',
        ),
        steps: [
          'The area of a circle is pi times radius squared.',
          '3.14 × ${items[i].$1}² = 3.14 × ${items[i].$1 * items[i].$1} = ${fmtNum(items[i].$2)}.',
          'The area is ${fmtNum(items[i].$2)} square centimetres.',
        ],
        hint: 'Square the radius first, then multiply by pi.',
      ),
  ];
}

List<MathExercise> _cylinderVolumeMore() {
  const items = [
    (3, 5, 141.3),
    (6, 2, 226.08),
    (2, 10, 125.6),
    (5, 5, 392.5),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7cv${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Volume of a cylinder',
        question:
            'A cylinder has a radius of ${items[i].$1} cm and a height of ${items[i].$2} cm. Use pi = 3.14. What is its volume in cubic centimetres?',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [10, -10, 1, -1, 20],
          'g7cv${i + 5}',
        ),
        steps: [
          'Volume is pi times radius squared times height.',
          '3.14 × ${items[i].$1}² × ${items[i].$2} = 3.14 × ${items[i].$1 * items[i].$1} × ${items[i].$2} = ${fmtNum(items[i].$3)}.',
          'The volume is ${fmtNum(items[i].$3)} cubic centimetres.',
        ],
        hint: 'Find the area of the circle first, then multiply by the height.',
      ),
  ];
}

List<MathExercise> _dilationMore() {
  const items = [
    (
      'A photo 8 cm wide is enlarged by a scale factor of 2. How wide is the enlargement?',
      '16 cm',
      16.0,
      ['16 cm', '10 cm', '12 cm', '8 cm'],
      [
        'Multiply by the scale factor.',
        '8 × 2 = 16.',
        'The enlargement is 16 cm wide.',
      ],
    ),
    (
      'A map uses a scale of 1 cm to 10 km. A road is 6 cm on the map. How long is it in real life?',
      '60 km',
      60.0,
      ['60 km', '16 km', '50 km', '70 km'],
      [
        'Each centimetre on the map is 10 km.',
        '6 × 10 = 60.',
        'The road is 60 km long.',
      ],
    ),
    (
      'A shape is reduced by a scale factor of 1/4. A side of 20 cm becomes how long?',
      '5 cm',
      5.0,
      ['5 cm', '80 cm', '4 cm', '20 cm'],
      [
        'Multiply by the scale factor.',
        '20 × 1/4 = 5.',
        'The side becomes 5 cm.',
      ],
    ),
    (
      'A drawing is enlarged by a scale factor of 1.5. A 6 cm line becomes how long?',
      '9 cm',
      9.0,
      ['9 cm', '7.5 cm', '12 cm', '10.5 cm'],
      [
        'Multiply by the scale factor.',
        '6 × 1.5 = 9.',
        'The line becomes 9 cm.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7dil${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Scale and dilations',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7dil${i + 5}'),
        steps: items[i].$5,
        hint: 'Multiply the length by the scale factor.',
      ),
  ];
}

List<MathExercise> _exchangeMore() {
  const items = [
    (
      '1 euro = 1.45 Canadian dollars. How many Canadian dollars is 40 euros?',
      '\$58',
      58.0,
      ['\$58', '\$40', '\$60', '\$50'],
      [
        'Multiply the euros by the rate.',
        '40 × 1.45 = 58.',
        '40 euros is \$58 Canadian.',
      ],
    ),
    (
      '1 US dollar = 1.35 Canadian dollars. How many Canadian dollars is 60 US dollars?',
      '\$81',
      81.0,
      ['\$81', '\$60', '\$90', '\$75'],
      [
        'Multiply the US dollars by the rate.',
        '60 × 1.35 = 81.',
        '60 US dollars is \$81 Canadian.',
      ],
    ),
    (
      '1 British pound = 1.70 Canadian dollars. How many Canadian dollars is 30 pounds?',
      '\$51',
      51.0,
      ['\$51', '\$30', '\$60', '\$45'],
      [
        'Multiply the pounds by the rate.',
        '30 × 1.70 = 51.',
        '30 pounds is \$51 Canadian.',
      ],
    ),
    (
      'A toy costs 25 US dollars. At a rate of 1.35, how many Canadian dollars is that?',
      '\$33.75',
      33.75,
      ['\$33.75', '\$25', '\$40', '\$30'],
      [
        'Multiply the US dollars by the rate.',
        '25 × 1.35 = 33.75.',
        'The toy costs \$33.75 Canadian.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7exch${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Exchange rates',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7exch${i + 5}'),
        steps: items[i].$5,
        hint: 'Multiply by the exchange rate.',
      ),
  ];
}

List<MathExercise> _interestBorrowMore() {
  const items = [
    (
      'How much interest is paid on a \$900 loan at 4% for 1 year?',
      '\$36',
      36.0,
      ['\$36', '\$40', '\$30', '\$72'],
      [
        'Interest is the principal times the rate.',
        '\$900 × 4% = \$900 × 0.04 = \$36.',
        'The interest is \$36.',
      ],
    ),
    (
      'A savings account has \$1500 at 2% for 1 year. How much interest is earned?',
      '\$30',
      30.0,
      ['\$30', '\$36', '\$25', '\$60'],
      [
        'Interest is the principal times the rate.',
        '\$1500 × 2% = \$1500 × 0.02 = \$30.',
        'The interest is \$30.',
      ],
    ),
    (
      'A \$2500 loan at 3% for 1 year costs how much interest?',
      '\$75',
      75.0,
      ['\$75', '\$70', '\$80', '\$150'],
      [
        'Interest is the principal times the rate.',
        '\$2500 × 3% = \$2500 × 0.03 = \$75.',
        'The interest is \$75.',
      ],
    ),
    (
      'How much interest is earned on \$600 at 7% for 1 year?',
      '\$42',
      42.0,
      ['\$42', '\$36', '\$48', '\$84'],
      [
        'Interest is the principal times the rate.',
        '\$600 × 7% = \$600 × 0.07 = \$42.',
        'The interest is \$42.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ib${i + 5}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Interest on savings and loans',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7ib${i + 5}'),
        steps: items[i].$5,
        hint: 'Turn the percent into a decimal first.',
      ),
  ];
}

List<MathExercise> _mult4Digit() {
  const items = [
    (3176, 249),
    (2456, 38),
    (3729, 47),
    (2458, 376),
    (5184, 26),
    (5294, 183),
    (6937, 54),
    (6735, 428),
    (4265, 73),
    (4817, 596),
    (8512, 69),
    (9263, 354),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7m4${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Multiplying 4 digit numbers',
        question: 'What is ${items[i].$1} × ${items[i].$2}?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [
            10,
            -10,
            100,
            -100,
            -(items[i].$1 * (items[i].$2 % 10)).toDouble(),
          ],
          'g7m4${i + 1}',
        ),
        steps: multStepsBig(items[i].$1, items[i].$2),
        hint: 'Multiply by the ones, then the tens, then the hundreds, and add the parts. Line the parts up by place value.',
      ),
  ];
}
