// Local progress storage.
// Everything works offline. No account, no network, no ads.
//
// Sprite progress lives beside the score counters: which
// exercises were answered correctly at least once, which were
// attempted, retry comebacks, the best run in a row, lessons
// finished, video topics opened, distinct practice days, and
// the sprites earned so far. The first launch of the sprite
// version grants everything the older counters already prove
// (correct totals, and the last practice day on record) and
// shows a one time summary. Everything else starts counting
// from that launch, because the older storage kept no per
// question history to read back.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'battle/battle_engine.dart';
import 'models.dart';
import 'sprites/accomplishments.dart';
import 'sprites/catalog.dart';

/// Scores per strand and sprite progress, stored on the
/// device only.
class ProgressService extends ChangeNotifier {
  final SharedPreferences prefs;
  final DateTime Function() _clock;

  ProgressService(this.prefs, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static Future<ProgressService> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ProgressService(prefs);
  }

  // Profile. Cobus starts at Grade 5 and moves up when ready.
  bool get hasProfile => prefs.getBool('hasProfile') ?? false;

  Profile get profile {
    final grade = prefs.getInt('grade') ?? 5;
    return Profile(
      name: prefs.getString('name') ?? 'Cobus',
      grade: grade == 7
          ? GradeLevel.seven
          : grade == 6
              ? GradeLevel.six
              : GradeLevel.five,
    );
  }

  Future<void> saveProfile(Profile profile) async {
    await prefs.setBool('hasProfile', true);
    await prefs.setString('name', profile.name);
    await prefs.setInt('grade', profile.grade.number);
    notifyListeners();
  }

  // Scores per strand: correct and total attempts.
  int correctFor(String skill) => prefs.getInt('correct_$skill') ?? 0;
  int totalFor(String skill) => prefs.getInt('total_$skill') ?? 0;

  /// Correct answers across every strand.
  int get totalCorrectAll {
    var sum = 0;
    for (final s in Strand.values) {
      sum += correctFor(s.key);
    }
    return sum;
  }

  // Streak in days.
  int get streakDays => prefs.getInt('streakDays') ?? 0;
  String? get lastPracticeDate => prefs.getString('lastPracticeDate');

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _todayKey() => _dateKey(_clock());

  Future<void> _touchStreak() async {
    final today = _todayKey();
    final last = lastPracticeDate;
    if (last == today) return;
    final yesterdayKey = _dateKey(_clock().subtract(const Duration(days: 1)));
    final streak = last == yesterdayKey ? streakDays + 1 : 1;
    await prefs.setString('lastPracticeDate', today);
    await prefs.setInt('streakDays', streak);
  }

  // Sprite storage.

  List<String> _list(String key) => prefs.getStringList(key) ?? const [];

  Set<String> get _correctIds => _list('spriteCorrectIds').toSet();
  Set<String> get _attemptedIds => _list('spriteAttemptedIds').toSet();
  Set<String> get _lessonsDone => _list('spriteLessonsDone').toSet();
  Set<String> get _videoTopics => _list('spriteVideoTopics').toSet();
  Set<String> get _practiceDays => _list('spritePracticeDays').toSet();

  int get _comebacks => prefs.getInt('spriteComebacks') ?? 0;
  int get _currentRun => prefs.getInt('spriteCurrentRun') ?? 0;
  int get _bestRun => prefs.getInt('spriteBestRun') ?? 0;

  /// Sprite ids earned so far, in the order they were earned.
  List<String> get unlockedSpriteIds => _list('spriteUnlocked');

  bool isUnlocked(String spriteId) => unlockedSpriteIds.contains(spriteId);

  int get unlockedCount => unlockedSpriteIds.length;

  /// The date key (year, month, day) a sprite was earned.
  String? unlockDateKey(String spriteId) {
    for (final entry in _list('spriteUnlockDates')) {
      final parts = entry.split('|');
      if (parts.length == 2 && parts[0] == spriteId) return parts[1];
    }
    return null;
  }

  /// The most recently earned sprite, for the home tile.
  SpriteDef? get mostRecentUnlock {
    final ids = unlockedSpriteIds;
    if (ids.isEmpty) return null;
    return spriteById(ids.last);
  }

  /// Sprites earned but not yet celebrated with a dialog.
  List<SpriteDef> get pendingCelebrations {
    return [for (final id in _list('spritePending')) spriteById(id)];
  }

