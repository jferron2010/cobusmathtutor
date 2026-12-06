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
//
// Boss battles remember the earning topic: the topic of the
// correct answer that opened the battle. Battle questions
// come from that topic, and the topic is named on the
// collection card, the invite, the pick screen, and the
// versus intro.
//
// Skill points come from clean streaks. A clean answer is
// first try correct with no retry and no skill help. One
// point lands at 3 clean answers in a row, a second at 5,
// then the streak restarts. The bank holds at most 5 points.
//
// Auto save: every meaningful change writes immediately and
// stamps lastSavedAt. Practice runs and battles snapshot
// their state at question and round boundaries so the home
// screen can offer to continue after the app closes.

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'battle/battle_engine.dart';
import 'content/all.dart';
import 'models.dart';
import 'sprites/accomplishments.dart';
import 'sprites/catalog.dart';

/// The topic a boss battle was earned in, with everything
/// needed to build its question pool.
class BattleEarningInfo {
  final String topic;
  final Strand strand;
  final ExerciseKind kind;
  final GradeLevel grade;

  const BattleEarningInfo({
    required this.topic,
    required this.strand,
    required this.kind,
    required this.grade,
  });

  String encode() =>
      '$topic|${strand.key}|${kind == ExerciseKind.drill ? 'drill' : 'wordProblem'}|${grade.number}';

  static BattleEarningInfo? decode(String? raw) {
    if (raw == null) return null;
    final parts = raw.split('|');
    if (parts.length != 4) return null;
    Strand? strand;
    for (final s in Strand.values) {
      if (s.key == parts[1]) strand = s;
    }
    if (strand == null) return null;
    final gradeNumber = int.tryParse(parts[3]);
    GradeLevel? grade;
    for (final g in GradeLevel.values) {
      if (g.number == gradeNumber) grade = g;
    }
    if (grade == null) return null;
    return BattleEarningInfo(
      topic: parts[0],
      strand: strand,
      kind: parts[2] == 'wordProblem'
          ? ExerciseKind.wordProblem
          : ExerciseKind.drill,
      grade: grade,
    );
  }

  static BattleEarningInfo fromExercise(MathExercise e) {
    return BattleEarningInfo(
      topic: e.topic,
      strand: e.strand,
      kind: e.kind,
      grade: e.grade,
    );
  }
}

/// A saved practice run, restored at a question boundary.
class RunSnapshot {
  final GradeLevel grade;
  final Strand strand;
  final ExerciseKind kind;
  final String? topic;
  final List<String> exerciseIds;
  final int index;
  final List<bool> results;

  const RunSnapshot({
    required this.grade,
    required this.strand,
    required this.kind,
    required this.topic,
    required this.exerciseIds,
    required this.index,
    required this.results,
  });

  int get correctCount => results.where((r) => r).length;

  String get displayTopic => topic ?? strand.label;

  Map<String, Object?> toJson() => {
    'grade': grade.number,
    'strand': strand.key,
    'kind': kind == ExerciseKind.drill ? 'drill' : 'wordProblem',
    'topic': topic,
    'ids': exerciseIds,
    'index': index,
    'results': results,
  };

  static RunSnapshot? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final gradeNumber = raw['grade'] as int;
      final grade = GradeLevel.values.firstWhere(
        (g) => g.number == gradeNumber,
      );
      final strand = Strand.values.firstWhere((s) => s.key == raw['strand']);
      final ids = (raw['ids'] as List).cast<String>();
      final results = (raw['results'] as List).cast<bool>();
      final index = raw['index'] as int;
      if (ids.isEmpty || index < 0 || index > ids.length) return null;
      return RunSnapshot(
        grade: grade,
        strand: strand,
        kind: raw['kind'] == 'wordProblem'
            ? ExerciseKind.wordProblem
            : ExerciseKind.drill,
        topic: raw['topic'] as String?,
        exerciseIds: ids,
        index: index,
        results: results,
      );
    } catch (_) {
      return null;
    }
  }
}

/// A saved boss battle, restored at a round boundary.
class BattleSnapshot {
  final int wins;
  final List<String> partyIds;
  final List<int> partyHp;
  final int activeIndex;
  final int bossHp;
  final int rounds;
  final int correctStreak;
  final int shieldCharges;

