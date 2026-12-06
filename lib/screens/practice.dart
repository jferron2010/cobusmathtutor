// Practice screens: drills and word problems in runs of
// 10 questions. Computation topics take a typed answer with
// one retry; fractions topics and conceptual topics keep
// multiple choice. Either way the worked solution shows once
// the question resolves, because seeing the working is how
// the maths sticks. The companion sprite rides along: its
// skill button spends skill points, and swapping companions
// is allowed between questions, never mid question. Runs
// auto save at every question boundary so an unfinished run
// can continue from the home screen.
// All user facing text avoids dashes, per the family rule.

import 'package:flutter/material.dart';

import '../answer_check.dart';
import '../content/all.dart';
import '../content/lessons.dart';
import '../models.dart';
import '../practice_run.dart';
import '../services.dart';
import '../sprite_skills.dart';
import '../sprites/sprite_view.dart';
import '../theme/game_theme.dart';
import 'answer_panel.dart';
import 'battle.dart';
import 'companion.dart';
import 'lesson.dart';
import 'scratchpad.dart';
import 'sprites.dart';
import 'walkthrough.dart';

const String runCompleteTitle = 'Run complete';
const String practiseAgainLabel = 'Practise again';
const String backToTopicsLabel = 'Back to topics';
const String nextTopicLabel = 'Next topic';
const String seeScoreLabel = 'See my score';
const String nextQuestionLabel = 'Next question';
const String nextProblemLabel = 'Next problem';
const String fightLabel = 'Fight';
const String endRunLabel = 'End run';
const String endRunTitle = 'End this run?';
const String endRunBody =
    'Your answers so far stay saved. The run will not be waiting to continue.';
const String cancelLabel = 'Cancel';
const String correctCheer = 'Great work!';
const String wrongCheer =
    'You have got this. Check the working and keep going.';
const String allTopicsTitle = 'All topics';
const String allTopicsSubtitle = 'Runs of 10 mixed questions';
const String topicRunSubtitle = 'Runs of 10 questions';
const String noQuestionsText = 'No questions here yet.';

String runScoreText(int correct) => 'You got $correct of 10';

String questionHeaderText(int index, String topic) =>
    'Question ${index + 1} of 10 • $topic';

String problemHeaderText(int index, String topic) =>
    'Problem ${index + 1} of 10 • $topic';

String continueRunText(String topic, int index) =>
    'Continue: $topic. Question ${index + 1} of 10.';

/// Every user facing string here, for the no dash test.
List<String> allPracticeStrings() {
  return [
    runCompleteTitle,
    practiseAgainLabel,
    backToTopicsLabel,
    nextTopicLabel,
    seeScoreLabel,
    nextQuestionLabel,
    nextProblemLabel,
    fightLabel,
    endRunLabel,
    endRunTitle,
    endRunBody,
    cancelLabel,
    correctCheer,
    wrongCheer,
    allTopicsTitle,
    allTopicsSubtitle,
    topicRunSubtitle,
    noQuestionsText,
    runScoreText(7),
    questionHeaderText(2, 'Adding fractions'),
    problemHeaderText(0, 'Money in a story'),
    continueRunText('Adding fractions', 3),
  ];
}

