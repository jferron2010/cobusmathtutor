// Sprite collection screens and celebration dialogs.
// Owned sprites show in full colour; locked ones are dark
// silhouettes with a hint. The unlock dialog celebrates one
// sprite at a time after the question feedback, so the
// worked solution is never covered mid question.
// All user facing text avoids dashes, per the family rule.

import 'package:flutter/material.dart';

import '../services.dart';
import '../sprites/accomplishments.dart';
import '../sprites/catalog.dart';
import '../sprites/sprite_view.dart';
import 'battle.dart';

const String spritesTitle = 'My Sprites';
const String newSpriteHeading = 'New sprite!';
const String keepGoingLabel = 'Keep going';
const String seeSpritesLabel = 'See my sprites';
const String lockedName = '???';
const String notEarnedYet = 'Not earned yet';
const String howToEarnHeading = 'How to earn it';
const String earnedForHeading = 'How you earned it';
const String retroHeading = 'Sprites earned so far';
const String lockedEncouragement =
    'Keep practising. This sprite is waiting for you.';
const String statsHeading = 'Battle stats';
const String strengthLabel = 'Strength';
const String defenseLabel = 'Defense';
const String hpLabel = 'HP';
const String powerLabel = 'Power';
const String moveHeading = 'Signature move';

String collectedCountText(int owned, int total) =>
    '$owned of $total collected';

String retroSummaryText(int count) {
  return count == 1
      ? 'Your progress so far earned 1 sprite.'
      : 'Your progress so far earned $count sprites.';
}

String earnedOnText(String dateKey) {
  final parts = dateKey.split('-');
  if (parts.length != 3) return '';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final month = int.tryParse(parts[1]) ?? 1;
  final day = int.tryParse(parts[2]) ?? 1;
  return 'Earned on ${months[month - 1]} $day, ${parts[0]}';
}

/// Every user facing string here, for the no dash test.
List<String> allSpriteScreenStrings() {
  return [
    spritesTitle,
    newSpriteHeading,
    keepGoingLabel,
    seeSpritesLabel,
    lockedName,
    notEarnedYet,
    howToEarnHeading,
    earnedForHeading,
    retroHeading,
    lockedEncouragement,
    statsHeading,
    strengthLabel,
    defenseLabel,
    hpLabel,
    powerLabel,
    moveHeading,
    collectedCountText(3, 28),
    retroSummaryText(1),
    retroSummaryText(4),
    earnedOnText('2026-12-03'),
  ];
}

bool _draining = false;

/// Show celebration dialogs for every pending sprite, one
/// after another. Safe to call from several screens: a
/// second call while one is running does nothing.
Future<void> drainSpriteCelebrations(
  BuildContext context,
  ProgressService progress,
) async {
  if (_draining) return;
  _draining = true;
  try {
    while (progress.pendingCelebrations.isNotEmpty) {
      final sprite = progress.pendingCelebrations.first;
      await progress.markCelebrated(sprite.id);
      if (!context.mounted) return;
      await showSpriteUnlockDialog(context, sprite);
      if (!context.mounted) return;
    }
  } finally {
    _draining = false;
  }
}

/// The celebration for one newly earned sprite.
Future<void> showSpriteUnlockDialog(
  BuildContext context,
  SpriteDef sprite,
) {
  final accomplishment = accomplishmentById(sprite.accomplishmentId);
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        backgroundColor: spriteBackdrop,
        title: const Text(
          newSpriteHeading,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpriteView(sprite: sprite, size: 170, animated: true),
            const SizedBox(height: 12),
            Text(
              sprite.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _RarityChip(rarity: sprite.rarity),
            const SizedBox(height: 12),
            Text(
              accomplishment.earnedText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFC3CCDF), fontSize: 16),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(keepGoingLabel),
          ),
        ],
        actionsAlignment: MainAxisAlignment.center,
      );
    },
  );
}

/// The one time summary for sprites earned by progress from
/// before this version. Returns true when Cobus wants to see
/// the collection.
Future<bool> showRetroSummaryDialog(
  BuildContext context,
  int count,
) async {
  final seeCollection = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: const Text(retroHeading),
        content: Text(retroSummaryText(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(keepGoingLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(seeSpritesLabel),
          ),
        ],
      );
    },
  );
  return seeCollection ?? false;
}

class _RarityChip extends StatelessWidget {
  final Rarity rarity;

  const _RarityChip({required this.rarity});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: rarity.color, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        rarity.label,
        style: TextStyle(
          color: rarity.color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}

/// The collection: every sprite, owned in colour, locked as
/// silhouettes with hints.
class CollectionScreen extends StatelessWidget {
  final ProgressService progress;

