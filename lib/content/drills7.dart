// Grade 7 drills, Ontario Mathematics 2020.
// Number: integers, fractions with unlike denominators, factors
// and multiples, exponents, rational numbers. Algebra: equations
// with variables on both sides, proportions, evaluating expressions.
// Data: circle graphs and independent events. Spatial Sense: circles,
// cylinders, dilations. Financial Literacy: exchange rates and
// interest.

import '../models.dart';
import 'builders.dart';
import 'drills7b.dart';

List<MathExercise> get grade7Drills => [
      ..._intAddSub(),
      ..._fracAddUnlike(),
      ..._factors(),
      ..._exponents(),
      ..._rationalOrder(),
      ..._equation3(),
      ..._proportion(),
      ..._evaluate(),
      ..._circleGraph(),
      ..._probEvents(),
      ..._circleArea(),
      ..._cylinderVolume(),
      ..._dilation(),
      ..._exchange(),
      ..._interestBorrow(),
      ...grade7ExtraDrills,
    ];

List<MathExercise> _intAddSub() {
  const items = [
    (
      'What is ${minus}6 $minus 4?',
      'Think of a number line.',
      'Start at ${minus}6 and move 4 steps to the left.',
      '${minus}6 $minus 4 = ${minus}10.',
      -10.0,
    ),
    (
      'What is 5 $minus (${minus}2)?',
      'Subtracting a negative is the same as adding.',
      '5 $minus (${minus}2) = 5 + 2.',
      '5 + 2 = 7.',
      7.0,
    ),
    (
      'What is ${minus}9 + 4?',
      'Think of a number line.',
      'Start at ${minus}9 and move 4 steps to the right.',
      '${minus}9 + 4 = ${minus}5.',
      -5.0,
    ),
    (
      'What is ${minus}3 $minus (${minus}8)?',
      'Subtracting a negative is the same as adding.',
      '${minus}3 $minus (${minus}8) = ${minus}3 + 8.',
      '${minus}3 + 8 = 5.',
      5.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7int${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Adding and subtracting integers',
        question: items[i].$1,
        answerValue: items[i].$5,
        options: numOptions(
          items[i].$5,
          [1, -1, 2, -2, 10],
          'g7int${i + 1}',
        ),
        steps: [items[i].$2, items[i].$3, items[i].$4],
        hint: 'Subtracting a negative is the same as adding.',
      ),
  ];
}

List<MathExercise> _fracAddUnlike() {
  const items = [
    (
      'What is 2/3 + 1/4?',
      '11/12',
      11 / 12,
      ['11/12', '5/7', '3/4', '1/2'],
      [
        'Find a common bottom. Thirds and quarters both fit in twelfths.',
        '2/3 = 8/12 and 1/4 = 3/12.',
        '8/12 + 3/12 = 11/12.',
      ],
    ),
    (
      'What is 1/2 + 2/5?',
      '9/10',
      0.9,
      ['9/10', '3/7', '7/10', '1/2'],
      [
        'Find a common bottom. Halves and fifths both fit in tenths.',
        '1/2 = 5/10 and 2/5 = 4/10.',
        '5/10 + 4/10 = 9/10.',
      ],
    ),
    (
      'What is 5/6 $minus 1/3?',
      '1/2',
      0.5,
      ['1/2', '4/6', '1/3', '2/3'],
      [
        'Find a common bottom. Sixths and thirds both fit in sixths.',
        '1/3 = 2/6, so the question becomes 5/6 $minus 2/6.',
        '5/6 $minus 2/6 = 3/6, which simplifies to 1/2.',
      ],
    ),
    (
      'What is 7/8 $minus 1/4?',
      '5/8',
      0.625,
      ['5/8', '6/8', '1/2', '3/4'],
      [
        'Find a common bottom. Eighths and quarters both fit in eighths.',
        '1/4 = 2/8, so the question becomes 7/8 $minus 2/8.',
        '7/8 $minus 2/8 = 5/8.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7fr${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Fractions with unlike denominators',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7fr${i + 1}'),
        steps: items[i].$5,
        hint: 'Find a common bottom first.',
      ),
  ];
}

List<MathExercise> _factors() {
  const items = [
    (
      'What is the greatest common factor of 12 and 18?',
      6.0,
      [
        'List the factors of 12: 1, 2, 3, 4, 6, 12.',
        'List the factors of 18: 1, 2, 3, 6, 9, 18.',
        'The greatest factor they share is 6.',
      ],
    ),
    (
      'What is the greatest common factor of 24 and 36?',
      12.0,
      [
        'List the factors of 24: 1, 2, 3, 4, 6, 8, 12, 24.',
        'List the factors of 36: 1, 2, 3, 4, 6, 9, 12, 18, 36.',
        'The greatest factor they share is 12.',
      ],
    ),
    (
      'What is the least common multiple of 4 and 6?',
      12.0,
      [
        'List multiples of 4: 4, 8, 12, 16.',
        'List multiples of 6: 6, 12, 18.',
        'The smallest multiple they share is 12.',
      ],
    ),
    (
      'What is the least common multiple of 6 and 8?',
      24.0,
      [
        'List multiples of 6: 6, 12, 18, 24.',
        'List multiples of 8: 8, 16, 24.',
        'The smallest multiple they share is 24.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7fac${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Factors and multiples',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [2, -2, 3, -3, 6],
          'g7fac${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'List them out and look for the match.',
      ),
  ];
}

List<MathExercise> _exponents() {
  const items = [
    (
      'What is 9²?',
      81.0,
      [
        '9² means 9 × 9.',
        '9 × 9 = 81.',
        '9² = 81.',
      ],
    ),
    (
      'What is 12²?',
      144.0,
      [
        '12² means 12 × 12.',
        '12 × 12 = 144.',
        '12² = 144.',
      ],
    ),
    (
      'What is 5³?',
      125.0,
      [
        '5³ means 5 × 5 × 5.',
        '5 × 5 = 25, and 25 × 5 = 125.',
        '5³ = 125.',
      ],
    ),
    (
      'What is the square root of 121?',
      11.0,
      [
        'The square root asks: what number times itself is 121?',
        '11 × 11 = 121.',
        'The square root of 121 is 11.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7exp${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Exponents and square roots',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [10, -10, 5, -5, 20],
          'g7exp${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'A square means the number times itself.',
      ),
  ];
}

List<MathExercise> _rationalOrder() {
  const items = [
    (
      'Write 3/4 as a decimal.',
      '0.75',
      0.75,
      ['0.75', '0.34', '0.43', '1.33'],
      [
        'A fraction means division.',
        '3 ÷ 4 = 0.75.',
        '3/4 = 0.75.',
      ],
    ),
    (
      'Write 0.6 as a percent.',
      '60%',
      60.0,
      ['60%', '6%', '0.6%', '600%'],
      [
        'Percent means out of 100.',
        '0.6 × 100 = 60.',
        '0.6 = 60%.',
      ],
    ),
    (
      'Write 45% as a decimal.',
      '0.45',
      0.45,
      ['0.45', '4.5', '0.045', '45'],
      [
        'Percent means out of 100.',
        '45 ÷ 100 = 0.45.',
        '45% = 0.45.',
      ],
    ),
    (
      'Write 80% as a fraction in lowest terms.',
      '4/5',
      0.8,
      ['4/5', '8/10', '1/5', '80/100'],
      [
        'Percent means out of 100, so 80% = 80/100.',
        'Divide the top and bottom by 20.',
        '80/100 simplifies to 4/5.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7rat${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Fractions, decimals, and percents',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7rat${i + 1}'),
        steps: items[i].$5,
        hint: 'Percent means out of 100.',
      ),
  ];
}

List<MathExercise> _equation3() {
  const items = [
    (
      '2x + 5 = 3x $minus 1',
      [
        'Subtract 2x from both sides: 5 = x $minus 1.',
        'Add 1 to both sides: 6 = x.',
        'x = 6.',
      ],
      6.0,
    ),
    (
      '4x $minus 3 = 2x + 7',
      [
        'Subtract 2x from both sides: 2x $minus 3 = 7.',
        'Add 3 to both sides: 2x = 10.',
        'Divide both sides by 2: x = 5.',
      ],
      5.0,
    ),
    (
      '5x + 2 = 3x + 12',
      [
        'Subtract 3x from both sides: 2x + 2 = 12.',
        'Subtract 2 from both sides: 2x = 10.',
        'Divide both sides by 2: x = 5.',
      ],
      5.0,
    ),
    (
      '3x $minus 5 = x + 9',
      [
        'Subtract x from both sides: 2x $minus 5 = 9.',
        'Add 5 to both sides: 2x = 14.',
        'Divide both sides by 2: x = 7.',
      ],
      7.0,
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7eq${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Equations with x on both sides',
        question: 'Solve for x. ${items[i].$1}',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [1, -1, 2, -2, 10],
          'g7eq${i + 1}',
        ),
        steps: items[i].$2,
        hint: 'Get all the x terms on one side first.',
      ),
  ];
}

List<MathExercise> _proportion() {
  const items = [
    (
      '3 kg of apples costs \$12. How much do 7 kg cost?',
      '\$28',
      28.0,
      ['\$28', '\$21', '\$35', '\$24'],
      [
        'Find the cost of 1 kg: \$12 ÷ 3 = \$4.',
        'Multiply by 7: 7 × \$4 = \$28.',
        '7 kg costs \$28.',
      ],
    ),
    (
      'A car travels 240 km in 3 hours. How far does it travel in 5 hours at the same speed?',
      '400 km',
      400.0,
      ['400 km', '350 km', '450 km', '300 km'],
      [
        'Find the speed: 240 ÷ 3 = 80 km per hour.',
        'Multiply by 5: 5 × 80 = 400.',
        'The car travels 400 km.',
      ],
    ),
    (
      '5 pencils cost \$10. How much do 8 pencils cost?',
      '\$16',
      16.0,
      ['\$16', '\$14', '\$20', '\$12'],
      [
        'Find the cost of 1 pencil: \$10 ÷ 5 = \$2.',
        'Multiply by 8: 8 × \$2 = \$16.',
        '8 pencils cost \$16.',
      ],
    ),
    (
      'A recipe uses 2 cups of flour for 12 muffins. How many cups are needed for 30 muffins?',
      '5',
      5.0,
      ['5', '4', '6', '7.5'],
      [
        'Find the flour per muffin: 2 ÷ 12 = 1/6 cup.',
        'Multiply by 30: 30 × 1/6 = 5.',
        '30 muffins need 5 cups.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7prop${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Proportional relationships',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7prop${i + 1}'),
        steps: items[i].$5,
        hint: 'Find the unit rate first.',
      ),
  ];
}

List<MathExercise> _evaluate() {
  const items = [
    (
      'Evaluate 3a $minus 2b when a = 5 and b = 4.',
      7.0,
      [
        'Replace a with 5 and b with 4: 3 × 5 $minus 2 × 4.',
        '15 $minus 8 = 7.',
        'The value is 7.',
      ],
    ),
    (
      'Evaluate 2x + 5y when x = 3 and y = 2.',
      16.0,
      [
        'Replace x with 3 and y with 2: 2 × 3 + 5 × 2.',
        '6 + 10 = 16.',
        'The value is 16.',
      ],
    ),
    (
      'Evaluate x² + 3 when x = 4.',
      19.0,
      [
        'Replace x with 4: 4² + 3.',
        '4² = 16, so 16 + 3 = 19.',
        'The value is 19.',
      ],
    ),
    (
      'Evaluate 3t $minus 4 when t = 9.',
      23.0,
      [
        'Replace t with 9: 3 × 9 $minus 4.',
        '27 $minus 4 = 23.',
        'The value is 23.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ev${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Evaluating expressions',
        question: items[i].$1,
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 2, -2, 5],
          'g7ev${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'Put the numbers in place of the letters first.',
      ),
  ];
}

List<MathExercise> _circleGraph() {
  const intro =
      'A circle graph shows how 200 students get to school: 50% by bus, 25% walk, 15% by car, and 10% by bike.';
  const items = [
    (
      'How many students take the bus?',
      100.0,
      [
        '50% of 200 students take the bus.',
        '50% means one half.',
        'One half of 200 is 100.',
      ],
    ),
    (
      'How many students walk?',
      50.0,
      [
        '25% of 200 students walk.',
        '25% means one quarter.',
        'One quarter of 200 is 50.',
      ],
    ),
    (
      'How many students ride in a car?',
      30.0,
      [
        '15% of 200 students ride in a car.',
        '15% of 200 is 200 × 0.15 = 30.',
        '30 students ride in a car.',
      ],
    ),
    (
      'How many students do not take the bus?',
      100.0,
      [
        '50% take the bus, so 50% do not.',
        '50% of 200 is 100.',
        '100 students do not take the bus.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7cg${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.data,
        topic: 'Reading a circle graph',
        question: '$intro ${items[i].$1}',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [10, -10, 25, -25, 50],
          'g7cg${i + 1}',
        ),
        steps: items[i].$3,
        hint: 'Turn the percent into a part of the total.',
      ),
  ];
}

List<MathExercise> _probEvents() {
  const items = [
    (
      'A coin is flipped and a die is rolled. What is the probability of heads and a 4?',
      '1/12',
      1 / 12,
      ['1/12', '1/8', '1/6', '2/3'],
      [
        'The probability of heads is 1/2.',
        'The probability of a 4 is 1/6.',
        'Multiply: 1/2 × 1/6 = 1/12.',
      ],
    ),
    (
      'Two coins are flipped. What is the probability of two heads?',
      '1/4',
      0.25,
      ['1/4', '1/2', '1/3', '2/4'],
      [
        'Each coin has a probability of 1/2 for heads.',
        'The flips are independent, so multiply.',
        '1/2 × 1/2 = 1/4.',
      ],
    ),
    (
      'A die is rolled twice. What is the probability of two 6s?',
      '1/36',
      1 / 36,
      ['1/36', '1/12', '1/6', '2/6'],
      [
        'Each roll has a probability of 1/6 for a 6.',
        'The rolls are independent, so multiply.',
        '1/6 × 1/6 = 1/36.',
      ],
    ),
    (
      'A coin is flipped three times. What is the probability of three heads?',
      '1/8',
      0.125,
      ['1/8', '1/6', '1/4', '3/8'],
      [
        'Each flip has a probability of 1/2 for heads.',
        'The flips are independent, so multiply.',
        '1/2 × 1/2 × 1/2 = 1/8.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7pe${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.data,
        topic: 'Independent events',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7pe${i + 1}'),
        steps: items[i].$5,
        hint: 'For independent events, multiply the probabilities.',
      ),
  ];
}

List<MathExercise> _circleArea() {
  const items = [
    (3, 28.26),
    (5, 78.5),
    (10, 314.0),
    (2, 12.56),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ca${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Area of a circle',
        question:
            'A circle has a radius of ${items[i].$1} cm. Use pi = 3.14. What is its area in square centimetres?',
        answerValue: items[i].$2,
        options: numOptions(
          items[i].$2,
          [1, -1, 10, -10, 3.14],
          'g7ca${i + 1}',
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

List<MathExercise> _cylinderVolume() {
  const items = [
    (3, 10, 282.6),
    (2, 5, 62.8),
    (5, 4, 314.0),
    (4, 6, 301.44),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7cv${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Volume of a cylinder',
        question:
            'A cylinder has a radius of ${items[i].$1} cm and a height of ${items[i].$2} cm. Use pi = 3.14. What is its volume in cubic centimetres?',
        answerValue: items[i].$3,
        options: numOptions(
          items[i].$3,
          [10, -10, 1, -1, 20],
          'g7cv${i + 1}',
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

List<MathExercise> _dilation() {
  const items = [
    (
      'A photo 6 cm wide is enlarged by a scale factor of 3. How wide is the enlargement?',
      '18 cm',
      18.0,
      ['18 cm', '9 cm', '12 cm', '3 cm'],
      [
        'Multiply by the scale factor.',
        '6 × 3 = 18.',
        'The enlargement is 18 cm wide.',
      ],
    ),
    (
      'A map uses a scale of 1 cm to 5 km. A road is 4 cm on the map. How long is it in real life?',
      '20 km',
      20.0,
      ['20 km', '9 km', '15 km', '25 km'],
      [
        'Each centimetre on the map is 5 km.',
        '4 × 5 = 20.',
        'The road is 20 km long.',
      ],
    ),
    (
      'A shape is reduced by a scale factor of 1/2. A side of 10 cm becomes how long?',
      '5 cm',
      5.0,
      ['5 cm', '20 cm', '2 cm', '10 cm'],
      [
        'Multiply by the scale factor.',
        '10 × 1/2 = 5.',
        'The side becomes 5 cm.',
      ],
    ),
    (
      'A drawing is enlarged by a scale factor of 2.5. A 4 cm line becomes how long?',
      '10 cm',
      10.0,
      ['10 cm', '6.5 cm', '8 cm', '12 cm'],
      [
        'Multiply by the scale factor.',
        '4 × 2.5 = 10.',
        'The line becomes 10 cm.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7dil${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Scale and dilations',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7dil${i + 1}'),
        steps: items[i].$5,
        hint: 'Multiply the length by the scale factor.',
      ),
  ];
}

List<MathExercise> _exchange() {
  const items = [
    (
      'The exchange rate is 1 US dollar = 1.35 Canadian dollars. How many Canadian dollars is 20 US dollars?',
      '\$27',
      27.0,
      ['\$27', '\$20', '\$35', '\$25'],
      [
        'Multiply the US dollars by the rate.',
        '20 × 1.35 = 27.',
        '20 US dollars is \$27 Canadian.',
      ],
    ),
    (
      '1 euro = 1.45 Canadian dollars. How many Canadian dollars is 10 euros?',
      '\$14.50',
      14.5,
      ['\$14.50', '\$10', '\$20', '\$14'],
      [
        'Multiply the euros by the rate.',
        '10 × 1.45 = 14.50.',
        '10 euros is \$14.50 Canadian.',
      ],
    ),
    (
      '1 US dollar = 1.35 Canadian dollars. How many Canadian dollars is 100 US dollars?',
      '\$135',
      135.0,
      ['\$135', '\$100', '\$150', '\$120'],
      [
        'Multiply the US dollars by the rate.',
        '100 × 1.35 = 135.',
        '100 US dollars is \$135 Canadian.',
      ],
    ),
    (
      'A jacket costs 50 US dollars. At a rate of 1.35, how many Canadian dollars is that?',
      '\$67.50',
      67.5,
      ['\$67.50', '\$50', '\$75', '\$60'],
      [
        'Multiply the US dollars by the rate.',
        '50 × 1.35 = 67.50.',
        'The jacket costs \$67.50 Canadian.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7exch${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Exchange rates',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7exch${i + 1}'),
        steps: items[i].$5,
        hint: 'Multiply by the exchange rate.',
      ),
  ];
}

List<MathExercise> _interestBorrow() {
  const items = [
    (
      'How much interest is paid on a \$500 loan at 6% for 1 year?',
      '\$30',
      30.0,
      ['\$30', '\$36', '\$25', '\$60'],
      [
        'Interest is the principal times the rate.',
        '\$500 × 6% = \$500 × 0.06 = \$30.',
        'The interest is \$30.',
      ],
    ),
    (
      'A savings account has \$800 at 3% for 1 year. How much interest is earned?',
      '\$24',
      24.0,
      ['\$24', '\$30', '\$18', '\$48'],
      [
        'Interest is the principal times the rate.',
        '\$800 × 3% = \$800 × 0.03 = \$24.',
        'The interest is \$24.',
      ],
    ),
    (
      'A \$1200 loan at 5% for 1 year costs how much interest?',
      '\$60',
      60.0,
      ['\$60', '\$50', '\$70', '\$120'],
      [
        'Interest is the principal times the rate.',
        '\$1200 × 5% = \$1200 × 0.05 = \$60.',
        'The interest is \$60.',
      ],
    ),
    (
      'How much interest is earned on \$2000 at 2.5% for 1 year?',
      '\$50',
      50.0,
      ['\$50', '\$40', '\$60', '\$25'],
      [
        'Interest is the principal times the rate.',
        '\$2000 × 2.5% = \$2000 × 0.025 = \$50.',
        'The interest is \$50.',
      ],
    ),
  ];
  return [
    for (var i = 0; i < items.length; i++)
      drill(
        id: 'g7ib${i + 1}',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Interest on savings and loans',
        question: items[i].$1,
        answerValue: items[i].$3,
        answerText: items[i].$2,
        options: strOptions(items[i].$2, items[i].$4.sublist(1), 'g7ib${i + 1}'),
        steps: items[i].$5,
        hint: 'Turn the percent into a decimal first.',
      ),
  ];
}
