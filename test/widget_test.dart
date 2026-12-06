// Widget tests: setup, home tiles, drills right and wrong,
// word problems right and wrong, and settings grade change.

import 'package:cobus_math_tutor/answer_check.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/main.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/practice.dart';
import 'package:cobus_math_tutor/screens/scratchpad.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressService> _serviceWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs);
}

Future<void> _pumpHome(WidgetTester tester) async {
  // Tall viewport so long screens build all their children at once.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final progress = await _serviceWith({
    'hasProfile': true,
    'name': 'Cobus',
    'grade': 5,
  });
  await tester.pumpWidget(MathTutorApp(progress: progress));
  await _pumpFrames(tester);
}

/// Pump frames by hand: the game theme animates forever, so
/// pumpAndSettle would never settle.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

/// Opens a skill tile from the home list. The first match is
/// the game card; the progress card repeats strand labels
/// lower down.
Future<void> _tapTile(WidgetTester tester, String title) async {
  final tile = find.text(title).first;
  await tester.scrollUntilVisible(tile, 100);
  await tester.tap(tile);
  await _pumpFrames(tester);
}

/// The exercise on screen, found by matching its question
/// text against the pool. Runs shuffle, so tests read the
/// question instead of assuming an order.
MathExercise _currentExercise(
  WidgetTester tester,
  List<MathExercise> pool,
) {
  final texts =
      tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').toSet();
  return pool.firstWhere((e) => texts.contains(e.question));
}

List<MathExercise> _numberDrills() =>
    exercisesFor(GradeLevel.five, Strand.number)
        .where((e) => e.isDrill)
        .toList();

List<MathExercise> _topicDrills(String topic) =>
    _numberDrills().where((e) => e.topic == topic).toList();

/// Scroll to a widget and tap it. Long game screens can
/// push buttons below the fold.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await _pumpFrames(tester);
}

/// Answer the question on screen correctly, typed or choice.
Future<MathExercise> _answerCorrectly(
  WidgetTester tester,
  List<MathExercise> pool,
) async {
  final exercise = _currentExercise(tester, pool);
  if (answerModeFor(exercise) == AnswerMode.multipleChoice) {
    await _tapVisible(
      tester,
      find.widgetWithText(FilledButton, exercise.answer),
    );
  } else {
    await tester.enterText(
      find.byKey(const Key('answerField')),
      exercise.answer,
    );
    await tester.pump();
    await _tapVisible(tester, find.text('Check'));
  }
  return exercise;
}

/// Answer the question on screen wrongly, typed or choice.
Future<MathExercise> _answerWrongly(
  WidgetTester tester,
  List<MathExercise> pool,
) async {
  final exercise = _currentExercise(tester, pool);
  if (answerModeFor(exercise) == AnswerMode.multipleChoice) {
    final wrong =
        exercise.options.firstWhere((o) => o != exercise.answer);
    await _tapVisible(tester, find.widgetWithText(FilledButton, wrong));
  } else {
    await tester.enterText(
      find.byKey(const Key('answerField')),
      fmtNum(exercise.answerValue + 7),
    );
    await tester.pump();
    await _tapVisible(tester, find.text('Check'));
  }
  return exercise;
}

/// Open a topic lesson from home and start its practise run.
Future<void> _openTopicRun(WidgetTester tester, String topic) async {
  await _tapTile(tester, 'Number');
  await _tapTile(tester, topic);
  await _tapVisible(tester, find.textContaining('Practise this topic'));
  await _dismissSprites(tester);
}

/// Dismiss any sprite celebration dialogs now showing. The
/// dialog sprite animates, so frames are pumped by hand
/// instead of settling while it is up.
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