/// Shared run behaviour for drill and word problem screens:
/// companion skills, reactions, snapshots, and the summary.
mixin _RunBehaviour<T extends StatefulWidget> on State<T> {
  ProgressService get progress;
  List<MathExercise> get runItems;
  int get runIndex;
  bool get currentResolved;
  SkillState get skillState;

  SpriteAnimState companionAnim = SpriteAnimState.idle;
  int companionToken = 0;
  String? companionNote;
  bool questionShake = false;

  /// A real attempt happened on this question (or a skill
  /// was used), so companion swapping locks until the
  /// question resolves.
  bool attemptedThisQuestion = false;

  bool get swapAllowed => currentResolved || !attemptedThisQuestion;

  MathExercise get currentItem => runItems[runIndex];

  bool get skillButtonEnabled {
    final companion = progress.companionSprite;
    if (companion == null || currentResolved) return false;
    if (!companion.skillKind.usableInPractice) return false;
    return progress.skillPoints >= companion.skillKind.cost;
  }

  String? get skillNote {
    final companion = progress.companionSprite;
    if (companion == null) return null;
    if (!companion.skillKind.usableInPractice) {
      return skillBattleOnlyNote(companion.skillKind);
    }
    if (skillState.extraCharges > 0) return skillArmedText;
    if (progress.skillPoints < companion.skillKind.cost) {
      return skillNotEnoughText;
    }
    return null;
  }

  Future<void> activateSkill() async {
    final companion = progress.companionSprite;
    if (companion == null || currentResolved) return;
    final kind = companion.skillKind;
    if (!kind.usableInPractice) return;
    final spent = await progress.spendSkillPoints(kind.cost);
    if (!spent || !mounted) return;
    attemptedThisQuestion = true;
    switch (kind) {
      case SkillKind.extraAttempt:
        setState(() {
          skillState.extraCharges += extraAttemptStrength(companion);
          skillState.assisted = true;
        });
      case SkillKind.hint:
        final item = currentItem;
        setState(() {
          skillState.assisted = true;
          if (answerModeFor(item) == AnswerMode.multipleChoice) {
            skillState.hiddenOptions = {
              ...skillState.hiddenOptions,
              ...hintOptionsToHide(
                item,
                count: hintStrength(companion),
                alreadyHidden: skillState.hiddenOptions,
              ),
            };
          } else {
            skillState.hintSteps = hintStepsFor(
              item,
              count: hintStrength(companion),
            );
          }
        });
      case SkillKind.walkthrough:
        setState(() => skillState.assisted = true);
        await showWalkthroughDialog(context, currentItem);
        if (!mounted) return;
        if (skillIsEnhanced(companion)) {
          setState(() => skillState.extraCharges += 1);
        }
      case SkillKind.shield:
      case SkillKind.mend:
        break;
    }
  }

  void reactToOutcome(QuestionOutcome outcome) {
    setState(() {
      if (outcome.correct) {
        companionAnim = SpriteAnimState.victory;
        companionNote = correctCheer;
        questionShake = false;
      } else {
        companionAnim = SpriteAnimState.idle;
        companionNote = wrongCheer;
        questionShake = true;
      }
      companionToken++;
    });
  }

  void resetReaction() {
    companionAnim = SpriteAnimState.idle;
    companionNote = null;
    questionShake = false;
    attemptedThisQuestion = false;
  }
}

class DrillScreen extends StatefulWidget {
  final Profile profile;
  final ProgressService progress;
  final Strand strand;

  /// When set, drill only this topic. When null, drill the
  /// whole strand mixed.
  final String? topic;

  /// A saved run to resume at its next question.
  final RunSnapshot? resume;

