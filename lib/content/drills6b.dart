// Grade 6 expansion drills, Ontario Mathematics 2020.
// These fill the gaps in v1.0.0: place value to one million,
// divisibility, prime factors, ratios and rates, decimals,
// and the missing algebra, data, spatial, and financial topics.
// Answers are computed from the operands, never typed twice.

import '../models.dart';
import 'builders.dart';

List<MathExercise> get grade6ExtraDrills => [
      ..._placeValue1m(),
      ..._compareMixed6(),
      ..._roundDecimals6(),
      ..._divisibility(),
      ..._primeFactors(),
      ..._mentalPercents(),
      ..._divDecimals(),
      ..._multFracWhole(),
      ..._fracOfNumber(),
      ..._multByTenths(),
      ..._divByTenths(),
      ..._ratios6(),
      ..._unitRates6(),
      ..._likeTerms6(),
      ..._inequalities6(),
      ..._patternRules6(),
      ..._medianMode6(),
      ..._probForms(),
      ..._independentEvents6(),
      ..._quadrilaterals(),
      ..._coordinate4Q(),
      ..._transformations6(),
      ..._areaTrapezoid(),
      ..._volumePrism(),
      ..._intAddMore(),
      ..._intSubMore(),
      ..._divByFractionMore(),
      ..._decMultMore(),
      ..._fracUnlikeMore(),
      ..._growingPatternMore(),
      ..._equation2More(),
      ..._expressionMore(),
      ..._meanMore(),
      ..._brokenLineMore(),
      ..._areaParaMore(),
      ..._surfaceAreaMore(),
      ..._anglesMore(),
      ..._interestMore(),
      ..._goalsMore(),
      ..._mult3Digit(),
      ..._longDivision(),
    ];