void main() {
  testWidgets('setup flow saves the profile and shows home', (tester) async {
    final progress = await _serviceWith({});
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await _pumpFrames(tester);

    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await _pumpFrames(tester);

    expect(find.text('Hi, Cobus!'), findsOneWidget);
    expect(find.text('Grade 5'), findsOneWidget);
  });

  testWidgets('home shows all five strand tiles and word problems', (tester) async {
    await _pumpHome(tester);
    const tiles = {
      'Number': 'Question 1 of',
      'Algebra': 'Question 1 of',
      'Data': 'Question 1 of',
      'Space and Shape': 'Question 1 of',
      'Money': 'Question 1 of',
      'Word Problems': 'Problem 1 of',
    };
    for (final entry in tiles.entries) {
      await _tapTile(tester, entry.key);
      if (entry.key == 'Word Problems') {
        expect(find.textContaining(entry.value), findsOneWidget);
        await tester.pageBack();
      } else {
        // A strand tile opens the topic list first.
        expect(find.text('All topics'), findsOneWidget);
        await _tapTile(tester, 'All topics');
        expect(find.textContaining(entry.value), findsOneWidget);
        await tester.pageBack();
        await _pumpFrames(tester);
        await tester.pageBack();
      }
      await _pumpFrames(tester);
    }
  });

  testWidgets('topic picker opens the lesson first, then drills', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');

    expect(find.text('All topics'), findsOneWidget);
    expect(find.text('Multiplication facts'), findsOneWidget);
    await _tapTile(tester, 'Multiplication facts');

    // The lesson explains the idea and shows a worked example.
    expect(find.text('How it works'), findsOneWidget);
    expect(find.text('Watch how it works'), findsOneWidget);
    expect(find.text('Another way to solve it'), findsOneWidget);
    expect(find.text('Worked example'), findsOneWidget);
    // The question shows three times: once in each player, once in the
    // text worked example below them.
    expect(find.text('What is 7 × 8?'), findsNWidgets(3));
    expect(find.text('Practise this topic (10 questions)'), findsOneWidget);

    await _tapVisible(tester, find.text('Practise this topic (10 questions)'));
    await _dismissSprites(tester);

    // A shuffled run of 10 multiplication facts. Multiplication
    // is a typed topic: no options, type the product.
    expect(find.textContaining('Question 1 of 10'), findsOneWidget);
    expect(find.byKey(const Key('answerField')), findsOneWidget);
    await _answerCorrectly(tester, _topicDrills('Multiplication facts'));
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('Learn button on a topic opens its lesson', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');

    expect(find.text('Learn'), findsWidgets);
    await tester.tap(find.text('Learn').first);
    await _pumpFrames(tester);
    expect(find.text('How it works'), findsOneWidget);
    expect(find.text('Worked example'), findsOneWidget);
  });

  testWidgets('lesson shows two players with independent controls',
      (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'Multiplication facts');

    // Both players are on screen, each with its own step count.
    expect(find.text('Watch how it works'), findsOneWidget);
    expect(find.text('Another way to solve it'), findsOneWidget);
    expect(find.text('Step 1 of 8'), findsNWidgets(2));
    // Stepping the second player forward does not move the first.
    await tester.tap(find.byTooltip('Step forward').last);
    await _pumpFrames(tester);
    expect(find.text('Step 1 of 8'), findsOneWidget);
    expect(find.text('Step 2 of 8'), findsOneWidget);
  });

  testWidgets('drill screen has a scratchpad with Undo and Clear', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    expect(find.text('Show your work here'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
    // Nothing drawn yet, so Undo and Clear are disabled.
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNull,
    );
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Clear')).onPressed,
      isNull,
    );

    // Draw a stroke on the pad, then Undo and Clear enable.
    final pad = find.byType(Scratchpad);
    await tester.drag(pad, const Offset(60, 10));
    await tester.pump();
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNotNull,
    );
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Clear')).onPressed,
      isNotNull,
    );

    // Undo takes the stroke away again.
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNull,
    );
  });

  testWidgets('scratchpad clears when moving to the next question', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    final pad = find.byType(Scratchpad);
    await tester.drag(pad, const Offset(60, 10));
    await tester.pump();
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNotNull,
    );

    // Answer, then move on. The pad must be empty again.
    await _answerCorrectly(tester, _numberDrills());
    await _tapVisible(tester, find.text('Next question'));
    await _dismissSprites(tester);
    expect(find.text('Show your work here'), findsOneWidget);
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNull,
    );
  });

  testWidgets('word problem screen has a scratchpad', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    expect(find.text('Show your work here'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
  });

  testWidgets('drill accepts the right typed answer and shows the working', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    // Answer the shuffled first question correctly; the
    // worked solution ends at its answer.
    final exercise = await _answerCorrectly(tester, _numberDrills());
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining(exercise.steps.last), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);

    await _tapVisible(tester, find.text('Next question'));
    await _dismissSprites(tester);
    expect(find.textContaining('Question 2 of 10'), findsOneWidget);
  });

  testWidgets('typed drill gives one retry, then shows the working', (tester) async {
    await _pumpHome(tester);
    await _openTopicRun(tester, 'Multiplication facts');
    final exercise =
        _currentExercise(tester, _topicDrills('Multiplication facts'));

    // Wrong first try: a retry prompt, no working yet, and the
    // answer field clears while the scratchpad keeps its work.
    await _answerWrongly(tester, _topicDrills('Multiplication facts'));
    expect(
      find.textContaining('Not quite. Check your working and try again.'),
      findsOneWidget,
    );
    expect(find.textContaining(exercise.steps.last), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('answerField')))
          .controller!
          .text,
      isEmpty,
    );

    // Wrong second try: the worked solution shows.
    await _answerWrongly(tester, _topicDrills('Multiplication facts'));
    expect(find.textContaining('Not quite. Here is the working.'), findsOneWidget);
    expect(find.textContaining(exercise.steps.last), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);
  });

  testWidgets('typed drill counts a retry success as correct', (tester) async {
    await _pumpHome(tester);
    await _openTopicRun(tester, 'Multiplication facts');

    await _answerWrongly(tester, _topicDrills('Multiplication facts'));
    await _answerCorrectly(tester, _topicDrills('Multiplication facts'));
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('empty typed answer prompts without using a try', (tester) async {
    await _pumpHome(tester);
    await _openTopicRun(tester, 'Multiplication facts');
    final exercise =
        _currentExercise(tester, _topicDrills('Multiplication facts'));

    await _tapVisible(tester, find.text('Check'));
    expect(find.text('Type your answer first.'), findsOneWidget);
    expect(find.textContaining('Not quite.'), findsNothing);

    // The question is still live: a right answer still counts.
    await tester.enterText(
      find.byKey(const Key('answerField')),
      exercise.answer,
    );
    await tester.pump();
    // Typing clears the prompt, so it never sits over an answer.
    expect(find.text('Type your answer first.'), findsNothing);
    await _tapVisible(tester, find.text('Check'));
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('fractions topic keeps multiple choice options', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'Fractions with like denominators');
    await _tapVisible(tester, find.textContaining('Practise this topic'));
    await _dismissSprites(tester);

    // No answer field; the four fraction options are buttons.
    expect(find.byKey(const Key('answerField')), findsNothing);
    await _answerCorrectly(
      tester,
      _topicDrills('Fractions with like denominators'),
    );
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('word problem accepts the right typed answer', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    // First Grade 5 word problem: Maya has 322 stickers left.
    await tester.enterText(find.byKey(const Key('answerField')), '322');
    await tester.pump();
    await _tapVisible(tester, find.text('Check'));
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining('Maya has 322 stickers left.'), findsOneWidget);
  });

  testWidgets('word problem gives one retry, then shows the answer', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    await tester.enterText(find.byKey(const Key('answerField')), '300');
    await tester.pump();
    await _tapVisible(tester, find.text('Check'));
    expect(
      find.textContaining('Not quite. Check your working and try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('The answer is 322.'), findsNothing);

    await tester.enterText(find.byKey(const Key('answerField')), '310');
    await tester.pump();
    await _tapVisible(tester, find.text('Check'));
    expect(find.textContaining('Not quite.'), findsOneWidget);
    expect(find.textContaining('The answer is 322.'), findsOneWidget);
  });

  testWidgets('long division shows the r key and accepts remainder answers',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progress = await _serviceWith({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 6,
    });
    await tester.pumpWidget(
      MaterialApp(
        home: DrillScreen(
          profile: const Profile(name: 'Cobus', grade: GradeLevel.six),
          progress: progress,
          strand: Strand.number,
          topic: 'Long division',
        ),
      ),
    );
    await _pumpFrames(tester);

    // The r quick key and its caption show for the whole topic.
    expect(find.widgetWithText(OutlinedButton, 'r'), findsOneWidget);
    expect(find.text('Tap r for the remainder.'), findsOneWidget);

    var sawRemainder = false;
    for (var i = 0; i < 25 && !sawRemainder; i++) {
      if (find.text('Run complete').evaluate().isNotEmpty) {
        await _tapVisible(tester, find.text('Practise again'));
      }
      final question = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .firstWhere((t) => t.startsWith('What is '));
      final match = RegExp(r'What is (\d+) ÷ (\d+)\?').firstMatch(question)!;
      final a = int.parse(match.group(1)!);
      final b = int.parse(match.group(2)!);
      final q = a ~/ b;
      final r = a % b;
      if (r > 0) {
        sawRemainder = true;
        // Type the quotient, tap the r key, then the remainder.
        await tester.enterText(find.byKey(const Key('answerField')), '$q');
        await tester.pump();
        await tester.tap(find.widgetWithText(OutlinedButton, 'r'));
        await tester.pump();
        final controller = tester
            .widget<TextField>(find.byKey(const Key('answerField')))
            .controller!;
        controller.text = '${controller.text}$r';
        await tester.pump();
        expect(controller.text, '$q r $r');
      } else {
        await tester.enterText(find.byKey(const Key('answerField')), '$q');
        await tester.pump();
      }
      await _tapVisible(tester, find.text('Check'));
      expect(find.textContaining('Correct!'), findsOneWidget,
          reason: question);
      if (!sawRemainder) {
        if (find.text('Next question').evaluate().isNotEmpty) {
          await _tapVisible(tester, find.text('Next question'));
        } else {
          await _tapVisible(tester, find.text('See my score'));
        }
        await _dismissSprites(tester);
      }
    }
    expect(sawRemainder, isTrue);
  });

  testWidgets('progress counts a question correct only before the reveal',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progress = await _serviceWith({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
    });
    await tester.pumpWidget(
      MaterialApp(
        home: DrillScreen(
          profile: const Profile(name: 'Cobus', grade: GradeLevel.five),
          progress: progress,
          strand: Strand.number,
          topic: 'Multiplication facts',
        ),
      ),
    );
    await _pumpFrames(tester);

    // Two wrong tries reveal the solution: the attempt
    // counts, the correct count does not.
    await _answerWrongly(tester, _topicDrills('Multiplication facts'));
    await _answerWrongly(tester, _topicDrills('Multiplication facts'));
    expect(progress.totalFor('number'), 1);
    expect(progress.correctFor('number'), 0);

    // Next question answered right on the retry counts correct.
    await _tapVisible(tester, find.text('Next question'));
    await _answerWrongly(tester, _topicDrills('Multiplication facts'));
    await _answerCorrectly(tester, _topicDrills('Multiplication facts'));
    expect(progress.totalFor('number'), 2);
    expect(progress.correctFor('number'), 1);
  });

  testWidgets('settings change the grade shown on home', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await _pumpFrames(tester);

    await tester.tap(find.text('Grade 6'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _pumpFrames(tester);
    expect(find.text('Grade 6'), findsOneWidget);
  });
}