  /// How many retroactive sprites still need their one time
  /// summary. Zero means none.
  int get retroSummaryPending => prefs.getInt('spriteRetroPending') ?? 0;

  /// Current stats for accomplishment checks. Boss battle wins
  /// add progress credit to the total correct count, so the
  /// existing total correct milestones advance through the same
  /// unlock logic as normal practice.
  SpriteStats get spriteStats {
    return computeSpriteStats(
      totalCorrect: totalCorrectAll + battleCredit,
      correctIds: _correctIds,
      attemptedIds: _attemptedIds,
      bestRun: _bestRun,
      comebacks: _comebacks,
      lessonsFinished: _lessonsDone.length,
      videoTopics: _videoTopics.length,
      practiceDays: _practiceDays.length,
    );
  }

  /// First launch of the sprite version: grant everything the
  /// older counters already prove. Correct totals carry over,
  /// and the last practice day on record counts as one
  /// practice day. Runs once; later calls do nothing.
  void seedSpritesIfNeeded() {
    if (prefs.getBool('spritesSeeded') ?? false) return;
    unawaited(prefs.setBool('spritesSeeded', true));
    final days = _practiceDays;
    final last = lastPracticeDate;
    if (days.isEmpty && last != null) {
      unawaited(
        prefs.setStringList('spritePracticeDays', [last]),
      );
    }
    final granted = _grantEarned(retro: true);
    if (granted.isNotEmpty) {
      unawaited(prefs.setInt('spriteRetroPending', granted.length));
    }
    notifyListeners();
  }

  /// Grant every earned accomplishment not yet unlocked.
  /// Retroactive grants skip the celebration queue; the one
  /// time summary covers them.
  List<SpriteDef> _grantEarned({required bool retro}) {
    final unlocked = unlockedSpriteIds.toList();
    final dates = _list('spriteUnlockDates').toList();
    final pending = _list('spritePending').toList();
    final granted = <SpriteDef>[];
    for (final id in earnedAccomplishmentIds(spriteStats)) {
      final sprite = spriteForAccomplishment(id);
      if (sprite == null || unlocked.contains(sprite.id)) continue;
      unlocked.add(sprite.id);
      dates.add('${sprite.id}|${_todayKey()}');
      if (!retro) pending.add(sprite.id);
      granted.add(sprite);
    }
    if (granted.isNotEmpty) {
      unawaited(prefs.setStringList('spriteUnlocked', unlocked));
      unawaited(prefs.setStringList('spriteUnlockDates', dates));
      unawaited(prefs.setStringList('spritePending', pending));
    }
    return granted;
  }

  /// Record one resolved question: strand score, sprite
  /// tracking, and any sprites it earns. Battle answers record
  /// the same way but pass countTowardBattle false, so fighting
  /// a boss never feeds the next battle trigger.
  Future<List<SpriteDef>> recordOutcome({
    required MathExercise exercise,
    required bool correct,
    required bool comeback,
    bool countTowardBattle = true,
  }) async {
    seedSpritesIfNeeded();
    final skill = exercise.strand.key;
    await prefs.setInt('total_$skill', totalFor(skill) + 1);
    if (correct) {
      await prefs.setInt('correct_$skill', correctFor(skill) + 1);
    }
    await _touchStreak();

    final attempted = _attemptedIds..add(exercise.id);
    await prefs.setStringList('spriteAttemptedIds', attempted.toList());
    if (correct) {
      final correctIds = _correctIds..add(exercise.id);
      await prefs.setStringList('spriteCorrectIds', correctIds.toList());
      final run = _currentRun + 1;
      await prefs.setInt('spriteCurrentRun', run);
      if (run > _bestRun) await prefs.setInt('spriteBestRun', run);
      if (comeback) {
        await prefs.setInt('spriteComebacks', _comebacks + 1);
      }
    } else {
      await prefs.setInt('spriteCurrentRun', 0);
    }
    final days = _practiceDays..add(_todayKey());
    await prefs.setStringList('spritePracticeDays', days.toList());

    if (correct && countTowardBattle) {
      await prefs.setInt('battleCorrectSince', battleCorrectSince + 1);
    }

    final granted = _grantEarned(retro: false);
    notifyListeners();
    return granted;
  }

