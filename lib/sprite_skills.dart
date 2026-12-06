// Sprite skills and the skill points economy.
//
// Every sprite has one skill. Skills are paid for with skill
// points earned by clean answer streaks: a clean answer is
// first try correct with no retry and no skill help on that
// question. One point lands at 3 clean answers in a row, a
// second at 5, then the streak restarts, so 10 clean answers
// in a row earn points at 3, 5, 8, and 10. A wrong answer, a
// retry success, or a skill assisted answer breaks the
// streak. Shield and Mend never assist an answer, so answers
// after using them can still be clean.
//
// Costs: Hint 1, Extra attempt 1, Shield 2, Mend 2,
// Walkthrough 3. Legendary sprites pay the same cost for a
// stronger effect: Hint removes two wrong choices or shows
// two steps, Extra attempt covers two wrong resolutions,
// Shield blocks two hits, Mend restores half the battle HP,
// and Walkthrough also arms one extra attempt.
// All user facing text avoids dashes, per the family rule.

import 'models.dart';
import 'sprites/catalog.dart';

export 'sprites/catalog.dart' show SkillKind;

// The SkillKind enum lives in catalog.dart beside SpriteDef,
// so the catalog can name each sprite skill without a
// circular import.

extension SkillKindText on SkillKind {
  /// The skill name shown on buttons.
  String get label {
    switch (this) {
      case SkillKind.extraAttempt:
        return 'Second Chance';
      case SkillKind.hint:
        return 'Bright Hint';
      case SkillKind.shield:
        return 'Aegis Shield';
      case SkillKind.walkthrough:
        return 'Guided Walkthrough';
      case SkillKind.mend:
        return 'Mend';
    }
  }

  /// What the skill does, in plain words.
  String get description {
    switch (this) {
      case SkillKind.extraAttempt:
        return 'Arms one more try if an answer would end wrong. The arm expires when the question ends.';
      case SkillKind.hint:
        return 'Removes one wrong choice, or shows the first step of the working.';
      case SkillKind.shield:
        return 'Blocks the next boss hit in a boss battle.';
      case SkillKind.walkthrough:
        return 'Walks through the method step by step, then you answer the question.';
      case SkillKind.mend:
        return 'Restores battle health in a boss battle.';
    }
  }

  /// Skill points the skill costs.
  int get cost {
    switch (this) {
      case SkillKind.extraAttempt:
        return 1;
      case SkillKind.hint:
        return 1;
      case SkillKind.shield:
        return 2;
      case SkillKind.mend:
        return 2;
      case SkillKind.walkthrough:
        return 3;
    }
  }

  /// Whether the skill can help during practice. Shield and
  /// Mend only work in boss battles.
  bool get usableInPractice {
    switch (this) {
      case SkillKind.extraAttempt:
      case SkillKind.hint:
      case SkillKind.walkthrough:
        return true;
      case SkillKind.shield:
      case SkillKind.mend:
        return false;
    }
  }
}

/// Button label with the cost, such as Bright Hint with 1 pt.
String skillButtonLabel(SkillKind kind) => kind.cost == 1
    ? '${kind.label} · 1 pt'
    : '${kind.label} · ${kind.cost} pts';

/// The note under a battle only skill during practice.
String skillBattleOnlyNote(SkillKind kind) =>
    '${kind.label} works in boss battles.';

/// Whether this sprite uses the stronger Legendary form.
bool skillIsEnhanced(SpriteDef sprite) => sprite.rarity == Rarity.legendary;

/// Wrong choices a Hint removes, or working steps it shows.
int hintStrength(SpriteDef sprite) => skillIsEnhanced(sprite) ? 2 : 1;

/// Wrong resolutions one armed Extra attempt covers.
int extraAttemptStrength(SpriteDef sprite) => skillIsEnhanced(sprite) ? 2 : 1;

/// Boss hits one Shield activation blocks.
int shieldStrength(SpriteDef sprite) => skillIsEnhanced(sprite) ? 2 : 1;

/// Battle HP a Mend restores for this sprite.
int mendAmount(SpriteDef sprite) {
  final maxHp = sprite.hp * 3;
  return skillIsEnhanced(sprite)
      ? (maxHp * 0.5).round()
      : (maxHp * 0.3).round();
}

/// Pick wrong options for a Hint to remove: the first wrong
/// options in list order that are not already hidden. The
/// correct option is never picked.
List<String> hintOptionsToHide(
  MathExercise exercise, {
  required int count,
  Set<String> alreadyHidden = const {},
}) {
  final out = <String>[];
  for (final option in exercise.options) {
    if (out.length >= count) break;
    if (option == exercise.answer) continue;
    if (alreadyHidden.contains(option)) continue;
    out.add(option);
  }
  return out;
}

/// The working steps a typed Hint shows, without the final
/// answer step.
List<String> hintStepsFor(MathExercise exercise, {required int count}) {
  if (exercise.steps.isEmpty) return const [];
  final available = exercise.steps.length - 1;
  final take = count < available ? count : available;
  if (take <= 0) return [exercise.steps.first];
  return exercise.steps.take(take).toList();
}

/// Every user facing string here, for the no dash test.
List<String> allSkillStrings() {
  final out = <String>[];
  for (final kind in SkillKind.values) {
    out.add(kind.label);
    out.add(kind.description);
    out.add(skillButtonLabel(kind));
    out.add(skillBattleOnlyNote(kind));
  }
  return out;
}
