// The companion sprite on the journey: picker, skill
// button, swap button, point bank, and clean streak meter,
// shared by home, practice, and battle screens. The
// companion skill button spends skill points; swapping is
// only ever offered between questions, never mid question.
// All user facing text avoids dashes, per the family rule.

import 'package:flutter/material.dart';

import '../services.dart';
import '../sprite_skills.dart';
import '../sprites/catalog.dart';
import '../sprites/sprite_view.dart';
import '../theme/game_theme.dart';

const String companionTitle = 'Companion';
const String companionPickTitle = 'Choose your companion';
const String companionCurrentLabel = 'Your companion';
const String swapLabel = 'Swap';
const String swapTooltip = 'Swap sprite';
const String pointsLabel = 'Points';
const String noCompanionText =
    'Earn your first sprite to bring a companion along.';
const String skillArmedText = 'Second Chance armed for this question.';
const String skillNotEnoughText = 'Not enough points yet.';

String pointsText(int points) => '$pointsLabel: $points';

String companionSkillLine(SpriteDef sprite) =>
    '${sprite.skillKind.label} · ${sprite.skillKind.cost == 1 ? '1 pt' : '${sprite.skillKind.cost} pts'}';

String companionStatsLine(SpriteDef sprite) =>
    'Strength ${sprite.strength} • Defense ${sprite.defense} • HP ${sprite.hp} • Power ${sprite.power}';

/// Per question skill state shared by practice and battle:
/// armed Second Chance charges, Hint effects, and whether
/// the question counts as skill assisted. Shield and Mend
/// never mark a question assisted.
class SkillState {
  int extraCharges = 0;
  bool assisted = false;
  Set<String> hiddenOptions = {};
  List<String> hintSteps = [];

  void resetQuestion() {
    extraCharges = 0;
    assisted = false;
    hiddenOptions = {};
    hintSteps = [];
  }
}

/// Open the companion picker. Earned sprites only, with
/// stats and skill shown. Tapping one sets the companion.
Future<void> showCompanionPicker(
  BuildContext context,
  ProgressService progress,
) async {
  final ranked = progress.rankedSprites;
  if (ranked.isEmpty) return;
  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text(companionPickTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final sprite in ranked)
                Card(
                  color: sprite.id == progress.companionSprite?.id
                      ? GamePalette.panelLight
                      : GamePalette.panel,
                  child: ListTile(
                    leading: SpriteView(sprite: sprite, size: 48),
                    title: Text('${sprite.name} • ${sprite.rarity.label}'),
                    subtitle: Text(
                      '${companionStatsLine(sprite)}\n${companionSkillLine(sprite)}',
                    ),
                    trailing: sprite.id == progress.companionSprite?.id
                        ? const Icon(
                            Icons.check_circle,
                            color: GamePalette.neonGreen,
                          )
                        : null,
                    onTap: () async {
                      await progress.setCompanionSprite(sprite.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      );
    },
  );
}

/// The companion strip on practice and battle screens: the
/// sprite, its skill button with cost, the swap button, the
/// point bank, and the clean streak meter.
class CompanionBar extends StatelessWidget {
  final ProgressService progress;
  final SpriteDef? sprite;
  final bool skillEnabled;
  final VoidCallback? onSkill;
  final bool swapEnabled;
  final VoidCallback? onSwap;
  final SpriteAnimState spriteAnimState;
  final int spriteAnimToken;
  final String? note;

  const CompanionBar({
    super.key,
    required this.progress,
    required this.sprite,
    required this.skillEnabled,
    required this.onSkill,
    required this.swapEnabled,
    required this.onSwap,
    this.spriteAnimState = SpriteAnimState.idle,
    this.spriteAnimToken = 0,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final current = sprite;
    return GameCard(
      rarity: current?.rarity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (current != null)
                SpriteView(
                  sprite: current,
                  size: 56,
                  animated: true,
                  animState: spriteAnimState,
                  animToken: spriteAnimToken,
                )
              else
                const Icon(
                  Icons.auto_awesome,
                  size: 40,
                  color: GamePalette.textMuted,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      current == null ? companionTitle : current.name,
                      style: const TextStyle(
                        color: GamePalette.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      current == null
                          ? noCompanionText
                          : '${current.rarity.label} • ${current.skillKind.label}',
                      style: TextStyle(
                        color:
                            current?.rarity.color ?? GamePalette.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: swapEnabled ? onSwap : null,
                icon: const Icon(Icons.swap_horiz, size: 20),
                label: const Text(swapLabel),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: current == null
                    ? const SizedBox.shrink()
                    : GlowButton(
                        onPressed: skillEnabled ? onSkill : null,
                        color: current.rarity.color,
                        child: Text(skillButtonLabel(current.skillKind)),
                      ),
              ),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: 6),
            Text(
              note!,
              style: const TextStyle(
                color: GamePalette.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PointsPips(points: progress.skillPoints),
                  const SizedBox(width: 6),
                  Text(
                    pointsText(progress.skillPoints),
                    style: const TextStyle(
                      color: GamePalette.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              StreakMeter(streak: progress.cleanStreak),
            ],
          ),
        ],
      ),
    );
  }
}

/// Every user facing string here, for the no dash test.
List<String> allCompanionStrings() {
  final sample = spriteCatalog.first;
  return [
    companionTitle,
    companionPickTitle,
    companionCurrentLabel,
    swapLabel,
    swapTooltip,
    pointsLabel,
    noCompanionText,
    skillArmedText,
    skillNotEnoughText,
    pointsText(3),
    companionSkillLine(sample),
    companionStatsLine(sample),
  ];
}
