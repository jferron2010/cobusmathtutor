// Lessons for Grade 5 topics. Plain explanations in words a
// grade 5 student can follow. All user facing text avoids dashes.

import '../models.dart';

List<Lesson> get grade5Lessons => [
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Adding 4 digit numbers',
        explanation:
            'Line the numbers up so the ones are under the ones, the tens under the tens, and so on. Add one column at a time, starting on the right. If a column adds to 10 or more, write the ones digit and carry the ten into the next column.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Subtracting 4 digit numbers',
        explanation:
            'Line the numbers up by place value, with the bigger number on top. Subtract one column at a time, starting on the right. If the top digit is smaller than the bottom digit, borrow 1 from the next place to the left.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplication facts',
        explanation:
            'A multiplication fact is one number times another, like 7 times 8. Think of it as groups: 7 times 8 means 7 groups of 8. Count by the second number, or use a fact you know to find one you do not.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Division facts',
        explanation:
            'Division undoes multiplication. To solve 56 divided by 8, ask what number times 8 equals 56. The matching multiplication fact gives the answer.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions with like denominators',
        explanation:
            'Fractions with the same bottom number are called like fractions. To add them, add the top numbers and keep the bottom the same. To subtract them, subtract the top numbers and keep the bottom the same.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Adding decimals',
        explanation:
            'Line the decimal points up so tenths are under tenths and hundredths under hundredths. Add one column at a time, starting on the right, just like whole numbers. Put the decimal point in the answer straight below the others.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Percentages',
        explanation:
            'A percent means out of 100. So 25 percent means 25 out of every 100. To find a percent of a number, you can use 10 percent as a building block, since 10 percent is one tenth of the number.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Comparing whole numbers',
        explanation:
            'To compare big numbers, first look at how many digits each number has. The number with more digits is bigger. If they have the same number of digits, compare from the left, place by place, until one digit is bigger.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplying 2 digit numbers',
        explanation:
            'Split the two digit number into tens and ones. Multiply each part by the other number, then add the two parts together. For example, 23 times 4 is 20 times 4 plus 3 times 4.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Dividing 3 digit numbers',
        explanation:
            'Division is sharing into equal groups. Take away big chunks of the divisor first, like ten times the divisor, then take away what is left. What is left over at the end, if it is smaller than the divisor, is the remainder.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Multiplying and dividing by unit fractions',
        explanation:
            'A unit fraction has a 1 on top, like 1/2 or 1/4. Multiplying by a unit fraction means finding that part of the number, so divide the number by the bottom. Dividing by a unit fraction means asking how many of those parts fit, so multiply by the bottom.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Equivalent fractions',
        explanation:
            'Equivalent fractions are different ways to write the same amount, like 1/2 and 2/4. Multiply or divide the top and the bottom by the same number and the value stays the same. The key rule is that whatever you do to the top, you must do to the bottom.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Comparing fractions',
        explanation:
            'To compare fractions, make the bottoms the same first. Then the fraction with the bigger top is bigger. You can also compare each fraction to a benchmark like 1/2.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Fractions of a set',
        explanation:
            'To find a fraction of a set, split the set into equal groups using the bottom number, then take as many groups as the top number says. For example, 2/3 of 12 means split 12 into 3 groups of 4, then take 2 groups, which is 8.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Comparing and ordering decimals',
        explanation:
            'Compare decimals place by place, starting at the tenths. The first place where they differ decides which is bigger. Adding a zero to the end of a decimal does not change its value, so 0.5 and 0.50 are the same.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Rounding decimals',
        explanation:
            'Look at the digit just after the place you are rounding to. If it is 5 or more, round up. If it is 4 or less, round down and leave the rest as it is.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Subtracting decimals',
        explanation:
            'Line the decimal points up, just like when adding decimals. Subtract one column at a time from the right, borrowing when you need to. Put the decimal point in the answer straight below the others.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Tenths and hundredths',
        explanation:
            'The first digit after the decimal point is tenths, the second is hundredths. So 0.3 means 3 tenths, and 0.37 means 37 hundredths. Ten hundredths make one tenth.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.number,
        topic: 'Equivalent ratios and rates',
        explanation:
            'A ratio compares two amounts, like 2 apples for every 3 oranges. Equivalent ratios show the same comparison with bigger or smaller numbers, made by multiplying or dividing both sides by the same number.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Number patterns',
        explanation:
            'A pattern is a list of numbers that follows a rule. Look at how each term changes to get to the next one. Once you know the rule, you can find any term in the pattern.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'One step equations',
        explanation:
            'An equation is a balance: both sides must be equal. To find the missing number, do the opposite operation to both sides. If the equation adds a number, subtract it from both sides.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Evaluating expressions',
        explanation:
            'An expression is a maths sentence with numbers and letters but no equals sign. To evaluate it, replace each letter with its value, then work out the answer. Follow the order of operations: brackets first, then multiply and divide, then add and subtract.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.algebra,
        topic: 'Inequalities',
        explanation:
            'An inequality compares two amounts using signs like greater than or less than. The open end of the sign always points to the bigger side. A number makes the inequality true if it fits the comparison.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Reading a bar graph',
        explanation:
            'A bar graph uses bars to show amounts. Read the label under each bar to know what it stands for, then read across to the scale to find its value. The taller the bar, the bigger the amount.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Probability',
        explanation:
            'Probability tells how likely something is to happen. Count how many ways the event can happen, and divide by how many outcomes are possible in all. A probability of 1 means it will always happen, and 0 means it never will.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.data,
        topic: 'Mean, median, and mode',
        explanation:
            'The mean is the average: add all the numbers and divide by how many there are. The median is the middle number when the numbers are in order. The mode is the number that appears most often.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Angles in a triangle',
        explanation:
            'The three angles inside any triangle always add to 180 degrees. If you know two angles, subtract them from 180 to find the third.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Metric conversions',
        explanation:
            'Metric units go up and down by tens. To change to a smaller unit, multiply. To change to a bigger unit, divide. A kilometre is 1,000 metres, a metre is 100 centimetres, and a centimetre is 10 millimetres.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Area of a rectangle',
        explanation:
            'Area is the space inside a shape, measured in square units. For a rectangle, multiply the length by the width. The answer is in square units, like square centimetres.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Perimeter',
        explanation:
            'Perimeter is the distance all the way around a shape. Add up the lengths of every side. For a rectangle you can double the length, double the width, and add them.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Coordinate grid',
        explanation:
            'A coordinate grid is a map made of squares. The first number tells how far across to go, and the second number tells how far up. A point is written as two numbers in brackets, like (3, 4).',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.spatial,
        topic: 'Slides, flips, and turns',
        explanation:
            'A slide moves a shape without turning it. A flip mirrors it, like a reflection in a mirror. A turn rotates it around a point. In all three, the shape stays the same size and shape.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Best value',
        explanation:
            'Best value means getting the most for your money. Work out the price for one item, or for the same amount, for each choice. The lower price per item is the better buy.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Budgets',
        explanation:
            'A budget is a plan for your money. Add up what you will earn, add up what you will spend, and check that the spending is not more than the earning. What is left over is what you can save.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Cost with tax',
        explanation:
            'Tax is extra money added to the price. In Ontario the tax rate is 13 percent, so for every 100 dollars, the tax is 13 dollars. Work out 13 percent of the price and add it on.',
      ),
      const Lesson(
        grade: GradeLevel.five,
        strand: Strand.financial,
        topic: 'Unit rates',
        explanation:
            'A unit rate tells the price or amount for one thing, like dollars per litre. Divide the total price by the number of units to find it. Unit rates let you compare two different sizes fairly.',
      ),
    ];
