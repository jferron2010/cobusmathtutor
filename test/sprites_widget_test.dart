// Sprite widget tests: the unlock celebration appears after
// feedback resolves, the collection shows owned sprites in
// color and locked ones as silhouettes with hints, the
// detail view shows how a sprite was earned, the home tile
// counts unlocks, and the retroactive summary shows once
// for progress earned before v1.9.0.

import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/main.dart';
import 'package:cobus_math_tutor/models.dart';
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
    await _pumpFrames(tester);
  } else {
    await _pumpFrames(tester);
  }
  return progress;
}

/// Pump frames by hand while an animated sprite is on screen.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

Future<void> _tapTile(WidgetTester tester, String title) async {
  final tile = find.text(title).first;
  await tester.scrollUntilVisible(
    tile,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(tile);
  await _pumpFrames(tester);
}

/// Scroll to a widget and tap it.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await _pumpFrames(tester);
}

/// Answer the multiplication question on screen correctly.
Future<void> _answerMultiplication(WidgetTester tester) async {
  // Let route transitions finish so only the drill screen
  // texts are on stage.
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  final texts =
      tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').toSet();
  final exercise = exercisesFor(GradeLevel.five, Strand.number)
      .where((e) => e.topic == 'Multiplication facts')
      .firstWhere((e) => texts.contains(e.question));
  await tester.enterText(
    find.byKey(const Key('answerField')),
    exercise.answer,
  );
  await tester.pump();
  await _tapVisible(tester, find.text('Check'));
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
    expect(find.text('Sprites: 0 of 40'), findsOneWidget);
    expect(find.text('Answer questions to earn sprites.'), findsOneWidget);

    await _tapTile(tester, 'Number');
    await _tapTile(tester, 'Multiplication facts');
    expect(find.text('How it works'), findsOneWidget);

    // Finishing the lesson earns Rust Runner before drills open.
    await _tapVisible(tester, find.text('Practise this topic (10 questions)'));
    await _pumpFrames(tester);
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Rust Runner'), findsOneWidget);
    expect(find.text('Common'), findsOneWidget);
    expect(find.text('You finished your first lesson.'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await _pumpFrames(tester);
    expect(find.textContaining('Question 1 of 10'), findsOneWidget);

    // Answer all 10 correctly. Celebrations drain at the
    // summary, not mid run.
    for (var i = 0; i < 10; i++) {
      await _answerMultiplication(tester);
      expect(find.textContaining('Correct!'), findsOneWidget);
      expect(find.text('New sprite!'), findsNothing);
      if (i < 9) {
        await _tapVisible(tester, find.text('Next question'));
      } else {
        await _tapVisible(tester, find.text('See my score'));
      }
    }
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Volt Pup'), findsOneWidget);
    expect(
      find.text('You answered your first question correctly.'),
      findsOneWidget,
    );
    while (find.text('Keep going').evaluate().isNotEmpty) {
      await tester.tap(find.text('Keep going'));
      await _pumpFrames(tester);
    }
    expect(find.text('You got 10 of 10'), findsOneWidget);
    expect(find.text('Fight'), findsOneWidget);
    // Rust Runner, Volt Pup, Shadow Kit, Iron Beetle,
    // Voidfang and War Circuit.
    expect(progress.unlockedCount, 6);

    // Back home, the tile counts the sprites and the boss.
    await tester.pageBack();
    await _pumpFrames(tester);
    await tester.pageBack();
    await _pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Sprites: 6 of 40'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sprites: 6 of 40'), findsOneWidget);
    expect(find.textContaining('boss battle is ready'), findsWidgets);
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

    expect(find.text('Sprites: 1 of 40'), findsOneWidget);
    await tester.tap(find.text('Sprites: 1 of 40'));
    await _pumpFrames(tester);

    expect(find.text('My Sprites'), findsOneWidget);
    expect(find.text('1 of 40 collected'), findsOneWidget);
    // The companion card and the grid both name Volt Pup.
    expect(find.text('Volt Pup'), findsWidgets);
    expect(find.text('Companion'), findsWidgets);
    expect(find.text('???'), findsWidgets);
    expect(find.text('Finish your first lesson.'), findsOneWidget);
    expect(find.text('Answer 10 questions correctly.'), findsOneWidget);

    // Owned detail: the stats page. Name, rarity, the three
    // stat bars, power, the signature move, then how it was
    // earned. The grid behind also labels rarities, so Common
    // is not unique.
    await tester.tap(find.text('Volt Pup').last);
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
    // Volt Pup is the only sprite, so it already is the
    // companion: the badge and the button both say so.
    expect(find.text('Companion'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Skill'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Skill'), findsOneWidget);
    expect(find.textContaining('Second Chance'), findsWidgets);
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
    await _pumpFrames(tester);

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
    await _pumpFrames(tester);
    expect(find.text('My Sprites'), findsOneWidget);
    expect(find.text('2 of 40 collected'), findsOneWidget);
    expect(find.text('Volt Pup'), findsWidgets);
    expect(find.text('Shadow Kit'), findsOneWidget);

    // Back home: the summary does not show again.
    await tester.pageBack();
    await _pumpFrames(tester);
    expect(find.text('Sprites earned so far'), findsNothing);
    expect(find.text('Sprites: 2 of 40'), findsOneWidget);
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
    expect(find.text('Volt Pup'), findsWidgets);
    await tester.tap(find.text('Keep going'));
    await _pumpFrames(tester);
    expect(find.text('New sprite!'), findsOneWidget);
    expect(find.text('Rust Runner'), findsWidgets);
    await tester.tap(find.text('Keep going'));
    await _pumpFrames(tester);
    expect(find.text('New sprite!'), findsNothing);
    expect(progress.pendingCelebrations, isEmpty);
  });
}
