// Word problems, Ontario Mathematics 2020. Each one is a short
// story with a typed number answer and a worked step by step
// solution. All arithmetic was checked by hand.

import '../models.dart';
import 'builders.dart';

List<MathExercise> get wordProblems => [
      // Grade 5
      wordProblem(
        id: 'w5a',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multi step story',
        question:
            'Maya has 4 bags with 125 stickers in each bag. She gives 178 stickers to her brother. How many stickers does she have left?',
        answerValue: 322,
        steps: [
          'First work out how many stickers she had: 4 × 125 = 500.',
          'Then take away what she gave: 500 $minus 178 = 322.',
          'Maya has 322 stickers left.',
        ],
        hint: 'Work out the total first, then subtract.',
      ),
      wordProblem(
        id: 'w5b',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Decimals in a story',
        question:
            'A jug holds 2.5 litres of juice. Sam pours out 0.75 litres, then adds 1.25 litres. How many litres are in the jug now?',
        answerValue: 3,
        steps: [
          'After pouring out: 2.5 $minus 0.75 = 1.75 litres.',
          'After adding: 1.75 + 1.25 = 3 litres.',
          'The jug holds 3 litres now.',
        ],
        hint: 'Take it one step at a time.',
      ),
      wordProblem(
        id: 'w5c',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions in a story',
        question:
            'A pizza is cut into 8 equal slices. Liam eats 3 slices and his sister eats 2 slices. How many slices are left?',
        answerValue: 3,
        steps: [
          'Add the slices eaten: 3 + 2 = 5 slices.',
          'Take them from the whole pizza: 8 $minus 5 = 3 slices.',
          'There are 3 slices left.',
        ],
        hint: 'Add up what is gone first.',
      ),
      wordProblem(
        id: 'w5d',
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Money in a story',
        question:
            'Tickets cost \$12 each. A family buys 4 tickets and pays with \$50. How much change do they get?',
        answerValue: 2,
        answerText: '\$2',
        steps: [
          'Four tickets cost 4 × \$12 = \$48.',
          'Take that from what they paid with: \$50 $minus \$48 = \$2.',
          'The family gets \$2 change.',
        ],
        hint: 'Work out the total cost first.',
      ),
      // Grade 6
      wordProblem(
        id: 'w6a',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Integers in a story',
        question:
            'The temperature was ${minus}3°C in the morning. By noon it rose 8 degrees. What is the temperature at noon?',
        answerValue: 5,
        answerText: '5°C',
        steps: [
          'Start at ${minus}3 on a number line.',
          'Rising 8 degrees moves 8 steps to the right.',
          '${minus}3 + 8 = 5, so the temperature at noon is 5°C.',
        ],
        hint: 'Rising means moving to the right on the number line.',
      ),
      wordProblem(
        id: 'w6b',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Fractions in a story',
        question:
            'A recipe needs 2/3 cup of sugar for one batch. How many cups are needed for 3 batches?',
        answerValue: 2,
        steps: [
          'Three batches need 3 times as much sugar.',
          '3 × 2/3 = 6/3.',
          '6/3 = 2, so 2 cups are needed.',
        ],
        hint: 'Multiply the amount by the number of batches.',
      ),
      wordProblem(
        id: 'w6c',
        grade: GradeLevel.six,
        strand: Strand.financial,
        topic: 'Saving in a story',
        question:
            'Sara saves \$15 a week. She wants a bike that costs \$180. How many weeks until she has enough?',
        answerValue: 12,
        steps: [
          'Divide the cost by the weekly savings.',
          '\$180 ÷ \$15 = 12.',
          'Sara needs 12 weeks.',
        ],
        hint: 'Divide the big number by the small weekly number.',
      ),
      wordProblem(
        id: 'w6d',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Area in a story',
        question:
            'A rectangular garden is 8 m long and 5 m wide. What is its area in square metres?',
        answerValue: 40,
        steps: [
          'The area of a rectangle is length times width.',
          '8 × 5 = 40.',
          'The garden is 40 square metres.',
        ],
        hint: 'Area is length times width.',
      ),
      // Grade 7
      wordProblem(
        id: 'w7a',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Unit rate in a story',
        question:
            'A store sells 3 notebooks for \$9. How much do 7 notebooks cost?',
        answerValue: 21,
        answerText: '\$21',
        steps: [
          'Find the cost of 1 notebook: \$9 ÷ 3 = \$3.',
          'Multiply by 7: 7 × \$3 = \$21.',
          '7 notebooks cost \$21.',
        ],
        hint: 'Find the price of one first.',
      ),
      wordProblem(
        id: 'w7b',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Interest in a story',
        question:
            'A bank account has \$250. It earns 4% simple interest in one year. How much interest is earned?',
        answerValue: 10,
        answerText: '\$10',
        steps: [
          'Interest is the principal times the rate.',
          '\$250 × 4% = \$250 × 0.04 = \$10.',
          'The interest earned is \$10.',
        ],
        hint: 'Turn the percent into a decimal first.',
      ),
      wordProblem(
        id: 'w7c',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Volume in a story',
        question:
            'A cylinder has a radius of 3 cm and a height of 10 cm. Use pi = 3.14. What is its volume in cubic centimetres?',
        answerValue: 282.6,
        steps: [
          'Volume is pi times radius squared times height.',
          '3.14 × 3² × 10 = 3.14 × 9 × 10.',
          '3.14 × 90 = 282.6, so the volume is 282.6 cubic centimetres.',
        ],
        hint: 'Square the radius first, then multiply by pi and height.',
      ),
      wordProblem(
        id: 'w7d',
        grade: GradeLevel.seven,
        strand: Strand.algebra,
        topic: 'Equation in a story',
        question: 'Solve for x: 2x + 5 = 3x $minus 1. What is x?',
        answerValue: 6,
        steps: [
          'Subtract 2x from both sides: 5 = x $minus 1.',
          'Add 1 to both sides: 6 = x.',
          'x = 6.',
        ],
        hint: 'Get all the x terms on one side first.',
      ),
    ];