  const DrillScreen({
    super.key,
    required this.profile,
    required this.progress,
    required this.strand,
    this.topic,
    this.resume,
  });

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> with _RunBehaviour {
  late final List<MathExercise> _pool;
  late List<MathExercise> _run;
  int _index = 0;
  List<bool> _results = [];
  bool _resolved = false;
  bool _showSummary = false;
  int _runSerial = 0;
  final SkillState _skill = SkillState();

  @override
  ProgressService get progress => widget.progress;

  @override
  List<MathExercise> get runItems => _run;

  @override
  int get runIndex => _index;

  @override
  bool get currentResolved => _resolved;

  @override
  SkillState get skillState => _skill;

  int get _correctCount => _results.where((r) => r).length;

  @override
  void initState() {
    super.initState();
    _pool = exercisesFor(widget.profile.grade, widget.strand)
        .where((e) => e.isDrill)
        .where((e) => widget.topic == null || e.topic == widget.topic)
        .toList();
    final resume = widget.resume;
    if (resume != null && resume.kind == ExerciseKind.drill) {
      final byId = {for (final e in allExercises) e.id: e};
      _run = [for (final id in resume.exerciseIds) byId[id]!];
      _index = resume.index.clamp(0, _run.length - 1);
      _results = List.of(resume.results);
      if (resume.index >= _run.length) _showSummary = true;
    } else {
      _run = buildRun(_pool);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showSummary) {
        progress.clearRunSnapshot();
      } else {
        _saveSnapshot();
      }
    });
  }

  Future<void> _saveSnapshot() async {
    if (_run.isEmpty) return;
    await progress.saveRunSnapshot(
      RunSnapshot(
        grade: widget.profile.grade,
        strand: widget.strand,
        kind: ExerciseKind.drill,
        topic: widget.topic,
        exerciseIds: [for (final e in _run) e.id],
        index: _showSummary ? _run.length : _index,
        results: _results,
      ),
    );
  }

  Future<void> _record(QuestionOutcome outcome) async {
    setState(() {
      _resolved = true;
      _results = [..._results, outcome.correct];
    });
    reactToOutcome(outcome);
    await progress.recordOutcome(
      exercise: currentItem,
      correct: outcome.correct,
      comeback: outcome.comeback,
      skillAssisted: outcome.skillAssisted,
    );
    await _saveSnapshot();
  }

  Future<void> _next() async {
    if (_index >= _run.length - 1) {
      setState(() => _showSummary = true);
      await progress.clearRunSnapshot();
      if (!mounted) return;
      await drainSpriteCelebrations(context, progress);
      return;
    }
    setState(() {
      _index++;
      _resolved = false;
      _skill.resetQuestion();
      resetReaction();
    });
    await _saveSnapshot();
  }

  void _practiseAgain() {
    setState(() {
      _run = buildRun(_pool);
      _index = 0;
      _results = [];
      _resolved = false;
      _showSummary = false;
      _runSerial++;
      _skill.resetQuestion();
      resetReaction();
    });
    _saveSnapshot();
  }

  Future<void> _endRun() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(endRunTitle),
        content: const Text(endRunBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(endRunLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await progress.clearRunSnapshot();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _swapCompanion() async {
    await showCompanionPicker(context, progress);
    if (mounted) setState(() {});
  }

  Future<void> _fight() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => BattleScreen(progress: progress)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic ?? widget.strand.label),
        actions: [
          if (!_showSummary)
            TextButton(onPressed: _endRun, child: const Text(endRunLabel)),
        ],
      ),
      body: AnimatedBackground(
        child: _run.isEmpty
            ? const Center(child: Text(noQuestionsText))
            : _showSummary
            ? _buildSummary(context)
            : _buildQuestion(context),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final item = currentItem;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CompanionBar(
          progress: progress,
          sprite: progress.companionSprite,
          skillEnabled: skillButtonEnabled,
          onSkill: activateSkill,
          swapEnabled: swapAllowed,
          onSwap: _swapCompanion,
          spriteAnimState: companionAnim,
          spriteAnimToken: companionToken,
          note: companionNote ?? skillNote,
        ),
        const SizedBox(height: 12),
        Text(
          questionHeaderText(_index, item.topic),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        RunProgressBar(answered: _results.length),
        const SizedBox(height: 16),
        _QuestionCard(
          question: item.question,
          shake: questionShake,
          correct: _resolved ? _results.last : null,
        ),
        const SizedBox(height: 16),
        Scratchpad(key: ValueKey('scratchpad-$_runSerial-$_index')),
        const SizedBox(height: 16),
        AnswerPanel(
          key: ValueKey('answer-$_runSerial-$_index'),
          exercise: item,
          nextLabel: _index >= _run.length - 1
              ? seeScoreLabel
              : nextQuestionLabel,
          showAnswerInFeedback: false,
          onResolved: _record,
          onNext: _next,
          hiddenOptions: _skill.hiddenOptions,
          skillHintSteps: _skill.hintSteps,
          skillAssisted: _skill.assisted,
          extraAttemptCharges: _skill.extraCharges,
          onExtraAttemptUsed: () => setState(() {}),
          onAttempt: () => setState(() => attemptedThisQuestion = true),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final name = widget.topic ?? widget.strand.label;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RunProgressBar(answered: _results.length),
        const SizedBox(height: 16),
        _RunSummaryCard(
          title: name,
          correct: _correctCount,
          onPractiseAgain: _practiseAgain,
          onBack: () => Navigator.of(context).pop(),
          progress: progress,
          onFight: progress.battleAvailable ? _fight : null,
        ),
      ],
    );
  }
}

