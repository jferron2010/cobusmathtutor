// Animation tests: every lesson has an animated worked
// example, the final frame states the answer, the column layout
// is correct, the player controls work, and stepping back then
// forward returns to the same frame.

import 'package:cobus_math_tutor/animation/builders.dart';
import 'package:cobus_math_tutor/animation/frames.dart';
import 'package:cobus_math_tutor/animation/player.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/content/lessons.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('animated worked examples for every topic', () {
    test('all 117 lessons build an animation with at least 2 frames', () {
      expect(allLessons.length, 117);
      for (final lesson in allLessons) {
        final ex = lessonExample(lesson);
        final anim = buildAnimation(ex);
        expect(anim.frames.length, greaterThanOrEqualTo(2), reason: lesson.topic);
        expect(anim.answer, ex.answer, reason: lesson.topic);
      }
    });

    test('every animation ends at the answer', () {
      for (final lesson in allLessons) {
        final ex = lessonExample(lesson);
        final anim = buildAnimation(ex);
        expect(
          anim.frames.last.caption.contains(ex.answer),
          isTrue,
          reason:
              '${lesson.topic}: last caption "${anim.frames.last.caption}" does not state "${ex.answer}"',
        );
      }
    });

    test('coverage by visual kind', () {
      final counts = <AnimKind, int>{};
      for (final lesson in allLessons) {
        final anim = buildAnimation(lessonExample(lesson));
        counts[anim.kind] = (counts[anim.kind] ?? 0) + 1;
      }
      expect(counts.values.fold(0, (a, b) => a + b), 117);
      // Diagrams, not just working lines, carry most topics.
      final diagrams = (counts[AnimKind.column] ?? 0) +
          (counts[AnimKind.bars] ?? 0) +
          (counts[AnimKind.numberLine] ?? 0) +
          (counts[AnimKind.tiles] ?? 0) +
          (counts[AnimKind.dots] ?? 0) +
          (counts[AnimKind.grid] ?? 0) +
          (counts[AnimKind.shape] ?? 0);
      expect(diagrams, greaterThanOrEqualTo(79), reason: counts.toString());
      expect(counts[AnimKind.lines] ?? 0, lessThanOrEqualTo(35),
          reason: counts.toString());
      expect(counts[AnimKind.column] ?? 0, greaterThanOrEqualTo(6),
          reason: counts.toString());
      expect(counts[AnimKind.bars] ?? 0, greaterThanOrEqualTo(12),
          reason: counts.toString());
      expect(counts[AnimKind.shape] ?? 0, greaterThanOrEqualTo(15),
          reason: counts.toString());
    });

    test('column addition lays out the problem on paper', () {
      final lesson = lessonFor(GradeLevel.five, 'Adding 4 digit numbers')!;
      final anim = buildAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      final first = anim.frames.first.visual as ColumnVisual;
      expect(first.rows.length, 2);
      expect(first.underlineAfter, 1);
      final topRow = first.rows[0].map((c) => c.ch).join().trim();
      final bottomRow = first.rows[1].map((c) => c.ch).join().trim();
      expect(topRow, '3456');
      expect(bottomRow, '+2781');
      final last = anim.frames.last.visual as ColumnVisual;
      final answerRow = last.rows.last.map((c) => c.ch).join().trim();
      expect(answerRow, '6237');
      // One frame per column, plus setup and final.
      expect(anim.frames.length, 6);
    });

    test('column subtraction shows the answer digit by digit', () {
      final lesson = lessonFor(GradeLevel.five, 'Subtracting 4 digit numbers')!;
      final anim = buildAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      final last = anim.frames.last.visual as ColumnVisual;
      final answerRow = last.rows.last.map((c) => c.ch).join().trim();
      expect(answerRow, '3456');
    });

    test('decimal addition lines the decimal points up', () {
      final lesson = lessonFor(GradeLevel.five, 'Adding decimals')!;
      final anim = buildAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      final first = anim.frames.first.visual as ColumnVisual;
      final topRow = first.rows[0].map((c) => c.ch).join();
      final bottomRow = first.rows[1].map((c) => c.ch).join();
      expect(topRow.indexOf('.'), bottomRow.indexOf('.'));
      final last = anim.frames.last.visual as ColumnVisual;
      expect(last.rows.last.map((c) => c.ch).join().trim(), '5.85');
    });

    test('fraction bars show the combined fraction', () {
      final lesson =
          lessonFor(GradeLevel.five, 'Fractions with like denominators')!;
      final anim = buildAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.bars);
      final last = anim.frames.last.visual as BarsVisual;
      expect(last.bars.single.segments, 4);
      expect(last.bars.single.shaded, 3);
      expect(last.resultLabel, '3/4');
    });

    test('equivalent fractions animation uses the unsimplified answer', () {
      final lesson = lessonFor(GradeLevel.five, 'Equivalent fractions')!;
      final ex = lessonExample(lesson);
      expect(ex.answer, '4/6');
      final anim = buildAnimation(ex);
      expect(anim.frames.last.caption.contains('4/6'), isTrue);
    });
  });

  group('second animated worked example, another way to solve it', () {
    test('all 117 lessons build a second animation with at least 2 frames',
        () {
      expect(allLessons.length, 117);
      for (final lesson in allLessons) {
        final ex = lessonExample(lesson);
        final anim = buildSecondAnimation(ex);
        expect(anim.frames.length, greaterThanOrEqualTo(2),
            reason: lesson.topic);
        expect(anim.answer, ex.answer, reason: lesson.topic);
      }
    });

    test('every second animation ends at the answer', () {
      for (final lesson in allLessons) {
        final ex = lessonExample(lesson);
        final anim = buildSecondAnimation(ex);
        expect(
          anim.frames.last.caption.contains(ex.answer),
          isTrue,
          reason:
              '${lesson.topic}: last caption "${anim.frames.last.caption}" does not state "${ex.answer}"',
        );
      }
    });

    test('the two animations on a lesson use different methods', () {
      for (final lesson in allLessons) {
        final ex = lessonExample(lesson);
        final first = buildAnimation(ex);
        final second = buildSecondAnimation(ex);
        final firstCaptions =
            first.frames.map((f) => f.caption).toList();
        final secondCaptions =
            second.frames.map((f) => f.caption).toList();
        final differentKind = first.kind != second.kind;
        final differentCaptions = firstCaptions.join('|') !=
            secondCaptions.join('|');
        expect(
          differentKind || differentCaptions,
          isTrue,
          reason:
              '${lesson.topic}: second animation is the same as the first',
        );
      }
    });

    test('second method coverage by visual kind', () {
      final counts = <AnimKind, int>{};
      for (final lesson in allLessons) {
        final anim = buildSecondAnimation(lessonExample(lesson));
        counts[anim.kind] = (counts[anim.kind] ?? 0) + 1;
      }
      expect(counts.values.fold(0, (a, b) => a + b), 117);
      // Number lines and working lines carry the second methods.
      expect(counts[AnimKind.numberLine] ?? 0, greaterThanOrEqualTo(20),
          reason: counts.toString());
      expect(counts[AnimKind.lines] ?? 0, greaterThanOrEqualTo(20),
          reason: counts.toString());
      expect(counts[AnimKind.tiles] ?? 0, greaterThanOrEqualTo(8),
          reason: counts.toString());
      expect(counts[AnimKind.bars] ?? 0, greaterThanOrEqualTo(5),
          reason: counts.toString());
      expect(counts[AnimKind.dots] ?? 0, greaterThanOrEqualTo(4),
          reason: counts.toString());
    });

    test('column addition second method breaks numbers apart', () {
      final lesson = lessonFor(GradeLevel.five, 'Adding 4 digit numbers')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.lines);
      expect(anim.frames.first.caption, '3456 + 2000 = 5456.');
      expect(anim.frames.last.caption, '3456 + 2781 = 6237.');
    });

    test('long division second method lays out the working on paper', () {
      final lesson =
          lessonFor(GradeLevel.five, 'Dividing 3 digit numbers')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      final last = anim.frames.last.visual as ColumnVisual;
      final quotientRow = last.rows.first.map((c) => c.ch).join().trim();
      expect(quotientRow, '12');
      expect(anim.frames.last.caption, '12 in all, so 96 ÷ 8 = 12.');
    });

    test('area model second method fills a grid row by row', () {
      final lesson =
          lessonFor(GradeLevel.five, 'Multiplying 2 digit numbers')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.grid);
      final last = anim.frames.last.visual as GridVisual;
      expect(last.rows, 4);
      expect(last.cols, 23);
      expect(
        last.cells.expand((row) => row).every(
              (cell) => cell == GridCellState.highlight,
            ),
        isTrue,
      );
    });

    test('big multiplication stacks partial products with carries', () {
      final lesson =
          lessonFor(GradeLevel.seven, 'Multiplying 4 digit numbers')!;
      final anim = buildAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      final first = anim.frames.first.visual as ColumnVisual;
      expect(first.rows[0].map((c) => c.ch).join().trim(), '3176');
      expect(first.rows[1].map((c) => c.ch).join().trim(), '×249');
      // A partial product frame shows the carries from 3176 × 9.
      final carryFrame = anim.frames.firstWhere(
        (f) =>
            f.visual is ColumnVisual &&
            (f.visual as ColumnVisual).rows.first.any(
                  (c) => c.style == CellStyle.carry && c.ch == '5',
                ),
      );
      final carryVisual = carryFrame.visual as ColumnVisual;
      expect(
        carryVisual.rows.map((r) => r.map((c) => c.ch).join().trim()),
        contains('28584'),
      );
      final last = anim.frames.last.visual as ColumnVisual;
      final lastRows =
          last.rows.map((r) => r.map((c) => c.ch).join().trim()).toList();
      expect(lastRows, contains('28584'));
      expect(lastRows, contains('127040'));
      expect(lastRows, contains('635200'));
      expect(lastRows.last, '790824');
      expect(anim.frames.last.caption, contains('790824'));
    });

    test('long division first method lays out the bracket working', () {
      final lesson = lessonFor(GradeLevel.six, 'Long division')!;
      final anim = buildAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      final last = anim.frames.last.visual as ColumnVisual;
      expect(last.rows.first.map((c) => c.ch).join().trim(), '152');
      expect(
        last.rows.map((r) => r.map((c) => c.ch).join().trim()),
        contains('36)5472'),
      );
      expect(anim.frames.last.caption, '72 − 72 = 0. 5472 ÷ 36 = 152.');
    });

    test('box model second method adds the boxes to the answer', () {
      final lesson =
          lessonFor(GradeLevel.seven, 'Multiplying 4 digit numbers')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.lines);
      final last = anim.frames.last.visual as LinesVisual;
      expect(last.lines, contains('3000 × 200 = 600000.'));
      expect(last.lines, contains('6 × 9 = 54.'));
      expect(
        anim.frames.last.caption,
        'All the boxes add to 790824, so 3176 × 249 = 790824.',
      );
    });

    test('chunking second method takes away place value chunks', () {
      final lesson = lessonFor(GradeLevel.six, 'Long division')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.column);
      expect(
        anim.frames.any(
          (f) => f.caption.startsWith('36 × 100 = 3600.'),
        ),
        isTrue,
      );
      final last = anim.frames.last.visual as ColumnVisual;
      expect(last.note, '152 in all');
      expect(anim.frames.last.caption, contains('152'));
    });

    test('integer chips second method cancels pairs', () {
      final lesson = lessonFor(GradeLevel.six, 'Adding integers')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.tiles);
      final crossed = anim.frames[2].visual as TilesVisual;
      final crossedCount = crossed.rows
          .expand((row) => row)
          .where((tile) => tile.state == TileState.crossed)
          .length;
      expect(crossedCount, 8);
      expect(anim.frames.last.caption, '−4 + 9 = 5.');
    });

    test('fraction addition second method jumps on a number line', () {
      final lesson =
          lessonFor(GradeLevel.five, 'Fractions with like denominators')!;
      final anim = buildSecondAnimation(lessonExample(lesson));
      expect(anim.kind, AnimKind.numberLine);
      final last = anim.frames.last.visual as NumberLineVisual;
      expect(
        last.points.any((p) => p.label == '3/4' && p.highlighted),
        isTrue,
      );
    });

    testWidgets('second player shows the same five controls',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkedExamplePlayer(
              example: buildSecondAnimation(
                lessonExample(
                  lessonFor(GradeLevel.five, 'Adding 4 digit numbers')!,
                ),
              ),
              question: 'What is 3456 + 2781?',
              title: 'Another way to solve it',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Another way to solve it'), findsOneWidget);
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(find.byTooltip('Step back'), findsOneWidget);
      expect(find.byTooltip('Step forward'), findsOneWidget);
      expect(find.byTooltip('Restart'), findsOneWidget);
      await tester.tap(find.byTooltip('Play'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Pause'), findsOneWidget);
    });

    testWidgets('second player fits a narrow phone screen', (tester) async {
      tester.view.physicalSize = const Size(360, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final topic in [
        'Dividing 3 digit numbers',
        'Multiplying 2 digit numbers',
        'Fractions with like denominators',
        'Adding integers',
      ]) {
        final grade = topic == 'Adding integers'
            ? GradeLevel.six
            : GradeLevel.five;
        final anim = buildSecondAnimation(
          lessonExample(lessonFor(grade, topic)!),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: WorkedExamplePlayer(
                  example: anim,
                  question: 'Question',
                  title: 'Another way to solve it',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: topic);
        for (var i = 1; i < anim.frames.length; i++) {
          await tester.tap(find.byTooltip('Step forward'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull,
              reason: '$topic frame ${i + 1}');
        }
      }
    });

    testWidgets('big number players fit a narrow phone screen',
        (tester) async {
      tester.view.physicalSize = const Size(360, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final topics = <(GradeLevel, String)>[
        (GradeLevel.six, 'Multiplying 3 digit numbers'),
        (GradeLevel.six, 'Long division'),
        (GradeLevel.seven, 'Multiplying 4 digit numbers'),
      ];
      for (final (grade, topic) in topics) {
        final ex = lessonExample(lessonFor(grade, topic)!);
        for (final anim in [buildAnimation(ex), buildSecondAnimation(ex)]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: WorkedExamplePlayer(
                    example: anim,
                    question: ex.question,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: topic);
          for (var i = 1; i < anim.frames.length; i++) {
            await tester.tap(find.byTooltip('Step forward'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull,
                reason: '$topic frame ${i + 1}');
          }
        }
      }
    });
  });

  group('worked example player', () {
    AnimatedExample sample() {
      return const AnimatedExample(
        frames: [
          AnimFrame(
            caption: 'First step.',
            visual: LinesVisual(lines: ['2 + 3'], highlightLine: 0),
          ),
          AnimFrame(
            caption: 'Second step.',
            visual: LinesVisual(lines: ['2 + 3', '= 5'], highlightLine: 1),
          ),
          AnimFrame(
            caption: 'The answer is 5.',
            visual: LinesVisual(lines: ['2 + 3', '= 5'], highlightLine: 1),
          ),
        ],
        kind: AnimKind.lines,
        answer: '5',
      );
    }

    Future<void> pumpPlayer(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkedExamplePlayer(
              example: sample(),
              question: 'What is 2 + 3?',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('player shows the controls', (tester) async {
      await pumpPlayer(tester);
      expect(find.text('Watch how it works'), findsOneWidget);
      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(find.byTooltip('Step back'), findsOneWidget);
      expect(find.byTooltip('Step forward'), findsOneWidget);
      expect(find.byTooltip('Restart'), findsOneWidget);
      expect(find.text('First step.'), findsOneWidget);
    });

    testWidgets('step forward, back, then forward returns to the same frame',
        (tester) async {
      await pumpPlayer(tester);
      await tester.tap(find.byTooltip('Step forward'));
      await tester.pumpAndSettle();
      expect(find.text('Second step.'), findsOneWidget);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      await tester.tap(find.byTooltip('Step back'));
      await tester.pumpAndSettle();
      expect(find.text('First step.'), findsOneWidget);
      await tester.tap(find.byTooltip('Step forward'));
      await tester.pumpAndSettle();
      expect(find.text('Second step.'), findsOneWidget);
      expect(find.text('Step 2 of 3'), findsOneWidget);
    });

    testWidgets('restart returns to the first frame', (tester) async {
      await pumpPlayer(tester);
      await tester.tap(find.byTooltip('Step forward'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Restart'));
      await tester.pumpAndSettle();
      expect(find.text('First step.'), findsOneWidget);
      expect(find.text('Step 1 of 3'), findsOneWidget);
    });

    testWidgets('play advances and pause stops it', (tester) async {
      await pumpPlayer(tester);
      await tester.tap(find.byTooltip('Play'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Pause'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();
      expect(find.text('Second step.'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Play'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();
      expect(find.text('Second step.'), findsOneWidget);
    });

    testWidgets('a shorter animation handed to a reused player restarts',
        (tester) async {
      await pumpPlayer(tester);
      await tester.tap(find.byTooltip('Step forward'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Step forward'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 3'), findsOneWidget);
      // Swap in a shorter animation at the same place in the tree.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkedExamplePlayer(
              example: const AnimatedExample(
                frames: [
                  AnimFrame(
                    caption: 'Only step.',
                    visual: LinesVisual(lines: ['1 + 1'], highlightLine: 0),
                  ),
                  AnimFrame(
                    caption: 'The answer is 2.',
                    visual:
                        LinesVisual(lines: ['1 + 1', '= 2'], highlightLine: 1),
                  ),
                ],
                kind: AnimKind.lines,
                answer: '2',
              ),
              question: 'What is 1 + 1?',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Step 1 of 2'), findsOneWidget);
      expect(find.text('Only step.'), findsOneWidget);
    });
  });
}