  const CollectionScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(spritesTitle)),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                collectedCountText(
                  progress.unlockedCount,
                  spriteCatalog.length,
                ),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                masteryExplanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              _BattleCard(progress: progress),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 175,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
                itemCount: spriteCatalog.length,
                itemBuilder: (context, index) {
                  final sprite = spriteCatalog[index];
                  return _SpriteCell(
                    sprite: sprite,
                    owned: progress.isUnlocked(sprite.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SpriteDetailScreen(
                          progress: progress,
                          sprite: sprite,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BattleCard extends StatelessWidget {
  final ProgressService progress;

  const _BattleCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    final boss = progress.nextBoss;
    final available = progress.battleAvailable;
    final String subtitle;
    if (progress.unlockedCount == 0) {
      subtitle = battleCardNoSprites;
    } else if (available) {
      subtitle = '${battleCardReady(boss)}\n${battleWinsLine(progress.battleWins)}';
    } else {
      subtitle =
          '${battleCardProgress(progress.battleCorrectNeeded, boss)}\n${battleWinsLine(progress.battleWins)}';
    }
    return Card(
      color: spriteBackdrop,
      child: ListTile(
        leading: Transform.scale(
          scaleX: -1,
          child: SpriteView(sprite: boss.sprite, size: 52),
        ),
        title: const Text(
          battleCardTitle,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: available
            ? FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BattleScreen(progress: progress),
                  ),
                ),
                child: const Text(battleCardButton),
              )
            : null,
      ),
    );
  }
}

class _SpriteCell extends StatelessWidget {
  final SpriteDef sprite;
  final bool owned;
  final VoidCallback onTap;

  const _SpriteCell({
    required this.sprite,
    required this.owned,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accomplishment = accomplishmentById(sprite.accomplishmentId);
    return Material(
      color: spriteBackdrop,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: owned ? sprite.rarity.color : const Color(0xFF3A415A),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpriteView(sprite: sprite, size: 84, locked: !owned),
              const SizedBox(height: 8),
              Text(
                owned ? sprite.name : lockedName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sprite.rarity.label,
                style: TextStyle(
                  color: sprite.rarity.color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!owned) ...[
                const SizedBox(height: 6),
                Text(
                  accomplishment.hint,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9AA5C0),
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One sprite up close: a stats page. Owned sprites show
/// their battle ratings and signature move above how they
/// were earned. Locked sprites keep their stats hidden and
/// show only the silhouette and the hint.
class SpriteDetailScreen extends StatelessWidget {
  final ProgressService progress;
  final SpriteDef sprite;

  const SpriteDetailScreen({
    super.key,
    required this.progress,
    required this.sprite,
  });

  @override
  Widget build(BuildContext context) {
    final owned = progress.isUnlocked(sprite.id);
    final accomplishment = accomplishmentById(sprite.accomplishmentId);
    final dateKey = progress.unlockDateKey(sprite.id);
    return Scaffold(
      appBar: AppBar(title: Text(owned ? sprite.name : notEarnedYet)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: spriteBackdrop,
              border: Border.all(color: sprite.rarity.color, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                SpriteView(
                  sprite: sprite,
                  size: 200,
                  locked: !owned,
                  animated: true,
                ),
                const SizedBox(height: 16),
                Text(
                  owned ? sprite.name : lockedName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _RarityChip(rarity: sprite.rarity),
              ],
            ),
          ),
          if (owned) ...[
            const SizedBox(height: 20),
            Text(
              statsHeading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            _StatBar(
              label: strengthLabel,
              value: sprite.strength,
              color: const Color(0xFFFF7A2F),
            ),
            _StatBar(
              label: defenseLabel,
              value: sprite.defense,
              color: const Color(0xFF3DF2FF),
            ),
            _StatBar(
              label: hpLabel,
              value: sprite.hp,
              color: const Color(0xFF7DFF5E),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(
                  width: 86,
                  child: Text(
                    powerLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  '${sprite.power}',
                  style: TextStyle(
                    color: sprite.rarity.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              moveHeading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              sprite.moveName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sprite.moveDescription,
              style: const TextStyle(fontSize: 16),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            owned ? earnedForHeading : howToEarnHeading,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            owned ? accomplishment.earnedText : accomplishment.hint,
            style: const TextStyle(fontSize: 16),
          ),
          if (owned && dateKey != null) ...[
            const SizedBox(height: 6),
            Text(
              earnedOnText(dateKey),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (!owned) ...[
            const SizedBox(height: 12),
            const Text(
              lockedEncouragement,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ],
      ),
    );
  }
}

/// One labeled rating bar, filled to the value out of 100.
class _StatBar extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF232733),
                borderRadius: BorderRadius.circular(7),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