/// The question panel: solid, readable, with a small shake
/// on a wrong answer and a green edge on a correct one.
class _QuestionCard extends StatefulWidget {
  final String question;
  final bool shake;
  final bool? correct;

  const _QuestionCard({
    required this.question,
    required this.shake,
    required this.correct,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void didUpdateWidget(_QuestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shake && !oldWidget.shake) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final offset = _shakeController.isAnimating
            ? Offset(6 * (1 - t) * (t < 0.5 ? 1 : -1), 0)
            : Offset.zero;
        return Transform.translate(offset: offset, child: child);
      },
      child: GameCard(
        accent: widget.correct == null
            ? GamePalette.neonCyan
            : widget.correct!
            ? GamePalette.neonGreen
            : GamePalette.danger,
        child: Text(
          widget.question,
          style: const TextStyle(
            color: GamePalette.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
      ),
    );
  }
}

/// End of run summary: score, topic, fresh run, back, and a
/// boss battle card when a battle is ready.
class _RunSummaryCard extends StatelessWidget {
  final String title;
  final int correct;
  final VoidCallback onPractiseAgain;
  final VoidCallback onBack;
  final ProgressService progress;
  final VoidCallback? onFight;
  final VoidCallback? onNextTopic;

  const _RunSummaryCard({
    required this.title,
    required this.correct,
    required this.onPractiseAgain,
    required this.onBack,
    required this.progress,
    required this.onFight,
    this.onNextTopic,
  });

