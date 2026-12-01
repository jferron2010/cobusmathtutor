// Grade 6 drills, Ontario Mathematics 2020.
// Number: whole numbers to 1,000,000, integers, divisibility,
// dividing a whole number by a fraction, decimals.
// Algebra: growing patterns, two step equations, expressions.
// Data: mean and broken line graphs. Spatial Sense: area,
// surface area, angles. Financial Literacy: interest and goals.

import '../models.dart';
import 'builders.dart';
import 'drills6b.dart';

List<MathExercise> get grade6Drills => [
      ..._intAdd(),
      ..._intSub(),
      ..._divByFraction(),
      ..._decMult(),
      ..._fracUnlike(),
      ..._growingPattern(),
      ..._equation2(),
      ..._expression(),
      ..._mean(),
      ..._brokenLine(),
      ..._areaPara(),
      ..._surfaceArea(),
      ..._angles(),
      ..._interest(),
      ..._goals(),
      ...grade6ExtraDrills,
    ];

List<MathExercise> _intAdd() {
  const items = [
    (-4, 9, 'Start at ${minus}4 on a number line and move 9 steps to the right.', 5.0),
    (-7, 3, 'Start at ${minus}7 on a number line and move 3 steps to the right.', -4.0),
    (6, -8, 'Start at 6 on a number line and move 8 steps to the left.', -2.0),
    (-5, -6, 'Start at ${minus}5 on a number line and move 6 steps to the left.', -11.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ia${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Adding integers',
        question:
            'What is ${fmtNum(items[i].$1.toDouble())} + ${fmtNum(items[i].$2.toDouble())}?',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [1, -1, 2, -2, 10],
          'g6ia${i + 1}',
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

List<MathExercise> _intSub() {
  const items = [
    (
      'What is 3 $minus 8?',
      'Think of a number line.',
      'Start at 3 and move 8 steps to the left.',
      '3 $minus 8 = ${minus}5.',
      -5.0,
    ),
    (
      'What is ${minus}2 $minus 5?',
      'Think of a number line.',
      'Start at ${minus}2 and move 5 steps to the left.',
      '${minus}2 $minus 5 = ${minus}7.',
      -7.0,
    ),
    (
      'What is 7 $minus (${minus}3)?',
      'Subtracting a negative is the same as adding.',
      '7 $minus (${minus}3) = 7 + 3.',
      '7 + 3 = 10.',
      10.0,
    ),
    (
      'What is ${minus}4 $minus (${minus}9)?',
      'Subtracting a negative is the same as adding.',
      '${minus}4 $minus (${minus}9) = ${minus}4 + 9.',
      '${minus}4 + 9 = 5.',
      5.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6is${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Subtracting integers',
        question: items[i].$1,
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g6is${i + 1}',
        ),
        steps: [items[i].$2, items[i].$3, items[i].$4],
        hint: 'Subtracting a negative is the same as adding.',
      ),
  ];
}

List<MathExercise> _divByFraction() {
  const items = [
    (4, 2, 'halves', 'half'),
    (3, 4, 'quarters', 'quarter'),
    (2, 3, 'thirds', 'third'),
    (5, 5, 'fifths', 'fifth'),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6df${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Dividing by a fraction',
        question: 'What is ${items[i].$1} ÷ 1/${items[i].$2}?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [2, -2, 4, -4, 1],
          'g6df${i + 1}',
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

List<MathExercise> _decMult() {
  const items = [
    ('2.5', '4', '25', '4', '100', 1, '10', 10.0),
    ('1.2', '3', '12', '3', '36', 1, '3.6', 3.6),
    ('0.5', '8', '5', '8', '40', 1, '4', 4.0),
    ('3.25', '2', '325', '2', '650', 2, '6.5', 6.5),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6dm${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Multiplying decimals',
        question: 'What is ${items[i].$1} × ${items[i].$2}?',
        answerValue: items[i].$8,
        options: numOptions(
          items[i].$8,
          [0.1, -0.1, 1, -1, 10],
          'g6dm${i + 1}',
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

List<MathExercise> _fracUnlike() {
  const items = [
    (
      'What is 1/2 + 1/4?',
      '3/4',
      0.75,
      ['3/4', '2/6', '1/2', '2/4'],
      [
        'Find a common bottom. Halves and quarters both fit in quarters.',
        '1/2 = 2/4, so the question becomes 2/4 + 1/4.',
        '2/4 + 1/4 = 3/4.',
      ],
    ),
    (
      'What is 1/3 + 1/6?',
      '1/2',
      0.5,
      ['1/2', '2/9', '1/3', '3/6'],
      [
        'Find a common bottom. Thirds and sixths both fit in sixths.',
        '1/3 = 2/6, so the question becomes 2/6 + 1/6.',
        '2/6 + 1/6 = 3/6, which simplifies to 1/2.',
      ],
    ),
    (
      'What is 2/3 $minus 1/6?',
      '1/2',
      0.5,
      ['1/2', '1/6', '1/3', '3/6'],
      [
        'Find a common bottom. Thirds and sixths both fit in sixths.',
        '2/3 = 4/6, so the question becomes 4/6 $minus 1/6.',
        '4/6 $minus 1/6 = 3/6, which simplifies to 1/2.',
      ],
    ),
    (
      'What is 1/4 + 2/3?',
      '11/12',
      11 / 12,
      ['11/12', '3/7', '5/12', '1/2'],
      [
        'Find a common bottom. Quarters and thirds both fit in twelfths.',
        '1/4 = 3/12 and 2/3 = 8/12.',
        '3/12 + 8/12 = 11/12.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6fu${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Fractions with unlike denominators',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6fu${i + 1}'),
        steps: items[i].$5,
        hint: 'Find a common bottom first.',
      ),
  ];
}

List<MathExercise> _growingPattern() {
  const items = [
    ('3, 6, 9, 12', 3, '3n', 10, 30.0, '3 × 10 = 30'),
    ('5, 10, 15, 20', 5, '5n', 8, 40.0, '5 × 8 = 40'),
    ('2, 5, 8, 11', 3, '3n $minus 1', 10, 29.0, '3 × 10 $minus 1 = 29'),
    ('4, 9, 14, 19', 5, '5n $minus 1', 7, 34.0, '5 × 7 $minus 1 = 34'),
  ];
  const ordinals = {10: '10th', 8: '8th', 7: '7th'};
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6gp${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Growing patterns',
        question:
            'What is the ${ordinals[items[i].$4]} term in this pattern? ${items[i].$1}, ...',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [3, -3, 10, -10, 1],
          'g6gp${i + 1}',
        ),
        steps: [
          'The pattern grows by ${items[i].$2} each time.',
          'The nth term is ${items[i].$3}.',
          'The ${ordinals[items[i].$4]} term is ${items[i].$6}.',
        ],
        hint: 'Find how much the pattern grows by each time.',
      ),
  ];
}

List<MathExercise> _equation2() {
  const items = [
    (2, 3, '+', 11, 4.0),
    (3, 2, minus, 10, 4.0),
    (4, 5, '+', 21, 4.0),
    (5, 7, minus, 18, 5.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6eq${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Two step equations',
        question:
            'Solve for x. ${items[i].$1}x ${items[i].$3} ${items[i].$2} = ${items[i].$4}',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g6eq${i + 1}',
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

List<MathExercise> _expression() {
  const items = [
    (
      '2x + 3x',
      'x = 4',
      '2 × 4 + 3 × 4',
      '8 + 12 = 20',
      'The value is 20.',
      20.0,
    ),
    (
      '5a $minus 2a',
      'a = 6',
      '5 × 6 $minus 2 × 6',
      '30 $minus 12 = 18',
      'The value is 18.',
      18.0,
    ),
    (
      '3m + 4',
      'm = 5',
      '3 × 5 + 4',
      '15 + 4 = 19',
      'The value is 19.',
      19.0,
    ),
    (
      '4n $minus 3',
      'n = 8',
      '4 × 8 $minus 3',
      '32 $minus 3 = 29',
      'The value is 29.',
      29.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ex${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.algebra,
        topic: 'Evaluating expressions',
        question: 'Evaluate ${items[i].$1} when ${items[i].$2}.',
        answerValue: items[i].$6,
        options: numOptions(
          items[i].$6,
          [1, -1, 2, -2, 10],
          'g6ex${i + 1}',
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

List<MathExercise> _mean() {
  const items = [
    ([4, 8, 6, 10, 2], 6.0),
    ([12, 15, 9, 12, 12], 12.0),
    ([5, 7, 9, 11, 13], 9.0),
    ([20, 25, 30, 25], 25.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6mean${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Mean average',
        question:
            'What is the mean of ${items[i].$1.join(', ')}?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g6mean${i + 1}',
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

List<MathExercise> _brokenLine() {
  const intro =
      'A broken line graph shows the temperature at noon each day: Monday 12°C, Tuesday 15°C, Wednesday 18°C, Thursday 14°C, Friday 20°C.';
  const items = [
    (
      'How much warmer was Friday than Monday?',
      8.0,
      [
        'Friday was 20°C and Monday was 12°C.',
        '20 $minus 12 = 8.',
        'Friday was 8 degrees warmer than Monday.',
      ],
    ),
    (
      'What was the temperature on Wednesday?',
      18.0,
      [
        'Find Wednesday on the graph.',
        'The point sits at 18.',
        'The temperature on Wednesday was 18°C.',
      ],
    ),
    (
      'How much did the temperature rise from Monday to Tuesday?',
      3.0,
      [
        'Monday was 12°C and Tuesday was 15°C.',
        '15 $minus 12 = 3.',
        'The temperature rose 3 degrees.',
      ],
    ),
    (
      'How much did the temperature fall from Wednesday to Thursday?',
      4.0,
      [
        'Wednesday was 18°C and Thursday was 14°C.',
        '18 $minus 14 = 4.',
        'The temperature fell 4 degrees.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6bl${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.data,
        topic: 'Reading a broken line graph',
        question: '$intro ${items[i].$1}',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g6bl${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'Read the value for each day first.',
      ),
  ];
}

List<MathExercise> _areaPara() {
  const items = [
    (8, 5),
    (12, 6),
    (7, 9),
    (15, 4),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6area${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Area of a parallelogram',
        question:
            'A parallelogram has a base of ${items[i].$1} cm and a height of ${items[i].$2} cm. What is its area in square centimetres?',
        answerValue: (items[i].$1 * items[i].$2).toDouble(),
        options: numOptions(
          (items[i].$1 * items[i].$2).toDouble(),
          [5, -5, 10, -10, 2],
          'g6area${i + 1}',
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

List<MathExercise> _surfaceArea() {
  const items = [
    (4, 3, 2),
    (5, 5, 5),
    (6, 4, 3),
    (10, 2, 3),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6sa${i + 1}',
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
          'g6sa${i + 1}',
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

List<MathExercise> _angles() {
  const items = [
    ('complementary', 35, 90, 55),
    ('supplementary', 110, 180, 70),
    ('complementary', 25, 90, 65),
    ('supplementary', 75, 180, 105),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6ang${i + 1}',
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
          'g6ang${i + 1}',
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

List<MathExercise> _interest() {
  const items = [
    (400, 5, 20.0),
    (600, 3, 18.0),
    (250, 4, 10.0),
    (800, 2, 16.0),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6int${i + 1}',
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
          'g6int${i + 1}',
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

List<MathExercise> _goals() {
  const items = [
    (
      'Sara wants to save \$240 in 8 weeks. How much must she save each week?',
      '\$30',
      30.0,
      ['\$30', '\$24', '\$40', '\$20'],
      [
        'Divide the total by the number of weeks.',
        '\$240 ÷ 8 = \$30.',
        'Sara must save \$30 each week.',
      ],
    ),
    (
      'A game costs \$90. Liam saves \$15 a week. How many weeks until he can buy it?',
      '6',
      6.0,
      ['6', '5', '7', '9'],
      [
        'Divide the cost by the weekly savings.',
        '\$90 ÷ \$15 = 6.',
        'Liam needs 6 weeks.',
      ],
    ),
    (
      'Emma needs \$500 for a trip. She has \$200 saved. How much more does she need?',
      '\$300',
      300.0,
      ['\$300', '\$200', '\$700', '\$250'],
      [
        'Subtract what she has from what she needs.',
        '\$500 $minus \$200 = \$300.',
        'Emma needs \$300 more.',
      ],
    ),
    (
      'A club charges a \$20 fee plus \$5 a month. How much does a year cost?',
      '\$80',
      80.0,
      ['\$80', '\$60', '\$75', '\$100'],
      [
        'Twelve months cost 12 × \$5 = \$60.',
        'Add the fee: \$60 + \$20 = \$80.',
        'A year costs \$80.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g6goal${i + 1}',
        grade: GradeLevel.six,
        strand: Strand.financial,
        topic: 'Saving goals',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g6goal${i + 1}'),
        steps: items[i].$5,
        hint: 'Work out what happens each week or month first.',
      ),
  ];
}
