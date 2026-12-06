// Boss battles: pick an earned sprite, then answer questions to
// fight. A correct answer launches your sprite attack, with its
// signature move firing on every third correct answer in a row. A
// wrong answer lets the boss hit back. Win and the boss falls,
// with 5 progress credit toward the next sprite milestones. Lose
// and nothing is taken away; a retry opens after 5 more correct
// answers. Questions come from the current grade pool and answer
// exactly like normal practice, retry and worked solution
// included, because battles teach too.
// All user facing text avoids dashes, per the family rule.

import 'dart:math';

import 'package:flutter/material.dart';

import '../battle/battle_engine.dart';
import '../content/all.dart';
import '../models.dart';
import '../services.dart';
import '../sprites/catalog.dart';
import '../sprites/sprite_view.dart';
import 'answer_panel.dart';
import 'scratchpad.dart';
import 'sprites.dart';

const String battleTitle = 'Boss Battle';
const String battleReadyTitle = 'A boss battle is ready!';
const String battleFightNow = 'Fight now';
const String battleLater = 'Later';
const String battlePickTitle = 'Choose your fighter';
const String battlePickHint =
    'Your strongest sprite is picked for you. Tap another sprite to fight with it instead.';
const String battleStart = 'Start the battle';
const String battleHowItWorks =
    'Answer a question correctly to launch your attack. Three correct answers in a row fire your signature move. A wrong answer lets the boss hit back.';
const String battleNextRound = 'Next round';
const String battleSeeResult = 'See the result';
const String battleVictoryTitle = 'Boss defeated!';
const String battleDefeatTitle = 'The boss wins this time';
const String battleVictoryCredit =
    'You earned 5 progress credit toward your next sprite milestones.';
const String battleDefeatNote =
    'Nothing is lost. Your sprites, streaks, and progress are all safe. Answer 5 more questions correctly and you can try again.';
const String battleDone = 'Done';
const String battleRoundLabel = 'Round';
const String battleCardTitle = 'Boss battles';
const String battleCardButton = 'Battle';
const String battleCardNoSprites =
    'Earn your first sprite to unlock boss battles.';
const String battleHomeReady = 'A boss battle is ready! Tap to fight.';

String battleCardReady(BossDef boss) =>
    'Boss ${boss.tier} is ready: ${boss.name}. Tap Battle to fight.';

String battleCardProgress(int needed, BossDef boss) => needed == 1
    ? 'Answer 1 more question correctly to face ${boss.name}.'
    : 'Answer $needed more questions correctly to face ${boss.name}.';

String battleInviteBody(BossDef boss) =>
    '${boss.name} is waiting. Boss ${boss.tier} has ${boss.maxHp} HP and hits for up to ${boss.attack}. Fight now, or keep practising and battle later from your sprite collection.';

String battleBossLine(BossDef boss) =>
    'Boss ${boss.tier}: ${boss.name}';

String battleBossStats(BossDef boss) =>
    '${boss.maxHp} HP • Attack ${boss.attack}';

String battleSpriteStats(SpriteDef sprite) =>
    'Strength ${sprite.strength} • Defense ${sprite.defense} • HP ${sprite.hp}';

String battleSpriteDamage(SpriteDef sprite) =>
    'Hits for ${playerDamage(sprite.strength)} • Signature ${playerDamage(sprite.strength) + signatureBonus(sprite.strength)} • Battle HP ${playerMaxHp(sprite.hp)}';

String battleWinsLine(int wins) =>
    wins == 1 ? '1 boss beaten so far.' : '$wins bosses beaten so far.';

String battlePlayerHitLine(SpriteDef sprite, BattleEvent event) =>
    event.signatureFired
        ? 'Signature move! ${sprite.moveName} deals ${event.damage} damage!'
        : '${sprite.name} attacks for ${event.damage} damage!';

String battleBossHitLine(BossDef boss, SpriteDef sprite, BattleEvent event) =>
    '${boss.name} hits ${sprite.name} for ${event.damage} damage.';

/// Every user facing battle string, for the no dash test.
List<String> allBattleStrings() {
  final sample = spriteCatalog.first;
  final boss = bossForWins(0);
  return [
    battleTitle,
    battleReadyTitle,
    battleFightNow,
    battleLater,
    battlePickTitle,
    battlePickHint,
    battleStart,
    battleHowItWorks,
    battleNextRound,
    battleSeeResult,
    battleVictoryTitle,
    battleDefeatTitle,
    battleVictoryCredit,
    battleDefeatNote,
    battleDone,
    battleRoundLabel,
    battleCardTitle,
    battleCardButton,
    battleCardNoSprites,
    battleHomeReady,
    battleCardReady(boss),
    battleCardProgress(1, boss),
    battleCardProgress(7, boss),
    battleInviteBody(boss),
    battleBossLine(boss),
    battleBossStats(boss),
    battleSpriteStats(sample),
    battleSpriteDamage(sample),
    battleWinsLine(1),
    battleWinsLine(3),
    battlePlayerHitLine(
      sample,
      const BattleEvent(
        playerAttacked: true,
        damage: 12,
        signatureFired: false,
        battleOver: false,
        playerWon: false,
      ),
    ),
    battlePlayerHitLine(
      sample,
      const BattleEvent(
        playerAttacked: true,
        damage: 28,
        signatureFired: true,
        battleOver: false,
        playerWon: false,
      ),
    ),
    battleBossHitLine(
      boss,
      sample,
      const BattleEvent(
        playerAttacked: false,
        damage: 9,
        signatureFired: false,
        battleOver: false,
        playerWon: false,
      ),
    ),
  ];
}

