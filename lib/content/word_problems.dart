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
      wordProblem(
        id: 'w5e',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplication in a story',
        question:
            'A bakery packs 15 muffins on each tray. How many muffins are on 24 trays?',
        answerValue: 360,
        steps: [
          'Each tray holds 15 muffins.',
          '24 × 15 = 360.',
          'There are 360 muffins on 24 trays.',
        ],
        hint: 'Multiply the trays by the muffins on each tray.',
      ),
      wordProblem(
        id: 'w5f',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Division with a remainder in a story',
        question:
            '97 apples are packed 12 to a box. How many full boxes are there?',
        answerValue: 8,
        steps: [
          'Divide 97 by 12: 97 ÷ 12 = 8 remainder 1.',
          '8 full boxes use 96 apples, with 1 apple left over.',
          'There are 8 full boxes.',
        ],
        hint: 'Divide, and count only the full boxes.',
      ),
      wordProblem(
        id: 'w5g',
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions of a set in a story',
        question:
            '28 students are in a class. One quarter of them ride the bus. How many students ride the bus?',
        answerValue: 7,
        steps: [
          'One quarter means divide by 4.',
          '28 ÷ 4 = 7.',
          '7 students ride the bus.',
        ],
        hint: 'One quarter is one part out of four.',
      ),
      wordProblem(
        id: 'w5h',
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Area in a story',
        question:
            'A garden is 9 m long and 6 m wide. What is its area in square metres?',
        answerValue: 54,
        steps: [
          'The area of a rectangle is length times width.',
          '9 × 6 = 54.',
          'The garden is 54 square metres.',
        ],
        hint: 'Area is length times width.',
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
      wordProblem(
        id: 'w6e',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Ratios in a story',
        question:
            'The ratio of red pens to blue pens is 2:3. There are 15 blue pens. How many red pens are there?',
        answerValue: 10,
        steps: [
          '3 parts is 15, so 1 part is 15 ÷ 3 = 5.',
          '2 parts is 2 × 5 = 10.',
          'There are 10 red pens.',
        ],
        hint: 'Find what one part is worth first.',
      ),
      wordProblem(
        id: 'w6f',
        grade: GradeLevel.six,
        strand: Strand.number,
        topic: 'Dividing decimals in a story',
        question:
            'A ribbon is 4.8 m long. It is cut into 6 equal pieces. How long is each piece in metres?',
        answerValue: 0.8,
        steps: [
          'Divide the length by the number of pieces.',
          '4.8 ÷ 6 = 0.8.',
          'Each piece is 0.8 metres long.',
        ],
        hint: 'Divide the total length by 6.',
      ),
      wordProblem(
        id: 'w6g',
        grade: GradeLevel.six,
        strand: Strand.financial,
        topic: 'Percent off in a story',
        question:
            'A shirt costs \$40. It is on sale for 25% off. How much money is saved?',
        answerValue: 10,
        answerText: '\$10',
        steps: [
          '25% means one quarter.',
          'One quarter of \$40 is \$40 ÷ 4 = \$10.',
          '\$10 is saved.',
        ],
        hint: '25% is one quarter of the price.',
      ),
      wordProblem(
        id: 'w6h',
        grade: GradeLevel.six,
        strand: Strand.spatial,
        topic: 'Volume in a story',
        question:
            'A box is 5 cm long, 4 cm wide, and 3 cm high. What is its volume in cubic centimetres?',
        answerValue: 60,
        steps: [
          'Volume is length times width times height.',
          '5 × 4 × 3 = 60.',
          'The volume is 60 cubic centimetres.',
        ],
        hint: 'Multiply all three sides together.',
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
      wordProblem(
        id: 'w7e',
        grade: GradeLevel.seven,
        strand: Strand.financial,
        topic: 'Percent increase in a story',
        question:
            'A bike costs \$80. Its price goes up by 10%. What is the new price?',
        answerValue: 88,
        answerText: '\$88',
        steps: [
          '10% of \$80 is \$8.',
          'Add the increase: \$80 + \$8 = \$88.',
          'The new price is \$88.',
        ],
        hint: 'Find 10% of the price first, then add it.',
      ),
      wordProblem(
        id: 'w7f',
        grade: GradeLevel.seven,
        strand: Strand.spatial,
        topic: 'Circumference in a story',
        question:
            'A circle has a diameter of 10 cm. Use pi = 3.14. What is its circumference in centimetres?',
        answerValue: 31.4,
        steps: [
          'Circumference is pi times diameter.',
          '3.14 × 10 = 31.4.',
          'The circumference is 31.4 cm.',
        ],
        hint: 'Multiply pi by the diameter.',
      ),
      wordProblem(
        id: 'w7g',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Multiplying fractions in a story',
        question:
            'A recipe needs 2/3 cup of flour. You make 3/4 of the recipe. How many cups of flour do you need?',
        answerValue: 0.5,
        answerText: '0.5',
        steps: [
          'Multiply the fractions: 2/3 × 3/4 = 6/12.',
          '6/12 simplifies to 1/2.',
          'You need 0.5 cups of flour.',
        ],
        hint: 'Multiply the fractions together.',
      ),
      wordProblem(
        id: 'w7h',
        grade: GradeLevel.seven,
        strand: Strand.number,
        topic: 'Integers in a story',
        question:
            'The temperature is ${minus}5°C. It drops 7 degrees. What is the new temperature?',
        answerValue: -12,
        answerText: '${minus}12°C',
        steps: [
          'Start at ${minus}5 on a number line.',
          'Dropping 7 degrees moves 7 steps to the left.',
          '${minus}5 $minus 7 = ${minus}12, so the temperature is ${minus}12°C.',
        ],
        hint: 'Dropping means moving to the left on the number line.',
      ),
    ];
