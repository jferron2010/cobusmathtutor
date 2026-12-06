// Practice run tests: the 10 question run builder, the
// drill run flow to its summary, word problem topic cycling,
// companion skills and swapping in practice, auto save and
// resume for runs and battles, and the guarded restart.

import 'dart:math';

import 'package:cobus_math_tutor/answer_check.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/main.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/practice_run.dart';
import 'package:cobus_math_tutor/screens/battle.dart';
import 'package:cobus_math_tutor/screens/practice.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await _pumpFrames(tester);
}

List<MathExercise> _multiplicationPool() =>
    exercisesFor(GradeLevel.five, Strand.number)
        .where((e) => e.topic == 'Multiplication facts')
        .toList();

MathExercise _currentExercise(
  WidgetTester tester,
  List<MathExercise> pool,
) {
  final texts =
      tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').toSet();
  return pool.firstWhere((e) => texts.contains(e.question));
}

Future<void> _answerCorrectly(
  WidgetTester tester,
  List<MathExercise> pool,
) async {
  final exercise = _currentExercise(tester, pool);
  await tester.enterText(find.byKey(const Key('answerField')), exercise.answer);
  await tester.pump();
  await _tapVisible(tester, find.text('Check'));
}

Future<void> _answerWrongly(
  WidgetTester tester,
  List<MathExercise> pool,
) async {
  final exercise = _currentExercise(tester, pool);
  await tester.enterText(
    find.byKey(const Key('answerField')),
    fmtNum(exercise.answerValue + 7),
  );
  await tester.pump();
  await _tapVisible(tester, find.text('Check'));
}

/// Scroll the screen back to the top so header widgets
/// rebuild.
Future<void> _scrollToTop(WidgetTester tester) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await _pumpFrames(tester);
}