/// Offer the battle at a question boundary. Returns true when
/// Cobus taps Fight now.
Future<bool> showBattleInviteDialog(
  BuildContext context,
  ProgressService progress,
) async {
  final boss = progress.nextBoss;
  final fight = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text(battleReadyTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpriteView(sprite: boss.sprite, size: 96, animated: true),
          const SizedBox(height: 12),
          Text(battleInviteBody(boss)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(battleLater),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(battleFightNow),
        ),
      ],
    ),
  );
  return fight ?? false;
}

enum _Phase { pick, fight, result }

class BattleScreen extends StatefulWidget {
  final ProgressService progress;

  /// Fixed question pool for tests. When null, questions come
  /// from the current grade pool across all topics, shuffled.
  final List<MathExercise>? questionPool;

  const BattleScreen({super.key, required this.progress, this.questionPool});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with SingleTickerProviderStateMixin {
  _Phase _phase = _Phase.pick;
  late final BossDef _boss;
  late final List<SpriteDef> _fighters;
  SpriteDef? _chosen;
  BattleState? _battle;
  late final List<MathExercise> _pool;
  int _questionIndex = 0;
  int _roundNumber = 1;
  BattleEvent? _lastEvent;
  bool _resultRecorded = false;

  late final AnimationController _attackController;
  late final Animation<double> _lunge;
  late final Animation<double> _flash;
  late final Animation<double> _damageFade;

  @override
  void initState() {
    super.initState();
    _boss = widget.progress.nextBoss;
    _fighters = [
      for (final id in widget.progress.unlockedSpriteIds) spriteById(id),
    ]..sort((a, b) => b.power.compareTo(a.power));
    _chosen = widget.progress.defaultBattleSprite;
    final fixed = widget.questionPool;
    if (fixed != null && fixed.isNotEmpty) {
      _pool = List.of(fixed);
    } else {
      final grade = widget.progress.profile.grade;
      _pool = allExercises.where((e) => e.grade == grade).toList()
        ..shuffle(Random());
    }
    _attackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _lunge = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 65),
    ]).animate(CurvedAnimation(parent: _attackController, curve: Curves.easeOut));
    _flash = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.55), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.55, end: 0), weight: 70),
    ]).animate(_attackController);
    _damageFade = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1, end: 1), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 30),
    ]).animate(_attackController);
  }

  @override
  void dispose() {
    _attackController.dispose();
    super.dispose();
  }

  MathExercise get _currentQuestion => _pool[_questionIndex % _pool.length];

  Future<void> _startBattle() async {
    final sprite = _chosen;
    if (sprite == null) return;
    await widget.progress.setBattleChosenSprite(sprite.id);
    setState(() {
      _battle = BattleState(sprite: sprite, boss: _boss);
      _questionIndex = 0;
      _roundNumber = 1;
      _lastEvent = null;
      _resultRecorded = false;
      _phase = _Phase.fight;
    });
  }

  void _onResolved(QuestionOutcome outcome) {
    final battle = _battle;
    if (battle == null) return;
    // Battle answers count as real practice, but never feed the
    // next battle trigger.
    widget.progress.recordOutcome(
      exercise: _currentQuestion,
      correct: outcome.correct,
      comeback: outcome.comeback,
      countTowardBattle: false,
    );
    setState(() {
      _lastEvent = battle.answer(outcome.correct);
    });
    _attackController.forward(from: 0);
  }

  Future<void> _onNext() async {
    final battle = _battle;
    if (battle == null) return;
    if (battle.over) {
      if (!_resultRecorded) {
        _resultRecorded = true;
        if (battle.won) {
          await widget.progress.recordBattleWin();
        } else {
          await widget.progress.recordBattleLoss();
        }
      }
      if (mounted) setState(() => _phase = _Phase.result);
      return;
    }
    setState(() {
      _questionIndex++;
      _roundNumber++;
      if (_questionIndex % _pool.length == 0 && widget.questionPool == null) {
        _pool.shuffle(Random());
      }
    });
  }

  Future<void> _finish() async {
    await drainSpriteCelebrations(context, widget.progress);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(battleTitle)),
      body: switch (_phase) {
        _Phase.pick => _buildPick(context),
        _Phase.fight => _buildFight(context),
        _Phase.result => _buildResult(context),
      },
    );
  }

  Widget _buildPick(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: spriteBackdrop,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Transform.scale(
                  scaleX: -1,
                  child: SpriteView(
                    sprite: _boss.sprite,
                    size: 110,
                    animated: true,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  battleBossLine(_boss),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
                Text(
                  battleBossStats(_boss),
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  battleWinsLine(widget.progress.battleWins),
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          battlePickTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text(battlePickHint),
        const SizedBox(height: 8),
        for (final sprite in _fighters)
          Card(
            color: sprite.id == _chosen?.id
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            child: ListTile(
              leading: SpriteView(sprite: sprite, size: 52),
              title: Text('${sprite.name} • ${sprite.rarity.label}'),
              subtitle: Text(
                '${battleSpriteStats(sprite)}\n${battleSpriteDamage(sprite)}',
              ),
              trailing: sprite.id == _chosen?.id
                  ? const Icon(Icons.check_circle)
                  : null,
              onTap: () => setState(() => _chosen = sprite),
            ),
          ),
        const SizedBox(height: 16),
        const Text(battleHowItWorks),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _chosen == null ? null : _startBattle,
          child: const Text(battleStart),
        ),
      ],
    );
  }

  Widget _buildFight(BuildContext context) {
    final battle = _battle!;
    final sprite = battle.sprite;
    final event = _lastEvent;
    final question = _currentQuestion;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: spriteBackdrop,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _fighterColumn(
                        sprite: sprite,
                        name: sprite.name,
                        hp: battle.playerHp,
                        maxHp: battle.playerHpMax,
                        isPlayer: true,
                        event: event,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 36),
                      child: Text(
                        'VS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _fighterColumn(
                        sprite: _boss.sprite,
                        name: _boss.name,
                        hp: battle.enemyHp,
                        maxHp: _boss.maxHp,
                        isPlayer: false,
                        event: event,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: Center(
                    child: Text(
                      event == null
                          ? battleHowItWorks
                          : event.playerAttacked
                              ? battlePlayerHitLine(sprite, event)
                              : battleBossHitLine(_boss, sprite, event),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '$battleRoundLabel $_roundNumber • ${question.topic}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              question.question,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Scratchpad(key: ValueKey('battle-scratch-$_roundNumber')),
        const SizedBox(height: 16),
        AnswerPanel(
          key: ValueKey('battle-answer-$_roundNumber'),
          exercise: question,
          nextLabel: battle.over ? battleSeeResult : battleNextRound,
          showAnswerInFeedback: !question.isDrill,
          onResolved: _onResolved,
          onNext: _onNext,
        ),
      ],
    );
  }

  Widget _fighterColumn({
    required SpriteDef sprite,
    required String name,
    required int hp,
    required int maxHp,
    required bool isPlayer,
    required BattleEvent? event,
  }) {
    final attacking = event != null && event.playerAttacked == isPlayer;
    final defending = event != null && event.playerAttacked != isPlayer;
    final damage = event?.damage ?? 0;
    final signature = event?.signatureFired ?? false;
    final direction = isPlayer ? 1.0 : -1.0;
    return Column(
      children: [
        AnimatedBuilder(
          animation: _attackController,
          builder: (context, child) {
            final shift = attacking ? _lunge.value * 26 * direction : 0.0;
            final flash = defending ? _flash.value : 0.0;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(shift, 0),
                  child: isPlayer
                      ? child
                      : Transform.scale(scaleX: -1, child: child),
                ),
                if (flash > 0)
                  Container(
                    width: 96,
                    height: 96,
                    color: Colors.white.withValues(alpha: flash),
                  ),
                if (defending && damage > 0)
                  Positioned(
                    top: 0,
                    child: Opacity(
                      opacity: _damageFade.value,
                      child: Transform.translate(
                        offset: Offset(0, -14 * _damageFade.value),
                        child: Text(
                          '$damage',
                          style: TextStyle(
                            color: signature
                                ? const Color(0xFFFFD23D)
                                : const Color(0xFFFF5252),
                            fontSize: signature ? 30 : 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          child: SpriteView(sprite: sprite, size: 96, animated: true),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: maxHp == 0 ? 0 : hp / maxHp,
            minHeight: 12,
            backgroundColor: Colors.white24,
            valueColor: AlwaysStoppedAnimation(
              hp / maxHp > 0.35
                  ? const Color(0xFF69F0AE)
                  : const Color(0xFFFF5252),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'HP $hp / $maxHp',
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final battle = _battle!;
    final sprite = battle.sprite;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: spriteBackdrop,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SpriteView(
                      sprite: sprite,
                      size: 110,
                      animated: battle.won,
                      locked: !battle.won,
                    ),
                    const SizedBox(width: 16),
                    Transform.scale(
                      scaleX: -1,
                      child: SpriteView(
                        sprite: _boss.sprite,
                        size: 110,
                        animated: !battle.won,
                        locked: battle.won,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  battle.won ? battleVictoryTitle : battleDefeatTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  battle.won
                      ? '${sprite.name} beat ${_boss.name} in ${battle.rounds} rounds. ${battleWinsLine(widget.progress.battleWins)}'
                      : '${_boss.name} still stands after ${battle.rounds} rounds.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          battle.won ? battleVictoryCredit : battleDefeatNote,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _finish,
          child: const Text(battleDone),
        ),
      ],
    );
  }
}
