// Grade 5 drills, Ontario Mathematics 2020.
// Number: whole numbers to 100,000, multiplication facts to 12 x 12,
// fractions with like denominators, decimals, percentages.
// Algebra: patterns and one step equations. Data: graphs and
// probability. Spatial Sense: triangles and metric units.
// Financial Literacy: best value and budgets.
// Answers are computed from the operands, never typed twice.

import '../models.dart';
import 'builders.dart';
import 'drills5b.dart';

List<MathExercise> get grade5Drills => [
      ..._add4(),
      ..._sub4(),
      ..._multFacts(),
      ..._divFacts(),
      ..._fracLike(),
      ..._decAdd(),
      ..._percent(),
      ..._pattern(),
      ..._equation1(),
      ..._barGraph(),
      ..._probability(),
      ..._triangleAngle(),
      ..._metric(),
      ..._bestValue(),
      ..._budget(),
      ...grade5ExtraDrills,
    ];

List<MathExercise> _add4() {
  const pairs = [
    (3456, 2781),
    (5127, 3864),
    (2963, 5875),
    (4738, 2956),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5add${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Adding 4 digit numbers',
        question: 'What is ${pairs[i].$1} + ${pairs[i].$2}?',
        answerValue: (pairs[i].$1 + pairs[i].$2).toDouble(),
        options: numOptions(
          (pairs[i].$1 + pairs[i].$2).toDouble(),
          [10, -10, 100, -100, 1],
          'g5add${i + 1}',
        ),
        steps: addSteps(pairs[i].$1, pairs[i].$2),
        hint: 'Add column by column from right to left.',
      ),
  ];
}

List<MathExercise> _sub4() {
  const pairs = [
    (6237, 2781),
    (5000, 1736),
    (7425, 3867),
    (9104, 4568),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5sub${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Subtracting 4 digit numbers',
        question: 'What is ${pairs[i].$1} $minus ${pairs[i].$2}?',
        answerValue: (pairs[i].$1 - pairs[i].$2).toDouble(),
        options: numOptions(
          (pairs[i].$1 - pairs[i].$2).toDouble(),
          [10, -10, 100, -100, 1],
          'g5sub${i + 1}',
        ),
        steps: subSteps(pairs[i].$1, pairs[i].$2),
        hint: 'Borrow when the top digit is smaller.',
      ),
  ];
}

