// Widget tests: setup, home tiles, drills right and wrong,
// word problems right and wrong, and settings grade change.

import 'package:cobus_math_tutor/main.dart';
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
    await tester.pumpAndSettle();

    // 12 multiplication fact drills, starting with 7 × 8.
    expect(find.textContaining('Question 1 of 12'), findsOneWidget);
    expect(find.text('What is 7 × 8?'), findsOneWidget);
    await tester.tap(find.text('56'));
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
    await tester.tap(find.text('6237'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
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

  testWidgets('drill accepts the right answer and shows the working', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    // First Grade 5 Number drill: 3456 + 2781 = 6237.
    expect(find.text('What is 3456 + 2781?'), findsOneWidget);
    await tester.tap(find.text('6237'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining('3456 + 2781 = 6237.'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);

    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 2 of'), findsOneWidget);
  });

  testWidgets('drill rejects a wrong answer and still shows the working', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'All topics');

    // 6247 is a distractor for the first drill, not the answer.
    await tester.tap(find.text('6247'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not quite.'), findsOneWidget);
    expect(find.textContaining('3456 + 2781 = 6237.'), findsOneWidget);
  });

  testWidgets('word problem accepts the right typed answer', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    // First Grade 5 word problem: Maya has 322 stickers left.
    await tester.enterText(find.byType(TextField), '322');
    await tester.pump();
    await tester.tap(find.text('Check my answer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining('Maya has 322 stickers left.'), findsOneWidget);
  });

  testWidgets('word problem rejects a wrong typed answer', (tester) async {
    await _pumpHome(tester);
    await _tapTile(tester, 'Word Problems');

    await tester.enterText(find.byType(TextField), '300');
    await tester.pump();
    await tester.tap(find.text('Check my answer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not quite.'), findsOneWidget);
    expect(find.textContaining('The answer is 322.'), findsOneWidget);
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
