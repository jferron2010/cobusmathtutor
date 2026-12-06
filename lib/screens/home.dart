// Home, first run setup, and settings screens in the dark
// arcade theme. The companion sprite sits front and centre
// with the point bank and clean streak meters, the boss
// battle status glows when ready, saved runs and battles
// offer to continue, and strands open as game world cards
// with mastery rings. Settings holds the grade picker, the
// last saved line, and the guarded restart.
// All user facing text avoids dashes, per the family rule.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../sprites/catalog.dart';
import '../sprites/sprite_view.dart';
import '../theme/game_theme.dart';
import 'battle.dart';
import 'companion.dart';
import 'practice.dart';
import 'search.dart';
import 'sprites.dart';

const String homeCompanionHint = 'Tap to choose your companion.';
const String homeBossReadyText = 'A boss battle is ready!';
const String homeContinueRunTitle = 'Continue your run';
const String homeContinueBattleTitle = 'Continue your battle';
const String homeSavedText = 'Progress saved';
const String settingsTitle = 'Settings';
const String settingsGradeLabel = 'Your grade';
const String settingsSaveLabel = 'Save';
const String restartLabel = 'Restart progress';
const String restartTitle = 'Restart all progress?';
const String restartBody =
    'This clears every sprite, skill point, boss win, topic progress, and streak. Your grade stays. This cannot be undone.';
const String restartTypeLabel = 'Type RESET to confirm';
const String restartConfirmLabel = 'Restart progress';
const String restartCancelLabel = 'Cancel';

String homeBossProgressText(int needed) => needed == 1
    ? 'Answer 1 more question correctly to open the next boss battle.'
    : 'Answer $needed more questions correctly to open the next boss battle.';

String savedTimeText(DateTime saved, DateTime now) {
  final sameDay =
      saved.year == now.year &&
      saved.month == now.month &&
      saved.day == now.day;
  String two(int v) => v.toString().padLeft(2, '0');
  final time = '${two(saved.hour)}:${two(saved.minute)}';
  if (sameDay) return '$homeSavedText at $time today';
  return '$homeSavedText on ${saved.year} ${two(saved.month)} ${two(saved.day)} at $time';
}

/// Every user facing string here, for the no dash test.
List<String> allHomeStrings() {
  return [
    homeCompanionHint,
    homeBossReadyText,
    homeContinueRunTitle,
    homeContinueBattleTitle,
    homeSavedText,
    settingsTitle,
    settingsGradeLabel,
    settingsSaveLabel,
    restartLabel,
    restartTitle,
    restartBody,
    restartTypeLabel,
    restartConfirmLabel,
    restartCancelLabel,
    homeBossProgressText(1),
    homeBossProgressText(6),
    savedTimeText(DateTime(2026, 12, 5, 9, 30), DateTime(2026, 12, 5, 12)),
    savedTimeText(DateTime(2026, 12, 1, 9, 30), DateTime(2026, 12, 5, 12)),
  ];
}

class HomeScreen extends StatefulWidget {
  final ProgressService progress;

  const HomeScreen({super.key, required this.progress});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _celebrating = false;

  ProgressService get progress => widget.progress;

