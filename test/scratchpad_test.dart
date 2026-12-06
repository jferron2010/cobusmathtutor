// Scratchpad tests: the Draw and Type modes, typed working
// kept across mode switches, quick keys, clearing, and the
// mode sticking from question to question while the work
// clears.

import 'package:cobus_math_tutor/answer_check.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/main.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/scratchpad.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpDrill(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({
    'hasProfile': true,
    'name': 'Cobus',
    'grade': 5,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(MathTutorApp(progress: ProgressService(prefs)));
  await _pumpFrames(tester);

  final numberTile = find.text('Number').first;
  await tester.scrollUntilVisible(
    numberTile,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(numberTile);
  await _pumpFrames(tester);
  await tester.tap(find.text('All topics').first);
  await _pumpFrames(tester);
  expect(find.text('Show your work here'), findsOneWidget);
}

Future<void> _setMode(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await _pumpFrames(tester);
}

/// Pump frames by hand: the game theme animates forever.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

/// Answer the question on screen correctly.
Future<void> _answerCurrent(WidgetTester tester) async {
  final texts =
      tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').toSet();
  final exercise = exercisesFor(GradeLevel.five, Strand.number)
      .where((e) => e.isDrill)
      .firstWhere((e) => texts.contains(e.question));
  if (answerModeFor(exercise) == AnswerMode.multipleChoice) {
    final option = find.widgetWithText(FilledButton, exercise.answer);
    await tester.scrollUntilVisible(
      option,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(option);
  } else {
    await tester.enterText(
      find.byKey(const Key('answerField')),
      exercise.answer,
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Check'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Check'));
  }
  await _pumpFrames(tester);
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

String _typedText(WidgetTester tester) {
  return tester
      .widget<TextField>(_padField())
      .controller!
      .text;
}

/// The scratchpad's own text field. The answer field is a
/// second TextField on typed screens, so finders scope to the
/// pad.
Finder _padField() =>
    find.descendant(of: find.byType(Scratchpad), matching: find.byType(TextField));

void main() {
  testWidgets('type mode accepts typed working and keeps it across switches',
      (tester) async {
    await _pumpDrill(tester);
    await _setMode(tester, 'Type');

    expect(find.text('Type your working here'), findsOneWidget);
    await tester.enterText(_padField(), '47 + 28 = 75');
    await tester.pump();
    expect(_typedText(tester), '47 + 28 = 75');

    // Switch to Draw and back. The typed work must still be there.
    await _setMode(tester, 'Draw');
    expect(_padField(), findsNothing);
    await _setMode(tester, 'Type');
    expect(_typedText(tester), '47 + 28 = 75');
  });

  testWidgets('clear empties typed work', (tester) async {
    await _pumpDrill(tester);
    await _setMode(tester, 'Type');

    // Nothing typed yet, so Clear is disabled.
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Clear')).onPressed,
      isNull,
    );

    await tester.enterText(_padField(), '47 + 28 = 75');
    await tester.pump();
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Clear')).onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(_typedText(tester), isEmpty);
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Clear')).onPressed,
      isNull,
    );
  });

  testWidgets('drawing survives a trip to type mode', (tester) async {
    await _pumpDrill(tester);
    await _setMode(tester, 'Draw');

    await tester.drag(find.byType(Scratchpad), const Offset(60, 10));
    await tester.pump();
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNotNull,
    );

    await _setMode(tester, 'Type');
    await _setMode(tester, 'Draw');
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Undo')).onPressed,
      isNotNull,
    );
  });

  testWidgets('quick keys insert maths symbols at the cursor', (tester) async {
    await _pumpDrill(tester);
    await _setMode(tester, 'Type');

    await tester.enterText(_padField(), '47 28');
    await tester.pump();

    // Put the cursor between the two numbers, then tap the
    // multiplication key.
    final controller =
        tester.widget<TextField>(_padField()).controller!;
    controller.selection = const TextSelection.collapsed(offset: 3);
    await tester.tap(find.widgetWithText(OutlinedButton, '×'));
    await tester.pump();
    expect(_typedText(tester), '47 ×28');

    // The minus key inserts the proper maths minus sign.
    await tester.tap(find.widgetWithText(OutlinedButton, minus));
    await tester.pump();
    expect(_typedText(tester), '47 ×$minus' '28');
  });

  testWidgets('type mode sticks across questions and the work clears',
      (tester) async {
    await _pumpDrill(tester);
    await _setMode(tester, 'Type');
    await tester.enterText(_padField(), '47 + 28 = 75');
    await tester.pump();

    // Answer the first drill, then move on.
    await _answerCurrent(tester);
    await tester.scrollUntilVisible(
      find.text('Next question'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Next question'));
    await _dismissSprites(tester);

    // Still in Type mode, with a fresh empty page.
    expect(find.text('Type your working here'), findsOneWidget);
    expect(_typedText(tester), isEmpty);
  });
}