List<MathExercise> _placeValue1m() {
  const items = [
    (473205, 7, 70000, 'ten thousands'),
    (821406, 2, 20000, 'ten thousands'),
    (650930, 9, 900, 'hundreds'),
    (104872, 8, 800, 'hundreds'),
    (390482, 9, 90000, 'ten thousands'),
    (271563, 7, 70000, 'ten thousands'),
    (508214, 8, 8000, 'thousands'),
    (632749, 2, 2000, 'thousands'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6pv${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Whole numbers to 1,000,000',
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
          'g6pv${i + 1}',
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

List<MathExercise> _compareMixed6() {
  const items = [
    (
      ['−3', '0.5', '1/2', '−1'],
      '−3',
      -3.0,
      true,
      'Turn each one into a decimal: −3, 0.5, 0.5, and −1.',
      'The smallest is −3.',
    ),
    (
      ['−2', '0.25', '3/4', '−0.5'],
      '3/4',
      0.75,
      false,
      'Turn each one into a decimal: −2, 0.25, 0.75, and −0.5.',
      'The largest is 3/4.',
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
      ['−4', '−3.5', '0', '1/4'],
      '1/4',
      0.25,
      false,
      'Turn each one into a decimal: −4, −3.5, 0, and 0.25.',
      'The largest is 1/4.',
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
      ['−1.5', '3/5', '0.7', '−1'],
      '0.7',
      0.7,
      false,
      'Turn each one into a decimal: −1.5, 0.6, 0.7, and −1.',
      'The largest is 0.7.',
    ),
    (
      ['5/8', '0.6', '−0.5', '2'],
      '−0.5',
      -0.5,
      true,
      'Turn each one into a decimal: 0.625, 0.6, −0.5, and 2.',
      'The smallest is −0.5.',
    ),
    (
      ['−0.75', '1/3', '0.4', '−2'],
      '0.4',
      0.4,
      false,
      'Turn each one into a decimal: −0.75, 0.33, 0.4, and −2.',
      'The largest is 0.4.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6cm${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Comparing integers, decimals, and fractions',
        question: items[i].$4
            ? 'Which is the smallest? ${items[i].$1.join(', ')}'
            : 'Which is the largest? ${items[i].$1.join(', ')}',
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(
          items[i].$2,
          items[i].$1.where((s) => s != items[i].$2).toList(),
          'g6cm${i + 1}',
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

List<MathExercise> _roundDecimals6() {
  const items = [
    (4.73, 0, 5.0),
    (2.86, 0, 3.0),
    (7.24, 0, 7.0),
    (3.456, 2, 3.46),
    (8.674, 2, 8.67),
    (1.295, 2, 1.3),
    (5.678, 2, 5.68),
    (9.954, 2, 9.95),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6rd${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Rounding decimals',
        question: items[i].$2 == 0
            ? 'Round ${fmtNum(items[i].$1)} to the nearest whole number.'
            : 'Round ${fmtNum(items[i].$1)} to the nearest hundredth.',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          items[i].$2 == 0 ? [1, -1, 2, -2, 10] : [0.01, -0.01, 0.1, -0.1, 1],
          'g6rd${i + 1}',
        ),
        steps: [
          items[i].$2 == 0
              ? 'Look at the tenths digit.'
              : 'Look at the thousandths digit.',
          items[i].$2 == 0
              ? 'The tenths digit decides whether to round up or down.'
              : 'The thousandths digit decides whether to round up or down.',
          '${fmtNum(items[i].$1)} rounded to the nearest ${items[i].$2 == 0 ? 'whole number' : 'hundredth'} is ${fmtNum(items[i].$3)}.',
        ],
        hint: 'Look at the digit after the place you are rounding to.',
      ),
  ];
}

List<MathExercise> _divisibility() {
  const items = [
    (
      3,
      '123',
      123.0,
      ['123', '124', '125', '127'],
      'A number is divisible by 3 when its digits add to a multiple of 3.',
      '1 + 2 + 3 = 6, and 6 is a multiple of 3.',
      '123 is divisible by 3.',
    ),
    (
      4,
      '116',
      116.0,
      ['116', '114', '118', '122'],
      'A number is divisible by 4 when its last two digits make a multiple of 4.',
      '16 is a multiple of 4.',
      '116 is divisible by 4.',
    ),
    (
      6,
      '126',
      126.0,
      ['126', '124', '128', '130'],
      'A number is divisible by 6 when it is divisible by both 2 and 3.',
      '126 is even, and 1 + 2 + 6 = 9, a multiple of 3.',
      '126 is divisible by 6.',
    ),
    (
      9,
      '153',
      153.0,
      ['153', '152', '154', '155'],
      'A number is divisible by 9 when its digits add to a multiple of 9.',
      '1 + 5 + 3 = 9, and 9 is a multiple of 9.',
      '153 is divisible by 9.',
    ),
    (
      8,
      '104',
      104.0,
      ['104', '102', '106', '110'],
      'A number is divisible by 8 when its last three digits make a multiple of 8.',
      '104 is 8 × 13.',
      '104 is divisible by 8.',
    ),
    (
      5,
      '235',
      235.0,
      ['235', '232', '233', '237'],
      'A number is divisible by 5 when it ends in 0 or 5.',
      '235 ends in 5.',
      '235 is divisible by 5.',
    ),
    (
      10,
      '340',
      340.0,
      ['340', '335', '342', '345'],
      'A number is divisible by 10 when it ends in 0.',
      '340 ends in 0.',
      '340 is divisible by 10.',
    ),
    (
      2,
      '478',
      478.0,
      ['478', '477', '479', '481'],
      'A number is divisible by 2 when it is even.',
      '478 ends in 8, so it is even.',
      '478 is divisible by 2.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6dv${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Divisibility rules',
        question: 'Which number is divisible by ${items[i].$1}?',
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6dv${i + 1}'),
        steps: [items[i].$5, items[i].$6, items[i].$7],
        hint: 'Use the divisibility rule.',
      ),
  ];
}

List<MathExercise> _primeFactors() {
  const items = [
    (
      36,
      '2 × 2 × 3 × 3',
      ['2 × 2 × 3 × 3', '2 × 3 × 6', '4 × 9', '2 × 18'],
      'Break 36 into factors: 36 = 6 × 6.',
      '6 = 2 × 3, so 36 = 2 × 3 × 2 × 3.',
      '36 = 2 × 2 × 3 × 3.',
    ),
    (
      48,
      '2 × 2 × 2 × 2 × 3',
      ['2 × 2 × 2 × 2 × 3', '2 × 2 × 12', '8 × 6', '4 × 12'],
      'Break 48 into factors: 48 = 8 × 6.',
      '8 = 2 × 2 × 2 and 6 = 2 × 3.',
      '48 = 2 × 2 × 2 × 2 × 3.',
    ),
    (
      60,
      '2 × 2 × 3 × 5',
      ['2 × 2 × 3 × 5', '2 × 30', '4 × 15', '6 × 10'],
      'Break 60 into factors: 60 = 6 × 10.',
      '6 = 2 × 3 and 10 = 2 × 5.',
      '60 = 2 × 2 × 3 × 5.',
    ),
    (
      72,
      '2 × 2 × 2 × 3 × 3',
      ['2 × 2 × 2 × 3 × 3', '8 × 9', '2 × 36', '4 × 18'],
      'Break 72 into factors: 72 = 8 × 9.',
      '8 = 2 × 2 × 2 and 9 = 3 × 3.',
      '72 = 2 × 2 × 2 × 3 × 3.',
    ),
    (
      90,
      '2 × 3 × 3 × 5',
      ['2 × 3 × 3 × 5', '9 × 10', '2 × 45', '3 × 30'],
      'Break 90 into factors: 90 = 9 × 10.',
      '9 = 3 × 3 and 10 = 2 × 5.',
      '90 = 2 × 3 × 3 × 5.',
    ),
    (
      24,
      '2 × 2 × 2 × 3',
      ['2 × 2 × 2 × 3', '4 × 6', '2 × 12', '8 × 3'],
      'Break 24 into factors: 24 = 4 × 6.',
      '4 = 2 × 2 and 6 = 2 × 3.',
      '24 = 2 × 2 × 2 × 3.',
    ),
    (
      42,
      '2 × 3 × 7',
      ['2 × 3 × 7', '6 × 7', '2 × 21', '3 × 14'],
      'Break 42 into factors: 42 = 6 × 7.',
      '6 = 2 × 3 and 7 is prime.',
      '42 = 2 × 3 × 7.',
    ),
    (
      100,
      '2 × 2 × 5 × 5',
      ['2 × 2 × 5 × 5', '4 × 25', '2 × 50', '10 × 10'],
      'Break 100 into factors: 100 = 10 × 10.',
      '10 = 2 × 5, so 100 = 2 × 5 × 2 × 5.',
      '100 = 2 × 2 × 5 × 5.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6pf${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Prime factorization',
        question: 'Write ${items[i].$1} as a product of prime numbers.',
        answerValue: items[i].$1.toDouble(),
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$3.sublist(1), 'g6pf${i + 1}'),
        steps: [items[i].$4, items[i].$5, items[i].$6],
        hint: 'Keep breaking the factors down until only primes are left.',
      ),
  ];
}

List<MathExercise> _mentalPercents() {
  const items = [
    (
      'What is 10% of 240?',
      '24',
      24.0,
      ['24', '12', '48', '240'],
      '10% means one tenth.',
      '240 ÷ 10 = 24.',
      '10% of 240 is 24.',
    ),
    (
      'What is 25% of 80?',
      '20',
      20.0,
      ['20', '25', '40', '8'],
      '25% means one quarter.',
      '80 ÷ 4 = 20.',
      '25% of 80 is 20.',
    ),
    (
      'What is 50% of 360?',
      '180',
      180.0,
      ['180', '90', '360', '36'],
      '50% means one half.',
      '360 ÷ 2 = 180.',
      '50% of 360 is 180.',
    ),
    (
      'What is 5% of 200?',
      '10',
      10.0,
      ['10', '5', '20', '100'],
      '5% is half of 10%.',
      '10% of 200 is 20, and half of 20 is 10.',
      '5% of 200 is 10.',
    ),
    (
      'What is 15% of 60?',
      '9',
      9.0,
      ['9', '6', '15', '12'],
      '15% is 10% plus 5%.',
      '10% of 60 is 6 and 5% of 60 is 3, so 6 + 3 = 9.',
      '15% of 60 is 9.',
    ),
    (
      'What is 1% of 500?',
      '5',
      5.0,
      ['5', '50', '1', '10'],
      '1% means one hundredth.',
      '500 ÷ 100 = 5.',
      '1% of 500 is 5.',
    ),
    (
      'What is 25% of 240?',
      '60',
      60.0,
      ['60', '24', '120', '48'],
      '25% means one quarter.',
      '240 ÷ 4 = 60.',
      '25% of 240 is 60.',
    ),
    (
      'What is 10% of 75?',
      '7.5',
      7.5,
      ['7.5', '75', '15', '0.75'],
      '10% means one tenth.',
      '75 ÷ 10 = 7.5.',
      '10% of 75 is 7.5.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6mp${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Mental math percents',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6mp${i + 1}'),
        steps: [items[i].$5, items[i].$6, items[i].$7],
        hint: 'Think of the percent as a fraction.',
      ),
  ];
}

List<MathExercise> _divDecimals() {
  const items = [
    (4.8, 6, 0.8),
    (3.6, 4, 0.9),
    (2.5, 5, 0.5),
    (9.6, 8, 1.2),
    (7.5, 3, 2.5),
    (12.6, 6, 2.1),
    (1.8, 9, 0.2),
    (6.3, 7, 0.9),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6dd${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Dividing decimals',
        question: 'What is ${fmtNum(items[i].$1)} ÷ ${items[i].$2}?',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [0.1, -0.1, 1, -1, 0.5],
          'g6dd${i + 1}',
        ),
        steps: [
          'Divide as if there is no decimal point: ${(items[i].$1 * 10).round()} ÷ ${items[i].$2} = ${fmtNum(items[i].$3 * 10)}.',
          'Put the decimal point back: ${fmtNum(items[i].$3 * 10)} becomes ${fmtNum(items[i].$3)}.',
          '${fmtNum(items[i].$1)} ÷ ${items[i].$2} = ${fmtNum(items[i].$3)}.',
        ],
        hint: 'Divide the whole numbers first, then place the decimal point.',
      ),
  ];
}

List<MathExercise> _multFracWhole() {
  const items = [
    (3, 2, 5),
    (4, 1, 3),
    (2, 3, 4),
    (5, 2, 7),
    (3, 4, 9),
    (6, 1, 2),
    (2, 5, 6),
    (4, 3, 8),
    (5, 1, 4),
    (3, 2, 7),
    (7, 2, 9),
    (2, 4, 5),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6mf${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Multiplying fractions by a whole number',
        question: 'What is ${items[i].$1} × ${items[i].$2}/${items[i].$3}?',
        answerValue: items[i].$1 * items[i].$2 / items[i].$3,
        answerText: mixedStr(items[i].$1 * items[i].$2, items[i].$3),
        options: strOptions(
          mixedStr(items[i].$1 * items[i].$2, items[i].$3),
          [
            fracStr(items[i].$1 * items[i].$2 + 1, items[i].$3),
            fracStr(items[i].$1 * items[i].$2, items[i].$3 + 1),
            fracStr(items[i].$2, items[i].$3),
          ],
          'g6mf${i + 1}',
        ),
        steps: [
          'Multiply the top by the whole number: ${items[i].$1} × ${items[i].$2} = ${items[i].$1 * items[i].$2}.',
          'The bottom stays ${items[i].$3}, so the answer is ${fracStr(items[i].$1 * items[i].$2, items[i].$3)}.',
          items[i].$1 * items[i].$2 >= items[i].$3
              ? '${fracStr(items[i].$1 * items[i].$2, items[i].$3)} is ${mixedStr(items[i].$1 * items[i].$2, items[i].$3)}.'
              : 'The answer is ${fracStr(items[i].$1 * items[i].$2, items[i].$3)}.',
        ],
        hint: 'Multiply the top number only.',
      ),
  ];
}

List<MathExercise> _fracOfNumber() {
  const items = [
    (2, 3, 12),
    (3, 4, 20),
    (1, 5, 30),
    (2, 5, 25),
    (3, 8, 24),
    (1, 2, 18),
    (4, 5, 35),
    (2, 7, 21),
    (3, 10, 50),
    (5, 6, 30),
    (1, 4, 36),
    (2, 9, 27),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6fn${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Fraction of a whole number',
        question: 'What is ${items[i].$1}/${items[i].$2} of ${items[i].$3}?',
        answerValue: (items[i].$1 * items[i].$3 / items[i].$2),
        options: numOptions(
          (items[i].$1 * items[i].$3 / items[i].$2),
          [1, -1, 2, -2, 5],
          'g6fn${i + 1}',
        ),
        steps: [
          '${items[i].$1}/${items[i].$2} of ${items[i].$3} means ${items[i].$3} ÷ ${items[i].$2} × ${items[i].$1}.',
          '${items[i].$3} ÷ ${items[i].$2} = ${items[i].$3 ~/ items[i].$2}.',
          '${items[i].$3 ~/ items[i].$2} × ${items[i].$1} = ${items[i].$1 * items[i].$3 ~/ items[i].$2}, so ${items[i].$1}/${items[i].$2} of ${items[i].$3} is ${items[i].$1 * items[i].$3 ~/ items[i].$2}.',
        ],
        hint: 'Divide by the bottom, then multiply by the top.',
      ),
  ];
}

List<MathExercise> _multByTenths() {
  const items = [
    (345, 34.5),
    (128, 12.8),
    (250, 25.0),
    (462, 46.2),
    (720, 72.0),
    (315, 31.5),
    (508, 50.8),
    (640, 64.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6mt${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Multiplying by tenths',
        question: 'What is ${items[i].$1} × 0.1?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [0.1, -0.1, 1, -1, 10],
          'g6mt${i + 1}',
        ),
        steps: [
          'Multiplying by 0.1 moves the decimal point one place to the left.',
          '${items[i].$1} becomes ${fmtNum(items[i].$2)}.',
          '${items[i].$1} × 0.1 = ${fmtNum(items[i].$2)}.',
        ],
        hint: 'Multiplying by 0.1 is the same as dividing by 10.',
      ),
  ];
}

List<MathExercise> _divByTenths() {
  const items = [
    (12.0, 120.0),
    (7.0, 70.0),
    (25.0, 250.0),
    (3.6, 36.0),
    (8.4, 84.0),
    (15.0, 150.0),
    (2.5, 25.0),
    (9.6, 96.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6dt${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Dividing by decimal tenths',
        question: 'What is ${fmtNum(items[i].$1)} ÷ 0.1?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [10, -10, 1, -1, 100],
          'g6dt${i + 1}',
        ),
        steps: [
          'Dividing by 0.1 is the same as multiplying by 10.',
          '${fmtNum(items[i].$1)} × 10 = ${fmtNum(items[i].$2)}.',
          '${fmtNum(items[i].$1)} ÷ 0.1 = ${fmtNum(items[i].$2)}.',
        ],
        hint: 'Dividing by 0.1 makes the number bigger.',
      ),
  ];
}

List<MathExercise> _ratios6() {
  const items = [
    (3, 5, 15, 25),
    (2, 3, 12, 18),
    (1, 4, 7, 28),
    (4, 3, 20, 15),
    (5, 2, 25, 10),
    (3, 7, 21, 49),
    (2, 5, 14, 35),
    (4, 9, 16, 36),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ra${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Ratios',
        question:
            'The ratio of boys to girls is ${items[i].$1}:${items[i].$2}. There are ${items[i].$3} boys. How many girls are there?',
        answerValue: items[i].$4.toDouble(),
        options: numOptions(
          items[i].$4.toDouble(),
          [1, -1, 5, -5, 10],
          'g6ra${i + 1}',
        ),
        steps: [
          '${items[i].$1} parts is ${items[i].$3}, so 1 part is ${items[i].$3} ÷ ${items[i].$1} = ${items[i].$3 ~/ items[i].$1}.',
          '${items[i].$2} parts is ${items[i].$2} × ${items[i].$3 ~/ items[i].$1} = ${items[i].$4}.',
          'There are ${items[i].$4} girls.',
        ],
        hint: 'Find what one part is worth first.',
      ),
  ];
}

List<MathExercise> _unitRates6() {
  const items = [
    (240.0, 20.0, 12.0, 'A car travels 240 km on 20 litres. How many km per litre?'),
    (150.0, 10.0, 15.0, 'A car travels 150 km on 10 litres. How many km per litre?'),
    (320.0, 16.0, 20.0, 'A car travels 320 km on 16 litres. How many km per litre?'),
    (450.0, 25.0, 18.0, 'A car travels 450 km on 25 litres. How many km per litre?'),
    (270.0, 18.0, 15.0, 'A car travels 270 km on 18 litres. How many km per litre?'),
    (100.0, 8.0, 12.5, 'A car travels 100 km on 8 litres. How many km per litre?'),
    (196.0, 14.0, 14.0, 'A car travels 196 km on 14 litres. How many km per litre?'),
    (385.0, 35.0, 11.0, 'A car travels 385 km on 35 litres. How many km per litre?'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ur${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Unit rates',
        question: items[i].$4,
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [1, -1, 2, -2, 5],
          'g6ur${i + 1}',
        ),
        steps: [
          'Divide the distance by the litres.',
          '${fmtNum(items[i].$1)} ÷ ${fmtNum(items[i].$2)} = ${fmtNum(items[i].$3)}.',
          'The car travels ${fmtNum(items[i].$3)} km per litre.',
        ],
        hint: 'A unit rate tells you the amount for 1 of something.',
      ),
  ];
}

List<MathExercise> _likeTerms6() {
  const items = [
    ('3x + 5x', '8x', 8, 'x', 'Add the numbers in front of x: 3 + 5 = 8.'),
    ('7a − 2a', '5a', 5, 'a', 'Subtract the numbers in front of a: 7 − 2 = 5.'),
    ('4m + 6m + 2m', '12m', 12, 'm', 'Add the numbers in front of m: 4 + 6 + 2 = 12.'),
    ('9y − 4y', '5y', 5, 'y', 'Subtract the numbers in front of y: 9 − 4 = 5.'),
    ('2n + 8n', '10n', 10, 'n', 'Add the numbers in front of n: 2 + 8 = 10.'),
    ('6b + 3b − 2b', '7b', 7, 'b', 'Add and subtract the numbers in front of b: 6 + 3 − 2 = 7.'),
    ('5p − p', '4p', 4, 'p', 'p means 1p, so 5 − 1 = 4.'),
    ('3x + 2x + 4x', '9x', 9, 'x', 'Add the numbers in front of x: 3 + 2 + 4 = 9.'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6lt${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Combining like terms',
        question: 'Simplify ${items[i].$1}.',
        answerValue: 0,
        answerText: items[i].$2,
        options: strOptions(
          items[i].$2,
          [
            '${items[i].$3 + 1}${items[i].$4}',
            '${items[i].$3 - 1}${items[i].$4}',
            '${items[i].$3 + 2}${items[i].$4}',
          ],
          'g6lt${i + 1}',
        ),
        steps: [
          items[i].$5,
          'The answer is ${items[i].$2}.',
        ],
        hint: 'Only add or subtract terms with the same letter.',
      ),
  ];
}

List<MathExercise> _inequalities6() {
  const items = [
    (
      '2x + 3 < 11',
      '2 × 3 + 3 = 9, which is less than 11.',
      '2 × 4 + 3 = 11, which is not less than 11.',
      '3',
      ['3', '4', '5', '6'],
    ),
    (
      '3x − 2 > 7',
      '3 × 4 − 2 = 10, which is greater than 7.',
      '3 × 3 − 2 = 7, which is not greater than 7.',
      '4',
      ['4', '3', '5', '6'],
    ),
    (
      '2x + 5 < 15',
      '2 × 4 + 5 = 13, which is less than 15.',
      '2 × 5 + 5 = 15, which is not less than 15.',
      '4',
      ['4', '5', '6', '7'],
    ),
    (
      '4x − 3 > 9',
      '4 × 4 − 3 = 13, which is greater than 9.',
      '4 × 3 − 3 = 9, which is not greater than 9.',
      '4',
      ['4', '3', '5', '6'],
    ),
    (
      '3x + 1 < 13',
      '3 × 3 + 1 = 10, which is less than 13.',
      '3 × 4 + 1 = 13, which is not less than 13.',
      '3',
      ['3', '4', '5', '6'],
    ),
    (
      '5x − 4 > 11',
      '5 × 4 − 4 = 16, which is greater than 11.',
      '5 × 3 − 4 = 11, which is not greater than 11.',
      '4',
      ['4', '3', '5', '6'],
    ),
    (
      '2x − 1 < 9',
      '2 × 4 − 1 = 7, which is less than 9.',
      '2 × 5 − 1 = 9, which is not less than 9.',
      '4',
      ['4', '5', '6', '7'],
    ),
    (
      '4x + 2 > 18',
      '4 × 5 + 2 = 22, which is greater than 18.',
      '4 × 4 + 2 = 18, which is not greater than 18.',
      '5',
      ['5', '4', '6', '7'],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6in${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Inequalities',
        question: 'Which number makes ${items[i].$1} true?',
        answerValue: double.parse(items[i].$4),
        answerText: items[i].$4,
        options: strOptions(items[i].$4, items[i].$5.sublist(1), 'g6in${i + 1}'),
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

List<MathExercise> _patternRules6() {
  const items = [
    (3, 4, 10, 39),
    (5, 3, 8, 26),
    (2, 6, 7, 38),
    (10, 5, 6, 35),
    (1, 9, 5, 37),
    (4, 7, 9, 60),
    (6, 2, 12, 28),
    (8, 8, 4, 32),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6pr${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Pattern rules with equations',
        question:
            'A pattern grows by ${items[i].$2} each time. The first term is ${items[i].$1}. What is the ${ordinal(items[i].$3)} term?',
        answerValue: items[i].$4.toDouble(),
        options: numOptions(
          items[i].$4.toDouble(),
          [1, -1, 2, -2, 5],
          'g6pr${i + 1}',
        ),
        steps: [
          'The nth term is ${items[i].$1} + (n − 1) × ${items[i].$2}.',
          'For the ${ordinal(items[i].$3)} term: ${items[i].$1} + ${items[i].$3 - 1} × ${items[i].$2} = ${items[i].$4}.',
          'The ${ordinal(items[i].$3)} term is ${items[i].$4}.',
        ],
        hint: 'Count how many steps there are from the first term.',
      ),
  ];
}

List<MathExercise> _medianMode6() {
  const items = [
    (
      'median',
      '3, 5, 8, 9, 12',
      '8',
      8.0,
      ['5', '9', '12'],
      'Order the numbers: 3, 5, 8, 9, 12.',
      'The middle number is 8.',
      'The median is 8.',
    ),
    (
      'median',
      '2, 4, 7, 10',
      '5.5',
      5.5,
      ['4', '7', '5'],
      'Order the numbers: 2, 4, 7, 10.',
      'The two middle numbers are 4 and 7, so the median is (4 + 7) ÷ 2 = 5.5.',
      'The median is 5.5.',
    ),
    (
      'median',
      '11, 15, 19, 23, 27',
      '19',
      19.0,
      ['15', '23', '11'],
      'Order the numbers: 11, 15, 19, 23, 27.',
      'The middle number is 19.',
      'The median is 19.',
    ),
    (
      'median',
      '6, 9, 12, 15, 18, 21',
      '13.5',
      13.5,
      ['12', '15', '13'],
      'Order the numbers: 6, 9, 12, 15, 18, 21.',
      'The two middle numbers are 12 and 15, so the median is (12 + 15) ÷ 2 = 13.5.',
      'The median is 13.5.',
    ),
    (
      'mode',
      '3, 3, 5, 7, 7, 7',
      '7',
      7.0,
      ['3', '5', '9'],
      'Count how often each number appears.',
      '7 appears three times, more than any other number.',
      'The mode is 7.',
    ),
    (
      'mode',
      '2, 4, 4, 4, 6, 8',
      '4',
      4.0,
      ['2', '6', '8'],
      'Count how often each number appears.',
      '4 appears three times, more than any other number.',
      'The mode is 4.',
    ),
    (
      'mode',
      '10, 12, 12, 15, 15, 15',
      '15',
      15.0,
      ['10', '12', '18'],
      'Count how often each number appears.',
      '15 appears three times, more than any other number.',
      'The mode is 15.',
    ),
    (
      'mode',
      '1, 2, 2, 3, 3, 3',
      '3',
      3.0,
      ['1', '2', '5'],
      'Count how often each number appears.',
      '3 appears three times, more than any other number.',
      'The mode is 3.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6mm${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Median and mode',
        question: 'What is the ${items[i].$1} of these numbers? ${items[i].$2}',
        answerValue: items[i].$4,
        answerText: items[i].$3,
        options: strOptions(
          items[i].$3,
          items[i].$5,
          'g6mm${i + 1}',
        ),
        steps: [items[i].$6, items[i].$7, items[i].$8],
        hint: items[i].$1 == 'median'
            ? 'The median is the middle number when they are in order.'
            : 'The mode is the number that appears most often.',
      ),
  ];
}

List<MathExercise> _probForms() {
  const items = [
    (
      'A bag has 4 red marbles and 6 blue marbles. What is the probability of picking a red marble, as a percent?',
      '40%',
      40.0,
      ['40%', '30%', '50%', '4%'],
      'There are 4 red marbles out of 10 in all.',
      '4 ÷ 10 = 0.4.',
      'As a percent that is 40%.',
    ),
    (
      'A spinner is divided into 4 equal parts. What is the probability of landing on one part, as a decimal?',
      '0.25',
      0.25,
      ['0.25', '0.4', '0.5', '0.2'],
      'There is 1 winning part out of 4 parts in all.',
      '1 ÷ 4 = 0.25.',
      'As a decimal that is 0.25.',
    ),
    (
      'A bag has 3 red marbles out of 8 in all. What is the probability of picking a red marble, as a percent?',
      '37.5%',
      37.5,
      ['37.5%', '30%', '40%', '3.75%'],
      'There are 3 red marbles out of 8 in all.',
      '3 ÷ 8 = 0.375.',
      'As a percent that is 37.5%.',
    ),
    (
      'A spinner is divided into 5 equal parts. What is the probability of landing on two parts, as a decimal?',
      '0.4',
      0.4,
      ['0.4', '0.5', '0.2', '0.25'],
      'There are 2 winning parts out of 5 parts in all.',
      '2 ÷ 5 = 0.4.',
      'As a decimal that is 0.4.',
    ),
    (
      'A coin is flipped. What is the probability of heads, as a percent?',
      '50%',
      50.0,
      ['50%', '25%', '100%', '5%'],
      'There is 1 heads out of 2 outcomes.',
      '1 ÷ 2 = 0.5.',
      'As a percent that is 50%.',
    ),
    (
      'A die is rolled. What is the probability of rolling a 3, 4, or 5, as a decimal?',
      '0.5',
      0.5,
      ['0.5', '0.3', '0.75', '0.6'],
      'There are 3 winning outcomes out of 6 in all.',
      '3 ÷ 6 = 0.5.',
      'As a decimal that is 0.5.',
    ),
    (
      'A bag has 1 red marble out of 5 in all. What is the probability of picking a red marble, as a percent?',
      '20%',
      20.0,
      ['20%', '5%', '25%', '10%'],
      'There is 1 red marble out of 5 in all.',
      '1 ÷ 5 = 0.2.',
      'As a percent that is 20%.',
    ),
    (
      'A spinner is divided into 10 equal parts. What is the probability of landing on 7 parts, as a decimal?',
      '0.7',
      0.7,
      ['0.7', '0.07', '0.5', '0.77'],
      'There are 7 winning parts out of 10 parts in all.',
      '7 ÷ 10 = 0.7.',
      'As a decimal that is 0.7.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6pf2${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Probability as a fraction, decimal, or percent',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6pf2${i + 1}'),
        steps: [items[i].$5, items[i].$6, items[i].$7],
        hint: 'Probability is the winning outcomes divided by all outcomes.',
      ),
  ];
}

List<MathExercise> _independentEvents6() {
  const items = [
    (
      'A coin is flipped and a die is rolled. What is the probability of heads and a 3?',
      '1/12',
      'The chance of heads is 1/2.',
      'The chance of a 3 is 1/6.',
      '1/2 × 1/6 = 1/12.',
    ),
    (
      'Two coins are flipped. What is the probability of two tails?',
      '1/4',
      'The chance of tails is 1/2.',
      'The two flips do not affect each other, so multiply.',
      '1/2 × 1/2 = 1/4.',
    ),
    (
      'A die is rolled and a coin is flipped. What is the probability of a 6 and heads?',
      '1/12',
      'The chance of a 6 is 1/6.',
      'The chance of heads is 1/2.',
      '1/6 × 1/2 = 1/12.',
    ),
    (
      'A spinner has 4 equal parts with 1 red part. A coin is flipped. What is the probability of red and heads?',
      '1/8',
      'The chance of red is 1/4.',
      'The chance of heads is 1/2.',
      '1/4 × 1/2 = 1/8.',
    ),
    (
      'Two dice are rolled. What is the probability of rolling a 5 on both?',
      '1/36',
      'The chance of a 5 is 1/6.',
      'The two rolls do not affect each other, so multiply.',
      '1/6 × 1/6 = 1/36.',
    ),
    (
      'A coin is flipped and a die is rolled. What is the probability of tails and an even number?',
      '1/4',
      'The chance of tails is 1/2.',
      'The chance of an even number is 3/6, or 1/2.',
      '1/2 × 1/2 = 1/4.',
    ),
    (
      'A spinner has 3 equal parts with 1 blue part. A die is rolled. What is the probability of blue and a 2?',
      '1/18',
      'The chance of blue is 1/3.',
      'The chance of a 2 is 1/6.',
      '1/3 × 1/6 = 1/18.',
    ),
    (
      'Two coins are flipped. What is the probability of one heads and one tails?',
      '1/2',
      'There are 4 possible pairs: HH, HT, TH, TT.',
      '2 of the 4 pairs have one heads and one tails.',
      'The probability is 2/4, or 1/2.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ie${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Independent events',
        question: items[i].$1,
        answerValue: 0,
        answerText: items[i].$2,
        options: strOptions(
          items[i].$2,
          ['1/2', '1/3', '1/4', '1/6', '1/8', '1/12', '1/18', '1/36']
              .where((s) => s != items[i].$2)
              .take(3)
              .toList(),
          'g6ie${i + 1}',
        ),
        steps: [items[i].$3, items[i].$4, items[i].$5],
        hint: 'Multiply the chances together when the events are independent.',
      ),
  ];
}

List<MathExercise> _quadrilaterals() {
  const items = [
    (
      'Which quadrilateral has all sides equal and all angles 90°?',
      'Square',
      ['Square', 'Rectangle', 'Rhombus', 'Trapezoid'],
      'The shape has four equal sides.',
      'Its angles are all 90°.',
      'The answer is Square.',
    ),
    (
      'Which quadrilateral has opposite sides equal and all angles 90°, but is not a square?',
      'Rectangle',
      ['Rectangle', 'Square', 'Rhombus', 'Kite'],
      'The shape has opposite sides equal.',
      'Its angles are all 90°, but its sides are not all equal.',
      'The answer is Rectangle.',
    ),
    (
      'Which quadrilateral has all sides equal but its angles are not 90°?',
      'Rhombus',
      ['Rhombus', 'Square', 'Rectangle', 'Trapezoid'],
      'The shape has four equal sides.',
      'Its angles are not 90°.',
      'The answer is Rhombus.',
    ),
    (
      'Which quadrilateral has both pairs of opposite sides parallel and equal?',
      'Parallelogram',
      ['Parallelogram', 'Trapezoid', 'Kite', 'Rectangle'],
      'The shape has two pairs of parallel sides.',
      'The opposite sides are equal.',
      'The answer is Parallelogram.',
    ),
    (
      'Which quadrilateral has exactly one pair of parallel sides?',
      'Trapezoid',
      ['Trapezoid', 'Parallelogram', 'Rectangle', 'Rhombus'],
      'The shape has four sides.',
      'Only one pair of opposite sides is parallel.',
      'The answer is Trapezoid.',
    ),
    (
      'Which quadrilateral has two pairs of adjacent sides equal?',
      'Kite',
      ['Kite', 'Square', 'Trapezoid', 'Parallelogram'],
      'The shape has four sides.',
      'The equal sides are next to each other, not opposite.',
      'The answer is Kite.',
    ),
    (
      'Which quadrilateral has opposite sides parallel, opposite sides equal, and opposite angles equal?',
      'Parallelogram',
      ['Parallelogram', 'Rectangle', 'Kite', 'Trapezoid'],
      'The shape has two pairs of parallel sides.',
      'Opposite sides and opposite angles match.',
      'The answer is Parallelogram.',
    ),
    (
      'Which quadrilateral has four equal sides and its diagonals cross at 90°?',
      'Rhombus',
      ['Rhombus', 'Rectangle', 'Square', 'Trapezoid'],
      'The shape has four equal sides.',
      'Its diagonals cross at 90°.',
      'The answer is Rhombus.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6qu${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Quadrilaterals',
        question: items[i].$1,
        answerValue: 0,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$3.sublist(1), 'g6qu${i + 1}'),
        steps: [items[i].$4, items[i].$5, items[i].$6],
        hint: 'Think about the sides and the angles.',
      ),
  ];
}

List<MathExercise> _coordinate4Q() {
  const items = [
    (-3, 2),
    (4, -5),
    (-2, -4),
    (5, 3),
    (-1, -1),
    (6, -2),
    (-4, 6),
    (3, 0),
  ];
  String point(int x, int y) =>
      '(${fmtNum(x.toDouble())}, ${fmtNum(y.toDouble())})';
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6cq${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Coordinate grid in four quadrants',
        question:
            'Which point is at ${point(items[i].$1, items[i].$2)} on the coordinate grid?',
        answerValue: 0,
        answerText: point(items[i].$1, items[i].$2),
        options: () {
          final answer = point(items[i].$1, items[i].$2);
          final candidates = <String>[
            point(-items[i].$1, items[i].$2),
            point(items[i].$1, -items[i].$2),
            point(-items[i].$1, -items[i].$2),
            point(0, 0),
            point(1, 1),
            point(-1, -1),
            point(2, -2),
          ];
          final picked = <String>[];
          for (final c in candidates) {
            if (c != answer && !picked.contains(c)) picked.add(c);
            if (picked.length == 3) break;
          }
          return strOptions(answer, picked, 'g6cq${i + 1}');
        }(),
        steps: [
          'The first number is x. ${fmtNum(items[i].$1.toDouble())} is ${items[i].$1 < 0 ? 'to the left of 0' : items[i].$1 == 0 ? 'on the y axis' : 'to the right of 0'}.',
          'The second number is y. ${fmtNum(items[i].$2.toDouble())} is ${items[i].$2 < 0 ? 'below 0' : items[i].$2 == 0 ? 'on the x axis' : 'above 0'}.',
          'The point is ${point(items[i].$1, items[i].$2)}.',
        ],
        hint: 'The first number is x, the second is y.',
      ),
  ];
}

List<MathExercise> _transformations6() {
  const items = [
    (
      'A point at (2, 3) is slid 4 squares to the left. Where does it land?',
      -2,
      3,
      'Sliding left changes x.',
      '2 − 4 = −2, and y stays 3.',
    ),
    (
      'A point at (−1, 5) is slid 3 squares to the right. Where does it land?',
      2,
      5,
      'Sliding right changes x.',
      '−1 + 3 = 2, and y stays 5.',
    ),
    (
      'A point at (3, −2) is slid 5 squares up. Where does it land?',
      3,
      3,
      'Sliding up changes y.',
      '−2 + 5 = 3, and x stays 3.',
    ),
    (
      'A point at (−4, 1) is slid 3 squares down. Where does it land?',
      -4,
      -2,
      'Sliding down changes y.',
      '1 − 3 = −2, and x stays −4.',
    ),
    (
      'A point at (5, −5) is slid 6 squares to the left. Where does it land?',
      -1,
      -5,
      'Sliding left changes x.',
      '5 − 6 = −1, and y stays −5.',
    ),
    (
      'A point at (−3, −3) is slid 6 squares up. Where does it land?',
      -3,
      3,
      'Sliding up changes y.',
      '−3 + 6 = 3, and x stays −3.',
    ),
    (
      'A point at (1, 1) is slid 5 squares to the right. Where does it land?',
      6,
      1,
      'Sliding right changes x.',
      '1 + 5 = 6, and y stays 1.',
    ),
    (
      'A point at (−2, 4) is slid 6 squares down. Where does it land?',
      -2,
      -2,
      'Sliding down changes y.',
      '4 − 6 = −2, and x stays −2.',
    ),
  ];
  String point(int x, int y) =>
      '(${fmtNum(x.toDouble())}, ${fmtNum(y.toDouble())})';
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6tr${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Transformations',
        question: items[i].$1,
        answerValue: 0,
        answerText: point(items[i].$2, items[i].$3),
        options: strOptions(
          point(items[i].$2, items[i].$3),
          [
            point(items[i].$2 + 1, items[i].$3),
            point(items[i].$2, items[i].$3 + 1),
            point(items[i].$2 - 1, items[i].$3),
          ],
          'g6tr${i + 1}',
        ),
        steps: [
          items[i].$4,
          items[i].$5,
          'The point lands at ${point(items[i].$2, items[i].$3)}.',
        ],
        hint: 'Sliding left or right changes x. Sliding up or down changes y.',
      ),
  ];
}

List<MathExercise> _areaTrapezoid() {
  const items = [
    (8, 6, 5, 35),
    (10, 4, 6, 42),
    (12, 8, 3, 30),
    (9, 5, 4, 28),
    (14, 6, 5, 50),
    (7, 3, 8, 40),
    (11, 9, 2, 20),
    (16, 10, 4, 52),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6at${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Area of a trapezoid',
        question:
            'A trapezoid has bases ${items[i].$1} cm and ${items[i].$2} cm and a height of ${items[i].$3} cm. What is its area?',
        answerValue: items[i].$4.toDouble(),
        options: numOptions(
          items[i].$4.toDouble(),
          [5, -5, 10, -10, 2],
          'g6at${i + 1}',
        ),
        steps: [
          'Add the two bases: ${items[i].$1} + ${items[i].$2} = ${items[i].$1 + items[i].$2}.',
          'Halve it and multiply by the height: ${items[i].$1 + items[i].$2} ÷ 2 × ${items[i].$3} = ${items[i].$4}.',
          'The area is ${items[i].$4} square centimetres.',
        ],
        hint: 'Area of a trapezoid is the average of the bases times the height.',
      ),
  ];
}

List<MathExercise> _volumePrism() {
  const items = [
    (5, 4, 3, 60),
    (6, 6, 6, 216),
    (8, 3, 4, 96),
    (10, 5, 2, 100),
    (7, 4, 5, 140),
    (12, 3, 3, 108),
    (9, 9, 2, 162),
    (4, 4, 10, 160),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6vp${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Volume of a rectangular prism',
        question:
            'A rectangular prism is ${items[i].$1} cm long, ${items[i].$2} cm wide, and ${items[i].$3} cm high. What is its volume?',
        answerValue: items[i].$4.toDouble(),
        options: numOptions(
          items[i].$4.toDouble(),
          [10, -10, 20, -20, 5],
          'g6vp${i + 1}',
        ),
        steps: [
          'Volume is length times width times height.',
          '${items[i].$1} × ${items[i].$2} × ${items[i].$3} = ${items[i].$4}.',
          'The volume is ${items[i].$4} cubic centimetres.',
        ],
        hint: 'Multiply all three sides together.',
      ),
  ];
}

// Extra drills for the v1.0.0 topics, taking each from 4 to 8,
// and dividing by a fraction and fractions with unlike
// denominators to 12.

List<MathExercise> _intAddMore() {
  const items = [
    (-2, 7, 'Start at ${minus}2 on a number line and move 7 steps to the right.', 5.0),
    (8, -3, 'Start at 8 on a number line and move 3 steps to the left.', 5.0),
    (-9, -2, 'Start at ${minus}9 on a number line and move 2 steps to the left.', -11.0),
    (10, -15, 'Start at 10 on a number line and move 15 steps to the left.', -5.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ia${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Adding integers',
        question:
            'What is ${fmtNum(items[i].$1.toDouble())} + ${fmtNum(items[i].$2.toDouble())}?',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [1, -1, 2, -2, 10],
          'g6ia${i + 5}',
        ),
        steps: [
          'Think of a number line.',
          items[i].$3,
          '${fmtNum(items[i].$1.toDouble())} + ${fmtNum(items[i].$2.toDouble())} = ${fmtNum(items[i].$4)}.',
        ],
        hint: 'Adding a positive moves right. Adding a negative moves left.',
      ),
  ];
}

List<MathExercise> _intSubMore() {
  const items = [
    (
      'What is 5 $minus 9?',
      'Think of a number line.',
      'Start at 5 and move 9 steps to the left.',
      '5 $minus 9 = ${minus}4.',
      -4.0,
    ),
    (
      'What is ${minus}6 $minus 2?',
      'Think of a number line.',
      'Start at ${minus}6 and move 2 steps to the left.',
      '${minus}6 $minus 2 = ${minus}8.',
      -8.0,
    ),
    (
      'What is 9 $minus (${minus}5)?',
      'Subtracting a negative is the same as adding.',
      '9 $minus (${minus}5) = 9 + 5.',
      '9 + 5 = 14.',
      14.0,
    ),
    (
      'What is ${minus}8 $minus (${minus}3)?',
      'Subtracting a negative is the same as adding.',
      '${minus}8 $minus (${minus}3) = ${minus}8 + 3.',
      '${minus}8 + 3 = ${minus}5.',
      -5.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6is${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Subtracting integers',
        question: items[i].$1,
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g6is${i + 5}',
        ),
        steps: [items[i].$2, items[i].$3, items[i].$4],
        hint: 'Subtracting a negative is the same as adding.',
      ),
  ];
}

List<MathExercise> _divByFractionMore() {
  const items = [
    (6, 3, 'thirds', 'third'),
    (2, 5, 'fifths', 'fifth'),
    (7, 2, 'halves', 'half'),
    (3, 8, 'eighths', 'eighth'),
    (8, 4, 'quarters', 'quarter'),
    (5, 3, 'thirds', 'third'),
    (9, 6, 'sixths', 'sixth'),
    (4, 10, 'tenths', 'tenth'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6df${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Dividing by a fraction',
        question: 'What is ${items[i].$1} ÷ 1/${items[i].$2}?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [2, -2, 4, -4, 1],
          'g6df${i + 5}',
        ),
        steps: [
          'Ask how many ${items[i].$3} fit in ${items[i].$1} wholes.',
          'Each whole has ${items[i].$2} ${items[i].$3}, so ${items[i].$1} × ${items[i].$2} = ${items[i].$1 * items[i].$2}.',
          '${items[i].$1} ÷ 1/${items[i].$2} = ${items[i].$1 * items[i].$2}.',
        ],
        hint: 'Count how many small pieces fit in each whole.',
      ),
  ];
}

List<MathExercise> _decMultMore() {
  const items = [
    ('1.5', '6', '15', '6', '90', 1, '9', 9.0),
    ('0.25', '4', '25', '4', '100', 2, '1', 1.0),
    ('2.4', '5', '24', '5', '120', 1, '12', 12.0),
    ('0.6', '7', '6', '7', '42', 1, '4.2', 4.2),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6dm${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Multiplying decimals',
        question: 'What is ${items[i].$1} × ${items[i].$2}?',
        answerValue: items[i].$8,
        options: numOptions(
          items[i].$8,
          [0.1, -0.1, 1, -1, 10],
          'g6dm${i + 5}',
        ),
        steps: [
          'Multiply as if there is no decimal point: ${items[i].$3} × ${items[i].$4} = ${items[i].$5}.',
          'Put the decimal point back. There ${items[i].$6 == 1 ? 'is 1 decimal place' : 'are ${items[i].$6} decimal places'}, so the answer is ${items[i].$7}.',
          '${items[i].$1} × ${items[i].$2} = ${items[i].$7}.',
        ],
        hint: 'Multiply the whole numbers first, then place the decimal point.',
      ),
  ];
}

List<MathExercise> _fracUnlikeMore() {
  const items = [
    (
      'What is 1/2 $minus 1/4?',
      '1/4',
      0.25,
      ['1/4', '1/2', '3/4', '1/8'],
      [
        'Find a common bottom. Halves and quarters both fit in quarters.',
        '1/2 = 2/4, so the question becomes 2/4 $minus 1/4.',
        '2/4 $minus 1/4 = 1/4.',
      ],
    ),
    (
      'What is 1/3 + 1/2?',
      '5/6',
      5 / 6,
      ['5/6', '2/5', '1/2', '5/12'],
      [
        'Find a common bottom. Thirds and halves both fit in sixths.',
        '1/3 = 2/6 and 1/2 = 3/6.',
        '2/6 + 3/6 = 5/6.',
      ],
    ),
    (
      'What is 3/4 $minus 1/3?',
      '5/12',
      5 / 12,
      ['5/12', '1/2', '2/7', '3/4'],
      [
        'Find a common bottom. Quarters and thirds both fit in twelfths.',
        '3/4 = 9/12 and 1/3 = 4/12.',
        '9/12 $minus 4/12 = 5/12.',
      ],
    ),
    (
      'What is 2/5 + 1/10?',
      '1/2',
      0.5,
      ['1/2', '3/15', '3/5', '1/10'],
      [
        'Find a common bottom. Fifths and tenths both fit in tenths.',
        '2/5 = 4/10, so the question becomes 4/10 + 1/10.',
        '4/10 + 1/10 = 5/10, which simplifies to 1/2.',
      ],
    ),
    (
      'What is 5/6 $minus 1/4?',
      '7/12',
      7 / 12,
      ['7/12', '1/2', '4/10', '1/3'],
      [
        'Find a common bottom. Sixths and quarters both fit in twelfths.',
        '5/6 = 10/12 and 1/4 = 3/12.',
        '10/12 $minus 3/12 = 7/12.',
      ],
    ),
    (
      'What is 1/8 + 3/4?',
      '7/8',
      0.875,
      ['7/8', '4/12', '1/2', '5/8'],
      [
        'Find a common bottom. Eighths and quarters both fit in eighths.',
        '3/4 = 6/8, so the question becomes 1/8 + 6/8.',
        '1/8 + 6/8 = 7/8.',
      ],
    ),
    (
      'What is 7/8 $minus 1/4?',
      '5/8',
      0.625,
      ['5/8', '6/8', '1/2', '3/8'],
      [
        'Find a common bottom. Eighths and quarters both fit in eighths.',
        '1/4 = 2/8, so the question becomes 7/8 $minus 2/8.',
        '7/8 $minus 2/8 = 5/8.',
      ],
    ),
    (
      'What is 2/3 + 1/5?',
      '13/15',
      13 / 15,
      ['13/15', '3/8', '1/2', '11/15'],
      [
        'Find a common bottom. Thirds and fifths both fit in fifteenths.',
        '2/3 = 10/15 and 1/5 = 3/15.',
        '10/15 + 3/15 = 13/15.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6fu${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Fractions with unlike denominators',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6fu${i + 5}'),
        steps: items[i].$5,
        hint: 'Find a common bottom first.',
      ),
  ];
}

List<MathExercise> _growingPatternMore() {
  const items = [
    ('6, 12, 18, 24', 6, '6n', 9, 54.0, '6 × 9 = 54'),
    ('3, 7, 11, 15', 4, '4n $minus 1', 9, 35.0, '4 × 9 $minus 1 = 35'),
    ('5, 8, 11, 14', 3, '3n + 2', 6, 20.0, '3 × 6 + 2 = 20'),
    ('7, 14, 21, 28', 7, '7n', 5, 35.0, '7 × 5 = 35'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6gp${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Growing patterns',
        question:
            'What is the ${ordinal(items[i].$4)} term in this pattern? ${items[i].$1}, ...',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [3, -3, 10, -10, 1],
          'g6gp${i + 5}',
        ),
        steps: [
          'The pattern grows by ${items[i].$2} each time.',
          'The nth term is ${items[i].$3}.',
          'The ${ordinal(items[i].$4)} term is ${items[i].$6}.',
        ],
        hint: 'Find how much the pattern grows by each time.',
      ),
  ];
}

List<MathExercise> _equation2More() {
  const items = [
    (3, 4, '+', 16, 4.0),
    (2, 5, minus, 9, 7.0),
    (6, 3, '+', 21, 3.0),
    (4, 2, minus, 14, 4.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6eq${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Two step equations',
        question:
            'Solve for x. ${items[i].$1}x ${items[i].$3} ${items[i].$2} = ${items[i].$4}',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g6eq${i + 5}',
        ),
        steps: [
          if (items[i].$3 == '+')
            'Subtract ${items[i].$2} from both sides: ${items[i].$1}x = ${items[i].$4 - items[i].$2}.'
          else
            'Add ${items[i].$2} to both sides: ${items[i].$1}x = ${items[i].$4 + items[i].$2}.',
          'Divide both sides by ${items[i].$1}: x = ${fmtNum(items[i].$5)}.',
          'x = ${fmtNum(items[i].$5)}.',
        ],
        hint: 'Undo the addition or subtraction first, then undo the multiplication.',
      ),
  ];
}

List<MathExercise> _expressionMore() {
  const items = [
    (
      '2a + 5',
      'a = 3',
      '2 × 3 + 5',
      '6 + 5 = 11',
      'The value is 11.',
      11.0,
    ),
    (
      '6x $minus 4',
      'x = 7',
      '6 × 7 $minus 4',
      '42 $minus 4 = 38',
      'The value is 38.',
      38.0,
    ),
    (
      '3n + 2n',
      'n = 5',
      '3 × 5 + 2 × 5',
      '15 + 10 = 25',
      'The value is 25.',
      25.0,
    ),
    (
      '10m $minus 6',
      'm = 4',
      '10 × 4 $minus 6',
      '40 $minus 6 = 34',
      'The value is 34.',
      34.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ex${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Evaluating expressions',
        question: 'Evaluate ${items[i].$1} when ${items[i].$2}.',
        answerValue: items[i].$6,
        options: numOptions(
          items[i].$6,
          [1, -1, 2, -2, 10],
          'g6ex${i + 5}',
        ),
        steps: [
          'Replace the letter with its value: ${items[i].$3}.',
          items[i].$4,
          items[i].$5,
        ],
        hint: 'Put the number in place of the letter first.',
      ),
  ];
}

List<MathExercise> _meanMore() {
  const items = [
    ([3, 6, 9, 12], 7.5),
    ([8, 8, 12, 12], 10.0),
    ([15, 20, 25, 40], 25.0),
    ([2, 4, 6, 8, 10], 6.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6mean${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Mean average',
        question:
            'What is the mean of ${items[i].$1.join(', ')}?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g6mean${i + 5}',
        ),
        steps: [
          'Add all the numbers: ${items[i].$1.join(' + ')} = ${items[i].$1.reduce((a, b) => a + b)}.',
          'Divide by how many numbers there are: ${items[i].$1.reduce((a, b) => a + b)} ÷ ${items[i].$1.length} = ${fmtNum(items[i].$2)}.',
          'The mean is ${fmtNum(items[i].$2)}.',
        ],
        hint: 'Add them all up, then divide by how many there are.',
      ),
  ];
}

List<MathExercise> _brokenLineMore() {
  const intro =
      'A broken line graph shows the temperature at noon each day: Monday 12°C, Tuesday 15°C, Wednesday 18°C, Thursday 14°C, Friday 20°C.';
  const items = [
    (
      'What was the temperature on Tuesday?',
      15.0,
      [
        'Find Tuesday on the graph.',
        'The point sits at 15.',
        'The temperature on Tuesday was 15°C.',
      ],
    ),
    (
      'What was the temperature on Friday?',
      20.0,
      [
        'Find Friday on the graph.',
        'The point sits at 20.',
        'The temperature on Friday was 20°C.',
      ],
    ),
    (
      'How much did the temperature rise from Tuesday to Wednesday?',
      3.0,
      [
        'Tuesday was 15°C and Wednesday was 18°C.',
        '18 $minus 15 = 3.',
        'The temperature rose 3 degrees.',
      ],
    ),
    (
      'How much did the temperature rise from Thursday to Friday?',
      6.0,
      [
        'Thursday was 14°C and Friday was 20°C.',
        '20 $minus 14 = 6.',
        'The temperature rose 6 degrees.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6bl${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Reading a broken line graph',
        question: '$intro ${items[i].$1}',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g6bl${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'Read the value for each day first.',
      ),
  ];
}

List<MathExercise> _areaParaMore() {
  const items = [
    (9, 6),
    (11, 8),
    (6, 13),
    (20, 3),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6area${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Area of a parallelogram',
        question:
            'A parallelogram has a base of ${items[i].$1} cm and a height of ${items[i].$2} cm. What is its area in square centimetres?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [5, -5, 10, -10, 2],
          'g6area${i + 5}',
        ),
        steps: [
          'The area of a parallelogram is base times height.',
          '${items[i].$1} × ${items[i].$2} = ${items[i].$1 * items[i].$2}.',
          'The area is ${items[i].$1 * items[i].$2} square centimetres.',
        ],
        hint: 'Area is base times height.',
      ),
  ];
}

List<MathExercise> _surfaceAreaMore() {
  const items = [
    (3, 3, 3),
    (8, 5, 2),
    (7, 3, 4),
    (12, 4, 4),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6sa${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Surface area of a rectangular prism',
        question:
            'A rectangular prism is ${items[i].$1} cm long, ${items[i].$2} cm wide, and ${items[i].$3} cm tall. What is its surface area in square centimetres?',
        answerValue:
            (2 * (items[i].$1 * items[i].$2 +
                    items[i].$1 * items[i].$3 +
                    items[i].$2 * items[i].$3))
                .toDouble(),
        options: numOptions(
          (2 * (items[i].$1 * items[i].$2 +
                  items[i].$1 * items[i].$3 +
                  items[i].$2 * items[i].$3))
              .toDouble(),
          [10, -10, 4, -4, 20],
          'g6sa${i + 5}',
        ),
        steps: [
          'Surface area is the total of all six faces.',
          'Front and back: 2 × (${items[i].$1} × ${items[i].$2}) = ${2 * items[i].$1 * items[i].$2}.',
          'Top and bottom: 2 × (${items[i].$1} × ${items[i].$3}) = ${2 * items[i].$1 * items[i].$3}.',
          'Sides: 2 × (${items[i].$2} × ${items[i].$3}) = ${2 * items[i].$2 * items[i].$3}.',
          '${2 * items[i].$1 * items[i].$2} + ${2 * items[i].$1 * items[i].$3} + ${2 * items[i].$2 * items[i].$3} = ${2 * (items[i].$1 * items[i].$2 + items[i].$1 * items[i].$3 + items[i].$2 * items[i].$3)} square centimetres.',
        ],
        hint: 'Add up all six faces. Opposite faces match.',
      ),
  ];
}

List<MathExercise> _anglesMore() {
  const items = [
    ('complementary', 30, 90, 60),
    ('supplementary', 130, 180, 50),
    ('complementary', 10, 90, 80),
    ('supplementary', 100, 180, 80),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ang${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Complementary and supplementary angles',
        question:
            'Two angles are ${items[i].$1}. One is ${items[i].$2}°. What is the other angle?',
        answerValue: items[i].$4.toDouble(),
        answerText: '${items[i].$4}°',
        options: strOptions(
          '${items[i].$4}°',
          [
            '${items[i].$4 + 10}°',
            '${items[i].$4 - 10}°',
            '${items[i].$2}°',
          ],
          'g6ang${i + 5}',
        ),
        steps: [
          '${items[i].$1 == 'complementary' ? 'Complementary' : 'Supplementary'} angles add to ${items[i].$3}°.',
          '${items[i].$3} $minus ${items[i].$2} = ${items[i].$4}.',
          'The other angle is ${items[i].$4}°.',
        ],
        hint: 'Complementary angles add to 90. Supplementary angles add to 180.',
      ),
  ];
}

List<MathExercise> _interestMore() {
  const items = [
    (500, 6, 30.0),
    (1000, 5, 50.0),
    (300, 8, 24.0),
    (700, 4, 28.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6int${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.financial,
        topic: 'Simple interest',
        question:
            'How much simple interest is earned on \$${items[i].$1} at ${items[i].$2}% for 1 year?',
        answerValue: items[i].$3,
        answerText: '\$${fmtNum(items[i].$3)}',
        options: strOptions(
          '\$${fmtNum(items[i].$3)}',
          [
            '\$${fmtNum(items[i].$3 + 5)}',
            '\$${fmtNum(items[i].$3 - 5)}',
            '\$${fmtNum(items[i].$3 * 2)}',
          ],
          'g6int${i + 5}',
        ),
        steps: [
          'Interest is the principal times the rate.',
          '\$${items[i].$1} × ${items[i].$2}% = \$${items[i].$1} × 0.0${items[i].$2} = \$${fmtNum(items[i].$3)}.',
          'The interest is \$${fmtNum(items[i].$3)}.',
        ],
        hint: 'Turn the percent into a decimal first.',
      ),
  ];
}

List<MathExercise> _goalsMore() {
  const items = [
    (
      'Ben wants to save \$180 in 6 weeks. How much must he save each week?',
      '\$30',
      30.0,
      ['\$30', '\$20', '\$36', '\$25'],
      [
        'Divide the total by the number of weeks.',
        '\$180 ÷ 6 = \$30.',
        'Ben must save \$30 each week.',
      ],
    ),
    (
      'A bike costs \$240. Mia saves \$20 a week. How many weeks until she can buy it?',
      '12',
      12.0,
      ['12', '10', '14', '8'],
      [
        'Divide the cost by the weekly savings.',
        '\$240 ÷ \$20 = 12.',
        'Mia needs 12 weeks.',
      ],
    ),
    (
      'Noah needs \$350 for a camp. He has \$150 saved. How much more does he need?',
      '\$200',
      200.0,
      ['\$200', '\$150', '\$500', '\$250'],
      [
        'Subtract what he has from what he needs.',
        '\$350 $minus \$150 = \$200.',
        'Noah needs \$200 more.',
      ],
    ),
    (
      'A gym charges a \$15 fee plus \$8 a month. How much does a year cost?',
      '\$111',
      111.0,
      ['\$111', '\$96', '\$120', '\$100'],
      [
        'Twelve months cost 12 × \$8 = \$96.',
        'Add the fee: \$96 + \$15 = \$111.',
        'A year costs \$111.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6goal${i + 5}',
        grade: GradeLevel.six,
        strand: Strand.financial,
        topic: 'Saving goals',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6goal${i + 5}'),
        steps: items[i].$5,
        hint: 'Work out what happens each week or month first.',
      ),
  ];
}

List<MathExercise> _mult3Digit() {
  const items = [
    (486, 37),
    (317, 249),
    (257, 46),
    (428, 356),
    (634, 28),
    (563, 274),
    (379, 54),
    (691, 385),
    (512, 63),
    (254, 467),
    (745, 29),
    (836, 192),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6m3${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Multiplying 3 digit numbers',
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
          'g6m3${i + 1}',
        ),
        steps: multStepsBig(items[i].$1, items[i].$2),
        hint: 'Multiply by the ones, then the tens, then the hundreds, and add the parts.',
      ),
  ];
}

List<MathExercise> _longDivision() {
  const items = [
    (5472, 36),
    (672, 24),
    (855, 19),
    (8355, 68),
    (936, 36),
    (745, 23),
    (6912, 48),
    (689, 17),
    (9234, 27),
    (527, 14),
    (7854, 63),
    (4608, 24),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ld${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Long division',
        question: 'What is ${items[i].$1} ÷ ${items[i].$2}?',
        answerValue: (items[i].$1 ~/ items[i].$2).toDouble(),
        answerText: items[i].$1 % items[i].$2 == 0
            ? '${items[i].$1 ~/ items[i].$2}'
            : '${items[i].$1 ~/ items[i].$2} remainder ${items[i].$1 % items[i].$2}',
        options: items[i].$1 % items[i].$2 == 0
            ? numOptions(
                (items[i].$1 ~/ items[i].$2).toDouble(),
                [1, -1, 10, -10, 2],
                'g6ld${i + 1}',
              )
            : strOptions(
                '${items[i].$1 ~/ items[i].$2} remainder ${items[i].$1 % items[i].$2}',
                [
                  '${items[i].$1 ~/ items[i].$2} remainder ${items[i].$1 % items[i].$2 + 1}',
                  '${items[i].$1 ~/ items[i].$2 + 1} remainder ${items[i].$1 % items[i].$2}',
                  '${items[i].$1 ~/ items[i].$2 - 1} remainder ${items[i].$1 % items[i].$2}',
                ],
                'g6ld${i + 1}',
              ),
        steps: longDivSteps(items[i].$1, items[i].$2),
        hint: 'Divide, multiply, subtract, bring down. Repeat until no digits are left.',
      ),
  ];
}