  /// Record a finished lesson (the Practise tap at its end)
  /// and grant any sprite it earns.
  Future<List<SpriteDef>> recordLessonFinished(
    GradeLevel grade,
    String topic,
  ) async {
    seedSpritesIfNeeded();
    final done = _lessonsDone..add('${grade.number}|$topic');
    await prefs.setStringList('spriteLessonsDone', done.toList());
    final granted = _grantEarned(retro: false);
    notifyListeners();
    return granted;
  }

  /// Record a video help screen opening for one topic.
  Future<List<SpriteDef>> recordVideoOpened(
    GradeLevel grade,
    String topic,
  ) async {
    seedSpritesIfNeeded();
    final topics = _videoTopics..add('${grade.number}|$topic');
    await prefs.setStringList('spriteVideoTopics', topics.toList());
    final granted = _grantEarned(retro: false);
    notifyListeners();
    return granted;
  }

  // Boss battle storage. Every getter defaults, so saves from
  // before battles existed load unchanged: the first battle
  // simply needs 10 fresh correct answers.

  /// Correct answers since the last battle ended.
  int get battleCorrectSince => prefs.getInt('battleCorrectSince') ?? 0;

  /// Correct answers needed before the next battle: 10 normally,
  /// 5 for a retry after a defeat.
  int get battleThreshold => prefs.getInt('battleThreshold') ?? 10;

  /// Bosses beaten so far. The next boss tier is wins plus one.
  int get battleWins => prefs.getInt('battleWins') ?? 0;

  /// Progress credit from boss wins, 5 per win, counted toward
  /// the total correct milestones.
  int get battleCredit => prefs.getInt('battleCredit') ?? 0;

  /// The sprite last chosen for a battle, if any.
  String? get battleChosenSpriteId => prefs.getString('battleChosenSprite');

  /// A battle can start once enough correct answers are banked
  /// and at least one sprite is earned to fight with.
  bool get battleAvailable =>
      unlockedCount > 0 && battleCorrectSince >= battleThreshold;

  /// Correct answers still needed before the next battle.
  int get battleCorrectNeeded {
    final needed = battleThreshold - battleCorrectSince;
    return needed > 0 ? needed : 0;
  }

  /// The boss waiting next.
  BossDef get nextBoss => bossForWins(battleWins);

  /// The sprite a battle defaults to: the last chosen one when
  /// still earned, otherwise the strongest earned sprite.
  SpriteDef? get defaultBattleSprite {
    final unlocked = [for (final id in unlockedSpriteIds) spriteById(id)];
    if (unlocked.isEmpty) return null;
    final chosenId = battleChosenSpriteId;
    for (final sprite in unlocked) {
      if (sprite.id == chosenId) return sprite;
    }
    unlocked.sort((a, b) => b.power.compareTo(a.power));
    return unlocked.first;
  }

  Future<void> setBattleChosenSprite(String spriteId) async {
    await prefs.setString('battleChosenSprite', spriteId);
    notifyListeners();
  }

  /// Record a boss victory: one more win, 5 progress credit
  /// toward the total correct milestones, and the battle
  /// counter resets to the normal 10. Returns sprites the
  /// credit earned, for celebrations.
  Future<List<SpriteDef>> recordBattleWin() async {
    seedSpritesIfNeeded();
    await prefs.setInt('battleWins', battleWins + 1);
    await prefs.setInt('battleCredit', battleCredit + 5);
    await prefs.setInt('battleCorrectSince', 0);
    await prefs.setInt('battleThreshold', 10);
    final granted = _grantEarned(retro: false);
    notifyListeners();
    return granted;
  }

  /// Record a boss defeat. Nothing is taken away: sprites,
  /// streaks, and progress all stay. A retry unlocks after 5
  /// more correct answers.
  Future<void> recordBattleLoss() async {
    seedSpritesIfNeeded();
    await prefs.setInt('battleCorrectSince', 0);
    await prefs.setInt('battleThreshold', 5);
    notifyListeners();
  }

  /// Take one sprite out of the celebration queue.
  Future<void> markCelebrated(String spriteId) async {
    final pending = _list('spritePending').toList()..remove(spriteId);
    await prefs.setStringList('spritePending', pending);
    notifyListeners();
  }

  /// The retroactive summary has been shown.
  Future<void> clearRetroSummary() async {
    await prefs.setInt('spriteRetroPending', 0);
    notifyListeners();
  }

  Future<void> resetAll() async {
    await prefs.clear();
    notifyListeners();
  }
}
