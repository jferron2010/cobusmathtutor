// Sprite tests: the catalog is well formed, accomplishments
// grant exactly at their thresholds, retroactive grants come
// from seeded old progress without double grants, distinct
// practice days count total days ever, and every new string
// follows the family no dash rule.

import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/sprites.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:cobus_math_tutor/sprites/accomplishments.dart';
import 'package:cobus_math_tutor/sprites/catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressService> _service(
  Map<String, Object> values, {
  DateTime Function()? clock,
}) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs, clock: clock);
}

MathExercise _drill(String id) {
  for (final grade in GradeLevel.values) {
    for (final strand in Strand.values) {
      for (final e in exercisesFor(grade, strand)) {
        if (e.id == id) return e;
      }
    }
  }
  throw StateError('no drill $id');
}

List<MathExercise> _topicDrills(
  GradeLevel grade,
  Strand strand,
  String topic,
) {
  return exercisesFor(grade, strand)
      .where((e) => e.isDrill && e.topic == topic)
      .toList();
}

void main() {
  group('sprite catalog', () {
    test('has 28 sprites with the designed rarity spread', () {
      expect(spriteCatalog.length, 28);
      int count(Rarity r) => spriteCatalog.where((s) => s.rarity == r).length;
      expect(count(Rarity.common), 8);
      expect(count(Rarity.rare), 8);
      expect(count(Rarity.epic), 7);
      expect(count(Rarity.legendary), 5);
    });

    test('ids and names are unique', () {
      expect(spriteCatalog.map((s) => s.id).toSet().length, 28);
      expect(spriteCatalog.map((s) => s.name).toSet().length, 28);
    });

    test('every grid is 16 by 16 with valid palette indices', () {
      for (final s in spriteCatalog) {
        expect(s.grid.length, 16, reason: s.id);
        for (final row in s.grid) {
          expect(row.length, 16, reason: s.id);
          for (final ch in row.split('')) {
            if (ch == '.') continue;
            expect(
              paletteIndexOf(ch),
              lessThan(s.palette.length),
              reason: '${s.id} uses $ch',
            );
          }
        }
      }
    });

    test('every sprite has glowing pixels that appear in its grid', () {
      for (final s in spriteCatalog) {
        expect(s.glowIndices, isNotEmpty, reason: s.id);
        for (final i in s.glowIndices) {
          expect(i, lessThan(s.palette.length), reason: s.id);
        }
        final used = <int>{
          for (final row in s.grid)
            for (final ch in row.split(''))
              if (ch != '.') paletteIndexOf(ch),
        };
        expect(
          s.glowIndices.any(used.contains),
          isTrue,
          reason: '${s.id} glow never shows',
        );
      }
    });

    test('every accomplishment maps to exactly one sprite', () {
      expect(accomplishments.length, 28);
      final mapped = [for (final s in spriteCatalog) s.accomplishmentId];
      expect(mapped.toSet().length, 28);
      for (final a in accomplishments) {
        expect(mapped, contains(a.id), reason: a.id);
        expect(spriteForAccomplishment(a.id)!.accomplishmentId, a.id);
      }
    });

    test('every sprite has stats in range and a signature move', () {
      for (final s in spriteCatalog) {
        expect(s.strength, inInclusiveRange(1, 100), reason: s.id);
        expect(s.defense, inInclusiveRange(1, 100), reason: s.id);
        expect(s.hp, inInclusiveRange(1, 100), reason: s.id);
        expect(s.power, s.strength + s.defense + s.hp, reason: s.id);
        expect(s.moveName.trim(), isNotEmpty, reason: s.id);
        expect(s.moveDescription.trim(), isNotEmpty, reason: s.id);
      }
      expect(spriteCatalog.map((s) => s.moveName).toSet().length, 28);
    });

    test('average power ascends with rarity', () {
      double average(Rarity r) {
        final powers = [
          for (final s in spriteCatalog)
            if (s.rarity == r) s.power,
        ];
        return powers.reduce((a, b) => a + b) / powers.length;
      }

      expect(average(Rarity.common), lessThan(average(Rarity.rare)));
      expect(average(Rarity.rare), lessThan(average(Rarity.epic)));
      expect(average(Rarity.epic), lessThan(average(Rarity.legendary)));
    });
  });

  group('accomplishment evaluation', () {
    SpriteStats stats({
      int totalCorrect = 0,
      int bestRun = 0,
      int comebacks = 0,
      int masteredTopics = 0,
      bool masteredStrand = false,
      bool masteredGrade = false,
      bool masteredLongDivision = false,
      bool masteredMult4 = false,
      int wordProblemsSolved = 0,
      int lessonsFinished = 0,
      int videoTopics = 0,
      int practiceDays = 0,
      bool attemptedFullTopic = false,
    }) {
      return SpriteStats(
        totalCorrect: totalCorrect,
        bestRun: bestRun,
        comebacks: comebacks,
        masteredTopics: masteredTopics,
        masteredStrand: masteredStrand,
        masteredGrade: masteredGrade,
        masteredLongDivision: masteredLongDivision,
        masteredMult4: masteredMult4,
        wordProblemsSolved: wordProblemsSolved,
        lessonsFinished: lessonsFinished,
        videoTopics: videoTopics,
        practiceDays: practiceDays,
        attemptedFullTopic: attemptedFullTopic,
      );
    }

    test('correct totals grant exactly at thresholds', () {
      expect(earnedAccomplishmentIds(stats(totalCorrect: 0)), isEmpty);
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 1)),
        contains('firstCorrect'),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 9)),
        isNot(contains('correct10')),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 10)),
        contains('correct10'),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 49)),
        isNot(contains('correct50')),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 50)),
        contains('correct50'),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 149)),
        isNot(contains('correct150')),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 150)),
        contains('correct150'),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 299)),
        isNot(contains('correct300')),
      );
      expect(
        earnedAccomplishmentIds(stats(totalCorrect: 300)),
        contains('correct300'),
      );
    });

    test('runs, comebacks, days, lessons, and videos hit thresholds', () {
      expect(
        earnedAccomplishmentIds(stats(bestRun: 2)),
        isNot(contains('run3')),
      );
      expect(earnedAccomplishmentIds(stats(bestRun: 3)), contains('run3'));
      expect(earnedAccomplishmentIds(stats(bestRun: 5)), contains('run5'));
      expect(earnedAccomplishmentIds(stats(bestRun: 10)), contains('run10'));
      expect(
        earnedAccomplishmentIds(stats(comebacks: 1)),
        contains('firstComeback'),
      );
      expect(
        earnedAccomplishmentIds(stats(comebacks: 4)),
        isNot(contains('comebacks5')),
      );
      expect(
        earnedAccomplishmentIds(stats(comebacks: 5)),
        contains('comebacks5'),
      );
      expect(
        earnedAccomplishmentIds(stats(practiceDays: 2)),
        isNot(contains('days3')),
      );
      expect(
        earnedAccomplishmentIds(stats(practiceDays: 3)),
        contains('days3'),
      );
      expect(
        earnedAccomplishmentIds(stats(practiceDays: 10)),
        contains('days10'),
      );
      expect(
        earnedAccomplishmentIds(stats(lessonsFinished: 1)),
        contains('firstLesson'),
      );
      expect(
        earnedAccomplishmentIds(stats(videoTopics: 1)),
        contains('firstVideo'),
      );
      expect(
        earnedAccomplishmentIds(stats(videoTopics: 3)),
        contains('videos3'),
      );
      expect(
        earnedAccomplishmentIds(stats(attemptedFullTopic: true)),
        contains('attemptTopic'),
      );
    });

    test('mastery and word problems hit thresholds', () {
      expect(
        earnedAccomplishmentIds(stats(masteredTopics: 1)),
        contains('master1'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredTopics: 3)),
        contains('master3'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredTopics: 8)),
        contains('master8'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredTopics: 15)),
        contains('master15'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredStrand: true)),
        contains('masterStrand'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredGrade: true)),
        contains('masterGrade'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredLongDivision: true)),
        contains('masterLongDivision'),
      );
      expect(
        earnedAccomplishmentIds(stats(masteredMult4: true)),
        contains('masterMult4'),
      );
      expect(
        earnedAccomplishmentIds(stats(wordProblemsSolved: 1)),
        contains('firstWordProblem'),
      );
      expect(
        earnedAccomplishmentIds(stats(wordProblemsSolved: 6)),
        contains('word6'),
      );
      expect(
        earnedAccomplishmentIds(stats(wordProblemsSolved: 12)),
        contains('word12'),
      );
      expect(
        earnedAccomplishmentIds(stats(wordProblemsSolved: 24)),
        contains('word24'),
      );
    });
  });

  group('stats from stored results', () {
    SpriteStats compute({
      Set<String> correctIds = const {},
      Set<String> attemptedIds = const {},
    }) {
      return computeSpriteStats(
        totalCorrect: correctIds.length,
        bestRun: 0,
        comebacks: 0,
        correctIds: correctIds,
        attemptedIds: attemptedIds,
        lessonsFinished: 0,
        videoTopics: 0,
        practiceDays: 0,
      );
    }

    test('a topic masters when every drill is correct once', () {
      final drills = _topicDrills(
        GradeLevel.five,
        Strand.number,
        'Multiplication facts',
      );
      expect(drills.length, 12);
      final almost = compute(
        correctIds: drills.take(11).map((e) => e.id).toSet(),
      );
      expect(almost.masteredTopics, 0);
      final full = compute(correctIds: drills.map((e) => e.id).toSet());
      expect(full.masteredTopics, 1);
      expect(full.masteredStrand, isFalse);
    });

    test('attempting every drill in a topic counts without mastery', () {
      final drills = _topicDrills(
        GradeLevel.five,
        Strand.number,
        'Multiplication facts',
      );
      final s = compute(attemptedIds: drills.map((e) => e.id).toSet());
      expect(s.attemptedFullTopic, isTrue);
      expect(s.masteredTopics, 0);
    });

    test('strand and grade mastery need every topic', () {
      final grade5Number = exercisesFor(GradeLevel.five, Strand.number)
          .where((e) => e.isDrill)
          .map((e) => e.id)
          .toSet();
      final strandDone = compute(correctIds: grade5Number);
      expect(strandDone.masteredStrand, isTrue);
      expect(strandDone.masteredGrade, isFalse);

      final grade5All = <String>{
        for (final strand in Strand.values)
          ...exercisesFor(GradeLevel.five, strand)
              .where((e) => e.isDrill)
              .map((e) => e.id),
      };
      final gradeDone = compute(correctIds: grade5All);
      expect(gradeDone.masteredGrade, isTrue);
    });

    test('long division and 4 digit multiplication topics are tracked', () {
      final longDivision = _topicDrills(
        GradeLevel.six,
        Strand.number,
        'Long division',
      );
      expect(longDivision, isNotEmpty);
      final s1 = compute(correctIds: longDivision.map((e) => e.id).toSet());
      expect(s1.masteredLongDivision, isTrue);
      expect(s1.masteredMult4, isFalse);

      final mult4 = _topicDrills(
        GradeLevel.seven,
        Strand.number,
        'Multiplying 4 digit numbers',
      );
      expect(mult4, isNotEmpty);
      final s2 = compute(correctIds: mult4.map((e) => e.id).toSet());
      expect(s2.masteredMult4, isTrue);
    });

    test('word problems solved counts distinct correct word problems', () {
      final words = wordProblemsFor(GradeLevel.five);
      final s = compute(correctIds: words.take(6).map((e) => e.id).toSet());
      expect(s.wordProblemsSolved, 6);
    });
  });

  group('sprite progress service', () {
    test('retroactive grants come from seeded old progress', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'correct_number': 55,
        'total_number': 80,
        'lastPracticeDate': '2026-12-01',
        'streakDays': 2,
      });
      service.seedSpritesIfNeeded();

      expect(service.isUnlocked('volt_pup'), isTrue);
      expect(service.isUnlocked('shadow_kit'), isTrue);
      expect(service.isUnlocked('razor_circuit'), isTrue);
      expect(service.unlockedCount, 3);
      expect(service.retroSummaryPending, 3);
      expect(service.pendingCelebrations, isEmpty);
      // The one known practice day is seeded, so day based
      // sprites are not granted retroactively.
      expect(service.isUnlocked('neon_raptor'), isFalse);

      // Seeding again never double grants.
      service.seedSpritesIfNeeded();
      expect(service.unlockedCount, 3);
      expect(service.retroSummaryPending, 3);
    });

    test('fresh progress seeds with nothing earned', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      service.seedSpritesIfNeeded();
      expect(service.unlockedCount, 0);
      expect(service.retroSummaryPending, 0);
    });

    test('first correct answer grants Volt Pup once', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final drill = _drill('g5add1');
      final granted = await service.recordOutcome(
        exercise: drill,
        correct: true,
        comeback: false,
      );
      expect(granted.map((s) => s.id), contains('volt_pup'));
      expect(service.pendingCelebrations.map((s) => s.id), ['volt_pup']);
      expect(service.correctFor('number'), 1);
      expect(service.totalFor('number'), 1);

      final again = await service.recordOutcome(
        exercise: drill,
        correct: true,
        comeback: false,
      );
      expect(again.map((s) => s.id), isNot(contains('volt_pup')));
      expect(service.unlockedCount, 1);

      await service.markCelebrated('volt_pup');
      expect(service.pendingCelebrations, isEmpty);
      expect(service.isUnlocked('volt_pup'), isTrue);
      expect(service.unlockDateKey('volt_pup'), isNotNull);
    });

    test('runs reset on a wrong answer and best run is kept', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final drill = _drill('g5add1');
      Future<List<String>> answer(bool correct) async {
        final granted = await service.recordOutcome(
          exercise: drill,
          correct: correct,
          comeback: false,
        );
        return granted.map((s) => s.id).toList();
      }

      await answer(true);
      await answer(true);
      await answer(false);
      var granted = await answer(true);
      expect(granted, isNot(contains('iron_beetle')));
      granted = await answer(true);
      expect(granted, isNot(contains('iron_beetle')));
      granted = await answer(true);
      expect(granted, contains('iron_beetle'));
      expect(service.spriteStats.bestRun, 3);
    });

    test('comebacks count retry successes', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final drill = _drill('g5add1');
      final first = await service.recordOutcome(
        exercise: drill,
        correct: true,
        comeback: true,
      );
      expect(first.map((s) => s.id), contains('bolt_bat'));
      List<String> ids = [];
      for (var i = 0; i < 4; i++) {
        final granted = await service.recordOutcome(
          exercise: drill,
          correct: true,
          comeback: true,
        );
        ids = granted.map((s) => s.id).toList();
      }
      expect(ids, contains('steel_mantis'));
      expect(service.spriteStats.comebacks, 5);
    });

    test('distinct practice days count total days ever', () async {
      var now = DateTime(2026, 12, 3, 10);
      final service = await _service(
        {'hasProfile': true, 'name': 'Cobus', 'grade': 5},
        clock: () => now,
      );
      final drill = _drill('g5add1');
      Future<void> answer() => service.recordOutcome(
            exercise: drill,
            correct: true,
            comeback: false,
          );

      await answer();
      await answer();
      expect(service.spriteStats.practiceDays, 1);

      now = DateTime(2026, 12, 4, 9);
      await answer();
      expect(service.spriteStats.practiceDays, 2);
      expect(service.isUnlocked('neon_raptor'), isFalse);

      now = DateTime(2026, 12, 5, 9);
      await answer();
      expect(service.spriteStats.practiceDays, 3);
      expect(service.isUnlocked('neon_raptor'), isTrue);

      // A long break takes nothing away and the count keeps
      // growing from where it left off.
      now = DateTime(2026, 12, 20, 9);
      await answer();
      expect(service.spriteStats.practiceDays, 4);
      expect(service.isUnlocked('neon_raptor'), isTrue);
    });

    test('mastering a topic through answers grants Night Circuit', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final drills = _topicDrills(
        GradeLevel.five,
        Strand.number,
        'Multiplication facts',
      );
      for (final drill in drills) {
        await service.recordOutcome(
          exercise: drill,
          correct: true,
          comeback: false,
        );
      }
      expect(service.spriteStats.masteredTopics, 1);
      expect(service.isUnlocked('night_circuit'), isTrue);
      // Answering every question also earns the attempt sprite.
      expect(service.isUnlocked('scrap_wolf'), isTrue);
    });

    test('lessons and videos grant their sprites', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final lessonGrants = await service.recordLessonFinished(
        GradeLevel.five,
        'Multiplication facts',
      );
      expect(lessonGrants.map((s) => s.id), contains('rust_runner'));

      final firstVideo = await service.recordVideoOpened(
        GradeLevel.five,
        'Multiplication facts',
      );
      expect(firstVideo.map((s) => s.id), contains('ember_viper'));
      await service.recordVideoOpened(GradeLevel.five, 'Adding 4 digit numbers');
      final third = await service.recordVideoOpened(
        GradeLevel.six,
        'Long division',
      );
      expect(third.map((s) => s.id), contains('hex_hound'));
      // The same topic twice still counts once.
      final repeat = await service.recordVideoOpened(
        GradeLevel.five,
        'Adding 4 digit numbers',
      );
      expect(repeat, isEmpty);
    });

    test('word problems grant at 1 and 6 solved', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final words = wordProblemsFor(GradeLevel.five);
      final first = await service.recordOutcome(
        exercise: words.first,
        correct: true,
        comeback: false,
      );
      expect(first.map((s) => s.id), contains('circuit_crow'));
      List<String> ids = [];
      for (final word in words.skip(1).take(5)) {
        final granted = await service.recordOutcome(
          exercise: word,
          correct: true,
          comeback: false,
        );
        ids = granted.map((s) => s.id).toList();
      }
      expect(ids, contains('ghost_reactor'));
    });

    test('correct totals grant at 10 through the service', () async {
      final service = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
      });
      final drill = _drill('g5add1');
      for (var i = 0; i < 9; i++) {
        await service.recordOutcome(
          exercise: drill,
          correct: true,
          comeback: false,
        );
      }
      expect(service.isUnlocked('shadow_kit'), isFalse);
      final tenth = await service.recordOutcome(
        exercise: drill,
        correct: true,
        comeback: false,
      );
      expect(tenth.map((s) => s.id), contains('shadow_kit'));
    });
  });

  group('no dash rule', () {
    test('new sprite strings use periods and commas only', () {
      final strings = <String>[
        ...allSpriteCatalogStrings(),
        ...allAccomplishmentStrings(),
        ...allSpriteScreenStrings(),
        'Sprites: 3 of 28',
        'Latest: Volt Pup. Tap to see your collection.',
        'Answer questions to earn sprites.',
      ];
      for (final s in strings) {
        expect(s.contains('-'), isFalse, reason: s);
        expect(s.contains('–'), isFalse, reason: s);
        expect(s.contains('—'), isFalse, reason: s);
      }
    });
  });
}
