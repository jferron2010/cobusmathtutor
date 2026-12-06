// Boss battles: pick a party of up to three sprites with
// the companion leading, watch the versus intro, then
// answer questions to fight. A correct answer launches the
// active sprite attack, with its signature move firing on
// every third correct answer in a row. A wrong answer lets
// the boss hit back. Each party sprite keeps its own HP; a
// fainted sprite cannot re enter, and the battle is lost
// only when the whole party has fainted. Win and the boss
// falls, with 5 progress credit toward the next sprite
// milestones. Lose and nothing is taken away; a retry opens
// after 5 more correct answers. Questions come from the
// earning topic and answer exactly like normal practice,
// retry and worked solution included, because battles teach
// too. Skills spend skill points; swapping fighters is
// allowed between rounds, never mid question. Battles auto
// save after each settled round and can continue from home.
// All user facing text avoids dashes, per the family rule.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../answer_check.dart';
import '../battle/battle_engine.dart';
import '../content/all.dart';
import '../models.dart';
import '../practice_run.dart';
import '../services.dart';
import '../sprite_skills.dart';
import '../sprites/catalog.dart';
import '../sprites/sprite_view.dart';
import '../theme/game_theme.dart';
import 'answer_panel.dart';
import 'companion.dart';
import 'scratchpad.dart';
import 'sprites.dart';
import 'walkthrough.dart';

const String battleTitle = 'Boss Battle';
const String battleReadyTitle = 'A boss battle is ready!';
const String battleFightNow = 'Fight now';
const String battleLater = 'Later';
const String battlePickTitle = 'Choose your party';
const String battlePickHint =
    'Your companion leads. Tap sprites to add them to your party of up to 3. Tap Lead to change who starts.';
const String battleLeadLabel = 'Lead';
const String battleInPartyLabel = 'In party';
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
const String battleSkipLabel = 'Skip';
const String battleVsLabel = 'VS';
const String battleLeaveLabel = 'Leave battle';
const String battleLeaveTitle = 'Leave this battle?';
const String battleLeaveBody =
    'The battle stays ready with the same questions topic. No loss is recorded.';
const String battleCancelLabel = 'Cancel';
const String battleSwapTitle = 'Swap fighter';
const String battleFaintedLabel = 'Fainted';
const String battleVerdictFavoured = 'Favoured';
const String battleVerdictEven = 'Even fight';
const String battleVerdictOutmatched = 'Outmatched';
const String battleShieldUpText =
    'Shield is up. The next boss hit will deal 0 damage.';
const String battleChooseFighterText =
    'Your fighter fainted. Choose who fights next.';
const String battleContinueLabel = 'Continue battle';

String battleCardReady(BossDef boss, {String? topic}) => topic == null
    ? 'Boss ${boss.tier} is ready: ${boss.name}. Tap Battle to fight.'
    : 'Boss ${boss.tier} is ready: ${boss.name}. Questions from $topic.';

String battleCardProgress(int needed, BossDef boss) => needed == 1
    ? 'Answer 1 more question correctly to face ${boss.name}.'
    : 'Answer $needed more questions correctly to face ${boss.name}.';

String battleInviteBody(BossDef boss, {String? topic}) {
  final base =
      '${boss.name} is waiting. Boss ${boss.tier} has ${boss.maxHp} HP and hits for up to ${boss.attack}.';
  final questions = topic == null ? '' : ' Questions from $topic.';
  return '$base$questions Fight now, or keep practising and battle later from your sprite collection.';
}

String battleBossLine(BossDef boss) => 'Boss ${boss.tier}: ${boss.name}';

String battleBossStats(BossDef boss) =>
    '${boss.maxHp} HP • Attack ${boss.attack}';

String battleQuestionsFrom(String topic) => 'Questions from: $topic';

String battleSpriteStats(SpriteDef sprite) =>
    'Strength ${sprite.strength} • Defense ${sprite.defense} • HP ${sprite.hp}';

String battleSpriteDamage(SpriteDef sprite) =>
    'Hits for ${playerDamage(sprite.strength)} • Signature ${playerDamage(sprite.strength) + signatureBonus(sprite.strength)} • Battle HP ${playerMaxHp(sprite.hp)}';

String battleSkillLine(SpriteDef sprite) =>
    'Skill: ${skillButtonLabel(sprite.skillKind)}';

