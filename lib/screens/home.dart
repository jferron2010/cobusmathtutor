// Home, first run setup, and settings screens.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../sprites/catalog.dart';
import '../sprites/sprite_view.dart';
import 'battle.dart';
import 'practice.dart';
import 'search.dart';
import 'sprites.dart';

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
        final seeCollection =
            await showRetroSummaryDialog(context, retroCount);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Math Tutor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(progress: progress),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final profileNow = progress.profile;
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
              _SkillTile(
                icon: Icons.search,
                title: 'Search topics',
                subtitle: 'Find any topic in grades 5 to 7.',
                onTap: () => _open(
                  context,
                  SearchScreen(
                    profile: profileNow,
                    progress: progress,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _ProgressCard(progress: progress),
              const SizedBox(height: 8),
              _SpritesTile(progress: progress),
              const SizedBox(height: 16),
              for (final strand in Strand.values)
                _SkillTile(
                  icon: _strandIcon(strand),
                  title: strand.label,
                  subtitle: _strandSubtitle(strand),
                  onTap: () => _open(
                    context,
                    TopicScreen(
                      profile: profileNow,
                      progress: progress,
                      strand: strand,
                    ),
                  ),
                ),
              _SkillTile(
                icon: Icons.lightbulb,
                title: 'Word Problems',
                subtitle: 'Short stories. Type your answer and see the working.',
                onTap: () => _open(
                  context,
                  WordProblemScreen(
                    profile: profileNow,
                    progress: progress,
                  ),
                ),
              ),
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
    );
  }

  IconData _strandIcon(Strand strand) {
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

  String _strandSubtitle(Strand strand) {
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

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    SizedBox(width: 110, child: Text(strand.label)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress.totalFor(strand.key) == 0
                            ? 0
                            : progress.correctFor(strand.key) /
                                progress.totalFor(strand.key),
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
    return Card(
      child: ListTile(
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: spriteBackdrop,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(4),
          child: recent == null
              ? const Icon(Icons.auto_awesome, color: Color(0xFF3DF2FF))
              : SpriteView(sprite: recent, size: 44),
        ),
        title: Text(
          'Sprites: ${progress.unlockedCount} of ${spriteCatalog.length}',
        ),
        subtitle: Text(
          progress.battleAvailable
              ? battleHomeReady
              : recent == null
                  ? 'Answer questions to earn sprites.'
                  : 'Latest: ${recent.name}. Tap to see your collection.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CollectionScreen(progress: progress),
          ),
        ),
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
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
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
      body: ListView(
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
          const Text('Your grade', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
          FilledButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              await widget.progress.saveProfile(
                Profile(
                  name: name.isEmpty ? 'Cobus' : name,
                  grade: _grade,
                ),
              );
              widget.onDone();
            },
            child: const Text('Start'),
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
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
          const Text('Your grade', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              await widget.progress.saveProfile(
                Profile(
                  name: name.isEmpty ? 'Cobus' : name,
                  grade: _grade,
                ),
              );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Erase everything?'),
                  content: const Text(
                    'Your points and your streak will be erased. This cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Erase'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await widget.progress.resetAll();
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Erase my progress'),
          ),
        ],
      ),
    );
  }
}
