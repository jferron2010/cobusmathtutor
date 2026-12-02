// Practice screens: drills and word problems.
// Every exercise shows its worked solution after answering,
// right or wrong, because seeing the working is how the
// maths sticks.

import 'package:flutter/material.dart';

import '../content/all.dart';
import '../content/lessons.dart';
import '../models.dart';
import '../services.dart';
import 'lesson.dart';
import 'scratchpad.dart';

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
  String? _selected;
  bool _answered = false;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _items = exercisesFor(widget.profile.grade, widget.strand)
        .where((e) => e.isDrill)
        .where((e) => widget.topic == null || e.topic == widget.topic)
        .toList();
  }

  MathExercise get _current => _items[_index];

  Future<void> _answer(String choice) async {
    if (_answered) return;
    final correct = choice == _current.answer;
    setState(() {
      _selected = choice;
      _answered = true;
    });
    await widget.progress.recordAttempt(widget.strand.key, correct);
  }

  void _next() {
    setState(() {
      _index = (_index + 1) % _items.length;
      _selected = null;
      _answered = false;
      _showHint = false;
    });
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
          for (final option in item.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton.tonal(
                onPressed: _answered ? null : () => _answer(option),
                style: FilledButton.styleFrom(
                  backgroundColor: _answered && option == item.answer
                      ? Colors.green.shade200
                      : _answered && option == _selected
                          ? Colors.red.shade200
                          : null,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                ),
                child: Text(option, style: const TextStyle(fontSize: 18)),
              ),
            ),
          const SizedBox(height: 8),
          if (!_answered)
            TextButton(
              onPressed: () => setState(() => _showHint = !_showHint),
              child: Text(_showHint ? 'Hide hint' : 'Show a hint'),
            ),
          if (_showHint && !_answered)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(item.hint),
              ),
            ),
          if (_answered) ...[
            Card(
              color: _selected == item.answer
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selected == item.answer
                          ? 'Correct! Here is the working.'
                          : 'Not quite. Here is the working.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final step in item.steps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $step'),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _next,
              child: const Text('Next question'),
            ),
          ],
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
  final _controller = TextEditingController();
  bool _answered = false;
  bool _correct = false;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _items = wordProblemsFor(widget.profile.grade);
    final startTopic = widget.startTopic;
    if (startTopic != null) {
      final at = _items.indexWhere((e) => e.topic == startTopic);
      if (at >= 0) _index = at;
    }
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  MathExercise get _current => _items[_index];

  Future<void> _check() async {
    if (_answered) return;
    final value = parseAnswer(_controller.text);
    final correct =
        value != null && (value - _current.answerValue).abs() < 0.011;
    setState(() {
      _answered = true;
      _correct = correct;
    });
    await widget.progress.recordAttempt(_current.strand.key, correct);
  }

  void _next() {
    setState(() {
      _index = (_index + 1) % _items.length;
      _controller.clear();
      _answered = false;
      _correct = false;
      _showHint = false;
    });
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
          TextField(
            controller: _controller,
            enabled: !_answered,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Your answer',
              hintText: 'Type a number',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _check(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _answered || _controller.text.isEmpty ? null : _check,
            child: const Text('Check my answer'),
          ),
          const SizedBox(height: 8),
          if (!_answered)
            TextButton(
              onPressed: () => setState(() => _showHint = !_showHint),
              child: Text(_showHint ? 'Hide hint' : 'Show a hint'),
            ),
          if (_showHint && !_answered)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(item.hint),
              ),
            ),
          if (_answered) ...[
            Card(
              color: _correct ? Colors.green.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _correct
                          ? 'Correct! The answer is ${item.answer}. Here is the working.'
                          : 'Not quite. The answer is ${item.answer}. Here is the working.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final step in item.steps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $step'),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _next,
              child: const Text('Next problem'),
            ),
          ],
        ],
      ),
    );
  }
}
