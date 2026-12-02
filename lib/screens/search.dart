// Search screen: type a topic name and jump straight to it.
// Results show the grade and strand so similar topics are easy
// to tell apart. Tapping a topic opens its lesson first, the
// same way the topic picker does.

import 'package:flutter/material.dart';

import '../content/lessons.dart';
import '../models.dart';
import '../services.dart';
import '../topic_search.dart';
import 'lesson.dart';
import 'practice.dart';

class SearchScreen extends StatefulWidget {
  final Profile profile;
  final ProgressService progress;

  const SearchScreen({
    super.key,
    required this.profile,
    required this.progress,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final List<TopicEntry> _entries = allTopicEntries();
  List<TopicEntry> _results = const [];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _results = searchTopics(_controller.text, _entries));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(TopicEntry entry) {
    if (entry.isWordProblem) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WordProblemScreen(
            profile: widget.profile.copyWith(grade: entry.grade),
            progress: widget.progress,
            startTopic: entry.topic,
          ),
        ),
      );
      return;
    }
    final lesson = lessonFor(entry.grade, entry.topic);
    if (lesson == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          profile: widget.profile,
          progress: widget.progress,
          strand: entry.strand,
          lesson: lesson,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _controller.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Search topics')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: 'Search topics',
                hintText: 'Try fractions, angles, or money',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: hasQuery
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: _controller.clear,
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: !hasQuery
                ? const _SearchHint()
                : _results.isEmpty
                    ? const _NoResults()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          for (final entry in _results)
                            Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Icon(
                                  entry.isWordProblem
                                      ? Icons.lightbulb
                                      : Icons.menu_book,
                                  size: 32,
                                ),
                                title: Text(
                                  entry.topic,
                                  style: const TextStyle(fontSize: 18),
                                ),
                                subtitle: Text(entry.subtitle),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _open(entry),
                              ),
                            ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'Type a topic name to find it in any grade. '
        'You can also try words like money, chance, or times.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'No topics found. Try another word.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}