String battleVerdictLabel(BattleVerdict verdict) {
  switch (verdict) {
    case BattleVerdict.favoured:
      return battleVerdictFavoured;
    case BattleVerdict.even:
      return battleVerdictEven;
    case BattleVerdict.outmatched:
      return battleVerdictOutmatched;
  }
}

String battleWinsLine(int wins) =>
    wins == 1 ? '1 boss beaten so far.' : '$wins bosses beaten so far.';

String battlePlayerHitLine(SpriteDef sprite, BattleEvent event) =>
    event.signatureFired
    ? 'Signature move! ${sprite.moveName} deals ${event.damage} damage!'
    : '${sprite.name} attacks for ${event.damage} damage!';

String battleBossHitLine(BossDef boss, SpriteDef sprite, BattleEvent event) =>
    event.shieldBlocked
    ? 'Shield blocked it! ${boss.name} deals 0 damage.'
    : '${boss.name} hits ${sprite.name} for ${event.damage} damage.';

String battleMendLine(SpriteDef sprite, int amount) =>
    '${sprite.name} mends $amount HP.';

String battleContinueText(BossDef boss) =>
    '$battleContinueLabel: ${boss.name}, Boss ${boss.tier}.';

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
    battleLeadLabel,
    battleInPartyLabel,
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
    battleSkipLabel,
    battleVsLabel,
    battleLeaveLabel,
    battleLeaveTitle,
    battleLeaveBody,
    battleCancelLabel,
    battleSwapTitle,
    battleFaintedLabel,
    battleVerdictFavoured,
    battleVerdictEven,
    battleVerdictOutmatched,
    battleShieldUpText,
    battleChooseFighterText,
    battleContinueLabel,
    battleCardReady(boss),
    battleCardReady(boss, topic: 'Adding fractions'),
    battleCardProgress(1, boss),
    battleCardProgress(7, boss),
    battleInviteBody(boss),
    battleInviteBody(boss, topic: 'Adding fractions'),
    battleBossLine(boss),
    battleBossStats(boss),
    battleQuestionsFrom('Adding fractions'),
    battleSpriteStats(sample),
    battleSpriteDamage(sample),
    battleSkillLine(sample),
    battleVerdictLabel(BattleVerdict.favoured),
    battleVerdictLabel(BattleVerdict.even),
    battleVerdictLabel(BattleVerdict.outmatched),
    battleWinsLine(1),
    battleWinsLine(3),
    battleMendLine(sample, 20),
    battleContinueText(boss),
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
    battleBossHitLine(
      boss,
      sample,
      const BattleEvent(
        playerAttacked: false,
        damage: 0,
        signatureFired: false,
        battleOver: false,
        playerWon: false,
        shieldBlocked: true,
      ),
    ),
  ];
}

