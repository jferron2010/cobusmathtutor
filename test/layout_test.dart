// Layout tests: the key screens render at a small phone
// size without overflow errors, and the home screen shows
// the companion with the point bank meter.

import 'package:cobus_math_tutor/content/lessons.dart';
import 'package:cobus_math_tutor/main.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/battle.dart';
import 'package:cobus_math_tutor/screens/companion.dart';
import 'package:cobus_math_tutor/screens/home.dart';
import 'package:cobus_math_tutor/screens/walkthrough.dart';
import 'package:cobus_math_tutor/screens/lesson.dart';
import 'package:cobus_math_tutor/screens/practice.dart';
import 'package:cobus_math_tutor/screens/sprites.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<ProgressService> _service(Map<String, Object> extra) async {
  SharedPreferences.setMockInitialValues({
    'hasProfile': true,
    'name': 'Cobus',
    'grade': 5,
    'spritesSeeded': true,
    'spriteUnlocked': ['volt_pup', 'rust_runner', 'ember_viper'],
    'battleCorrectSince': 10,
    'skillPoints': 3,
    'cleanStreak': 2,
    ...extra,
  });
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs);
}

void main() {
  testWidgets('home renders at a small phone size', (tester) async {
    _smallPhone(tester);
    final progress = await _service({});
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home shows the companion and the point bank',
      (tester) async {
    _smallPhone(tester);
    final progress = await _service({});
    await tester.pumpWidget(MathTutorApp(progress: progress));
    await _pumpFrames(tester);
    // Volt Pup is the strongest earned sprite, so it is the
    // default companion on the home hero.
    expect(find.text('Volt Pup'), findsWidgets);
    expect(find.text('Points: 3'), findsOneWidget);
    expect(find.textContaining('Clean streak'), findsWidgets);
    expect(find.byIcon(Icons.swap_horiz), findsOneWidget);
  });

  testWidgets('practice drill renders at a small phone size',
      (tester) async {
    _smallPhone(tester);
    final progress = await _service({});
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
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Question 1 of 10'), findsOneWidget);
  });

  testWidgets('battle pick renders at a small phone size',
      (tester) async {
    _smallPhone(tester);
    final progress = await _service({});
    await tester.pumpWidget(
      MaterialApp(home: BattleScreen(progress: progress)),
    );
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(battlePickTitle), findsOneWidget);
  });

  testWidgets('collection renders at a small phone size',
      (tester) async {
    _smallPhone(tester);
    final progress = await _service({});
    await tester.pumpWidget(
      MaterialApp(home: CollectionScreen(progress: progress)),
    );
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('My Sprites'), findsOneWidget);
  });

  group('new screen strings carry no dashes', () {
    void checkDashFree(List<String> strings, String label) {
      for (final s in strings) {
        expect(s.contains('\u2014'), isFalse, reason: '$label em dash: $s');
        expect(s.contains('\u2013'), isFalse, reason: '$label en dash: $s');
        expect(s.contains(' - '), isFalse, reason: '$label hyphen: $s');
      }
    }

    test('home strings', () => checkDashFree(allHomeStrings(), 'home'));
    test(
      'practice strings',
      () => checkDashFree(allPracticeStrings(), 'practice'),
    );
    test(
      'companion strings',
      () => checkDashFree(allCompanionStrings(), 'companion'),
    );
    test(
      'walkthrough strings',
      () => checkDashFree(allWalkthroughStrings(), 'walkthrough'),
    );
    test(
      'sprite screen strings',
      () => checkDashFree(allSpriteScreenStrings(), 'sprites'),
    );
  });

  testWidgets('lesson renders at a small phone size', (tester) async {
    _smallPhone(tester);
    final progress = await _service({});
    final lesson = lessonFor(GradeLevel.five, 'Multiplication facts')!;
    await tester.pumpWidget(
      MaterialApp(
        home: LessonScreen(
          profile: const Profile(name: 'Cobus', grade: GradeLevel.five),
          progress: progress,
          strand: Strand.number,
          lesson: lesson,
        ),
      ),
    );
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('How it works'), findsOneWidget);
  });
}
