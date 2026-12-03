// Widget tests: setup, home tiles, drills right and wrong,
// word problems right and wrong, and settings grade change.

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
  await tester.pumpAndSettle();
}

/// Opens a skill tile from the home list. Uses widgetWithText so a
/// tile is not confused with the same label in the progress card.
Future<void> _tapTile(WidgetTester tester, String title) async {
  final tile = find.widgetWithText(ListTile, title);
  await tester.scrollUntilVisible(tile, 100);
  await tester.tap(tile);
  await tester.pumpAndSettle();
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
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('setup flow saves the profile and shows home', (tester) async {
    final progress = await _serviceWith({});
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await tester.pumpAndSettle();

    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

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
        await tester.pumpAndSettle();
        await tester.pageBack();
      }
      await tester.pumpAndSettle();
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
    expect(find.text('Practise this topic (12 questions)'), findsOneWidget);

    await tester.tap(find.text('Practise this topic (12 questions)'));
    await _dismissSprites(tester);

    // 12 multiplication fact drills, starting with 7 × 8.
    // Multiplication is a typed topic now: no options, type 56.
    expect(find.textContaining('Question 1 of 12'), findsOneWidget);
    expect(find.text('What is 7 × 8?'), findsOneWidget);
    expect(find.byKey(const Key('answerField')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('answerField')), '56');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('Learn button on a topic opens its lesson', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');

    expect(find.text('Learn'), findsWidgets);
    await tester.tap(find.text('Learn').first);
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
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
    await tester.enterText(find.byKey(const Key('answerField')), '6237');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next question'));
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

    // First Grade 5 Number drill: 3456 + 2781 = 6237.
    expect(find.text('What is 3456 + 2781?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('answerField')), '6237');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining('3456 + 2781 = 6237.'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);

    await tester.tap(find.text('Next question'));
    await _dismissSprites(tester);
    expect(find.textContaining('Question 2 of'), findsOneWidget);
  });

  testWidgets('typed drill gives one retry, then shows the working', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    // Wrong first try: a retry prompt, no working yet, and the
    // answer field clears while the scratchpad keeps its work.
    await tester.enterText(find.byKey(const Key('answerField')), '6247');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Not quite. Check your working and try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('3456 + 2781 = 6237.'), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('answerField')))
          .controller!
          .text,
      isEmpty,
    );

    // Wrong second try: the worked solution shows.
    await tester.enterText(find.byKey(const Key('answerField')), '6200');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not quite. Here is the working.'), findsOneWidget);
    expect(find.textContaining('3456 + 2781 = 6237.'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);
  });

  testWidgets('typed drill counts a retry success as correct', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    await tester.enterText(find.byKey(const Key('answerField')), '6247');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('answerField')), '6237');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('empty typed answer prompts without using a try', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Type your answer first.'), findsOneWidget);
    expect(find.textContaining('Not quite.'), findsNothing);

    // The question is still live: a right answer still counts.
    await tester.enterText(find.byKey(const Key('answerField')), '6237');
    await tester.pump();
    // Typing clears the prompt, so it never sits over an answer.
    expect(find.text('Type your answer first.'), findsNothing);
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('fractions topic keeps multiple choice options', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'Fractions with like denominators');
    await tester.tap(find.textContaining('Practise this topic'));
    await _dismissSprites(tester);

    // No answer field; the four fraction options are buttons.
    expect(find.byKey(const Key('answerField')), findsNothing);
    expect(find.text('What is 1/4 + 2/4?'), findsOneWidget);
    await tester.tap(find.text('3/4'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('word problem accepts the right typed answer', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    // First Grade 5 word problem: Maya has 322 stickers left.
    await tester.enterText(find.byKey(const Key('answerField')), '322');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining('Maya has 322 stickers left.'), findsOneWidget);
  });

  testWidgets('word problem gives one retry, then shows the answer', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    await tester.enterText(find.byKey(const Key('answerField')), '300');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Not quite. Check your working and try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('The answer is 322.'), findsNothing);

    await tester.enterText(find.byKey(const Key('answerField')), '310');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();

    // The r quick key and its caption show for the whole topic.
    expect(find.widgetWithText(OutlinedButton, 'r'), findsOneWidget);
    expect(find.text('Tap r for the remainder.'), findsOneWidget);

    var sawRemainder = false;
    for (var i = 0; i < 12 && !sawRemainder; i++) {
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
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Correct!'), findsOneWidget,
          reason: question);
      if (!sawRemainder) {
        await tester.tap(find.text('Next question'));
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
    await tester.pumpAndSettle();

    // 7 x 8 = 56. Two wrong tries reveal the solution: the
    // attempt counts, the correct count does not.
    await tester.enterText(find.byKey(const Key('answerField')), '54');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('answerField')), '55');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(progress.totalFor('number'), 1);
    expect(progress.correctFor('number'), 0);

    // Next question answered right on the retry counts correct.
    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    final question = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((t) => t.startsWith('What is '));
    final match = RegExp(r'What is (\d+) × (\d+)\?').firstMatch(question)!;
    final product = int.parse(match.group(1)!) * int.parse(match.group(2)!);
    await tester.enterText(find.byKey(const Key('answerField')), '1');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('answerField')), '$product');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(progress.totalFor('number'), 2);
    expect(progress.correctFor('number'), 1);
  });

  testWidgets('settings change the grade shown on home', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Grade 6'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Grade 6'), findsOneWidget);
  });
}
