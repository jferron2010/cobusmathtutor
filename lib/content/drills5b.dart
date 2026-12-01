// Grade 5 expansion drills, Ontario Mathematics 2020.
// These fill the gaps in v1.0.0: multi digit multiplication and
// division, equivalent and comparing fractions, fractions of a
// set, decimals, ratios, and the missing algebra, data, spatial,
// and financial topics. Answers are computed from the operands,
// never typed twice.

import '../models.dart';
import 'builders.dart';

List<MathExercise> get grade5ExtraDrills => [
      ..._compareWhole(),
      ..._mult2Digit(),
      ..._div3Digit(),
      ..._unitFractions(),
      ..._equivFractions(),
      ..._compareFractions(),
      ..._fractionsOfSet(),
      ..._compareDecimals(),
      ..._roundDecimals(),
      ..._subDecimals(),
      ..._tenthsHundredths(),
      ..._equivRatios(),
      ..._evaluateExpr5(),
      ..._inequalities5(),
      ..._averages5(),
      ..._areaRect(),
      ..._perimeter(),
      ..._coordinateGrid(),
      ..._transformations5(),
      ..._costWithTax(),
      ..._unitRates(),
      ..._add4More(),
      ..._sub4More(),
      ..._multFactsMore(),
      ..._divFactsMore(),
      ..._fracLikeMore(),
      ..._decAddMore(),
      ..._percentMore(),
      ..._patternMore(),
      ..._equation1More(),
      ..._barGraphMore(),
      ..._probabilityMore(),
      ..._triangleAngleMore(),
      ..._metricMore(),
      ..._bestValueMore(),
      ..._budgetMore(),
    ];

List<MathExercise> _compareWhole() {
  const items = [
    (
      [45210, 45120, 45201, 45012],
      true,
      '45,210 and 45,201 both have 2 hundreds, but 45,210 has 1 ten and 45,201 has 0 tens.',
    ),
    (
      [8402, 8240, 8024, 8420],
      false,
      '8,024 has 0 hundreds, fewer than the others.',
    ),
    (
      [120305, 120530, 120035, 120503],
      true,
      '120,530 has 5 hundreds, more than the others.',
    ),
    (
      [67890, 67098, 67809, 67089],
      false,
      '67,089 has 0 hundreds, fewer than the others.',
    ),
    (
      [99999, 100000, 99990, 99909],
      true,
      '100,000 has 6 digits, and the others have 5.',
    ),
    (
      [250001, 205010, 250100, 205001],
      false,
      '205,001 and 205,010 both start with 205, but 205,001 has 0 tens.',
    ),
    (
      [7654, 7564, 7645, 7456],
      true,
      '7,654 and 7,645 both have 6 hundreds, but 7,654 has 5 tens and 7,645 has 4 tens.',
    ),
    (
      [3410, 3104, 3401, 3014],
      false,
      '3,014 has 0 hundreds, fewer than the others.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5cw${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Comparing whole numbers',
        question: items[i].$2
            ? 'Which number is the largest? ${items[i].$1.map(fmtInt).join(', ')}'
            : 'Which number is the smallest? ${items[i].$1.map(fmtInt).join(', ')}',
        answerValue: (items[i].$2
                ? items[i].$1.reduce((a, b) => a > b ? a : b)
                : items[i].$1.reduce((a, b) => a < b ? a : b))
            .toDouble(),
        answerText: fmtInt(items[i].$2
            ? items[i].$1.reduce((a, b) => a > b ? a : b)
            : items[i].$1.reduce((a, b) => a < b ? a : b)),
        options: strOptions(
          fmtInt(items[i].$2
              ? items[i].$1.reduce((a, b) => a > b ? a : b)
              : items[i].$1.reduce((a, b) => a < b ? a : b)),
          items[i].$1
              .where(
                (n) =>
                    n !=
                    (items[i].$2
                        ? items[i].$1.reduce((a, b) => a > b ? a : b)
                        : items[i].$1.reduce((a, b) => a < b ? a : b)),
              )
              .map(fmtInt)
              .toList(),
          'g5cw${i + 1}',
        ),
        steps: [
          'Line the numbers up by place value and compare from the left.',
          items[i].$3,
          items[i].$2
              ? 'The largest is ${fmtInt(items[i].$1.reduce((a, b) => a > b ? a : b))}.'
              : 'The smallest is ${fmtInt(items[i].$1.reduce((a, b) => a < b ? a : b))}.',
        ],
        hint: 'Compare the biggest place first.',
      ),
  ];
}

List<MathExercise> _mult2Digit() {
  const items = [
    (23, 4, true),
    (47, 3, true),
    (56, 6, true),
    (38, 7, true),
    (64, 5, true),
    (29, 8, true),
    (23, 14, false),
    (36, 12, false),
    (45, 16, false),
    (28, 13, false),
    (52, 11, false),
    (17, 15, false),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5m2${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplying 2 digit numbers',
        question: 'What is ${items[i].$1} × ${items[i].$2}?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [10, -10, 100, -100, 20],
          'g5m2${i + 1}',
        ),
        steps: items[i].$3
            ? multSteps2x1(items[i].$1, items[i].$2)
            : multSteps2x2(items[i].$1, items[i].$2),
        hint: items[i].$3
            ? 'Split the 2 digit number into tens and ones.'
            : 'Multiply by the ones, then by the tens.',
      ),
  ];
}

List<MathExercise> _div3Digit() {
  const items = [
    (96, 8),
    (125, 5),
    (144, 6),
    (175, 7),
    (100, 6),
    (135, 4),
    (144, 12),
    (168, 14),
    (180, 15),
    (196, 14),
    (150, 12),
    (175, 11),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5d3${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Dividing 3 digit numbers',
        question: 'What is ${items[i].$1} ÷ ${items[i].$2}?',
        answerValue: (items[i].$1 ~/ items[i].$2).toDouble(),
        answerText: items[i].$1 % items[i].$2 == 0
            ? '${items[i].$1 ~/ items[i].$2}'
            : '${items[i].$1 ~/ items[i].$2} remainder ${items[i].$1 % items[i].$2}',
        options: items[i].$1 % items[i].$2 == 0
            ? numOptions(
                (items[i].$1 ~/ items[i].$2).toDouble(),
                [1, -1, 10, -10, 2],
                'g5d3${i + 1}',
              )
            : strOptions(
                '${items[i].$1 ~/ items[i].$2} remainder ${items[i].$1 % items[i].$2}',
                [
                  '${items[i].$1 ~/ items[i].$2} remainder ${items[i].$1 % items[i].$2 + 1}',
                  '${items[i].$1 ~/ items[i].$2 + 1} remainder ${items[i].$1 % items[i].$2}',
                  '${items[i].$1 ~/ items[i].$2 - 1} remainder ${items[i].$1 % items[i].$2}',
                ],
                'g5d3${i + 1}',
              ),
        steps: divSteps(items[i].$1, items[i].$2),
        hint: 'Take away big chunks of the divisor first.',
      ),
  ];
}