Future<void> _dismissSprites(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  while (find.text('Keep going').evaluate().isNotEmpty) {
    await tester.tap(find.text('Keep going'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
  await _pumpFrames(tester);
}

Future<ProgressService> _service(
  Map<String, Object> values,
) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs);
}

void _tallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<ProgressService> _pumpDrill(
  WidgetTester tester, {
  Map<String, Object> extra = const {},
  RunSnapshot? resume,
}) async {
  _tallView(tester);
  final progress = await _service({
    'hasProfile': true,
    'name': 'Cobus',
    'grade': 5,
    ...extra,
  });
  await tester.pumpWidget(
    MaterialApp(
      home: DrillScreen(
        profile: const Profile(name: 'Cobus', grade: GradeLevel.five),
        progress: progress,
        strand: Strand.number,
        topic: 'Multiplication facts',
        resume: resume,
      ),
    ),
  );
  await _pumpFrames(tester);
  return progress;
}

void main() {
  group('run builder', () {
    List<String> ids(int n) => [for (var i = 0; i < n; i++) 'e$i'];

    test('produces exactly 10 from a large pool', () {
      final run = buildRun(ids(25), random: Random(3));
      expect(run.length, 10);
      expect(run.toSet().length, 10);
    });

    test('pool of 10 is a permutation', () {
      final run = buildRun(ids(10), random: Random(4));
      expect(run.toSet(), ids(10).toSet());
    });

    test('small pools cycle without immediate repeats', () {
      for (final size in [2, 3, 4, 7]) {
        final run = buildRun(ids(size), random: Random(size));
        expect(run.length, 10);
        for (var i = 1; i < run.length; i++) {
          expect(run[i], isNot(run[i - 1]), reason: 'pool $size');
        }
        expect(run.toSet(), ids(size).toSet(), reason: 'pool $size covers');
      }
    });

    test('pool of one repeats it, empty pool stays empty', () {
      expect(buildRun(['only'], random: Random(1)), everyElement('only'));
      expect(buildRun(<String>[]), isEmpty);
    });

    test('seeded runs are deterministic', () {
      expect(
        buildRun(ids(12), random: Random(7)),
        buildRun(ids(12), random: Random(7)),
      );
    });

    test('cycling deck never repeats across reshuffles', () {
      final deck = CyclingDeck(ids(3), random: Random(9));
      String? last;
      for (var i = 0; i < 40; i++) {
        final next = deck.current;
        expect(next, isNot(last));
        last = next;
        deck.advance();
      }
    });
  });

  testWidgets('drill run of 10 ends at the summary with a boss card',
      (tester) async {
    _tallView(tester);
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DrillScreen(
                      profile: const Profile(
                        name: 'Cobus',
                        grade: GradeLevel.five,
                      ),
                      progress: progress,
                      strand: Strand.number,
                      topic: 'Multiplication facts',
                    ),
                  ),
                ),
                child: const Text('Open drill'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(find.text('Open drill'));
    await _pumpFrames(tester);

    final pool = _multiplicationPool();
    for (var i = 0; i < 10; i++) {
      expect(find.textContaining('Question ${i + 1} of 10'), findsOneWidget);
      await _answerCorrectly(tester, pool);
      if (i < 9) {
        await _tapVisible(tester, find.text('Next question'));
      } else {
        await _tapVisible(tester, find.text('See my score'));
      }
    }
    await _dismissSprites(tester);
    expect(find.text('Run complete'), findsOneWidget);
    expect(find.text('You got 10 of 10'), findsOneWidget);
    expect(find.text('Fight'), findsOneWidget);

    await _tapVisible(tester, find.text('Practise again'));
    expect(find.textContaining('Question 1 of 10'), findsOneWidget);

    await _tapVisible(tester, find.text('End run'));
    await tester.tap(find.text('End run').last);
    await _pumpFrames(tester);
    expect(find.text('Open drill'), findsOneWidget);
  });

  testWidgets('word problem run cycles to the next topic', (tester) async {
    _tallView(tester);
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
    });
    await tester.pumpWidget(
      MaterialApp(
        home: WordProblemScreen(
          profile: const Profile(name: 'Cobus', grade: GradeLevel.five),
          progress: progress,
        ),
      ),
    );
    await _pumpFrames(tester);
    final topics = <String>[];
    for (final e in wordProblemsFor(GradeLevel.five)) {
      if (!topics.contains(e.topic)) topics.add(e.topic);
    }
    expect(find.textContaining('Problem 1 of 10'), findsOneWidget);
    expect(find.textContaining(topics.first), findsWidgets);

    for (var i = 0; i < 10; i++) {
      final pool = wordProblemsFor(GradeLevel.five);
      final exercise = _currentExercise(tester, pool);
      await tester.enterText(
        find.byKey(const Key('answerField')),
        exercise.answer,
      );
      await tester.pump();
      await _tapVisible(tester, find.text('Check'));
      if (i < 9) {
        await _tapVisible(tester, find.text('Next problem'));
      } else {
        await _tapVisible(tester, find.text('See my score'));
      }
    }
    await _dismissSprites(tester);
    expect(find.text('You got 10 of 10'), findsOneWidget);

    await _tapVisible(tester, find.text('Next topic'));
    expect(find.textContaining('Problem 1 of 10'), findsOneWidget);
    expect(find.textContaining(topics[1]), findsWidgets);
  });

  testWidgets('companion hint spends a point and breaks the streak',
      (tester) async {
    final progress = await _pumpDrill(
      tester,
      extra: {
        'spritesSeeded': true,
        'spriteUnlocked': ['rust_runner'],
        'companionSpriteId': 'rust_runner',
        'skillPoints': 1,
        'cleanStreak': 2,
      },
    );
    await _tapVisible(tester, find.text('Bright Hint · 1 pt'));
    expect(progress.skillPoints, 0);
    await tester.scrollUntilVisible(
      find.text('First step'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('First step'), findsOneWidget);

    await _answerCorrectly(tester, _multiplicationPool());
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(progress.cleanStreak, 0, reason: 'assisted answer breaks it');

    // The skill button is disabled with an empty bank.
    await _scrollToTop(tester);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Bright Hint · 1 pt'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('companion extra attempt grants one more try',
      (tester) async {
    final progress = await _pumpDrill(
      tester,
      extra: {
        'spritesSeeded': true,
        'spriteUnlocked': ['volt_pup'],
        'skillPoints': 1,
      },
    );
    await _tapVisible(tester, find.text('Second Chance · 1 pt'));
    expect(progress.skillPoints, 0);

    final pool = _multiplicationPool();
    await _answerWrongly(tester, pool);
    await _answerWrongly(tester, pool);
    // The armed try covers the second wrong resolution: the
    // working is not revealed and the field is live again.
    expect(find.textContaining('Here is the working'), findsNothing);
    await _answerCorrectly(tester, pool);
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('companion swap locks mid question and persists',
      (tester) async {
    final progress = await _pumpDrill(
      tester,
      extra: {
        'spritesSeeded': true,
        'spriteUnlocked': ['volt_pup', 'rust_runner'],
        'skillPoints': 3,
      },
    );
    Future<OutlinedButton> swapButton() async {
      await _scrollToTop(tester);
      return tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Swap'),
      );
    }
    expect(progress.companionSpriteId, isNull);
    expect((await swapButton()).onPressed, isNotNull);

    await _tapVisible(tester, find.text('Swap'));
    await tester.tap(
      find.widgetWithText(ListTile, 'Rust Runner • Common'),
    );
    await _pumpFrames(tester);
    expect(progress.companionSpriteId, 'rust_runner');
    expect(find.text('Bright Hint · 1 pt'), findsOneWidget);

    // A wrong first try leaves a retry pending: swap locks.
    await _answerWrongly(tester, _multiplicationPool());
    expect((await swapButton()).onPressed, isNull);

    await _answerCorrectly(tester, _multiplicationPool());
    expect((await swapButton()).onPressed, isNotNull);
  });

  testWidgets('auto save resumes a run at the next question',
      (tester) async {
    final progress = await _pumpDrill(tester);
    final pool = _multiplicationPool();
    for (var i = 0; i < 3; i++) {
      await _answerCorrectly(tester, pool);
      await _tapVisible(tester, find.text('Next question'));
    }
    expect(progress.runSnapshot, isNotNull);
    expect(progress.runSnapshot!.index, 3);
    expect(progress.lastSavedAt, isNotNull);

    // Simulate an app restart: a fresh service over the same
    // storage, resuming from the snapshot.
    final prefs = await SharedPreferences.getInstance();
    final fresh = ProgressService(prefs);
    await tester.pumpWidget(
      MaterialApp(
        home: DrillScreen(
          profile: const Profile(name: 'Cobus', grade: GradeLevel.five),
          progress: fresh,
          strand: Strand.number,
          topic: 'Multiplication facts',
          resume: fresh.runSnapshot,
        ),
      ),
    );
    await _pumpFrames(tester);
    expect(find.textContaining('Question 4 of 10'), findsOneWidget);

    for (var i = 3; i < 10; i++) {
      await _answerCorrectly(tester, pool);
      if (i < 9) {
        await _tapVisible(tester, find.text('Next question'));
      } else {
        await _tapVisible(tester, find.text('See my score'));
      }
    }
    await _dismissSprites(tester);
    expect(find.text('You got 10 of 10'), findsOneWidget);
    expect(fresh.runSnapshot, isNull, reason: 'finishing clears the save');
  });

  testWidgets('boundary restore presents the question unanswered',
      (tester) async {
    final pool = _multiplicationPool();
    final snapshot = RunSnapshot(
      grade: GradeLevel.five,
      strand: Strand.number,
      kind: ExerciseKind.drill,
      topic: 'Multiplication facts',
      exerciseIds: [for (final e in pool.take(10)) e.id],
      index: 2,
      results: const [true, false],
    );
    await _pumpDrill(tester, resume: snapshot);
    expect(find.textContaining('Question 3 of 10'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('answerField')))
          .controller!
          .text,
      isEmpty,
    );
    expect(find.text('Check'), findsOneWidget);
  });

  test('corrupt snapshots fall back without crashing', () async {
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'runSnapshot': 'this is not json',
      'battleSnapshot': '{"party": 42}',
    });
    expect(progress.runSnapshot, isNull);
    expect(progress.battleSnapshot, isNull);

    final stale = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'runSnapshot':
          '{"grade":5,"strand":"number","kind":"drill","topic":"Multiplication facts","ids":["no_such_id"],"index":0,"results":[]}',
    });
    expect(stale.runSnapshot, isNull);
  });

  testWidgets('home offers to continue a saved run', (tester) async {
    _tallView(tester);
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
    });
    final pool = _multiplicationPool();
    await progress.saveRunSnapshot(
      RunSnapshot(
        grade: GradeLevel.five,
        strand: Strand.number,
        kind: ExerciseKind.drill,
        topic: 'Multiplication facts',
        exerciseIds: [for (final e in pool.take(10)) e.id],
        index: 3,
        results: const [true, true, false],
      ),
    );
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await _pumpFrames(tester);
    expect(find.text('Continue your run'), findsOneWidget);
    expect(
      find.text('Continue: Multiplication facts. Question 4 of 10.'),
      findsOneWidget,
    );
    await _tapVisible(tester, find.text('Continue your run'));
    expect(find.textContaining('Question 4 of 10'), findsOneWidget);
  });

  testWidgets('home offers to continue a saved battle', (tester) async {
    _tallView(tester);
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'spritesSeeded': true,
      'spriteUnlocked': ['ember_viper'],
      'battleCorrectSince': 10,
    });
    final boss = progress.nextBoss;
    await progress.saveBattleSnapshot(
      BattleSnapshot(
        wins: 0,
        partyIds: const ['ember_viper'],
        partyHp: const [80],
        activeIndex: 0,
        bossHp: boss.maxHp - 14,
        rounds: 1,
        correctStreak: 1,
        shieldCharges: 0,
      ),
    );
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await _pumpFrames(tester);
    expect(find.text('Continue your battle'), findsOneWidget);
    expect(
      find.textContaining('Boss 1'),
      findsWidgets,
    );
    await _tapVisible(tester, find.text('Continue your battle'));
    expect(find.textContaining('Round 2'), findsOneWidget);
    expect(
      find.text('HP ${boss.maxHp - 14} / ${boss.maxHp}'),
      findsOneWidget,
    );
    expect(find.text('HP 80 / 96'), findsOneWidget);
  });

  testWidgets('battle resume restores HP and rounds', (tester) async {
    _tallView(tester);
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'spritesSeeded': true,
      'spriteUnlocked': ['ember_viper'],
      'battleCorrectSince': 10,
    });
    final exercise = allExercises.firstWhere(
      (e) =>
          e.grade == GradeLevel.five &&
          answerModeFor(e) == AnswerMode.multipleChoice &&
          e.options.length >= 3,
    );
    final bossBefore = progress.nextBoss;
    await tester.pumpWidget(
      MaterialApp(
        home: BattleScreen(progress: progress, questionPool: [exercise]),
      ),
    );
    await _pumpFrames(tester);
    await _tapVisible(tester, find.text(battleStart));
    await tester.tap(find.text(battleSkipLabel));
    await _pumpFrames(tester);

    Future<void> answer(String option) async {
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, option),
      );
      for (var i = 0; i < 4; i++) {
        if (find.text(battleSkipLabel).evaluate().isEmpty) break;
        await tester.tap(find.text(battleSkipLabel));
        await _pumpFrames(tester);
      }
    }

    await answer(exercise.answer);
    await _tapVisible(tester, find.text(battleNextRound));
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await answer(wrong);
    await _tapVisible(tester, find.text(battleNextRound));

    final snapshot = progress.battleSnapshot;
    expect(snapshot, isNotNull);
    expect(snapshot!.rounds, 2);

    final prefs = await SharedPreferences.getInstance();
    final fresh = ProgressService(prefs);
    await tester.pumpWidget(
      MaterialApp(
        home: BattleScreen(
          progress: fresh,
          questionPool: [exercise],
          resume: fresh.battleSnapshot,
        ),
      ),
    );
    await _pumpFrames(tester);
    expect(find.textContaining('Round 3'), findsOneWidget);
    expect(
      find.text('HP ${snapshot.bossHp} / ${bossBefore.maxHp}'),
      findsOneWidget,
    );
    expect(
      find.text('HP ${snapshot.partyHp.first} / 96'),
      findsOneWidget,
    );
  });

  testWidgets('restart needs RESET typed and keeps the grade',
      (tester) async {
    _tallView(tester);
    final progress = await _service({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 6,
      'spritesSeeded': true,
      'spriteUnlocked': ['volt_pup'],
      'skillPoints': 4,
      'battleWins': 2,
    });
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await _pumpFrames(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await _pumpFrames(tester);
    expect(find.textContaining('Progress saved'), findsOneWidget);

    await _tapVisible(tester, find.text('Restart progress'));
    FilledButton confirm() => tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Restart progress'),
        );
    expect(confirm().onPressed, isNull);

    await tester.enterText(find.byType(TextField).last, 'RESET');
    await _pumpFrames(tester);
    expect(confirm().onPressed, isNotNull);

    await tester.tap(find.text('Cancel'));
    await _pumpFrames(tester);
    expect(progress.unlockedCount, 1, reason: 'cancel keeps progress');

    await _tapVisible(tester, find.text('Restart progress'));
    await tester.enterText(find.byType(TextField).last, 'RESET');
    await _pumpFrames(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Restart progress'));
    await _pumpFrames(tester);

    expect(progress.unlockedCount, 0);
    expect(progress.skillPoints, 0);
    expect(progress.battleWins, 0);
    expect(progress.profile.grade, GradeLevel.six);
    expect(progress.profile.name, 'Cobus');

    // The first correct answer earns Volt Pup again.
    await progress.recordOutcome(
      exercise: _multiplicationPool().first,
      correct: true,
      comeback: false,
    );
    expect(progress.unlockedCount, 1);
    expect(progress.pendingCelebrations.first.id, 'volt_pup');
  });
}