  @override
  void initState() {
    super.initState();
    progress.seedSpritesIfNeeded();
    progress.addListener(_onProgressChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeCelebrate();
    });
  }

  @override
  void dispose() {
    progress.removeListener(_onProgressChanged);
    super.dispose();
  }

  void _onProgressChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeCelebrate();
    });
  }

  /// Show the retroactive summary first, then any pending
  /// unlock celebrations, but only while home is the screen
  /// on top. Practice screens celebrate their own unlocks.
  Future<void> _maybeCelebrate() async {
    if (_celebrating || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (progress.retroSummaryPending <= 0 &&
        progress.pendingCelebrations.isEmpty) {
      return;
    }
    _celebrating = true;
    try {
      final retroCount = progress.retroSummaryPending;
      if (retroCount > 0) {
        await progress.clearRetroSummary();
        if (!mounted) return;
        final seeCollection = await showRetroSummaryDialog(context, retroCount);
        if (!mounted) return;
        if (seeCollection) {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CollectionScreen(progress: progress),
            ),
          );
          if (!mounted) return;
        }
      }
      await drainSpriteCelebrations(context, progress);
    } finally {
      _celebrating = false;
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _continueRun(BuildContext context, RunSnapshot snapshot) {
    final profile = progress.profile.copyWith(grade: snapshot.grade);
    if (snapshot.kind == ExerciseKind.wordProblem) {
      _open(
        context,
        WordProblemScreen(
          profile: profile,
          progress: progress,
          resume: snapshot,
        ),
      );
    } else {
      _open(
        context,
        DrillScreen(
          profile: profile,
          progress: progress,
          strand: snapshot.strand,
          topic: snapshot.topic,
          resume: snapshot,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Math Tutor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: settingsTitle,
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(progress: progress),
                ),
              );
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: AnimatedBackground(
        child: ListenableBuilder(
          listenable: progress,
          builder: (context, _) {
            final profileNow = progress.profile;
            final runSnapshot = progress.runSnapshot;
            final battleSnapshot = progress.battleSnapshot;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Hi, ${profileNow.name}!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  profileNow.grade.label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                _CompanionHero(progress: progress),
                const SizedBox(height: 12),
                _MetersCard(progress: progress),
                const SizedBox(height: 12),
                if (battleSnapshot != null) ...[
                  _ContinueBattleCard(
                    progress: progress,
                    snapshot: battleSnapshot,
                    onTap: () => _open(
                      context,
                      BattleScreen(progress: progress, resume: battleSnapshot),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (runSnapshot != null) ...[
                  GameCard(
                    accent: GamePalette.neonGreen,
                    onTap: () => _continueRun(context, runSnapshot),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.play_circle_fill,
                          size: 36,
                          color: GamePalette.neonGreen,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                homeContinueRunTitle,
                                style: TextStyle(
                                  color: GamePalette.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                continueRunText(
                                  runSnapshot.displayTopic,
                                  runSnapshot.index,
                                ),
                                style: const TextStyle(
                                  color: GamePalette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: GamePalette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                _BossCard(
                  progress: progress,
                  onFight: () =>
                      _open(context, BattleScreen(progress: progress)),
                ),
                const SizedBox(height: 12),
                _SpritesTile(progress: progress),
                const SizedBox(height: 16),
                _SkillTile(
                  icon: Icons.search,
                  title: 'Search topics',
                  subtitle: 'Find any topic in grades 5 to 7.',
                  onTap: () => _open(
                    context,
                    SearchScreen(profile: profileNow, progress: progress),
                  ),
                ),
                const SizedBox(height: 12),
                for (final strand in Strand.values)
                  _StrandCard(
                    progress: progress,
                    profile: profileNow,
                    strand: strand,
                    onTap: () => _open(
                      context,
                      TopicScreen(
                        profile: profileNow,
                        progress: progress,
                        strand: strand,
                      ),
                    ),
                  ),
                _WordProblemsCard(
                  progress: progress,
                  profile: profileNow,
                  onTap: () => _open(
                    context,
                    WordProblemScreen(profile: profileNow, progress: progress),
                  ),
                ),
                const SizedBox(height: 16),
                _ProgressCard(progress: progress),
                const SizedBox(height: 16),
                Text(
                  kIsWeb
                      ? 'Everything works without internet after the first visit. Your points stay in this browser.'
                      : 'Everything works without internet. Your points stay on this device.',
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompanionHero extends StatelessWidget {
  final ProgressService progress;

  const _CompanionHero({required this.progress});

  @override
  Widget build(BuildContext context) {
    final companion = progress.companionSprite;
    if (companion == null) {
      return GameCard(
        child: Row(
          children: [
            const Icon(
              Icons.auto_awesome,
              size: 44,
              color: GamePalette.neonCyan,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                noCompanionText,
                style: TextStyle(color: GamePalette.textPrimary, fontSize: 16),
              ),
            ),
          ],
        ),
      );
    }
    return GameCard(
      rarity: companion.rarity,
      onTap: () => showCompanionPicker(context, progress),
      child: Row(
        children: [
          SpriteView(sprite: companion, size: 110, animated: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  companionTitle,
                  style: TextStyle(
                    color: GamePalette.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  companion.name,
                  style: const TextStyle(
                    color: GamePalette.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${companion.rarity.label} • ${companionSkillLine(companion)}',
                  style: TextStyle(
                    color: companion.rarity.color,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  homeCompanionHint,
                  style: TextStyle(
                    color: GamePalette.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.swap_horiz, color: GamePalette.textSecondary),
        ],
      ),
    );
  }
}

class _MetersCard extends StatelessWidget {
  final ProgressService progress;

  const _MetersCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    return GameCard(
      child: Wrap(
        spacing: 20,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PointsPips(points: progress.skillPoints),
              const SizedBox(width: 8),
              Text(
                pointsText(progress.skillPoints),
                style: const TextStyle(
                  color: GamePalette.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          StreakMeter(streak: progress.cleanStreak),
        ],
      ),
    );
  }
}

class _ContinueBattleCard extends StatelessWidget {
  final ProgressService progress;
  final BattleSnapshot snapshot;
  final VoidCallback onTap;

  const _ContinueBattleCard({
    required this.progress,
    required this.snapshot,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final boss = progress.nextBoss;
    return GameCard(
      accent: GamePalette.neonPink,
      onTap: onTap,
      child: Row(
        children: [
          Transform.scale(
            scaleX: -1,
            child: SpriteView(sprite: boss.sprite, size: 56),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  homeContinueBattleTitle,
                  style: TextStyle(
                    color: GamePalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  battleContinueText(boss),
                  style: const TextStyle(color: GamePalette.textSecondary),
                ),
                Text(
                  'Boss HP ${snapshot.bossHp} • Round ${snapshot.rounds + 1}',
                  style: const TextStyle(color: GamePalette.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: GamePalette.textSecondary),
        ],
      ),
    );
  }
}

class _BossCard extends StatelessWidget {
  final ProgressService progress;
  final VoidCallback onFight;

  const _BossCard({required this.progress, required this.onFight});

  @override
  Widget build(BuildContext context) {
    final boss = progress.nextBoss;
    final available = progress.battleAvailable;
    return GameCard(
      accent: available ? GamePalette.neonPink : GamePalette.panelBorder,
      child: Row(
        children: [
          Transform.scale(
            scaleX: -1,
            child: SpriteView(sprite: boss.sprite, size: 64),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  battleCardTitle,
                  style: TextStyle(
                    color: GamePalette.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                if (progress.unlockedCount == 0)
                  const Text(
                    battleCardNoSprites,
                    style: TextStyle(color: GamePalette.textSecondary),
                  )
                else if (available) ...[
                  const Text(
                    homeBossReadyText,
                    style: TextStyle(
                      color: GamePalette.neonPink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    battleCardReady(boss, topic: progress.battleEarningTopic),
                    style: const TextStyle(color: GamePalette.textSecondary),
                  ),
                ] else ...[
                  Text(
                    homeBossProgressText(progress.battleCorrectNeeded),
                    style: const TextStyle(color: GamePalette.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  MeterBar(
                    fraction:
                        progress.battleCorrectSince / progress.battleThreshold,
                    color: GamePalette.neonPink,
                    height: 10,
                  ),
                ],
              ],
            ),
          ),
          if (available)
            GlowButton(
              onPressed: onFight,
              color: GamePalette.neonPink,
              child: const Text(battleCardButton),
            ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final ProgressService progress;

  const _ProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    var totalCorrect = 0;
    var totalAttempts = 0;
    for (final s in Strand.values) {
      totalCorrect += progress.correctFor(s.key);
      totalAttempts += progress.totalFor(s.key);
    }
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department, color: Colors.orange),
              const SizedBox(width: 8),
              Text(
                'Streak: ${progress.streakDays} day${progress.streakDays == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              Text(
                '$totalCorrect correct out of $totalAttempts',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final strand in Strand.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(width: 110, child: Text(strand.label)),
                  Expanded(
                    child: MeterBar(
                      fraction: progress.totalFor(strand.key) == 0
                          ? 0
                          : progress.correctFor(strand.key) /
                                progress.totalFor(strand.key),
                      color: GamePalette.neonCyan,
                      height: 10,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${progress.correctFor(strand.key)}/${progress.totalFor(strand.key)}',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SpritesTile extends StatelessWidget {
  final ProgressService progress;

  const _SpritesTile({required this.progress});

  @override
  Widget build(BuildContext context) {
    final recent = progress.mostRecentUnlock;
    return GameCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CollectionScreen(progress: progress)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: spriteBackdrop,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(4),
            child: recent == null
                ? const Icon(Icons.auto_awesome, color: Color(0xFF3DF2FF))
                : SpriteView(sprite: recent, size: 48, animated: true),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sprites: ${progress.unlockedCount} of ${spriteCatalog.length}',
                  style: const TextStyle(
                    color: GamePalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  progress.battleAvailable
                      ? battleHomeReady
                      : recent == null
                      ? 'Answer questions to earn sprites.'
                      : 'Latest: ${recent.name}. Tap to see your collection.',
                  style: const TextStyle(color: GamePalette.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: GamePalette.textSecondary),
        ],
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SkillTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GameCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 32, color: GamePalette.neonCyan),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: GamePalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: GamePalette.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: GamePalette.textSecondary),
        ],
      ),
    );
  }
}

class _StrandCard extends StatelessWidget {
  final ProgressService progress;
  final Profile profile;
  final Strand strand;
  final VoidCallback onTap;

  const _StrandCard({
    required this.progress,
    required this.profile,
    required this.strand,
    required this.onTap,
  });

  IconData get _icon {
    switch (strand) {
      case Strand.number:
        return Icons.calculate;
      case Strand.algebra:
        return Icons.functions;
      case Strand.data:
        return Icons.bar_chart;
      case Strand.spatial:
        return Icons.category;
      case Strand.financial:
        return Icons.attach_money;
    }
  }

  String get _subtitle {
    switch (strand) {
      case Strand.number:
        return 'Whole numbers, fractions, decimals, and percents.';
      case Strand.algebra:
        return 'Patterns and equations.';
      case Strand.data:
        return 'Graphs, averages, and probability.';
      case Strand.spatial:
        return 'Angles, area, and volume.';
      case Strand.financial:
        return 'Money, saving, and interest.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mastery = progress.strandMastery(profile.grade, strand);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GameCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(_icon, size: 34, color: GamePalette.neonCyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strand.label,
                    style: const TextStyle(
                      color: GamePalette.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _subtitle,
                    style: const TextStyle(color: GamePalette.textSecondary),
                  ),
                ],
              ),
            ),
            ProgressRing(
              fraction: mastery.total == 0
                  ? 0
                  : mastery.mastered / mastery.total,
              color: GamePalette.neonGreen,
              label: '${mastery.mastered}/${mastery.total}',
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: GamePalette.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _WordProblemsCard extends StatelessWidget {
  final ProgressService progress;
  final Profile profile;
  final VoidCallback onTap;

  const _WordProblemsCard({
    required this.progress,
    required this.profile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final wordProgress = progress.wordProblemProgress(profile.grade);
    return GameCard(
      onTap: onTap,
      child: Row(
        children: [
          const Icon(Icons.lightbulb, size: 34, color: GamePalette.neonCyan),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Word Problems',
                  style: TextStyle(
                    color: GamePalette.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Short stories. Type your answer and see the working.',
                  style: TextStyle(color: GamePalette.textSecondary),
                ),
              ],
            ),
          ),
          ProgressRing(
            fraction: wordProgress.total == 0
                ? 0
                : wordProgress.solved / wordProgress.total,
            color: GamePalette.gold,
            label: '${wordProgress.solved}/${wordProgress.total}',
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: GamePalette.textSecondary),
        ],
      ),
    );
  }
}

class SetupScreen extends StatefulWidget {
  final ProgressService progress;
  final VoidCallback onDone;

  const SetupScreen({super.key, required this.progress, required this.onDone});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nameController = TextEditingController(text: 'Cobus');
  GradeLevel _grade = GradeLevel.five;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome!')),
      body: AnimatedBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Tell me who you are to get started. Everything stays on this device.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your first name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your grade',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<GradeLevel>(
              segments: const [
                ButtonSegment(value: GradeLevel.five, label: Text('Grade 5')),
                ButtonSegment(value: GradeLevel.six, label: Text('Grade 6')),
                ButtonSegment(value: GradeLevel.seven, label: Text('Grade 7')),
              ],
              selected: {_grade},
              onSelectionChanged: (selected) {
                setState(() => _grade = selected.first);
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'Start at Grade 5 and move up when you are ready. The exercises change with your grade.',
            ),
            const SizedBox(height: 32),
            GlowButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                await widget.progress.saveProfile(
                  Profile(name: name.isEmpty ? 'Cobus' : name, grade: _grade),
                );
                widget.onDone();
              },
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final ProgressService progress;

  const SettingsScreen({super.key, required this.progress});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  late GradeLevel _grade;

  @override
  void initState() {
    super.initState();
    final profile = widget.progress.profile;
    _nameController = TextEditingController(text: profile.name);
    _grade = profile.grade;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _confirmRestart() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _RestartDialog(),
    );
    if (confirmed != true || !mounted) return;
    await widget.progress.resetProgress();
    if (!mounted) return;
    setState(() {
      _grade = widget.progress.profile.grade;
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.progress.lastSavedAt;
    return Scaffold(
      appBar: AppBar(title: const Text(settingsTitle)),
      body: AnimatedBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your first name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              settingsGradeLabel,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<GradeLevel>(
              segments: const [
                ButtonSegment(value: GradeLevel.five, label: Text('Grade 5')),
                ButtonSegment(value: GradeLevel.six, label: Text('Grade 6')),
                ButtonSegment(value: GradeLevel.seven, label: Text('Grade 7')),
              ],
              selected: {_grade},
              onSelectionChanged: (selected) {
                setState(() => _grade = selected.first);
              },
            ),
            const SizedBox(height: 16),
            GameCard(
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: GamePalette.neonGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      saved == null
                          ? homeSavedText
                          : savedTimeText(saved, DateTime.now()),
                      style: const TextStyle(
                        color: GamePalette.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GlowButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                await widget.progress.saveProfile(
                  Profile(name: name.isEmpty ? 'Cobus' : name, grade: _grade),
                );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text(settingsSaveLabel),
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: _confirmRestart,
              style: OutlinedButton.styleFrom(
                foregroundColor: GamePalette.danger,
                side: const BorderSide(color: GamePalette.danger, width: 1.5),
              ),
              child: const Text(restartLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Restart guard: the confirm button stays disabled until
/// RESET is typed exactly. Cancel always works.
class _RestartDialog extends StatefulWidget {
  const _RestartDialog();

  @override
  State<_RestartDialog> createState() => _RestartDialogState();
}

class _RestartDialogState extends State<_RestartDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller.text.trim() == 'RESET';
    return AlertDialog(
      title: const Text(restartTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(restartBody),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: restartTypeLabel,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(restartCancelLabel),
        ),
        FilledButton(
          onPressed: ready ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: GamePalette.danger,
            foregroundColor: Colors.white,
          ),
          child: const Text(restartConfirmLabel),
        ),
      ],
    );
  }
}
