// Sprite widget tests: the unlock celebration appears after
// feedback resolves, the collection shows owned sprites in
// color and locked ones as silhouettes with hints, the
// detail view shows how a sprite was earned, the home tile
// counts unlocks, and the retroactive summary shows once
// for progress earned before v1.9.0.

import 'package:cobus_math_tutor/main.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressService> _pumpApp(
  WidgetTester tester,
  Map<String, Object> values, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final progress = ProgressService(prefs);
  await tester.pumpWidget(MathTutorApp(progress: progress));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await _pumpFrames(tester);
  }
  return progress;
}

/// Pump frames by hand while an animated sprite is on screen.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tapTile(WidgetTester tester, String title) async {
  final tile = find.widgetWithText(ListTile, title);
  await tester.scrollUntilVisible(tile, 100);
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lesson finish and first correct answer celebrate sprites',
      (tester) async {
    final progress = await _pumpApp(tester, {
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
    });

    // Fresh home tile: nothing earned yet.
    expect(find.text('Sprites: 0 of 28'), findsOneWidget);
    expect(find.text('Answer questions to earn sprites.'), findsOneWidget);

    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'Multiplication facts');
    expect(find.text('How it works'), findsOneWidget);

    // Finishing the lesson earns Rust Runner before drills open.
    await tester.tap(find.text('Practise this topic (12 questions)'));
    await _pumpFrames(tester);
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Rust Runner'), findsOneWidget);
    expect(find.text('Common'), findsOneWidget);
    expect(find.text('You finished your first lesson.'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1 of 12'), findsOneWidget);

    // First correct answer earns Volt Pup on the Next tap.
    await tester.enterText(find.byKey(const Key('answerField')), '56');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.text('New sprite!'), findsNothing);
    await tester.tap(find.text('Next question'));
    await _pumpFrames(tester);
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Volt Pup'), findsOneWidget);
    expect(
      find.text('You answered your first question correctly.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 2 of 12'), findsOneWidget);
    expect(progress.unlockedCount, 2);

    // Back home, the tile counts both sprites.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sprites: 2 of 28'), findsOneWidget);
    expect(
      find.text('Latest: Volt Pup. Tap to see your collection.'),
      findsOneWidget,
    );
  });

  testWidgets('collection shows owned and locked sprites with detail',
      (tester) async {
    await _pumpApp(tester, {
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'spritesSeeded': true,
      'spriteUnlocked': ['volt_pup'],
      'spriteUnlockDates': ['volt_pup|2026-12-03'],
    });

    expect(find.text('Sprites: 1 of 28'), findsOneWidget);
    await tester.tap(find.text('Sprites: 1 of 28'));
    await tester.pumpAndSettle();

    expect(find.text('My Sprites'), findsOneWidget);
    expect(find.text('1 of 28 collected'), findsOneWidget);
    expect(find.text('Volt Pup'), findsOneWidget);
    expect(find.text('???'), findsWidgets);
    expect(find.text('Finish your first lesson.'), findsOneWidget);
    expect(find.text('Answer 10 questions correctly.'), findsOneWidget);

    // Owned detail: the stats page. Name, rarity, the three
    // stat bars, power, the signature move, then how it was
    // earned. The grid behind also labels rarities, so Common
    // is not unique.
    await tester.tap(find.text('Volt Pup'));
    await _pumpFrames(tester);
    expect(find.text('Common'), findsWidgets);
    expect(find.text('Battle stats'), findsOneWidget);
    expect(find.text('Strength'), findsOneWidget);
    expect(find.text('Defense'), findsOneWidget);
    expect(find.text('HP'), findsOneWidget);
    expect(find.text('48'), findsOneWidget);
    expect(find.text('26'), findsOneWidget);
    expect(find.text('38'), findsOneWidget);
    expect(find.text('Power'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(find.text('Signature move'), findsOneWidget);
    expect(find.text('Static Bite'), findsOneWidget);
    expect(
      find.text(
        'Volt Pup lunges in and bites down with a snap of blue sparks. '
        'Anything it catches gets a sharp electric jolt.',
      ),
      findsOneWidget,
    );
    expect(find.text('How you earned it'), findsOneWidget);
    expect(
      find.text('You answered your first question correctly.'),
      findsOneWidget,
    );
    expect(find.text('Earned on Dec 3, 2026'), findsOneWidget);
    // Two Back buttons are in the tree (collection and detail),
    // so tap the topmost one.
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();

    // Locked detail: silhouette state with the hint. The grid
    // behind shows the same hint, so it is not unique. Stats
    // and the move stay hidden until the sprite is earned.
    await tester.tap(find.text('Finish your first lesson.'));
    await _pumpFrames(tester);
    expect(find.text('Not earned yet'), findsOneWidget);
    expect(find.text('How to earn it'), findsOneWidget);
    expect(find.text('Finish your first lesson.'), findsWidgets);
    expect(find.text('Battle stats'), findsNothing);
    expect(find.text('Strength'), findsNothing);
    expect(find.text('Signature move'), findsNothing);
    expect(find.text('Scrap Dash'), findsNothing);
  });

  testWidgets('retroactive summary shows once for old progress',
      (tester) async {
    final progress = await _pumpApp(tester, {
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'correct_number': 12,
      'total_number': 20,
      'lastPracticeDate': '2026-12-01',
      'streakDays': 1,
    });

    expect(find.text('Sprites earned so far'), findsOneWidget);
    expect(
      find.text('Your progress so far earned 2 sprites.'),
      findsOneWidget,
    );
    expect(progress.unlockedCount, 2);

    await tester.tap(find.text('See my sprites'));
    await tester.pumpAndSettle();
    expect(find.text('My Sprites'), findsOneWidget);
    expect(find.text('2 of 28 collected'), findsOneWidget);
    expect(find.text('Volt Pup'), findsOneWidget);
    expect(find.text('Shadow Kit'), findsOneWidget);

    // Back home: the summary does not show again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sprites earned so far'), findsNothing);
    expect(find.text('Sprites: 2 of 28'), findsOneWidget);
  });

  testWidgets('two unlocks at once celebrate one after the other',
      (tester) async {
    final progress = await _pumpApp(
      tester,
      {
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': ['volt_pup', 'rust_runner'],
        'spriteUnlockDates': [
          'volt_pup|2026-12-03',
          'rust_runner|2026-12-03',
        ],
        'spritePending': ['volt_pup', 'rust_runner'],
      },
      settle: false,
    );

    // Pending celebrations drain on home, one dialog each.
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Volt Pup'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await _pumpFrames(tester);
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Rust Runner'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(find.text('New sprite!'), findsNothing);
    expect(progress.pendingCelebrations, isEmpty);
  });
}