List<MathExercise> _unitFractions() {
  const items = [
    (
      'What is 4 × 1/3?',
      '1 1/3',
      4 / 3,
      ['1 1/3', '4/3', '1/3', '3/4'],
      [
        '4 × 1/3 means 4 thirds.',
        '4 thirds is 4/3.',
        '4/3 is 1 1/3.',
      ],
    ),
    (
      'What is 3 × 1/4?',
      '3/4',
      0.75,
      ['3/4', '3/8', '1/12', '4/3'],
      [
        '3 × 1/4 means 3 quarters.',
        '3 quarters is 3/4.',
        '3 × 1/4 = 3/4.',
      ],
    ),
    (
      'What is 5 × 1/2?',
      '2 1/2',
      2.5,
      ['2 1/2', '5/2', '1/10', '2/5'],
      [
        '5 × 1/2 means 5 halves.',
        '5 halves is 5/2.',
        '5/2 is 2 1/2.',
      ],
    ),
    (
      'What is 2 × 1/5?',
      '2/5',
      0.4,
      ['2/5', '2/10', '1/5', '5/2'],
      [
        '2 × 1/5 means 2 fifths.',
        '2 fifths is 2/5.',
        '2 × 1/5 = 2/5.',
      ],
    ),
    (
      'How many 1/4s are in 3?',
      '12',
      12.0,
      ['12', '3', '7', '4'],
      [
        'One quarter fits into 1 whole 4 times.',
        'In 3 wholes it fits 3 × 4 = 12 times.',
        'There are 12 quarters in 3.',
      ],
    ),
    (
      'How many 1/3s are in 2?',
      '6',
      6.0,
      ['6', '2', '3', '5'],
      [
        'One third fits into 1 whole 3 times.',
        'In 2 wholes it fits 2 × 3 = 6 times.',
        'There are 6 thirds in 2.',
      ],
    ),
    (
      'How many 1/2s are in 5?',
      '10',
      10.0,
      ['10', '5', '2', '7'],
      [
        'One half fits into 1 whole 2 times.',
        'In 5 wholes it fits 5 × 2 = 10 times.',
        'There are 10 halves in 5.',
      ],
    ),
    (
      'How many 1/5s are in 4?',
      '20',
      20.0,
      ['20', '4', '5', '9'],
      [
        'One fifth fits into 1 whole 5 times.',
        'In 4 wholes it fits 4 × 5 = 20 times.',
        'There are 20 fifths in 4.',
      ],
    ),
    (
      'What is 6 × 1/4?',
      '1 1/2',
      1.5,
      ['1 1/2', '2/4', '1/4', '6/8'],
      [
        '6 × 1/4 means 6 quarters.',
        '6 quarters is 6/4.',
        '6/4 is 1 1/2.',
      ],
    ),
    (
      'What is 2 × 1/3?',
      '2/3',
      2 / 3,
      ['2/3', '2/6', '1/3', '3/2'],
      [
        '2 × 1/3 means 2 thirds.',
        '2 thirds is 2/3.',
        '2 × 1/3 = 2/3.',
      ],
    ),
    (
      'How many 1/6s are in 3?',
      '18',
      18.0,
      ['18', '3', '6', '12'],
      [
        'One sixth fits into 1 whole 6 times.',
        'In 3 wholes it fits 3 × 6 = 18 times.',
        'There are 18 sixths in 3.',
      ],
    ),
    (
      'How many 1/8s are in 2?',
      '16',
      16.0,
      ['16', '2', '8', '10'],
      [
        'One eighth fits into 1 whole 8 times.',
        'In 2 wholes it fits 2 × 8 = 16 times.',
        'There are 16 eighths in 2.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5uf${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplying and dividing by unit fractions',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5uf${i + 1}'),
        steps: items[i].$5,
        hint: 'A unit fraction has 1 on top.',
      ),
  ];
}

List<MathExercise> _equivFractions() {
  const items = [
    (2, 3, 2),
    (3, 4, 3),
    (1, 2, 5),
    (3, 5, 2),
    (4, 5, 3),
    (1, 3, 4),
    (5, 6, 2),
    (2, 5, 4),
    (3, 4, 2),
    (1, 6, 3),
    (4, 7, 2),
    (5, 8, 2),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5ef${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Equivalent fractions',
        question: 'Which fraction is equal to ${items[i].$1}/${items[i].$2}?',
        answerValue: items[i].$1 / items[i].$2,
        // The answer is the unsimplified product on purpose:
        // fracStr would simplify 4/6 back to 2/3, which is the
        // fraction in the question.
        answerText:
            '${items[i].$1 * items[i].$3}/${items[i].$2 * items[i].$3}',
        options: strOptions(
          '${items[i].$1 * items[i].$3}/${items[i].$2 * items[i].$3}',
          [
            fracStr(items[i].$1 + 1, items[i].$2),
            fracStr(items[i].$1, items[i].$2 + 1),
            fracStr(items[i].$1 * items[i].$3, items[i].$2 * items[i].$3 + 1),
          ],
          'g5ef${i + 1}',
        ),
        steps: [
          'Multiply the top and the bottom by ${items[i].$3}.',
          '${items[i].$1} × ${items[i].$3} = ${items[i].$1 * items[i].$3} and ${items[i].$2} × ${items[i].$3} = ${items[i].$2 * items[i].$3}.',
          'The fraction equal to ${items[i].$1}/${items[i].$2} is ${items[i].$1 * items[i].$3}/${items[i].$2 * items[i].$3}.',
        ],
        hint: 'Multiply the top and the bottom by the same number.',
      ),
  ];
}

List<MathExercise> _compareFractions() {
  const items = [
    (2, 3, 3, 4, true),
    (1, 2, 2, 3, true),
    (3, 5, 2, 5, true),
    (5, 6, 7, 8, true),
    (1, 4, 1, 3, true),
    (4, 5, 3, 4, true),
    (2, 7, 3, 8, true),
    (5, 8, 2, 3, true),
    (7, 10, 3, 4, false),
    (1, 6, 2, 9, false),
    (3, 8, 1, 2, false),
    (9, 10, 4, 5, false),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5cf${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Comparing fractions',
        question: items[i].$5
            ? 'Which fraction is greater, ${items[i].$1}/${items[i].$2} or ${items[i].$3}/${items[i].$4}?'
            : 'Which fraction is smaller, ${items[i].$1}/${items[i].$2} or ${items[i].$3}/${items[i].$4}?',
        answerValue: (items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2)
            ? (items[i].$5
                ? items[i].$1 / items[i].$2
                : items[i].$3 / items[i].$4)
            : (items[i].$5
                ? items[i].$3 / items[i].$4
                : items[i].$1 / items[i].$2),
        answerText: (items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2)
            ? (items[i].$5
                ? fracStr(items[i].$1, items[i].$2)
                : fracStr(items[i].$3, items[i].$4))
            : (items[i].$5
                ? fracStr(items[i].$3, items[i].$4)
                : fracStr(items[i].$1, items[i].$2)),
        options: strOptions(
          (items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2)
              ? (items[i].$5
                  ? fracStr(items[i].$1, items[i].$2)
                  : fracStr(items[i].$3, items[i].$4))
              : (items[i].$5
                  ? fracStr(items[i].$3, items[i].$4)
                  : fracStr(items[i].$1, items[i].$2)),
          [
            (items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2)
                ? (items[i].$5
                    ? fracStr(items[i].$3, items[i].$4)
                    : fracStr(items[i].$1, items[i].$2))
                : (items[i].$5
                    ? fracStr(items[i].$1, items[i].$2)
                    : fracStr(items[i].$3, items[i].$4)),
            fracStr(items[i].$1 + items[i].$3, items[i].$2 + items[i].$4),
            fracStr(items[i].$1, items[i].$2 + 2),
          ],
          'g5cf${i + 1}',
        ),
        steps: [
          'Cross multiply: ${items[i].$1} × ${items[i].$4} = ${items[i].$1 * items[i].$4} and ${items[i].$3} × ${items[i].$2} = ${items[i].$3 * items[i].$2}.',
          items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2
              ? '${items[i].$1 * items[i].$4} is greater than ${items[i].$3 * items[i].$2}, so ${items[i].$1}/${items[i].$2} is greater than ${items[i].$3}/${items[i].$4}.'
              : '${items[i].$3 * items[i].$2} is greater than ${items[i].$1 * items[i].$4}, so ${items[i].$3}/${items[i].$4} is greater than ${items[i].$1}/${items[i].$2}.',
          items[i].$5
              ? 'The greater fraction is ${(items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2) ? fracStr(items[i].$1, items[i].$2) : fracStr(items[i].$3, items[i].$4)}.'
              : 'The smaller fraction is ${(items[i].$1 * items[i].$4 > items[i].$3 * items[i].$2) ? fracStr(items[i].$3, items[i].$4) : fracStr(items[i].$1, items[i].$2)}.',
        ],
        hint: 'Cross multiply to compare the fractions.',
      ),
  ];
}

List<MathExercise> _fractionsOfSet() {
  const items = [
    (24, 1, 3, 'counters'),
    (30, 1, 5, 'marbles'),
    (36, 2, 3, 'stickers'),
    (40, 3, 4, 'apples'),
    (20, 1, 4, 'pencils'),
    (48, 1, 6, 'crayons'),
    (27, 2, 9, 'grapes'),
    (50, 3, 5, 'coins'),
    (18, 2, 3, 'cookies'),
    (60, 1, 4, 'beads'),
    (42, 1, 7, 'cards'),
    (32, 3, 8, 'blocks'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5fs${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions of a set',
        question:
            'There are ${items[i].$1} ${items[i].$4}. ${items[i].$2}/${items[i].$3} of them are red. How many are red?',
        answerValue: (items[i].$1 * items[i].$2 / items[i].$3),
        options: numOptions(
          (items[i].$1 * items[i].$2 / items[i].$3),
          [1, -1, 2, -2, 4],
          'g5fs${i + 1}',
        ),
        steps: [
          '${items[i].$2}/${items[i].$3} of ${items[i].$1} means ${items[i].$1} ÷ ${items[i].$3} × ${items[i].$2}.',
          '${items[i].$1} ÷ ${items[i].$3} = ${items[i].$1 ~/ items[i].$3}.',
          '${items[i].$1 ~/ items[i].$3} × ${items[i].$2} = ${items[i].$1 * items[i].$2 ~/ items[i].$3}, so ${items[i].$1 * items[i].$2 ~/ items[i].$3} ${items[i].$4} are red.',
        ],
        hint: 'Divide by the bottom, then multiply by the top.',
      ),
  ];
}

List<MathExercise> _compareDecimals() {
  const items = [
    (
      [0.45, 0.5, 0.54, 0.4],
      true,
      '0.54 has 5 tenths, more than 0.45 and 0.4, and its hundredths beat 0.5.',
    ),
    (
      [1.2, 1.25, 1.05, 1.5],
      true,
      '1.5 has 5 tenths, more than the others.',
    ),
    (
      [0.09, 0.9, 0.19, 0.99],
      true,
      '0.99 has 9 tenths and 9 hundredths. 0.9 has 9 tenths but no hundredths, so 0.99 is larger.',
    ),
    (
      [2.34, 2.43, 2.3, 2.4],
      true,
      '2.43 and 2.4 both have 4 tenths, but 2.43 has 3 hundredths and 2.4 has 0.',
    ),
    (
      [0.7, 0.07, 0.77, 0.17],
      false,
      '0.07 has 0 tenths, fewer than the others.',
    ),
    (
      [3.6, 3.06, 3.66, 3.16],
      false,
      '3.06 has 0 tenths, fewer than the others.',
    ),
    (
      [0.25, 0.52, 0.05, 0.2],
      false,
      '0.05 has 0 tenths, fewer than the others.',
    ),
    (
      [4.08, 4.8, 4.18, 4.81],
      true,
      '4.81 and 4.8 both have 8 tenths, but 4.81 has 1 hundredth and 4.8 has 0.',
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5cd${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Comparing and ordering decimals',
        question: items[i].$2
            ? 'Which decimal is the largest? ${items[i].$1.map(fmtNum).join(', ')}'
            : 'Which decimal is the smallest? ${items[i].$1.map(fmtNum).join(', ')}',
        answerValue: items[i].$2
            ? items[i].$1.reduce((a, b) => a > b ? a : b)
            : items[i].$1.reduce((a, b) => a < b ? a : b),
        options: strOptions(
          fmtNum(
            items[i].$2
                ? items[i].$1.reduce((a, b) => a > b ? a : b)
                : items[i].$1.reduce((a, b) => a < b ? a : b),
          ),
          items[i].$1
              .where(
                (n) =>
                    n !=
                    (items[i].$2
                        ? items[i].$1.reduce((a, b) => a > b ? a : b)
                        : items[i].$1.reduce((a, b) => a < b ? a : b)),
              )
              .map(fmtNum)
              .toList(),
          'g5cd${i + 1}',
        ),
        steps: [
          'Compare the tenths first, then the hundredths.',
          items[i].$3,
          items[i].$2
              ? 'The largest is ${fmtNum(items[i].$1.reduce((a, b) => a > b ? a : b))}.'
              : 'The smallest is ${fmtNum(items[i].$1.reduce((a, b) => a < b ? a : b))}.',
        ],
        hint: 'Compare the tenths first.',
      ),
  ];
}

List<MathExercise> _roundDecimals() {
  const values = [4.73, 2.86, 7.24, 5.68, 3.45, 9.96, 1.37, 6.52];
  return [
    for (var i = 0; i < values.length; i++)
      drill(
        id: 'g5rd${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Rounding decimals',
        question: 'Round ${fmtNum(values[i])} to the nearest tenth.',
        answerValue: (values[i] * 10).round() / 10,
        options: numOptions(
          (values[i] * 10).round() / 10,
          [0.1, -0.1, 1, -1, 0.5],
          'g5rd${i + 1}',
        ),
        steps: [
          'Look at the hundredths digit. It is ${((values[i] * 100).round()) % 10}.',
          ((values[i] * 100).round()) % 10 >= 5
              ? '5 or more rounds the tenths up.'
              : 'Less than 5 leaves the tenths as they are.',
          '${fmtNum(values[i])} rounded to the nearest tenth is ${fmtNum((values[i] * 10).round() / 10)}.',
        ],
        hint: 'Look at the hundredths digit.',
      ),
  ];
}

List<MathExercise> _subDecimals() {
  const items = [
    ('5.85', '1.6', '1.60', 4.25),
    ('7.4', '2.75', '2.75', 4.65),
    ('9.05', '1.95', '1.95', 7.1),
    ('12.6', '3.45', '3.45', 9.15),
    ('4.2', '1.85', '1.85', 2.35),
    ('8.75', '3.5', '3.50', 5.25),
    ('6.3', '0.45', '0.45', 5.85),
    ('10.05', '2.5', '2.50', 7.55),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5ds${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Subtracting decimals',
        question: 'What is ${items[i].$1} $minus ${items[i].$2}?',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [0.1, -0.1, 1, -1, 0.5],
          'g5ds${i + 1}',
        ),
        steps: [
          'Line the decimal points up: ${items[i].$1} and ${items[i].$3}.',
          'Subtract the hundredths, then the tenths, then the ones.',
          '${items[i].$1} $minus ${items[i].$2} = ${fmtNum(items[i].$4)}.',
        ],
        hint: 'Line the decimal points up first.',
      ),
  ];
}

List<MathExercise> _tenthsHundredths() {
  const items = [
    (
      'What is 1/10 of 340?',
      '34',
      34.0,
      ['34', '3.4', '340', '17'],
      [
        'One tenth means divide by 10.',
        '340 ÷ 10 = 34.',
        '1/10 of 340 is 34.',
      ],
    ),
    (
      'What is 1/100 of 520?',
      '5.2',
      5.2,
      ['5.2', '52', '0.52', '520'],
      [
        'One hundredth means divide by 100.',
        '520 ÷ 100 = 5.2.',
        '1/100 of 520 is 5.2.',
      ],
    ),
    (
      'What is 1/10 of 75?',
      '7.5',
      7.5,
      ['7.5', '75', '0.75', '15'],
      [
        'One tenth means divide by 10.',
        '75 ÷ 10 = 7.5.',
        '1/10 of 75 is 7.5.',
      ],
    ),
    (
      'What is 1/100 of 900?',
      '9',
      9.0,
      ['9', '90', '0.9', '900'],
      [
        'One hundredth means divide by 100.',
        '900 ÷ 100 = 9.',
        '1/100 of 900 is 9.',
      ],
    ),
    (
      'Estimate 4.82 + 3.19. About how much is it?',
      '8',
      8.0,
      ['8', '7', '9', '10'],
      [
        'Round each number: 4.82 is about 5 and 3.19 is about 3.',
        '5 + 3 = 8.',
        'The sum is about 8.',
      ],
    ),
    (
      'Estimate 7.65 $minus 2.41. About how much is it?',
      '6',
      6.0,
      ['6', '5', '7', '10'],
      [
        'Round each number: 7.65 is about 8 and 2.41 is about 2.',
        '8 $minus 2 = 6.',
        'The difference is about 6.',
      ],
    ),
    (
      'Estimate 9.48 + 1.53. About how much is it?',
      '11',
      11.0,
      ['11', '10', '12', '9'],
      [
        'Round each number: 9.48 is about 9 and 1.53 is about 2.',
        '9 + 2 = 11.',
        'The sum is about 11.',
      ],
    ),
    (
      'Estimate 6.27 $minus 3.84. About how much is it?',
      '2',
      2.0,
      ['2', '3', '1', '10'],
      [
        'Round each number: 6.27 is about 6 and 3.84 is about 4.',
        '6 $minus 4 = 2.',
        'The difference is about 2.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5th${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Tenths and hundredths',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5th${i + 1}'),
        steps: items[i].$5,
        hint: 'One tenth means divide by 10. One hundredth means divide by 100.',
      ),
  ];
}

List<MathExercise> _equivRatios() {
  const items = [
    (2, 3, 2),
    (1, 4, 3),
    (3, 5, 2),
    (5, 2, 3),
    (4, 7, 2),
    (1, 2, 6),
    (3, 8, 2),
    (2, 7, 3),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5er${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Equivalent ratios and rates',
        question: 'Which ratio is equal to ${items[i].$1}:${items[i].$2}?',
        answerValue: items[i].$1 / items[i].$2,
        answerText: '${items[i].$1 * items[i].$3}:${items[i].$2 * items[i].$3}',
        options: strOptions(
          '${items[i].$1 * items[i].$3}:${items[i].$2 * items[i].$3}',
          [
            '${items[i].$1 + 1}:${items[i].$2}',
            '${items[i].$1}:${items[i].$2 + 1}',
            '${items[i].$1 * items[i].$3}:${items[i].$2 * items[i].$3 + 1}',
          ],
          'g5er${i + 1}',
        ),
        steps: [
          'Multiply both parts by ${items[i].$3}.',
          '${items[i].$1} × ${items[i].$3} = ${items[i].$1 * items[i].$3} and ${items[i].$2} × ${items[i].$3} = ${items[i].$2 * items[i].$3}.',
          'The ratio equal to ${items[i].$1}:${items[i].$2} is ${items[i].$1 * items[i].$3}:${items[i].$2 * items[i].$3}.',
        ],
        hint: 'Multiply both parts by the same number.',
      ),
  ];
}

List<MathExercise> _evaluateExpr5() {
  const items = [
    (3, 4, '+', 2, 14.0),
    (5, 3, '−', 4, 11.0),
    (2, 7, '+', 9, 23.0),
    (4, 6, '−', 5, 19.0),
    (3, 5, '+', 11, 26.0),
    (6, 2, '−', 7, 5.0),
    (2, 9, '+', 4, 22.0),
    (7, 3, '−', 6, 15.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5ev${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Evaluating expressions',
        question: 'Evaluate ${items[i].$1}x ${items[i].$3} ${items[i].$4} when x = ${items[i].$2}.',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g5ev${i + 1}',
        ),
        steps: [
          'Replace x with ${items[i].$2}: ${items[i].$1} × ${items[i].$2} ${items[i].$3} ${items[i].$4}.',
          '${items[i].$1 * items[i].$2} ${items[i].$3} ${items[i].$4} = ${fmtNum(items[i].$5)}.',
          'The value is ${fmtNum(items[i].$5)}.',
        ],
        hint: 'Put the number in place of the letter first.',
      ),
  ];
}

List<MathExercise> _inequalities5() {
  const items = [
    (
      'x + 5 < 12',
      '6',
      6.0,
      ['6', '7', '8', '9'],
      [
        'Put 6 in place of x: 6 + 5 = 11.',
        '11 is less than 12, so 6 works. 7 + 5 = 12, and 12 is not less than 12.',
        'Only 6 makes x + 5 < 12 true.',
      ],
    ),
    (
      'x $minus 3 > 4',
      '8',
      8.0,
      ['8', '6', '7', '9'],
      [
        'Put 8 in place of x: 8 $minus 3 = 5.',
        '5 is greater than 4, so 8 works. 7 $minus 3 = 4, and 4 is not greater than 4.',
        'Only 8 makes x $minus 3 > 4 true.',
      ],
    ),
    (
      '2x < 14',
      '6',
      6.0,
      ['6', '7', '8', '10'],
      [
        'Put 6 in place of x: 2 × 6 = 12.',
        '12 is less than 14, so 6 works. 2 × 7 = 14, and 14 is not less than 14.',
        'Only 6 makes 2x < 14 true.',
      ],
    ),
    (
      'x + 8 < 16',
      '7',
      7.0,
      ['7', '8', '9', '10'],
      [
        'Put 7 in place of x: 7 + 8 = 15.',
        '15 is less than 16, so 7 works. 8 + 8 = 16, and 16 is not less than 16.',
        'Only 7 makes x + 8 < 16 true.',
      ],
    ),
    (
      'x $minus 6 < 5',
      '10',
      10.0,
      ['10', '9', '11', '12'],
      [
        'Put 10 in place of x: 10 $minus 6 = 4.',
        '4 is less than 5, so 10 works. 11 $minus 6 = 5, and 5 is not less than 5.',
        'Only 10 makes x $minus 6 < 5 true.',
      ],
    ),
    (
      '3x > 15',
      '6',
      6.0,
      ['6', '4', '5', '7'],
      [
        'Put 6 in place of x: 3 × 6 = 18.',
        '18 is greater than 15, so 6 works. 3 × 5 = 15, and 15 is not greater than 15.',
        'Only 6 makes 3x > 15 true.',
      ],
    ),
    (
      'x + 4 < 9',
      '4',
      4.0,
      ['4', '5', '6', '7'],
      [
        'Put 4 in place of x: 4 + 4 = 8.',
        '8 is less than 9, so 4 works. 5 + 4 = 9, and 9 is not less than 9.',
        'Only 4 makes x + 4 < 9 true.',
      ],
    ),
    (
      'x $minus 2 > 6',
      '9',
      9.0,
      ['9', '7', '8', '10'],
      [
        'Put 9 in place of x: 9 $minus 2 = 7.',
        '7 is greater than 6, so 9 works. 8 $minus 2 = 6, and 6 is not greater than 6.',
        'Only 9 makes x $minus 2 > 6 true.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5ineq${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Inequalities',
        question: 'Which number makes ${items[i].$1} true?',
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5ineq${i + 1}'),
        steps: items[i].$5,
        hint: 'Try the number in the inequality.',
      ),
  ];
}

List<MathExercise> _averages5() {
  const items = [
    (
      'mean',
      'What is the mean of 3, 7, 5, 9, 6?',
      '6',
      6.0,
      ['6', '5', '7', '9'],
      [
        'Add all the numbers: 3 + 7 + 5 + 9 + 6 = 30.',
        'Divide by how many numbers there are: 30 ÷ 5 = 6.',
        'The mean is 6.',
      ],
    ),
    (
      'mean',
      'What is the mean of 10, 12, 8, 14, 6?',
      '10',
      10.0,
      ['10', '9', '11', '12'],
      [
        'Add all the numbers: 10 + 12 + 8 + 14 + 6 = 50.',
        'Divide by how many numbers there are: 50 ÷ 5 = 10.',
        'The mean is 10.',
      ],
    ),
    (
      'mean',
      'What is the mean of 2, 4, 4, 6, 4?',
      '4',
      4.0,
      ['4', '5', '3', '6'],
      [
        'Add all the numbers: 2 + 4 + 4 + 6 + 4 = 20.',
        'Divide by how many numbers there are: 20 ÷ 5 = 4.',
        'The mean is 4.',
      ],
    ),
    (
      'median',
      'What is the median of 3, 7, 9?',
      '7',
      7.0,
      ['7', '3', '9', '6'],
      [
        'Put the numbers in order: 3, 7, 9.',
        'The middle number is 7.',
        'The median is 7.',
      ],
    ),
    (
      'median',
      'What is the median of 2, 5, 8, 11, 14?',
      '8',
      8.0,
      ['8', '5', '11', '2'],
      [
        'Put the numbers in order: 2, 5, 8, 11, 14.',
        'The middle number is 8.',
        'The median is 8.',
      ],
    ),
    (
      'median',
      'What is the median of 4, 6, 10, 12?',
      '8',
      8.0,
      ['8', '6', '10', '4'],
      [
        'Put the numbers in order: 4, 6, 10, 12.',
        'There are two middle numbers, 6 and 10.',
        'The median is halfway between them: (6 + 10) ÷ 2 = 8.',
      ],
    ),
    (
      'mode',
      'What is the mode of 2, 3, 3, 5, 7?',
      '3',
      3.0,
      ['3', '2', '5', '7'],
      [
        'Count how often each number appears.',
        '3 appears twice, more than any other number.',
        'The mode is 3.',
      ],
    ),
    (
      'mode',
      'What is the mode of 4, 4, 6, 6, 6, 9?',
      '6',
      6.0,
      ['6', '4', '9', '2'],
      [
        'Count how often each number appears.',
        '6 appears three times, more than any other number.',
        'The mode is 6.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5avg${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Mean, median, and mode',
        question: items[i].$2,
        answerValue: items[i].$4,
        answerText: items[i].$3,
        options: strOptions(items[i].$3, items[i].$5.sublist(1), 'g5avg${i + 1}'),
        steps: items[i].$6,
        hint: 'Mean is the average. Median is the middle. Mode is the most common.',
      ),
  ];
}

List<MathExercise> _areaRect() {
  const items = [
    (8, 5),
    (12, 6),
    (7, 9),
    (15, 4),
    (11, 3),
    (9, 9),
    (20, 7),
    (13, 5),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5ar${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Area of a rectangle',
        question:
            'A rectangle is ${items[i].$1} cm long and ${items[i].$2} cm wide. What is its area in square centimetres?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [5, -5, 10, -10, 2],
          'g5ar${i + 1}',
        ),
        steps: [
          'The area of a rectangle is length times width.',
          '${items[i].$1} × ${items[i].$2} = ${items[i].$1 * items[i].$2}.',
          'The area is ${items[i].$1 * items[i].$2} square centimetres.',
        ],
        hint: 'Area is length times width.',
      ),
  ];
}

List<MathExercise> _perimeter() {
  const items = [
    (8, 5),
    (12, 6),
    (7, 9),
    (15, 4),
    (10, 10),
    (6, 13),
    (9, 4),
    (11, 7),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5per${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Perimeter',
        question:
            'A rectangle is ${items[i].$1} cm long and ${items[i].$2} cm wide. What is its perimeter in centimetres?',
        answerValue: (2 * (items[i].$1 + items[i].$2)).toDouble(),
        options: numOptions(
          (2 * (items[i].$1 + items[i].$2)).toDouble(),
          [2, -2, 4, -4, 10],
          'g5per${i + 1}',
        ),
        steps: [
          'Perimeter is the distance all the way around.',
          'Add all four sides: ${items[i].$1} + ${items[i].$2} + ${items[i].$1} + ${items[i].$2} = ${2 * (items[i].$1 + items[i].$2)}.',
          'The perimeter is ${2 * (items[i].$1 + items[i].$2)} cm.',
        ],
        hint: 'Add up all four sides.',
      ),
  ];
}

List<MathExercise> _coordinateGrid() {
  const items = [
    (
      'Which point is at (4, 2)?',
      '(4, 2)',
      ['(4, 2)', '(2, 4)', '(4, 4)', '(2, 2)'],
      [
        'The first number tells how far across, the second tells how far up.',
        'Go across 4, then up 2.',
        'The point is (4, 2).',
      ],
    ),
    (
      'Which point is at (7, 5)?',
      '(7, 5)',
      ['(7, 5)', '(5, 7)', '(7, 7)', '(5, 5)'],
      [
        'The first number tells how far across, the second tells how far up.',
        'Go across 7, then up 5.',
        'The point is (7, 5).',
      ],
    ),
    (
      'Which point is at (2, 8)?',
      '(2, 8)',
      ['(2, 8)', '(8, 2)', '(2, 2)', '(8, 8)'],
      [
        'The first number tells how far across, the second tells how far up.',
        'Go across 2, then up 8.',
        'The point is (2, 8).',
      ],
    ),
    (
      'Which point is at (5, 1)?',
      '(5, 1)',
      ['(5, 1)', '(1, 5)', '(5, 5)', '(1, 1)'],
      [
        'The first number tells how far across, the second tells how far up.',
        'Go across 5, then up 1.',
        'The point is (5, 1).',
      ],
    ),
    (
      'Point A is at (6, 3). What is its x coordinate?',
      '6',
      ['6', '3', '9', '2'],
      [
        'The first number is the x coordinate, across.',
        'The second number is the y coordinate, up.',
        'Point A at (6, 3) has x coordinate 6.',
      ],
    ),
    (
      'Point B is at (2, 9). What is its y coordinate?',
      '9',
      ['9', '2', '11', '7'],
      [
        'The first number is the x coordinate, across.',
        'The second number is the y coordinate, up.',
        'Point B at (2, 9) has y coordinate 9.',
      ],
    ),
    (
      'Point C is at (8, 4). What is its x coordinate?',
      '8',
      ['8', '4', '12', '2'],
      [
        'The first number is the x coordinate, across.',
        'The second number is the y coordinate, up.',
        'Point C at (8, 4) has x coordinate 8.',
      ],
    ),
    (
      'Point D is at (1, 7). What is its y coordinate?',
      '7',
      ['7', '1', '8', '6'],
      [
        'The first number is the x coordinate, across.',
        'The second number is the y coordinate, up.',
        'Point D at (1, 7) has y coordinate 7.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5cg${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Coordinate grid',
        question: items[i].$1,
        answerValue: 0,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$3.sublist(1), 'g5cg${i + 1}'),
        steps: items[i].$4,
        hint: 'The first number is across, the second is up.',
      ),
  ];
}

List<MathExercise> _transformations5() {
  const items = [
    (
      'A point at (2, 4) is slid 3 squares to the right. Where does it land?',
      '(5, 4)',
      ['(5, 4)', '(2, 7)', '(5, 7)', '(2, 1)'],
      [
        'A slide to the right adds to the x coordinate.',
        '2 + 3 = 5, and the y coordinate stays 4.',
        'The point moves to (5, 4).',
      ],
    ),
    (
      'A point at (6, 3) is slid 2 squares to the left. Where does it land?',
      '(4, 3)',
      ['(4, 3)', '(6, 1)', '(8, 3)', '(4, 1)'],
      [
        'A slide to the left takes away from the x coordinate.',
        '6 $minus 2 = 4, and the y coordinate stays 3.',
        'The point moves to (4, 3).',
      ],
    ),
    (
      'A point at (3, 2) is slid 4 squares up. Where does it land?',
      '(3, 6)',
      ['(3, 6)', '(7, 2)', '(3, 2)', '(7, 6)'],
      [
        'A slide up adds to the y coordinate.',
        '2 + 4 = 6, and the x coordinate stays 3.',
        'The point moves to (3, 6).',
      ],
    ),
    (
      'A point at (5, 7) is slid 2 squares down. Where does it land?',
      '(5, 5)',
      ['(5, 5)', '(3, 7)', '(7, 7)', '(5, 9)'],
      [
        'A slide down takes away from the y coordinate.',
        '7 $minus 2 = 5, and the x coordinate stays 5.',
        'The point moves to (5, 5).',
      ],
    ),
    (
      'A point at (1, 3) is slid 5 squares to the right. Where does it land?',
      '(6, 3)',
      ['(6, 3)', '(1, 8)', '(6, 8)', '(1, 2)'],
      [
        'A slide to the right adds to the x coordinate.',
        '1 + 5 = 6, and the y coordinate stays 3.',
        'The point moves to (6, 3).',
      ],
    ),
    (
      'A point at (8, 6) is slid 4 squares to the left. Where does it land?',
      '(4, 6)',
      ['(4, 6)', '(8, 2)', '(12, 6)', '(4, 2)'],
      [
        'A slide to the left takes away from the x coordinate.',
        '8 $minus 4 = 4, and the y coordinate stays 6.',
        'The point moves to (4, 6).',
      ],
    ),
    (
      'A point at (4, 1) is slid 2 squares up. Where does it land?',
      '(4, 3)',
      ['(4, 3)', '(6, 1)', '(6, 3)', '(4, 1)'],
      [
        'A slide up adds to the y coordinate.',
        '1 + 2 = 3, and the x coordinate stays 4.',
        'The point moves to (4, 3).',
      ],
    ),
    (
      'A point at (7, 9) is slid 5 squares down. Where does it land?',
      '(7, 4)',
      ['(7, 4)', '(2, 9)', '(12, 9)', '(7, 14)'],
      [
        'A slide down takes away from the y coordinate.',
        '9 $minus 5 = 4, and the x coordinate stays 7.',
        'The point moves to (7, 4).',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5tr${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Slides, flips, and turns',
        question: items[i].$1,
        answerValue: 0,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$3.sublist(1), 'g5tr${i + 1}'),
        steps: items[i].$4,
        hint: 'A slide moves the point. The other coordinate stays the same.',
      ),
  ];
}

List<MathExercise> _costWithTax() {
  const items = [
    (
      'A toy costs \$20. Tax is 13%. How much is the tax?',
      '\$2.60',
      2.6,
      ['\$2.60', '\$2', '\$3', '\$13'],
      [
        'Tax is 13% of \$20.',
        '13% of \$20 = \$20 × 0.13 = \$2.60.',
        'The tax is \$2.60.',
      ],
    ),
    (
      'A game costs \$50. Tax is 13%. How much is the tax?',
      '\$6.50',
      6.5,
      ['\$6.50', '\$6', '\$13', '\$5'],
      [
        'Tax is 13% of \$50.',
        '13% of \$50 = \$50 × 0.13 = \$6.50.',
        'The tax is \$6.50.',
      ],
    ),
    (
      'A jacket costs \$100. Tax is 13%. How much is the tax?',
      '\$13',
      13.0,
      ['\$13', '\$10', '\$15', '\$20'],
      [
        'Tax is 13% of \$100.',
        '13% of \$100 = \$100 × 0.13 = \$13.',
        'The tax is \$13.',
      ],
    ),
    (
      'A book costs \$40. Tax is 13%. How much is the tax?',
      '\$5.20',
      5.2,
      ['\$5.20', '\$5', '\$4', '\$13'],
      [
        'Tax is 13% of \$40.',
        '13% of \$40 = \$40 × 0.13 = \$5.20.',
        'The tax is \$5.20.',
      ],
    ),
    (
      'A book costs \$30 plus 13% tax. What is the total cost?',
      '\$33.90',
      33.9,
      ['\$33.90', '\$30', '\$43', '\$33'],
      [
        'First find the tax: 13% of \$30 = \$3.90.',
        'Add the tax: \$30 + \$3.90 = \$33.90.',
        'The total cost is \$33.90.',
      ],
    ),
    (
      'A toy costs \$20 plus 13% tax. What is the total cost?',
      '\$22.60',
      22.6,
      ['\$22.60', '\$20', '\$33', '\$23'],
      [
        'First find the tax: 13% of \$20 = \$2.60.',
        'Add the tax: \$20 + \$2.60 = \$22.60.',
        'The total cost is \$22.60.',
      ],
    ),
    (
      'A game costs \$60 plus 13% tax. What is the total cost?',
      '\$67.80',
      67.8,
      ['\$67.80', '\$60', '\$73', '\$66'],
      [
        'First find the tax: 13% of \$60 = \$7.80.',
        'Add the tax: \$60 + \$7.80 = \$67.80.',
        'The total cost is \$67.80.',
      ],
    ),
    (
      'A shirt costs \$25 plus 13% tax. What is the total cost?',
      '\$28.25',
      28.25,
      ['\$28.25', '\$25', '\$38', '\$28'],
      [
        'First find the tax: 13% of \$25 = \$3.25.',
        'Add the tax: \$25 + \$3.25 = \$28.25.',
        'The total cost is \$28.25.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5tax${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Cost with tax',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5tax${i + 1}'),
        steps: items[i].$5,
        hint: 'Find the tax first, then add it.',
      ),
  ];
}

List<MathExercise> _unitRates() {
  const items = [
    (
      'Pack A: 4 pens for \$8. Pack B: 6 pens for \$9. What is the unit rate of the better buy?',
      '\$1.50',
      1.5,
      ['\$1.50', '\$2', '\$1', '\$3'],
      [
        'Pack A: \$8 ÷ 4 = \$2 per pen.',
        'Pack B: \$9 ÷ 6 = \$1.50 per pen.',
        'Pack B is the better buy at \$1.50 per pen.',
      ],
    ),
    (
      'Bag A: 2 kg of apples for \$6. Bag B: 3 kg of apples for \$7.50. What is the unit rate of the better buy?',
      '\$2.50',
      2.5,
      ['\$2.50', '\$3', '\$2', '\$1.50'],
      [
        'Bag A: \$6 ÷ 2 = \$3 per kg.',
        'Bag B: \$7.50 ÷ 3 = \$2.50 per kg.',
        'Bag B is the better buy at \$2.50 per kg.',
      ],
    ),
    (
      'Box A: 8 granola bars for \$12. Box B: 12 granola bars for \$15. What is the unit rate of the better buy?',
      '\$1.25',
      1.25,
      ['\$1.25', '\$1.50', '\$1', '\$2'],
      [
        'Box A: \$12 ÷ 8 = \$1.50 per bar.',
        'Box B: \$15 ÷ 12 = \$1.25 per bar.',
        'Box B is the better buy at \$1.25 per bar.',
      ],
    ),
    (
      'Jug A: 5 litres of juice for \$10. Jug B: 10 litres of juice for \$18. What is the unit rate of the better buy?',
      '\$1.80',
      1.8,
      ['\$1.80', '\$2', '\$1.50', '\$1'],
      [
        'Jug A: \$10 ÷ 5 = \$2 per litre.',
        'Jug B: \$18 ÷ 10 = \$1.80 per litre.',
        'Jug B is the better buy at \$1.80 per litre.',
      ],
    ),
    (
      'Pack A: 3 notebooks for \$6. Pack B: 5 notebooks for \$8. What is the unit rate of the better buy?',
      '\$1.60',
      1.6,
      ['\$1.60', '\$2', '\$1.50', '\$1'],
      [
        'Pack A: \$6 ÷ 3 = \$2 per notebook.',
        'Pack B: \$8 ÷ 5 = \$1.60 per notebook.',
        'Pack B is the better buy at \$1.60 per notebook.',
      ],
    ),
    (
      'Bag A: 10 apples for \$5. Bag B: 6 apples for \$4. What is the unit rate of the better buy?',
      '\$0.50',
      0.5,
      ['\$0.50', '\$0.67', '\$1', '\$0.40'],
      [
        'Bag A: \$5 ÷ 10 = \$0.50 per apple.',
        'Bag B: \$4 ÷ 6 is about \$0.67 per apple.',
        'Bag A is the better buy at \$0.50 per apple.',
      ],
    ),
    (
      'Pack A: 4 cans for \$3. Pack B: 6 cans for \$4.20. What is the unit rate of the better buy?',
      '\$0.70',
      0.7,
      ['\$0.70', '\$0.75', '\$0.50', '\$1'],
      [
        'Pack A: \$3 ÷ 4 = \$0.75 per can.',
        'Pack B: \$4.20 ÷ 6 = \$0.70 per can.',
        'Pack B is the better buy at \$0.70 per can.',
      ],
    ),
    (
      'Store A: 2 shirts for \$16. Store B: 3 shirts for \$21. What is the unit rate of the better buy?',
      '\$7',
      7.0,
      ['\$7', '\$8', '\$6', '\$10'],
      [
        'Store A: \$16 ÷ 2 = \$8 per shirt.',
        'Store B: \$21 ÷ 3 = \$7 per shirt.',
        'Store B is the better buy at \$7 per shirt.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5ur${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Unit rates',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5ur${i + 1}'),
        steps: items[i].$5,
        hint: 'Work out the price of one first.',
      ),
  ];
}

// Extra drills for the v1.0.0 topics, taking each from 4 to 8,
// and multiplication, division, and fractions to 12.

List<MathExercise> _add4More() {
  const pairs = [
    (8451, 3927),
    (6198, 2745),
    (3750, 4286),
    (9082, 1764),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5add${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Adding 4 digit numbers',
        question: 'What is ${pairs[i].$1} + ${pairs[i].$2}?',
        answerValue: (pairs[i].$1 + pairs[i].$2).toDouble(),
        options: numOptions(
          (pairs[i].$1 + pairs[i].$2).toDouble(),
          [10, -10, 100, -100, 1],
          'g5add${i + 5}',
        ),
        steps: addSteps(pairs[i].$1, pairs[i].$2),
        hint: 'Add column by column from right to left.',
      ),
  ];
}

List<MathExercise> _sub4More() {
  const pairs = [
    (8345, 4192),
    (8000, 2941),
    (6420, 2951),
    (9153, 5678),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5sub${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Subtracting 4 digit numbers',
        question: 'What is ${pairs[i].$1} $minus ${pairs[i].$2}?',
        answerValue: (pairs[i].$1 - pairs[i].$2).toDouble(),
        options: numOptions(
          (pairs[i].$1 - pairs[i].$2).toDouble(),
          [10, -10, 100, -100, 1],
          'g5sub${i + 5}',
        ),
        steps: subSteps(pairs[i].$1, pairs[i].$2),
        hint: 'Borrow when the top digit is smaller.',
      ),
  ];
}

List<MathExercise> _multFactsMore() {
  const pairs = [
    (8, 9),
    (9, 7),
    (12, 12),
    (11, 9),
    (5, 12),
    (8, 7),
    (9, 9),
    (6, 12),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5mul${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplication facts',
        question: 'What is ${pairs[i].$1} × ${pairs[i].$2}?',
        answerValue: (pairs[i].$1 * pairs[i].$2).toDouble(),
        options: numOptions(
          (pairs[i].$1 * pairs[i].$2).toDouble(),
          [6, -6, 10, -10, 12],
          'g5mul${i + 5}',
        ),
        steps: [
          '${pairs[i].$1} × ${pairs[i].$2} means ${pairs[i].$1} groups of ${pairs[i].$2}.',
          'Count by ${pairs[i].$2}s: ${List.generate(pairs[i].$1, (n) => pairs[i].$2 * (n + 1)).join(', ')}.',
          '${pairs[i].$1} × ${pairs[i].$2} = ${pairs[i].$1 * pairs[i].$2}.',
        ],
        hint: 'Count by the second number.',
      ),
  ];
}

List<MathExercise> _divFactsMore() {
  const pairs = [
    (48, 6, 8),
    (60, 5, 12),
    (108, 9, 12),
    (66, 11, 6),
    (90, 9, 10),
    (42, 7, 6),
    (120, 10, 12),
    (54, 6, 9),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5div${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Division facts',
        question: 'What is ${pairs[i].$1} ÷ ${pairs[i].$2}?',
        answerValue: pairs[i].$3.toDouble(),
        options: numOptions(
          pairs[i].$3.toDouble(),
          [1, -1, 2, -2, 10],
          'g5div${i + 5}',
        ),
        steps: [
          'Division undoes multiplication.',
          'Ask: ${pairs[i].$2} times what equals ${pairs[i].$1}?',
          '${pairs[i].$2} × ${pairs[i].$3} = ${pairs[i].$1}, so ${pairs[i].$1} ÷ ${pairs[i].$2} = ${pairs[i].$3}.',
        ],
        hint: 'Think of the matching multiplication fact.',
      ),
  ];
}

List<MathExercise> _fracLikeMore() {
  const items = [
    (
      'What is 3/8 + 1/8?',
      '1/2',
      0.5,
      ['1/2', '3/8', '5/8', '1/4'],
      [
        'When the bottoms match, add the tops only.',
        '3 + 1 = 4, and the bottom stays 8, so the answer is 4/8.',
        '4/8 simplifies to 1/2.',
      ],
    ),
    (
      'What is 4/9 $minus 2/9?',
      '2/9',
      2 / 9,
      ['2/9', '1/9', '2/3', '4/9'],
      [
        'When the bottoms match, subtract the tops only.',
        '4 $minus 2 = 2, and the bottom stays 9.',
        '4/9 $minus 2/9 = 2/9.',
      ],
    ),
    (
      'What is 1/6 + 4/6?',
      '5/6',
      5 / 6,
      ['5/6', '4/6', '1/2', '5/12'],
      [
        'When the bottoms match, add the tops only.',
        '1 + 4 = 5, and the bottom stays 6.',
        '1/6 + 4/6 = 5/6.',
      ],
    ),
    (
      'What is 7/10 $minus 3/10?',
      '2/5',
      0.4,
      ['2/5', '1/5', '3/5', '4/5'],
      [
        'When the bottoms match, subtract the tops only.',
        '7 $minus 3 = 4, and the bottom stays 10, so the answer is 4/10.',
        '4/10 simplifies to 2/5.',
      ],
    ),
    (
      'What is 2/3 + 1/3?',
      '1',
      1.0,
      ['1', '2/3', '1/3', '3/6'],
      [
        'When the bottoms match, add the tops only.',
        '2 + 1 = 3, and the bottom stays 3, so the answer is 3/3.',
        '3/3 is 1.',
      ],
    ),
    (
      'What is 5/6 $minus 1/6?',
      '2/3',
      2 / 3,
      ['2/3', '1/3', '5/6', '1/2'],
      [
        'When the bottoms match, subtract the tops only.',
        '5 $minus 1 = 4, and the bottom stays 6, so the answer is 4/6.',
        '4/6 simplifies to 2/3.',
      ],
    ),
    (
      'What is 3/10 + 4/10?',
      '7/10',
      0.7,
      ['7/10', '7/20', '3/10', '1/2'],
      [
        'When the bottoms match, add the tops only.',
        '3 + 4 = 7, and the bottom stays 10.',
        '3/10 + 4/10 = 7/10.',
      ],
    ),
    (
      'What is 9/12 $minus 5/12?',
      '1/3',
      1 / 3,
      ['1/3', '1/4', '2/3', '5/12'],
      [
        'When the bottoms match, subtract the tops only.',
        '9 $minus 5 = 4, and the bottom stays 12, so the answer is 4/12.',
        '4/12 simplifies to 1/3.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5fr${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions with like denominators',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5fr${i + 5}'),
        steps: items[i].$5,
        hint: 'Only the top number changes.',
      ),
  ];
}

List<MathExercise> _decAddMore() {
  const items = [
    ('2.35', '4.2', '4.20', 6.55),
    ('9.75', '0.85', '0.85', 10.6),
    ('5.5', '3.25', '3.25', 8.75),
    ('8.4', '6.75', '6.75', 15.15),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5dec${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Adding decimals',
        question: 'What is ${items[i].$1} + ${items[i].$2}?',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [0.1, -0.1, 1, -1, 0.5],
          'g5dec${i + 5}',
        ),
        steps: [
          'Line the decimal points up: ${items[i].$1} and ${items[i].$3}.',
          'Add the hundredths, then the tenths, then the ones.',
          '${items[i].$1} + ${items[i].$2} = ${fmtNum(items[i].$4)}.',
        ],
        hint: 'Line the decimal points up first.',
      ),
  ];
}

List<MathExercise> _percentMore() {
  const items = [
    (
      20,
      150,
      '20% means 20 out of 100, or one fifth.',
      'One fifth of 150 is 150 ÷ 5 = 30.',
      30.0,
    ),
    (
      30,
      120,
      '30% means 30 out of 100, or three tenths.',
      'Three tenths of 120 is 120 ÷ 10 × 3 = 36.',
      36.0,
    ),
    (
      40,
      250,
      '40% means 40 out of 100, or two fifths.',
      'Two fifths of 250 is 250 ÷ 5 × 2 = 100.',
      100.0,
    ),
    (
      60,
      80,
      '60% means 60 out of 100, or three fifths.',
      'Three fifths of 80 is 80 ÷ 5 × 3 = 48.',
      48.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5pct${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Percentages',
        question: 'What is ${items[i].$1}% of ${items[i].$2}?',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [10, -10, 5, -5, 25],
          'g5pct${i + 5}',
        ),
        steps: [
          items[i].$3,
          items[i].$4,
          '${items[i].$1}% of ${items[i].$2} = ${fmtNum(items[i].$5)}.',
        ],
        hint: 'Think of the percent as a fraction.',
      ),
  ];
}

List<MathExercise> _patternMore() {
  const items = [
    (
      '2, 5, 8, 11',
      'Each number goes up by 3.',
      'The next number is 11 + 3 = 14.',
      14.0,
    ),
    (
      '50, 45, 40, 35',
      'Each number goes down by 5.',
      'The next number is 35 $minus 5 = 30.',
      30.0,
    ),
    (
      '4, 8, 16, 32',
      'Each number doubles.',
      'The next number is 32 × 2 = 64.',
      64.0,
    ),
    (
      '81, 64, 49, 36',
      'These are square numbers counting down: 9 × 9, 8 × 8, 7 × 7, 6 × 6.',
      'The next square is 5 × 5 = 25.',
      25.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5pat${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Number patterns',
        question: 'What comes next in this pattern? ${items[i].$1}, ...',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [1, -1, 4, -4, 10],
          'g5pat${i + 5}',
        ),
        steps: [
          'Look at how each number changes.',
          items[i].$2,
          items[i].$3,
        ],
        hint: 'Find the rule first.',
      ),
  ];
}

List<MathExercise> _equation1More() {
  const items = [
    (
      'x + 12 = 25',
      'To find x, undo the addition. Subtract 12 from both sides.',
      'x = 25 $minus 12.',
      'x = 13.',
      13.0,
    ),
    (
      'x $minus 15 = 20',
      'To find x, undo the subtraction. Add 15 to both sides.',
      'x = 20 + 15.',
      'x = 35.',
      35.0,
    ),
    (
      'x + 30 = 47',
      'To find x, undo the addition. Subtract 30 from both sides.',
      'x = 47 $minus 30.',
      'x = 17.',
      17.0,
    ),
    (
      '50 $minus x = 22',
      'To find x, first think: 50 take away what is 22?',
      'x = 50 $minus 22.',
      'x = 28.',
      28.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5eq${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'One step equations',
        question: 'Solve for x. ${items[i].$1}',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g5eq${i + 5}',
        ),
        steps: [items[i].$2, items[i].$3, items[i].$4],
        hint: 'Do the opposite operation to both sides.',
      ),
  ];
}

List<MathExercise> _barGraphMore() {
  const intro =
      'A bar graph shows books read in a month. Ana read 8, Ben read 5, Cara read 12, and Dan read 3.';
  const items = [
    (
      'How many books did Ben read?',
      5.0,
      [
        'Find Ben on the graph.',
        'His bar goes up to 5.',
        'Ben read 5 books.',
      ],
    ),
    (
      'How many books did Dan read?',
      3.0,
      [
        'Find Dan on the graph.',
        'His bar goes up to 3.',
        'Dan read 3 books.',
      ],
    ),
    (
      'How many books did Ana read?',
      8.0,
      [
        'Find Ana on the graph.',
        'Her bar goes up to 8.',
        'Ana read 8 books.',
      ],
    ),
    (
      'How many more books did Ben read than Dan?',
      2.0,
      [
        'Ben read 5 and Dan read 3.',
        '5 $minus 3 = 2.',
        'Ben read 2 more books than Dan.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5bar${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Reading a bar graph',
        question: '$intro ${items[i].$1}',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g5bar${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'Read the value from the graph first.',
      ),
  ];
}

List<MathExercise> _probabilityMore() {
  const items = [
    (
      'A bag has 5 red marbles and 5 blue marbles. What is the probability of picking a blue marble?',
      '1/2',
      0.5,
      ['1/2', '1/5', '2/5', '1/10'],
      [
        'Probability is the number of ways it can happen over the total number of outcomes.',
        'There are 5 blue marbles out of 10 marbles in all.',
        'The probability is 5/10, which simplifies to 1/2.',
      ],
    ),
    (
      'A spinner has 6 equal parts. What is the probability of landing on one part?',
      '1/6',
      1 / 6,
      ['1/6', '1/2', '1/3', '1/4'],
      [
        'Probability is the number of ways it can happen over the total number of outcomes.',
        'There is 1 part out of 6 parts in all.',
        'The probability is 1/6.',
      ],
    ),
    (
      'A die is rolled. What is the probability of rolling an even number?',
      '1/2',
      0.5,
      ['1/2', '1/3', '1/6', '2/3'],
      [
        'There are 3 even numbers on a die: 2, 4, and 6.',
        'That is 3 outcomes out of 6 in all.',
        '3/6 simplifies to 1/2.',
      ],
    ),
    (
      'A bag has 4 yellow balls and 12 red balls. What is the probability of picking a yellow ball?',
      '1/4',
      0.25,
      ['1/4', '1/3', '1/2', '1/12'],
      [
        'There are 4 yellow balls out of 16 balls in all, so the probability is 4/16.',
        '4/16 simplifies to 1/4.',
        'The probability is 1/4.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5prob${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Probability',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5prob${i + 5}'),
        steps: items[i].$5,
        hint: 'Count the ways it can happen, then count all outcomes.',
      ),
  ];
}

List<MathExercise> _triangleAngleMore() {
  const items = [
    (45, 55, 80),
    (75, 60, 45),
    (20, 110, 50),
    (85, 25, 70),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5tri${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Angles in a triangle',
        question:
            'Two angles in a triangle are ${items[i].$1}° and ${items[i].$2}°. What is the third angle?',
        answerValue: items[i].$3.toDouble(),
        answerText: '${items[i].$3}°',
        options: strOptions(
          '${items[i].$3}°',
          [
            '${items[i].$3 + 10}°',
            '${items[i].$3 - 10}°',
            '${items[i].$1 + items[i].$2}°',
          ],
          'g5tri${i + 5}',
        ),
        steps: [
          'The angles in a triangle add to 180°.',
          '${items[i].$1} + ${items[i].$2} = ${items[i].$1 + items[i].$2}.',
          '180 $minus ${items[i].$1 + items[i].$2} = ${items[i].$3}, so the missing angle is ${items[i].$3}°.',
        ],
        hint: 'The three angles add to 180 degrees.',
      ),
  ];
}

List<MathExercise> _metricMore() {
  const items = [
    (
      'How many millimetres are in 4 centimetres?',
      40.0,
      [
        '1 centimetre = 10 millimetres.',
        '4 × 10 = 40.',
        'There are 40 millimetres in 4 centimetres.',
      ],
    ),
    (
      'How many metres are in 700 centimetres?',
      7.0,
      [
        '100 centimetres = 1 metre.',
        '700 ÷ 100 = 7.',
        '700 centimetres is 7 metres.',
      ],
    ),
    (
      'How many grams are in 6 kilograms?',
      6000.0,
      [
        '1 kilogram = 1000 grams.',
        '6 × 1000 = 6000.',
        'There are 6000 grams in 6 kilograms.',
      ],
    ),
    (
      'How many litres are in 3 kilolitres?',
      3000.0,
      [
        '1 kilolitre = 1000 litres.',
        '3 × 1000 = 3000.',
        'There are 3000 litres in 3 kilolitres.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5met${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Metric conversions',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [100, -100, 10, -10, 1000],
          'g5met${i + 5}',
        ),
        steps: items[i].$3,
        hint: 'Remember how many small units make one big unit.',
      ),
  ];
}

List<MathExercise> _bestValueMore() {
  const items = [
    (
      'A pack of 3 notebooks costs \$9. How much does one notebook cost?',
      '\$3',
      3.0,
      ['\$3', '\$2', '\$4', '\$6'],
      [
        'Divide the total cost by the number of notebooks.',
        '\$9 ÷ 3 = \$3.',
        'One notebook costs \$3.',
      ],
    ),
    (
      'A 5 kg bag of rice costs \$10. How much does 1 kg cost?',
      '\$2',
      2.0,
      ['\$2', '\$1', '\$3', '\$5'],
      [
        'Divide the total cost by the number of kilograms.',
        '\$10 ÷ 5 = \$2.',
        'One kilogram costs \$2.',
      ],
    ),
    (
      'A box of 4 juice boxes costs \$6. How much does one juice box cost?',
      '\$1.50',
      1.5,
      ['\$1.50', '\$2', '\$1', '\$3'],
      [
        'Divide the total cost by the number of juice boxes.',
        '\$6 ÷ 4 = \$1.50.',
        'One juice box costs \$1.50.',
      ],
    ),
    (
      'A pack of 10 pencils costs \$5. How much does one pencil cost?',
      '\$0.50',
      0.5,
      ['\$0.50', '\$1', '\$0.25', '\$2'],
      [
        'Divide the total cost by the number of pencils.',
        '\$5 ÷ 10 = \$0.50.',
        'One pencil costs \$0.50.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5val${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Best value',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5val${i + 5}'),
        steps: items[i].$5,
        hint: 'Divide the price by how many you get.',
      ),
  ];
}

List<MathExercise> _budgetMore() {
  const items = [
    (
      'Jake has \$60. He buys a toy for \$25 and a snack for \$8. How much money does he have left?',
      '\$27',
      27.0,
      ['\$27', '\$25', '\$30', '\$20'],
      [
        'Add what he spent: \$25 + \$8 = \$33.',
        'Subtract from what he had: \$60 $minus \$33 = \$27.',
        'Jake has \$27 left.',
      ],
    ),
    (
      'Nina earns \$12 a week for 6 weeks. How much does she earn in all?',
      '\$72',
      72.0,
      ['\$72', '\$60', '\$84', '\$48'],
      [
        'Multiply the weekly pay by the number of weeks.',
        '\$12 × 6 = \$72.',
        'Nina earns \$72 in all.',
      ],
    ),
    (
      'Omar has \$40. He spends \$9 on a game and \$11 on a book. How much is left?',
      '\$20',
      20.0,
      ['\$20', '\$15', '\$25', '\$30'],
      [
        'Add what he spent: \$9 + \$11 = \$20.',
        'Subtract from what he had: \$40 $minus \$20 = \$20.',
        'Omar has \$20 left.',
      ],
    ),
    (
      'Zoe has \$75. She buys 2 tickets at \$18 each. How much change does she get?',
      '\$39',
      39.0,
      ['\$39', '\$36', '\$42', '\$45'],
      [
        'Two tickets cost 2 × \$18 = \$36.',
        'Subtract from what she paid with: \$75 $minus \$36 = \$39.',
        'Zoe gets \$39 change.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5bud${i + 5}',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Budgets',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5bud${i + 5}'),
        steps: items[i].$5,
        hint: 'Work out what was spent first.',
      ),
  ];
}