  const BattleSnapshot({
    required this.wins,
    required this.partyIds,
    required this.partyHp,
    required this.activeIndex,
    required this.bossHp,
    required this.rounds,
    required this.correctStreak,
    required this.shieldCharges,
  });

  Map<String, Object?> toJson() => {
    'wins': wins,
    'party': partyIds,
    'hp': partyHp,
    'active': activeIndex,
    'bossHp': bossHp,
    'rounds': rounds,
    'streak': correctStreak,
    'shield': shieldCharges,
  };

  static BattleSnapshot? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final party = (raw['party'] as List).cast<String>();
      final hp = (raw['hp'] as List).cast<int>();
      if (party.isEmpty || party.length != hp.length) return null;
      return BattleSnapshot(
        wins: raw['wins'] as int,
        partyIds: party,
        partyHp: hp,
        activeIndex: raw['active'] as int,
        bossHp: raw['bossHp'] as int,
        rounds: raw['rounds'] as int,
        correctStreak: raw['streak'] as int,
        shieldCharges: raw['shield'] as int,
      );
    } catch (_) {
      return null;
    }
  }
}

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

  /// Stamp the last save time. Called by every write path.
  Future<void> _stampSaved() async {
    await prefs.setInt('lastSavedAt', _clock().millisecondsSinceEpoch);
  }

  /// When progress was last saved, for the settings screen.
  DateTime? get lastSavedAt {
    final ms = prefs.getInt('lastSavedAt');
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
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
    await _stampSaved();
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

  /// Earned sprites ranked by Power, strongest first.
  List<SpriteDef> get rankedSprites {
    final sprites = [for (final id in unlockedSpriteIds) spriteById(id)];
    sprites.sort((a, b) => b.power.compareTo(a.power));
    return sprites;
  }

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
      battleWins: battleWins,
    );
  }

  /// Topic mastery for one strand at one grade, for the home
  /// progress rings: mastered topics over total topics.
  ({int mastered, int total}) strandMastery(GradeLevel grade, Strand strand) {
    final topics = topicsFor(grade, strand);
    final correct = _correctIds;
    var mastered = 0;
    for (final t in topics) {
      final drills = exercisesFor(
        grade,
        strand,
      ).where((e) => e.isDrill && e.topic == t.topic);
      if (drills.every((e) => correct.contains(e.id))) mastered++;
    }
    return (mastered: mastered, total: topics.length);
  }

  /// Word problems solved at one grade, for the home ring.
  ({int solved, int total}) wordProblemProgress(GradeLevel grade) {
    final problems = wordProblemsFor(grade);
    final correct = _correctIds;
    return (
      solved: problems.where((e) => correct.contains(e.id)).length,
      total: problems.length,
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
      unawaited(prefs.setStringList('spritePracticeDays', [last]));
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

  // Skill points and the clean streak.

  /// Skill points in the bank, capped at 5.
  int get skillPoints => prefs.getInt('skillPoints') ?? 0;

  /// Clean answers in a row toward the next point. One point
  /// lands at 3, a second at 5, then the streak restarts.
  int get cleanStreak => prefs.getInt('cleanStreak') ?? 0;

  static const int skillPointCap = 5;

  Future<void> _applyCleanStreak({
    required bool correct,
    required bool comeback,
    required bool skillAssisted,
  }) async {
    final clean = correct && !comeback && !skillAssisted;
    if (!clean) {
      await prefs.setInt('cleanStreak', 0);
      return;
    }
    var streak = cleanStreak + 1;
    var points = skillPoints;
    if (streak == 3 || streak == 5) {
      points = min(skillPointCap, points + 1);
    }
    if (streak >= 5) streak = 0;
    await prefs.setInt('cleanStreak', streak);
    await prefs.setInt('skillPoints', points);
  }

  /// Spend skill points. Returns false and changes nothing
  /// when the bank cannot cover the cost.
  Future<bool> spendSkillPoints(int cost) async {
    if (skillPoints < cost) return false;
    await prefs.setInt('skillPoints', skillPoints - cost);
    await _stampSaved();
    notifyListeners();
    return true;
  }

  /// Record one resolved question: strand score, sprite
  /// tracking, clean streak points, battle trigger counting,
  /// and any sprites it earns. Battle answers record the same
  /// way but pass countTowardBattle false, so fighting a boss
  /// never feeds the next battle trigger. A skill assisted
  /// answer breaks the clean streak.
  Future<List<SpriteDef>> recordOutcome({
    required MathExercise exercise,
    required bool correct,
    required bool comeback,
    bool countTowardBattle = true,
    bool skillAssisted = false,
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

    await _applyCleanStreak(
      correct: correct,
      comeback: comeback,
      skillAssisted: skillAssisted,
    );

    if (countTowardBattle) {
      final info = BattleEarningInfo.fromExercise(exercise);
      await prefs.setString('battleLastTopic', info.encode());
      if (correct) {
        final next = battleCorrectSince + 1;
        await prefs.setInt('battleCorrectSince', next);
        if (next >= battleThreshold &&
            prefs.getString('battleEarning') == null) {
          await prefs.setString('battleEarning', info.encode());
        }
      }
    }

    final granted = _grantEarned(retro: false);
    await _stampSaved();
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
    await _stampSaved();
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
    await _stampSaved();
    notifyListeners();
    return granted;
  }

  // Companion.

  String? get companionSpriteId => prefs.getString('companionSpriteId');

  /// The companion sprite: the chosen one while it stays
  /// earned, otherwise the strongest earned sprite.
  SpriteDef? get companionSprite {
    final ranked = rankedSprites;
    if (ranked.isEmpty) return null;
    final chosenId = companionSpriteId;
    for (final sprite in ranked) {
      if (sprite.id == chosenId) return sprite;
    }
    return ranked.first;
  }

  Future<void> setCompanionSprite(String spriteId) async {
    await prefs.setString('companionSpriteId', spriteId);
    await _stampSaved();
    notifyListeners();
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

  /// The topic of the correct answer that opened the waiting
  /// battle. Saves from before earning topics existed fall
  /// back to the last practised topic while a battle waits.
  BattleEarningInfo? get battleEarningInfo {
    final stored = BattleEarningInfo.decode(prefs.getString('battleEarning'));
    if (stored != null) return stored;
    if (battleAvailable) {
      return BattleEarningInfo.decode(prefs.getString('battleLastTopic'));
    }
    return null;
  }

  /// The earning topic name, or null when no battle topic is
  /// known yet.
  String? get battleEarningTopic => battleEarningInfo?.topic;

  /// The last topic practised outside battles, if recorded.
  BattleEarningInfo? get battleLastTopicInfo =>
      BattleEarningInfo.decode(prefs.getString('battleLastTopic'));

  BossDef? _bossCache;
  String _bossCacheKey = '';

  /// The boss waiting next, pegged to the earned collection.
  BossDef get nextBoss {
    final key = '$battleWins|${unlockedSpriteIds.join(',')}';
    if (_bossCache == null || _bossCacheKey != key) {
      _bossCacheKey = key;
      _bossCache = bossForWins(
        battleWins,
        peg: BossPeg.fromSprites(rankedSprites),
      );
    }
    return _bossCache!;
  }

  /// The sprite a battle defaults to: the companion leads,
  /// then the last chosen one, then the strongest earned.
  SpriteDef? get defaultBattleSprite {
    final companion = companionSprite;
    if (companion != null) return companion;
    final ranked = rankedSprites;
    if (ranked.isEmpty) return null;
    final chosenId = battleChosenSpriteId;
    for (final sprite in ranked) {
      if (sprite.id == chosenId) return sprite;
    }
    return ranked.first;
  }

  Future<void> setBattleChosenSprite(String spriteId) async {
    await prefs.setString('battleChosenSprite', spriteId);
    await _stampSaved();
    notifyListeners();
  }

  /// Record a boss victory: one more win, 5 progress credit
  /// toward the total correct milestones, and the battle
  /// counter resets to the normal 10. The earning topic
  /// clears so the next battle earns a fresh one. Returns
  /// sprites the credit and the win earned.
  Future<List<SpriteDef>> recordBattleWin() async {
    seedSpritesIfNeeded();
    await prefs.setInt('battleWins', battleWins + 1);
    await prefs.setInt('battleCredit', battleCredit + 5);
    await prefs.setInt('battleCorrectSince', 0);
    await prefs.setInt('battleThreshold', 10);
    await prefs.remove('battleEarning');
    await clearBattleSnapshot();
    final granted = _grantEarned(retro: false);
    await _stampSaved();
    notifyListeners();
    return granted;
  }

  /// Record a boss defeat. Nothing is taken away: sprites,
  /// streaks, and progress all stay. A retry unlocks after 5
  /// more correct answers, against the same earning topic.
  Future<void> recordBattleLoss() async {
    seedSpritesIfNeeded();
    await prefs.setInt('battleCorrectSince', 0);
    await prefs.setInt('battleThreshold', 5);
    await clearBattleSnapshot();
    await _stampSaved();
    notifyListeners();
  }

  // Run and battle snapshots for resume.

  Future<void> saveRunSnapshot(RunSnapshot snapshot) async {
    await prefs.setString('runSnapshot', jsonEncode(snapshot.toJson()));
    await _stampSaved();
  }

  /// The saved run, or null. Corrupt or stale snapshots
  /// clear themselves and start fresh.
  RunSnapshot? get runSnapshot {
    final raw = prefs.getString('runSnapshot');
    if (raw == null) return null;
    try {
      final snapshot = RunSnapshot.fromJson(jsonDecode(raw));
      if (snapshot == null) {
        unawaited(prefs.remove('runSnapshot'));
        return null;
      }
      final known = allExercises.map((e) => e.id).toSet();
      if (!snapshot.exerciseIds.every(known.contains)) {
        unawaited(prefs.remove('runSnapshot'));
        return null;
      }
      return snapshot;
    } catch (_) {
      unawaited(prefs.remove('runSnapshot'));
      return null;
    }
  }

  Future<void> clearRunSnapshot() async {
    await prefs.remove('runSnapshot');
    await _stampSaved();
  }

  Future<void> saveBattleSnapshot(BattleSnapshot snapshot) async {
    await prefs.setString('battleSnapshot', jsonEncode(snapshot.toJson()));
    await _stampSaved();
  }

  /// The saved battle, or null. Corrupt or stale snapshots
  /// clear themselves.
  BattleSnapshot? get battleSnapshot {
    final raw = prefs.getString('battleSnapshot');
    if (raw == null) return null;
    try {
      final snapshot = BattleSnapshot.fromJson(jsonDecode(raw));
      if (snapshot == null) {
        unawaited(prefs.remove('battleSnapshot'));
        return null;
      }
      final catalogIds = spriteCatalog.map((s) => s.id).toSet();
      final earned = unlockedSpriteIds.toSet();
      final valid = snapshot.partyIds.every(
        (id) => catalogIds.contains(id) && earned.contains(id),
      );
      if (!valid ||
          snapshot.activeIndex < 0 ||
          snapshot.activeIndex >= snapshot.partyIds.length ||
          snapshot.wins != battleWins) {
        unawaited(prefs.remove('battleSnapshot'));
        return null;
      }
      return snapshot;
    } catch (_) {
      unawaited(prefs.remove('battleSnapshot'));
      return null;
    }
  }

  Future<void> clearBattleSnapshot() async {
    await prefs.remove('battleSnapshot');
    await _stampSaved();
  }

  /// Take one sprite out of the celebration queue.
  Future<void> markCelebrated(String spriteId) async {
    final pending = _list('spritePending').toList()..remove(spriteId);
    await prefs.setStringList('spritePending', pending);
    await _stampSaved();
    notifyListeners();
  }

  /// The retroactive summary has been shown.
  Future<void> clearRetroSummary() async {
    await prefs.setInt('spriteRetroPending', 0);
    await _stampSaved();
    notifyListeners();
  }

  /// Keys restart keeps: the profile and the grade picker
  /// choice. Everything else is progress and clears.
  static const Set<String> preservedKeys = {'hasProfile', 'name', 'grade'};

  /// Restart progress from scratch, keeping the grade and
  /// the profile name. Sprites, points, boss progress, topic
  /// progress, streaks, the companion, and saved runs and
  /// battles all clear. The first correct answer after a
  /// restart earns the first sprite again right away.
  Future<void> resetProgress() async {
    final keys = prefs.getKeys().toList();
    for (final key in keys) {
      if (!preservedKeys.contains(key)) {
        await prefs.remove(key);
      }
    }
    _bossCache = null;
    _bossCacheKey = '';
    await prefs.setBool('spritesSeeded', true);
    await _stampSaved();
    notifyListeners();
  }

  Future<void> resetAll() async {
    await prefs.clear();
    _bossCache = null;
    _bossCacheKey = '';
    notifyListeners();
  }
}