/// The battle question pool for the waiting battle: every
/// exercise in the earning topic at the earning grade with
/// the earning kind. Falls back to the current grade mixed
/// pool when no earning topic is known or the topic pool is
/// empty.
List<MathExercise> battlePoolFor(ProgressService progress) {
  final earning = progress.battleEarningInfo;
  if (earning != null) {
    final pool = allExercises
        .where(
          (e) =>
              e.grade == earning.grade &&
              e.topic == earning.topic &&
              e.kind == earning.kind,
        )
        .toList();
    if (pool.isNotEmpty) return pool;
  }
  final grade = progress.profile.grade;
  return allExercises.where((e) => e.grade == grade).toList();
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
          Text(battleInviteBody(boss, topic: progress.battleEarningTopic)),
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

enum _Phase { pick, versus, fight, result }

class BattleScreen extends StatefulWidget {
  final ProgressService progress;

  /// Fixed question pool for tests. When null, questions come
  /// from the earning topic pool.
  final List<MathExercise>? questionPool;

  /// A saved battle to resume at its next round.
  final BattleSnapshot? resume;

  const BattleScreen({
    super.key,
    required this.progress,
    this.questionPool,
    this.resume,
  });

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with TickerProviderStateMixin {
  _Phase _phase = _Phase.pick;
  late final BossDef _boss;
  late final List<SpriteDef> _fighters;
  final List<SpriteDef> _partyPick = [];
  BattleState? _battle;
  late final CyclingDeck<MathExercise> _deck;
  int _roundNumber = 1;
  BattleEvent? _lastEvent;
  bool _resultRecorded = false;

  // Round animation state.
  late final AnimationController _versusController;
  late final AnimationController _roundController;
  late final AnimationController _faintController;
  late final AnimationController _swapController;
  bool _animating = false;
  bool _fainting = false;
  bool _swapping = false;
  bool _hurtTriggered = false;
  bool _spritesSettled = false;
  int _prePlayerHp = 0;
  int _preEnemyHp = 0;
  SpriteAnimState _playerAnim = SpriteAnimState.idle;
  SpriteAnimState _bossAnim = SpriteAnimState.idle;
  int _playerToken = 0;
  int _bossToken = 0;

  // Question and skill state.
  bool _questionResolved = false;
  bool _attempted = false;
  final SkillState _skill = SkillState();
  String? _skillNote;

  @override
  void initState() {
    super.initState();
    _boss = widget.progress.nextBoss;
    _fighters = widget.progress.rankedSprites;
    final fixed = widget.questionPool;
    _deck = CyclingDeck(
      fixed != null && fixed.isNotEmpty
          ? fixed
          : battlePoolFor(widget.progress),
    );
    _versusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _roundController = AnimationController(vsync: this);
    _faintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _swapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _roundController.addListener(_onRoundTick);
    _roundController.addStatusListener(_onRoundStatus);
    _versusController.addStatusListener(_onVersusStatus);
    _faintController.addStatusListener(_onFaintStatus);
    _swapController.addStatusListener(_onSwapStatus);

    final resume = widget.resume;
    if (resume != null) {
      final party = <PartyFighter>[];
      for (var i = 0; i < resume.partyIds.length; i++) {
        party.add(
          PartyFighter.withHp(
            spriteById(resume.partyIds[i]),
            resume.partyHp[i],
          ),
        );
      }
      _battle = BattleState.restored(
        party: party,
        boss: _boss,
        activeIndex: resume.activeIndex,
        enemyHp: resume.bossHp,
        correctStreak: resume.correctStreak,
        rounds: resume.rounds,
        shieldCharges: resume.shieldCharges,
      );
      _roundNumber = resume.rounds + 1;
      _phase = _Phase.fight;
    } else {
      final lead = widget.progress.defaultBattleSprite;
      if (lead != null) _partyPick.add(lead);
    }
  }

  @override
  void dispose() {
    _versusController.dispose();
    _roundController.dispose();
    _faintController.dispose();
    _swapController.dispose();
    super.dispose();
  }

  MathExercise get _currentQuestion => _deck.current;

  SpriteDef get _activeSprite => _battle!.sprite;

  bool get _busy => _animating || _fainting || _swapping;

  bool get _swapAllowed =>
      _phase == _Phase.fight &&
      !_busy &&
      _battle != null &&
      !_battle!.over &&
      (_questionResolved || !_attempted) &&
      _battle!.party.any((f) => !f.fainted && f != _battle!.active);

  bool get _mustSwap =>
      _battle != null && !_battle!.over && _battle!.active.fainted;

  void _onRoundTick() {
    if (!_hurtTriggered && _roundController.value >= 0.38) {
      _hurtTriggered = true;
      final event = _lastEvent;
      if (event != null && event.damage > 0) {
        setState(() {
          if (event.playerAttacked) {
            _bossAnim = SpriteAnimState.hurt;
            _bossToken++;
          } else {
            _playerAnim = SpriteAnimState.hurt;
            _playerToken++;
          }
        });
      }
    }
  }

  void _onRoundStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _settleRound();
  }

  void _settleRound() {
    if (!mounted) return;
    setState(() {
      _animating = false;
      _spritesSettled = true;
    });
    final battle = _battle;
    if (battle != null && battle.over) {
      _beginFaint();
    } else if (battle != null && battle.active.fainted) {
      _beginFaint();
    }
    _saveSnapshot();
  }

  void _beginFaint() {
    final battle = _battle!;
    setState(() {
      _fainting = true;
      if (battle.over && battle.won) {
        _bossAnim = SpriteAnimState.faint;
        _bossToken++;
      } else {
        _playerAnim = SpriteAnimState.faint;
        _playerToken++;
      }
    });
    _faintController.forward(from: 0);
  }

  void _onFaintStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!mounted) return;
    setState(() => _fainting = false);
    _saveSnapshot();
  }

  void _onVersusStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _enterFight();
  }

  void _onSwapStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!mounted) return;
    setState(() => _swapping = false);
    _saveSnapshot();
  }

  void _skipAnimation() {
    if (_phase == _Phase.versus) {
      _enterFight();
      return;
    }
    if (_animating) {
      _roundController.stop();
      _settleRound();
      return;
    }
    if (_fainting) {
      _faintController.stop();
      _faintController.value = 1;
      setState(() => _fainting = false);
      _saveSnapshot();
      return;
    }
    if (_swapping) {
      _swapController.stop();
      _swapController.value = 1;
      setState(() => _swapping = false);
      _saveSnapshot();
    }
  }

  Future<void> _saveSnapshot() async {
    final battle = _battle;
    if (battle == null || battle.over) return;
    await widget.progress.saveBattleSnapshot(
      BattleSnapshot(
        wins: widget.progress.battleWins,
        partyIds: [for (final f in battle.party) f.sprite.id],
        partyHp: [for (final f in battle.party) f.hp],
        activeIndex: battle.activeIndex,
        bossHp: battle.enemyHp,
        rounds: battle.rounds,
        correctStreak: battle.correctStreak,
        shieldCharges: battle.shieldCharges,
      ),
    );
  }

  void _togglePartyMember(SpriteDef sprite) {
    setState(() {
      if (_partyPick.contains(sprite)) {
        if (_partyPick.length > 1) _partyPick.remove(sprite);
      } else if (_partyPick.length < 3) {
        _partyPick.add(sprite);
      }
    });
  }

  void _makeLead(SpriteDef sprite) {
    setState(() {
      _partyPick.remove(sprite);
      _partyPick.insert(0, sprite);
    });
  }

  Future<void> _startBattle() async {
    if (_partyPick.isEmpty) return;
    await widget.progress.setBattleChosenSprite(_partyPick.first.id);
    setState(() {
      _battle = BattleState(fighters: List.of(_partyPick), boss: _boss);
      _roundNumber = 1;
      _lastEvent = null;
      _resultRecorded = false;
      _questionResolved = false;
      _attempted = false;
      _skill.resetQuestion();
      _skillNote = null;
      _playerAnim = SpriteAnimState.idle;
      _bossAnim = SpriteAnimState.idle;
      _phase = _Phase.versus;
    });
    _saveSnapshot();
    _versusController.forward(from: 0);
  }

  void _enterFight() {
    if (!mounted || _phase != _Phase.versus) return;
    _versusController.stop();
    setState(() => _phase = _Phase.fight);
  }

  void _onResolved(QuestionOutcome outcome) {
    final battle = _battle;
    if (battle == null) return;
    // Battle answers count as real practice and build clean
    // streak points, but never feed the next battle trigger.
    widget.progress.recordOutcome(
      exercise: _currentQuestion,
      correct: outcome.correct,
      comeback: outcome.comeback,
      countTowardBattle: false,
      skillAssisted: outcome.skillAssisted,
    );
    setState(() {
      _questionResolved = true;
      _prePlayerHp = battle.playerHp;
      _preEnemyHp = battle.enemyHp;
      _lastEvent = battle.answer(outcome.correct);
      _animating = true;
      _hurtTriggered = false;
      _spritesSettled = false;
      if (_lastEvent!.playerAttacked) {
        _playerAnim = SpriteAnimState.attack;
        _playerToken++;
      } else if (_lastEvent!.damage > 0) {
        _bossAnim = SpriteAnimState.attack;
        _bossToken++;
      }
    });
    _roundController.duration = Duration(
      milliseconds: _lastEvent!.signatureFired ? 1500 : 1200,
    );
    _roundController.forward(from: 0);
  }

  Future<void> _onNext() async {
    final battle = _battle;
    if (battle == null || _busy || _mustSwap) return;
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
      _deck.advance();
      _roundNumber++;
      _questionResolved = false;
      _attempted = false;
      _skill.resetQuestion();
      _skillNote = null;
      _lastEvent = null;
      _playerAnim = SpriteAnimState.idle;
      _bossAnim = SpriteAnimState.idle;
      _spritesSettled = false;
    });
    _saveSnapshot();
  }

  bool get _skillEnabled {
    final battle = _battle;
    if (battle == null || _busy || battle.over) return false;
    final kind = _activeSprite.skillKind;
    if (widget.progress.skillPoints < kind.cost) return false;
    switch (kind) {
      case SkillKind.extraAttempt:
      case SkillKind.hint:
      case SkillKind.walkthrough:
        return !_questionResolved;
      case SkillKind.shield:
        return battle.shieldCharges == 0;
      case SkillKind.mend:
        return battle.playerHp < battle.playerHpMax;
    }
  }

  String? get _skillButtonNote {
    final battle = _battle;
    if (battle == null) return null;
    if (_skillNote != null) return _skillNote;
    if (_skill.extraCharges > 0) return skillArmedText;
    if (battle.shieldCharges > 0) return battleShieldUpText;
    if (widget.progress.skillPoints < _activeSprite.skillKind.cost) {
      return skillNotEnoughText;
    }
    return null;
  }

  Future<void> _activateSkill() async {
    final battle = _battle;
    if (battle == null || !_skillEnabled) return;
    final sprite = _activeSprite;
    final kind = sprite.skillKind;
    final spent = await widget.progress.spendSkillPoints(kind.cost);
    if (!spent || !mounted) return;
    switch (kind) {
      case SkillKind.extraAttempt:
        setState(() {
          _skill.extraCharges += extraAttemptStrength(sprite);
          _skill.assisted = true;
          _attempted = true;
        });
      case SkillKind.hint:
        final question = _currentQuestion;
        setState(() {
          _skill.assisted = true;
          _attempted = true;
          if (answerModeFor(question) == AnswerMode.multipleChoice) {
            _skill.hiddenOptions = {
              ..._skill.hiddenOptions,
              ...hintOptionsToHide(
                question,
                count: hintStrength(sprite),
                alreadyHidden: _skill.hiddenOptions,
              ),
            };
          } else {
            _skill.hintSteps = hintStepsFor(
              question,
              count: hintStrength(sprite),
            );
          }
        });
      case SkillKind.walkthrough:
        setState(() {
          _skill.assisted = true;
          _attempted = true;
        });
        await showWalkthroughDialog(context, _currentQuestion);
        if (!mounted) return;
        if (skillIsEnhanced(sprite)) {
          setState(() => _skill.extraCharges += 1);
        }
      case SkillKind.shield:
        setState(() {
          battle.shieldCharges += shieldStrength(sprite);
          _skillNote = battleShieldUpText;
        });
        _saveSnapshot();
      case SkillKind.mend:
        final amount = mendAmount(sprite);
        setState(() {
          battle.healActive(amount);
          _prePlayerHp = battle.playerHp;
          _skillNote = battleMendLine(sprite, amount);
        });
        _saveSnapshot();
    }
  }

  Future<void> _swapFighter() async {
    final battle = _battle;
    if (battle == null || !_swapAllowed) return;
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(battleSwapTitle),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (var i = 0; i < battle.party.length; i++)
                  Card(
                    child: ListTile(
                      leading: SpriteView(
                        sprite: battle.party[i].sprite,
                        size: 48,
                        locked: battle.party[i].fainted,
                      ),
                      title: Text(battle.party[i].sprite.name),
                      subtitle: Text(
                        battle.party[i].fainted
                            ? battleFaintedLabel
                            : 'HP ${battle.party[i].hp} / ${battle.party[i].maxHp}',
                      ),
                      enabled:
                          !battle.party[i].fainted && i != battle.activeIndex,
                      onTap: () => Navigator.of(context).pop(i),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(battleCancelLabel),
            ),
          ],
        );
      },
    );
    if (chosen == null || !mounted) return;
    setState(() {
      battle.swapTo(chosen);
      _swapping = true;
      _playerAnim = SpriteAnimState.idle;
      _playerToken++;
      _skillNote = null;
    });
    _swapController.forward(from: 0);
  }

  Future<void> _leaveBattle() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(battleLeaveTitle),
        content: const Text(battleLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(battleCancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(battleLeaveLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.progress.clearBattleSnapshot();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _finish() async {
    await drainSpriteCelebrations(context, widget.progress);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(battleTitle),
        actions: [
          if (_phase == _Phase.fight || _phase == _Phase.versus)
            TextButton(
              onPressed: _leaveBattle,
              child: const Text(battleLeaveLabel),
            ),
        ],
      ),
      body: AnimatedBackground(
        child: switch (_phase) {
          _Phase.pick => _buildPick(context),
          _Phase.versus => _buildVersus(context),
          _Phase.fight => _buildFight(context),
          _Phase.result => _buildResult(context),
        },
      ),
    );
  }

  Widget _buildPick(BuildContext context) {
    final topic = widget.progress.battleEarningTopic;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GameCard(
          accent: GamePalette.neonPink,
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
                style: const TextStyle(
                  color: GamePalette.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                battleBossStats(_boss),
                style: const TextStyle(color: GamePalette.textSecondary),
              ),
              if (topic != null)
                Text(
                  battleQuestionsFrom(topic),
                  style: const TextStyle(
                    color: GamePalette.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                battleWinsLine(widget.progress.battleWins),
                style: const TextStyle(color: GamePalette.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(battlePickTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text(battlePickHint),
        const SizedBox(height: 8),
        for (final sprite in _fighters) _pickRow(sprite),
        const SizedBox(height: 16),
        const Text(battleHowItWorks),
        const SizedBox(height: 16),
        GlowButton(
          onPressed: _partyPick.isEmpty ? null : _startBattle,
          color: GamePalette.neonPink,
          child: const Text(battleStart),
        ),
      ],
    );
  }

  Widget _pickRow(SpriteDef sprite) {
    final inParty = _partyPick.contains(sprite);
    final isLead = _partyPick.isNotEmpty && _partyPick.first == sprite;
    final verdict = verdictFor(sprite, _boss);
    final verdictColor = switch (verdict) {
      BattleVerdict.favoured => GamePalette.neonGreen,
      BattleVerdict.even => GamePalette.gold,
      BattleVerdict.outmatched => GamePalette.danger,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GameCard(
        rarity: sprite.rarity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            SpriteView(sprite: sprite, size: 52, animated: inParty),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${sprite.name} • ${sprite.rarity.label}',
                    style: const TextStyle(
                      color: GamePalette.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${battleSpriteStats(sprite)}\n${battleSpriteDamage(sprite)}\n${battleSkillLine(sprite)}',
                    style: const TextStyle(
                      color: GamePalette.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    battleVerdictLabel(verdict),
                    style: TextStyle(
                      color: verdictColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                if (isLead)
                  const Chip(
                    label: Text(battleLeadLabel),
                    visualDensity: VisualDensity.compact,
                  )
                else if (inParty)
                  TextButton(
                    onPressed: () => _makeLead(sprite),
                    child: const Text(battleLeadLabel),
                  ),
                IconButton(
                  onPressed: () => _togglePartyMember(sprite),
                  icon: Icon(
                    inParty ? Icons.check_circle : Icons.add_circle_outline,
                    color: inParty
                        ? GamePalette.neonGreen
                        : GamePalette.textSecondary,
                  ),
                  tooltip: battleInPartyLabel,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersus(BuildContext context) {
    final topic = widget.progress.battleEarningTopic;
    final lead = _battle!.sprite;
    return GestureDetector(
      onTap: _enterFight,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AnimatedBuilder(
            animation: _versusController,
            builder: (context, _) {
              final t = _versusController.value;
              final slide = Curves.easeOut.transform(
                (t / 0.45).clamp(0.0, 1.0),
              );
              final vsScale = t < 0.4
                  ? 0.0
                  : Curves.elasticOut.transform(
                      ((t - 0.4) / 0.35).clamp(0.0, 1.0),
                    );
              return GameCard(
                accent: GamePalette.neonPink,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Transform.translate(
                          offset: Offset(-140 * (1 - slide), 0),
                          child: SpriteView(
                            sprite: lead,
                            size: 120,
                            animated: true,
                          ),
                        ),
                        Transform.scale(
                          scale: vsScale,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: GamePalette.gold,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: GamePalette.gold.withValues(
                                    alpha: 0.6,
                                  ),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: const Text(
                              battleVsLabel,
                              style: TextStyle(
                                color: Color(0xFF4A3200),
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(140 * (1 - slide), 0),
                          child: Transform.scale(
                            scaleX: -1,
                            child: SpriteView(
                              sprite: _boss.sprite,
                              size: 120,
                              animated: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      battleBossLine(_boss),
                      style: const TextStyle(
                        color: GamePalette.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      battleBossStats(_boss),
                      style: const TextStyle(color: GamePalette.textSecondary),
                    ),
                    if (topic != null)
                      Text(
                        battleQuestionsFrom(topic),
                        style: const TextStyle(
                          color: GamePalette.gold,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          GlowButton(
            onPressed: _enterFight,
            color: GamePalette.neonPink,
            child: const Text(battleSkipLabel),
          ),
        ],
      ),
    );
  }

  double _displayHp(int pre, int post, int maxHp) {
    if (!_animating) return post.toDouble();
    final t = Curves.easeOut.transform(_roundController.value);
    return pre + (post - pre) * t;
  }

  Widget _buildFight(BuildContext context) {
    final battle = _battle!;
    final sprite = battle.sprite;
    final event = _lastEvent;
    final question = _currentQuestion;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([
            _roundController,
            _faintController,
            _swapController,
          ]),
          builder: (context, _) {
            final playerDisplay = _displayHp(
              _prePlayerHp,
              battle.playerHp,
              battle.playerHpMax,
            );
            final enemyDisplay = _displayHp(
              _preEnemyHp,
              battle.enemyHp,
              _boss.maxHp,
            );
            final t = _roundController.value;
            final shake = _animating && t > 0.35 && t < 0.85
                ? sin(t * 55) * 3.5 * (1 - t)
                : 0.0;
            final signature = event?.signatureFired ?? false;
            final punch = _animating && signature && t > 0.3 && t < 0.75
                ? 1 + 0.14 * sin((t - 0.3) / 0.45 * pi)
                : 1.0;
            final swapSlide = _swapping
                ? Curves.easeOut.transform(_swapController.value)
                : 1.0;
            return Transform.translate(
              offset: Offset(shake, 0),
              child: GameCard(
                accent: GamePalette.neonPink,
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _fighterColumn(
                            sprite: sprite,
                            name: sprite.name,
                            hp: playerDisplay.round(),
                            maxHp: battle.playerHpMax,
                            isPlayer: true,
                            event: event,
                            animState: _playerAnim,
                            animToken: _playerToken,
                            punch: event?.playerAttacked == true ? punch : 1.0,
                            slideIn: swapSlide,
                            fainted: battle.active.fainted,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 36),
                          child: Text(
                            battleVsLabel,
                            style: TextStyle(
                              color: GamePalette.gold,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _fighterColumn(
                            sprite: _boss.sprite,
                            name: _boss.name,
                            hp: enemyDisplay.round(),
                            maxHp: _boss.maxHp,
                            isPlayer: false,
                            event: event,
                            animState: _bossAnim,
                            animToken: _bossToken,
                            punch: event?.playerAttacked == false ? punch : 1.0,
                            slideIn: 1.0,
                            fainted: battle.enemyHp <= 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _partyStrip(battle),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          _mustSwap
                              ? battleChooseFighterText
                              : event == null
                              ? battleHowItWorks
                              : event.playerAttacked
                              ? battlePlayerHitLine(sprite, event)
                              : battleBossHitLine(_boss, sprite, event),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: GamePalette.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    if (_busy)
                      Align(
                        alignment: Alignment.centerRight,
                        child: GlowButton(
                          onPressed: _skipAnimation,
                          color: GamePalette.neonViolet,
                          child: const Text(battleSkipLabel),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        CompanionBar(
          progress: widget.progress,
          sprite: sprite,
          skillEnabled: _skillEnabled,
          onSkill: _activateSkill,
          swapEnabled: _swapAllowed,
          onSwap: _swapFighter,
          note: _skillButtonNote,
        ),
        const SizedBox(height: 16),
        Text(
          '$battleRoundLabel $_roundNumber • ${question.topic}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        GameCard(
          accent: GamePalette.neonCyan,
          child: Text(
            question.question,
            style: const TextStyle(
              color: GamePalette.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.3,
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
          nextEnabled: !_busy && !_mustSwap,
          hiddenOptions: _skill.hiddenOptions,
          skillHintSteps: _skill.hintSteps,
          skillAssisted: _skill.assisted,
          extraAttemptCharges: _skill.extraCharges,
          onExtraAttemptUsed: () => setState(() {}),
          onAttempt: () => setState(() => _attempted = true),
        ),
      ],
    );
  }

  Widget _partyStrip(BattleState battle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < battle.party.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: i == battle.activeIndex
                          ? GamePalette.neonGreen
                          : GamePalette.panelBorder,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: SpriteView(
                    sprite: battle.party[i].sprite,
                    size: 36,
                    locked: battle.party[i].fainted,
                  ),
                ),
                Text(
                  battle.party[i].fainted
                      ? battleFaintedLabel
                      : '${battle.party[i].hp}',
                  style: TextStyle(
                    color: battle.party[i].fainted
                        ? GamePalette.danger
                        : GamePalette.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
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
    required SpriteAnimState animState,
    required int animToken,
    required double punch,
    required double slideIn,
    required bool fainted,
  }) {
    final defending = event != null && event.playerAttacked != isPlayer;
    final damage = event?.damage ?? 0;
    final signature = event?.signatureFired ?? false;
    final t = _roundController.value;
    final damageVisible = _animating && defending && damage > 0 && t > 0.35;
    final damageOpacity = damageVisible
        ? (t < 0.5
                  ? (t - 0.35) / 0.15
                  : t > 0.85
                  ? (1 - t) / 0.15
                  : 1.0)
              .clamp(0.0, 1.0)
        : 0.0;
    final fraction = maxHp == 0 ? 0.0 : hp / maxHp;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(isPlayer ? -60 * (1 - slideIn) : 0, 0),
              child: Transform.scale(
                scale: punch,
                child: isPlayer
                    ? SpriteView(
                        sprite: sprite,
                        size: 96,
                        animated: true,
                        animState: animState,
                        animToken: animToken,
                        settled: _spritesSettled,
                      )
                    : Transform.scale(
                        scaleX: -1,
                        child: SpriteView(
                          sprite: sprite,
                          size: 96,
                          animated: true,
                          animState: animState,
                          animToken: animToken,
                          settled: _spritesSettled,
                        ),
                      ),
              ),
            ),
            if (damageVisible)
              Positioned(
                top: 0,
                child: Opacity(
                  opacity: damageOpacity,
                  child: Transform.translate(
                    offset: Offset(0, -18 * t),
                    child: Text(
                      '$damage',
                      style: TextStyle(
                        color: signature
                            ? GamePalette.gold
                            : GamePalette.danger,
                        fontSize: signature ? 34 : 26,
                        fontWeight: FontWeight.w900,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GamePalette.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        MeterBar(
          fraction: fraction,
          color: fraction > 0.35 ? GamePalette.neonGreen : GamePalette.danger,
          height: 12,
        ),
        const SizedBox(height: 2),
        Text(
          'HP $hp / $maxHp',
          style: const TextStyle(color: GamePalette.textSecondary),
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
        GameCard(
          accent: battle.won ? GamePalette.gold : GamePalette.danger,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SpriteView(
                    sprite: sprite,
                    size: 110,
                    animated: true,
                    animState: battle.won
                        ? SpriteAnimState.victory
                        : SpriteAnimState.faint,
                    animToken: 1,
                    settled: !battle.won,
                    locked: !battle.won,
                  ),
                  const SizedBox(width: 16),
                  Transform.scale(
                    scaleX: -1,
                    child: SpriteView(
                      sprite: _boss.sprite,
                      size: 110,
                      animated: true,
                      animState: battle.won
                          ? SpriteAnimState.faint
                          : SpriteAnimState.victory,
                      animToken: 1,
                      settled: battle.won,
                      locked: battle.won,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                battle.won ? battleVictoryTitle : battleDefeatTitle,
                style: const TextStyle(
                  color: GamePalette.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                battle.won
                    ? '${sprite.name} beat ${_boss.name} in ${battle.rounds} rounds. ${battleWinsLine(widget.progress.battleWins)}'
                    : '${_boss.name} still stands after ${battle.rounds} rounds.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: GamePalette.textSecondary),
              ),
              const SizedBox(height: 12),
              _partyStrip(battle),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          battle.won ? battleVictoryCredit : battleDefeatNote,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        GlowButton(onPressed: _finish, child: const Text(battleDone)),
      ],
    );
  }
}