  @override
  Widget build(BuildContext context) {
    final boss = progress.nextBoss;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameCard(
          accent: GamePalette.neonGreen,
          child: Column(
            children: [
              const Text(
                runCompleteTitle,
                style: TextStyle(
                  color: GamePalette.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: GamePalette.textSecondary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                runScoreText(correct),
                style: const TextStyle(
                  color: GamePalette.gold,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlowButton(
          onPressed: onPractiseAgain,
          child: const Text(practiseAgainLabel),
        ),
        if (onNextTopic != null) ...[
          const SizedBox(height: 10),
          GlowButton(
            onPressed: onNextTopic,
            color: GamePalette.neonViolet,
            child: const Text(nextTopicLabel),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton(onPressed: onBack, child: const Text(backToTopicsLabel)),
        if (onFight != null) ...[
          const SizedBox(height: 16),
          GameCard(
            accent: GamePalette.neonPink,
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
                      Text(
                        battleCardReady(
                          boss,
                          topic: progress.battleEarningTopic,
                        ),
                        style: const TextStyle(
                          color: GamePalette.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                GlowButton(
                  onPressed: onFight,
                  color: GamePalette.neonPink,
                  child: const Text(fightLabel),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Topic picker for one strand: tap a topic to learn it
/// first, or tap All topics for a mixed run of 10.
class TopicScreen extends StatelessWidget {
  final Profile profile;
  final ProgressService progress;
  final Strand strand;

  const TopicScreen({
    super.key,
    required this.profile,
    required this.progress,
    required this.strand,
  });

  @override
  Widget build(BuildContext context) {
    final topics = topicsFor(profile.grade, strand);
    return Scaffold(
      appBar: AppBar(title: Text(strand.label)),
      body: AnimatedBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GameCard(
              accent: GamePalette.neonCyan,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DrillScreen(
                    profile: profile,
                    progress: progress,
                    strand: strand,
                  ),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.play_arrow, size: 34, color: GamePalette.neonCyan),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          allTopicsTitle,
                          style: TextStyle(
                            color: GamePalette.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          allTopicsSubtitle,
                          style: TextStyle(
                            color: GamePalette.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: GamePalette.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final t in topics)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GameCard(
                  onTap: () => _openLesson(context, t.topic),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.list,
                        size: 30,
                        color: GamePalette.neonCyan,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.topic,
                              style: const TextStyle(
                                color: GamePalette.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Text(
                              topicRunSubtitle,
                              style: TextStyle(
                                color: GamePalette.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _openLesson(context, t.topic),
                        child: const Text('Learn'),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        color: GamePalette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openLesson(BuildContext context, String topic) {
    final lesson = lessonFor(profile.grade, topic);
    if (lesson == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          profile: profile,
          progress: progress,
          strand: strand,
          lesson: lesson,
        ),
      ),
    );
  }
}

class WordProblemScreen extends StatefulWidget {
  final Profile profile;
  final ProgressService progress;

  /// When set, start at this word problem topic. Search uses
  /// this to jump straight to a topic.
  final String? startTopic;

  /// A saved run to resume at its next problem.
  final RunSnapshot? resume;

  const WordProblemScreen({
    super.key,
    required this.profile,
    required this.progress,
    this.startTopic,
    this.resume,
  });

  @override
  State<WordProblemScreen> createState() => _WordProblemScreenState();
}

class _WordProblemScreenState extends State<WordProblemScreen>
    with _RunBehaviour {
  late final List<String> _topics;
  int _topicIndex = 0;
  late List<MathExercise> _run;
  int _index = 0;
  List<bool> _results = [];
  bool _resolved = false;
  bool _showSummary = false;
  int _runSerial = 0;
  final SkillState _skill = SkillState();

  @override
  ProgressService get progress => widget.progress;

  @override
  List<MathExercise> get runItems => _run;

  @override
  int get runIndex => _index;

  @override
  bool get currentResolved => _resolved;

  @override
  SkillState get skillState => _skill;

  int get _correctCount => _results.where((r) => r).length;

  String get _topic => _topics[_topicIndex];

  List<MathExercise> _topicPool(String topic) {
    return wordProblemsFor(widget.profile.grade)
        .where((e) => e.topic == topic)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    final problems = wordProblemsFor(widget.profile.grade);
    _topics = [];
    for (final e in problems) {
      if (!_topics.contains(e.topic)) _topics.add(e.topic);
    }
    final resume = widget.resume;
    if (resume != null && resume.kind == ExerciseKind.wordProblem) {
      final byId = {for (final e in allExercises) e.id: e};
      _run = [for (final id in resume.exerciseIds) byId[id]!];
      _topicIndex = _topics.indexOf(_run.first.topic);
      if (_topicIndex < 0) _topicIndex = 0;
      _index = resume.index.clamp(0, _run.length - 1);
      _results = List.of(resume.results);
      if (resume.index >= _run.length) _showSummary = true;
    } else {
      final start = widget.startTopic;
      if (start != null) {
        final at = _topics.indexOf(start);
        if (at >= 0) _topicIndex = at;
      }
      _run = buildRun(_topicPool(_topic));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showSummary) {
        progress.clearRunSnapshot();
      } else {
        _saveSnapshot();
      }
    });
  }

  Future<void> _saveSnapshot() async {
    if (_run.isEmpty) return;
    await progress.saveRunSnapshot(
      RunSnapshot(
        grade: widget.profile.grade,
        strand: currentItem.strand,
        kind: ExerciseKind.wordProblem,
        topic: _topic,
        exerciseIds: [for (final e in _run) e.id],
        index: _showSummary ? _run.length : _index,
        results: _results,
      ),
    );
  }

  Future<void> _record(QuestionOutcome outcome) async {
    setState(() {
      _resolved = true;
      _results = [..._results, outcome.correct];
    });
    reactToOutcome(outcome);
    await progress.recordOutcome(
      exercise: currentItem,
      correct: outcome.correct,
      comeback: outcome.comeback,
      skillAssisted: outcome.skillAssisted,
    );
    await _saveSnapshot();
  }

  Future<void> _next() async {
    if (_index >= _run.length - 1) {
      setState(() => _showSummary = true);
      await progress.clearRunSnapshot();
      if (!mounted) return;
      await drainSpriteCelebrations(context, progress);
      return;
    }
    setState(() {
      _index++;
      _resolved = false;
      _skill.resetQuestion();
      resetReaction();
    });
    await _saveSnapshot();
  }

  void _startRun(int topicIndex) {
    setState(() {
      _topicIndex = topicIndex;
      _run = buildRun(_topicPool(_topic));
      _index = 0;
      _results = [];
      _resolved = false;
      _showSummary = false;
      _runSerial++;
      _skill.resetQuestion();
      resetReaction();
    });
    _saveSnapshot();
  }

  Future<void> _endRun() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(endRunTitle),
        content: const Text(endRunBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(endRunLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await progress.clearRunSnapshot();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _swapCompanion() async {
    await showCompanionPicker(context, progress);
    if (mounted) setState(() {});
  }

  Future<void> _fight() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => BattleScreen(progress: progress)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Problems'),
        actions: [
          if (!_showSummary)
            TextButton(onPressed: _endRun, child: const Text(endRunLabel)),
        ],
      ),
      body: AnimatedBackground(
        child: _run.isEmpty
            ? const Center(child: Text(noQuestionsText))
            : _showSummary
            ? _buildSummary(context)
            : _buildQuestion(context),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final item = currentItem;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CompanionBar(
          progress: progress,
          sprite: progress.companionSprite,
          skillEnabled: skillButtonEnabled,
          onSkill: activateSkill,
          swapEnabled: swapAllowed,
          onSwap: _swapCompanion,
          spriteAnimState: companionAnim,
          spriteAnimToken: companionToken,
          note: companionNote ?? skillNote,
        ),
        const SizedBox(height: 12),
        Text(
          problemHeaderText(_index, item.topic),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        RunProgressBar(answered: _results.length),
        const SizedBox(height: 16),
        _QuestionCard(
          question: item.question,
          shake: questionShake,
          correct: _resolved ? _results.last : null,
        ),
        const SizedBox(height: 16),
        Scratchpad(key: ValueKey('scratchpad-$_runSerial-$_index')),
        const SizedBox(height: 16),
        AnswerPanel(
          key: ValueKey('answer-$_runSerial-$_index'),
          exercise: item,
          nextLabel: _index >= _run.length - 1
              ? seeScoreLabel
              : nextProblemLabel,
          showAnswerInFeedback: true,
          onResolved: _record,
          onNext: _next,
          hiddenOptions: _skill.hiddenOptions,
          skillHintSteps: _skill.hintSteps,
          skillAssisted: _skill.assisted,
          extraAttemptCharges: _skill.extraCharges,
          onExtraAttemptUsed: () => setState(() {}),
          onAttempt: () => setState(() => attemptedThisQuestion = true),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RunProgressBar(answered: _results.length),
        const SizedBox(height: 16),
        _RunSummaryCard(
          title: _topic,
          correct: _correctCount,
          onPractiseAgain: () => _startRun(_topicIndex),
          onBack: () => Navigator.of(context).pop(),
          progress: progress,
          onFight: progress.battleAvailable ? _fight : null,
          onNextTopic: () => _startRun((_topicIndex + 1) % _topics.length),
        ),
      ],
    );
  }
}
