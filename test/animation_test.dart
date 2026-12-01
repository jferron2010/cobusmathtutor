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
    test('all 114 lessons build an animation with at least 2 frames', () {
      expect(allLessons.length, 114);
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
      expect(counts.values.fold(0, (a, b) => a + b), 114);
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
  });
}
