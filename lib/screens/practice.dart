// Practice screens: drills and word problems.
// Computation topics take a typed answer with one retry;
// fractions topics and conceptual topics keep multiple
// choice. Either way the worked solution shows once the
// question resolves, because seeing the working is how the
// maths sticks.

import 'package:flutter/material.dart';

import '../content/all.dart';
import '../content/lessons.dart';
import '../models.dart';
import '../services.dart';
import 'answer_panel.dart';
import 'battle.dart';
import 'lesson.dart';
import 'scratchpad.dart';
import 'sprites.dart';

class DrillScreen extends StatefulWidget {
  final Profile profile;
  final ProgressService progress;
  final Strand strand;

  /// When set, drill only this topic. When null, drill the whole
  /// strand in order.
  final String? topic;

  const DrillScreen({
    super.key,
    required this.profile,
    required this.progress,
    required this.strand,
    this.topic,
  });

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  late final List<MathExercise> _items;
  int _index = 0;
  bool _battleOffered = false;

  @override
  void initState() {
    super.initState();
    _items = exercisesFor(widget.profile.grade, widget.strand)
        .where((e) => e.isDrill)
        .where((e) => widget.topic == null || e.topic == widget.topic)
        .toList();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) drainSpriteCelebrations(context, widget.progress);
    });
  }

  MathExercise get _current => _items[_index];

  Future<void> _record(QuestionOutcome outcome) async {
    await widget.progress.recordOutcome(
      exercise: _current,
      correct: outcome.correct,
      comeback: outcome.comeback,
    );
  }

  Future<void> _next() async {
    await drainSpriteCelebrations(context, widget.progress);
    if (!mounted) return;
    await _maybeOfferBattle();
    if (!mounted) return;
    setState(() {
      _index = (_index + 1) % _items.length;
    });
  }

  /// At a question boundary, offer a ready boss battle once per
  /// practice session. Declining leaves the battle waiting on
  /// the collection screen.
  Future<void> _maybeOfferBattle() async {
    if (_battleOffered || !widget.progress.battleAvailable) return;
    _battleOffered = true;
    final fight = await showBattleInviteDialog(context, widget.progress);
    if (fight && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BattleScreen(progress: widget.progress),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _current;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic ?? widget.strand.label),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Question ${_index + 1} of ${_items.length} • ${item.topic}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                item.question,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Scratchpad(key: ValueKey('scratchpad-$_index')),
          const SizedBox(height: 16),
          AnswerPanel(
            key: ValueKey('answer-$_index'),
            exercise: item,
            nextLabel: 'Next question',
            showAnswerInFeedback: false,
            onResolved: _record,
            onNext: _next,
          ),
        ],
      ),
    );
  }
}

/// Topic picker for one strand: tap a topic to drill just that
/// topic, or tap All topics to run the whole strand in order.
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
    final total = topics.fold<int>(0, (sum, t) => sum + t.count);
    return Scaffold(
      appBar: AppBar(
        title: Text(strand.label),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.play_arrow, size: 32),
              title: const Text('All topics'),
              subtitle: Text('$total questions, in order'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DrillScreen(
                    profile: profile,
                    progress: progress,
                    strand: strand,
                  ),
                ),
              ),
            ),
          ),
          for (final t in topics)
            Card(
              child: ListTile(
                leading: const Icon(Icons.list, size: 32),
                title: Text(t.topic),
                subtitle: Text('${t.count} questions'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () => _openLesson(context, t.topic),
                      child: const Text('Learn'),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                onTap: () => _openLesson(context, t.topic),
              ),
            ),
        ],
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

  /// When set, start at the first problem with this topic.
  /// Search uses this to jump straight to a topic.
  final String? startTopic;

  const WordProblemScreen({
    super.key,
    required this.profile,
    required this.progress,
    this.startTopic,
  });

  @override
  State<WordProblemScreen> createState() => _WordProblemScreenState();
}

class _WordProblemScreenState extends State<WordProblemScreen> {
  late final List<MathExercise> _items;
  int _index = 0;
  bool _battleOffered = false;

  @override
  void initState() {
    super.initState();
    _items = wordProblemsFor(widget.profile.grade);
    final startTopic = widget.startTopic;
    if (startTopic != null) {
      final at = _items.indexWhere((e) => e.topic == startTopic);
      if (at >= 0) _index = at;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) drainSpriteCelebrations(context, widget.progress);
    });
  }

  MathExercise get _current => _items[_index];

  Future<void> _record(QuestionOutcome outcome) async {
    await widget.progress.recordOutcome(
      exercise: _current,
      correct: outcome.correct,
      comeback: outcome.comeback,
    );
  }

  Future<void> _next() async {
    await drainSpriteCelebrations(context, widget.progress);
    if (!mounted) return;
    await _maybeOfferBattle();
    if (!mounted) return;
    setState(() {
      _index = (_index + 1) % _items.length;
    });
  }

  /// At a question boundary, offer a ready boss battle once per
  /// practice session. Declining leaves the battle waiting on
  /// the collection screen.
  Future<void> _maybeOfferBattle() async {
    if (_battleOffered || !widget.progress.battleAvailable) return;
    _battleOffered = true;
    final fight = await showBattleInviteDialog(context, widget.progress);
    if (fight && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BattleScreen(progress: widget.progress),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Problems'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Problem ${_index + 1} of ${_items.length} • ${item.topic}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                item.question,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Scratchpad(key: ValueKey('scratchpad-$_index')),
          const SizedBox(height: 16),
          AnswerPanel(
            key: ValueKey('answer-$_index'),
            exercise: item,
            nextLabel: 'Next problem',
            showAnswerInFeedback: true,
            onResolved: _record,
            onNext: _next,
          ),
        ],
      ),
    );
  }
}