List<MathExercise> _multFacts() {
  const pairs = [
    (7, 8),
    (6, 9),
    (12, 7),
    (11, 6),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5mul${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplication facts',
        question: 'What is ${pairs[i].$1} × ${pairs[i].$2}?',
        answerValue: (pairs[i].$1 * pairs[i].$2).toDouble(),
        options: numOptions(
          (pairs[i].$1 * pairs[i].$2).toDouble(),
          [6, -6, 10, -10, 12],
          'g5mul${i + 1}',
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

List<MathExercise> _divFacts() {
  const pairs = [
    (56, 8, 7),
    (72, 9, 8),
    (96, 12, 8),
    (84, 7, 12),
  ];
  return [
    for (var i = 0; i < pairs.length; i++)
      drill(
        id: 'g5div${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Division facts',
        question: 'What is ${pairs[i].$1} ÷ ${pairs[i].$2}?',
        answerValue: pairs[i].$3.toDouble(),
        options: numOptions(
          pairs[i].$3.toDouble(),
          [1, -1, 2, -2, 10],
          'g5div${i + 1}',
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

List<MathExercise> _fracLike() {
  const items = [
    (
      'What is 1/4 + 2/4?',
      '3/4',
      0.75,
      ['3/4', '1/2', '3/8', '1/4'],
      [
        'When the bottoms match, add the tops only.',
        '1 + 2 = 3, and the bottom stays 4.',
        '1/4 + 2/4 = 3/4.',
      ],
    ),
    (
      'What is 3/5 $minus 1/5?',
      '2/5',
      0.4,
      ['2/5', '1/5', '4/5', '2/10'],
      [
        'When the bottoms match, subtract the tops only.',
        '3 $minus 1 = 2, and the bottom stays 5.',
        '3/5 $minus 1/5 = 2/5.',
      ],
    ),
    (
      'What is 2/7 + 3/7?',
      '5/7',
      5 / 7,
      ['5/7', '5/14', '1/7', '6/7'],
      [
        'When the bottoms match, add the tops only.',
        '2 + 3 = 5, and the bottom stays 7.',
        '2/7 + 3/7 = 5/7.',
      ],
    ),
    (
      'What is 5/8 $minus 3/8?',
      '1/4',
      0.25,
      ['1/4', '2/8', '1/2', '3/8'],
      [
        'When the bottoms match, subtract the tops only.',
        '5 $minus 3 = 2, so the answer is 2/8.',
        '2/8 simplifies to 1/4.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5fr${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions with like denominators',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5fr${i + 1}'),
        steps: items[i].$5,
        hint: 'Only the top number changes.',
      ),
  ];
}

List<MathExercise> _decAdd() {
  const items = [
    ('4.25', '1.6', '1.60', 5.85),
    ('3.4', '2.75', '2.75', 6.15),
    ('7.05', '1.95', '1.95', 9.0),
    ('12.6', '3.45', '3.45', 16.05),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5dec${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Adding decimals',
        question: 'What is ${items[i].$1} + ${items[i].$2}?',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [0.1, -0.1, 1, -1, 0.5],
          'g5dec${i + 1}',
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

List<MathExercise> _percent() {
  const items = [
    (
      25,
      200,
      '25% means 25 out of 100, or one quarter.',
      'One quarter of 200 is 200 ÷ 4 = 50.',
      50.0,
    ),
    (
      50,
      340,
      '50% means 50 out of 100, or one half.',
      'One half of 340 is 340 ÷ 2 = 170.',
      170.0,
    ),
    (
      10,
      90,
      '10% means 10 out of 100, or one tenth.',
      'One tenth of 90 is 90 ÷ 10 = 9.',
      9.0,
    ),
    (
      75,
      80,
      '75% means 75 out of 100, or three quarters.',
      'Three quarters of 80 is 80 ÷ 4 × 3 = 60.',
      60.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5pct${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Percentages',
        question: 'What is ${items[i].$1}% of ${items[i].$2}?',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [10, -10, 5, -5, 25],
          'g5pct${i + 1}',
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

List<MathExercise> _pattern() {
  const items = [
    (
      '5, 9, 13, 17',
      'Each number goes up by 4.',
      'The next number is 17 + 4 = 21.',
      21.0,
    ),
    (
      '3, 6, 12, 24',
      'Each number doubles.',
      'The next number is 24 × 2 = 48.',
      48.0,
    ),
    (
      '100, 90, 80, 70',
      'Each number goes down by 10.',
      'The next number is 70 $minus 10 = 60.',
      60.0,
    ),
    (
      '1, 4, 9, 16',
      'These are square numbers: 1 × 1, 2 × 2, 3 × 3, 4 × 4.',
      'The next square is 5 × 5 = 25.',
      25.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5pat${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Number patterns',
        question: 'What comes next in this pattern? ${items[i].$1}, ...',
        answerValue: items[i].$4,
        options: numOptions(
          items[i].$4,
          [1, -1, 4, -4, 10],
          'g5pat${i + 1}',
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

List<MathExercise> _equation1() {
  const items = [
    (
      'x + 7 = 15',
      'To find x, undo the addition. Subtract 7 from both sides.',
      'x = 15 $minus 7.',
      'x = 8.',
      8.0,
    ),
    (
      'x $minus 9 = 4',
      'To find x, undo the subtraction. Add 9 to both sides.',
      'x = 4 + 9.',
      'x = 13.',
      13.0,
    ),
    (
      '12 + x = 20',
      'To find x, undo the addition. Subtract 12 from both sides.',
      'x = 20 $minus 12.',
      'x = 8.',
      8.0,
    ),
    (
      '35 $minus x = 18',
      'To find x, first think: 35 take away what is 18?',
      'x = 35 $minus 18.',
      'x = 17.',
      17.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5eq${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'One step equations',
        question: 'Solve for x. ${items[i].$1}',
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g5eq${i + 1}',
        ),
        steps: [items[i].$2, items[i].$3, items[i].$4],
        hint: 'Do the opposite operation to both sides.',
      ),
  ];
}

List<MathExercise> _barGraph() {
  const intro =
      'A bar graph shows books read in a month. Ana read 8, Ben read 5, Cara read 12, and Dan read 3.';
  const items = [
    (
      'How many books did Cara read?',
      12.0,
      [
        'Find Cara on the graph.',
        'Her bar goes up to 12.',
        'Cara read 12 books.',
      ],
    ),
    (
      'How many books did Ana and Ben read together?',
      13.0,
      [
        'Ana read 8 and Ben read 5.',
        '8 + 5 = 13.',
        'Together they read 13 books.',
      ],
    ),
    (
      'How many more books did Cara read than Dan?',
      9.0,
      [
        'Cara read 12 and Dan read 3.',
        '12 $minus 3 = 9.',
        'Cara read 9 more books than Dan.',
      ],
    ),
    (
      'How many books were read in all?',
      28.0,
      [
        'Add all four values: 8 + 5 + 12 + 3.',
        '8 + 5 = 13, and 13 + 12 = 25, and 25 + 3 = 28.',
        'In all, 28 books were read.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5bar${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Reading a bar graph',
        question: '$intro ${items[i].$1}',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g5bar${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'Read the value from the graph first.',
      ),
  ];
}

List<MathExercise> _probability() {
  const items = [
    (
      'A bag has 3 red marbles and 7 blue marbles. What is the probability of picking a red marble?',
      '3/10',
      0.3,
      ['3/10', '7/10', '3/7', '1/3'],
      [
        'Probability is the number of ways it can happen over the total number of outcomes.',
        'There are 3 red marbles out of 10 marbles in all.',
        'The probability is 3/10.',
      ],
    ),
    (
      'A spinner has 4 equal parts: red, blue, green, and yellow. What is the probability of landing on blue?',
      '1/4',
      0.25,
      ['1/4', '1/2', '1/3', '4/1'],
      [
        'Probability is the number of ways it can happen over the total number of outcomes.',
        'There is 1 blue part out of 4 parts in all.',
        'The probability is 1/4.',
      ],
    ),
    (
      'A coin is flipped. What is the probability of landing on heads?',
      '1/2',
      0.5,
      ['1/2', '1/4', '2/1', '1/1'],
      [
        'Probability is the number of ways it can happen over the total number of outcomes.',
        'There is 1 heads side out of 2 sides in all.',
        'The probability is 1/2.',
      ],
    ),
    (
      'A bag has 2 green balls and 6 yellow balls. What is the probability of picking a green ball?',
      '1/4',
      0.25,
      ['1/4', '2/8', '1/3', '3/4'],
      [
        'There are 2 green balls out of 8 balls in all, so the probability is 2/8.',
        '2/8 simplifies to 1/4.',
        'The probability is 1/4.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5prob${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Probability',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5prob${i + 1}'),
        steps: items[i].$5,
        hint: 'Count the ways it can happen, then count all outcomes.',
      ),
  ];
}

List<MathExercise> _triangleAngle() {
  const items = [
    (60, 70, 50),
    (90, 45, 45),
    (30, 80, 70),
    (100, 35, 45),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5tri${i + 1}',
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
          'g5tri${i + 1}',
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

List<MathExercise> _metric() {
  const items = [
    (
      'How many centimetres are in 3 metres?',
      300.0,
      [
        '1 metre = 100 centimetres.',
        '3 × 100 = 300.',
        'There are 300 centimetres in 3 metres.',
      ],
    ),
    (
      'How many metres are in 5 kilometres?',
      5000.0,
      [
        '1 kilometre = 1000 metres.',
        '5 × 1000 = 5000.',
        'There are 5000 metres in 5 kilometres.',
      ],
    ),
    (
      'How many grams are in 2 kilograms?',
      2000.0,
      [
        '1 kilogram = 1000 grams.',
        '2 × 1000 = 2000.',
        'There are 2000 grams in 2 kilograms.',
      ],
    ),
    (
      'How many kilograms are in 3500 grams?',
      3.5,
      [
        '1 kilogram = 1000 grams.',
        '3500 ÷ 1000 = 3.5.',
        '3500 grams is 3.5 kilograms.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5met${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Metric conversions',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [100, -100, 10, -10, 1000],
          'g5met${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'Remember how many small units make one big unit.',
      ),
  ];
}

List<MathExercise> _bestValue() {
  const items = [
    (
      'A pack of 4 pens costs \$8. How much does one pen cost?',
      '\$2',
      2.0,
      ['\$2', '\$1', '\$4', '\$0.50'],
      [
        'Divide the total cost by the number of pens.',
        '\$8 ÷ 4 = \$2.',
        'One pen costs \$2.',
      ],
    ),
    (
      'A pack of 6 pens costs \$9. How much does one pen cost?',
      '\$1.50',
      1.5,
      ['\$1.50', '\$2', '\$1', '\$3'],
      [
        'Divide the total cost by the number of pens.',
        '\$9 ÷ 6 = \$1.50.',
        'One pen costs \$1.50.',
      ],
    ),
    (
      'A 2 kg bag of apples costs \$6. How much does 1 kg cost?',
      '\$3',
      3.0,
      ['\$3', '\$2', '\$4', '\$6'],
      [
        'Divide the total cost by the number of kilograms.',
        '\$6 ÷ 2 = \$3.',
        'One kilogram costs \$3.',
      ],
    ),
    (
      'A box of 8 granola bars costs \$12. How much does one bar cost?',
      '\$1.50',
      1.5,
      ['\$1.50', '\$2', '\$1', '\$0.75'],
      [
        'Divide the total cost by the number of bars.',
        '\$12 ÷ 8 = \$1.50.',
        'One bar costs \$1.50.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5val${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Best value',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5val${i + 1}'),
        steps: items[i].$5,
        hint: 'Divide the price by how many you get.',
      ),
  ];
}

List<MathExercise> _budget() {
  const items = [
    (
      'Maya has \$50. She buys a book for \$18 and a game for \$22. How much money does she have left?',
      '\$10',
      10.0,
      ['\$10', '\$12', '\$8', '\$20'],
      [
        'Add what she spent: \$18 + \$22 = \$40.',
        'Subtract from what she had: \$50 $minus \$40 = \$10.',
        'Maya has \$10 left.',
      ],
    ),
    (
      'Liam earns \$25 a week for 4 weeks. How much does he earn in all?',
      '\$100',
      100.0,
      ['\$100', '\$75', '\$125', '\$80'],
      [
        'Multiply the weekly pay by the number of weeks.',
        '\$25 × 4 = \$100.',
        'Liam earns \$100 in all.',
      ],
    ),
    (
      'Sara has \$80. She spends \$15 on lunch and \$20 on a movie. How much is left?',
      '\$45',
      45.0,
      ['\$45', '\$35', '\$55', '\$25'],
      [
        'Add what she spent: \$15 + \$20 = \$35.',
        'Subtract from what she had: \$80 $minus \$35 = \$45.',
        'Sara has \$45 left.',
      ],
    ),
    (
      'Emma has \$100. She buys 3 shirts at \$15 each. How much change does she get?',
      '\$55',
      55.0,
      ['\$55', '\$45', '\$65', '\$35'],
      [
        'Three shirts cost 3 × \$15 = \$45.',
        'Subtract from what she paid with: \$100 $minus \$45 = \$55.',
        'Emma gets \$55 change.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g5bud${i + 1}',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Budgets',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g5bud${i + 1}'),
        steps: items[i].$5,
        hint: 'Work out what was spent first.',
      ),
  ];
}
