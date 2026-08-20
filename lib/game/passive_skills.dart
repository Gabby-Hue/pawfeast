import 'package:flutter/material.dart';

/// Enum representing the source of damage taken by the player.
enum DamageSource {
  trash,
  miss,
}

/// The result returned by a passive skill when food is eaten.
class PassiveFoodResult {
  final int extraScore;
  final int healAmount;
  final int extraCampaignProgress;
  final String? popupText;
  final bool isGoldenPopup;

  const PassiveFoodResult({
    this.extraScore = 0,
    this.healAmount = 0,
    this.extraCampaignProgress = 0,
    this.popupText,
    this.isGoldenPopup = false,
  });
}

/// The result returned by a passive skill when damage is triggered.
class PassiveDamageResult {
  final bool blockDamage;
  final int newHp;
  final String? popupText;
  final bool isGoldenPopup;

  const PassiveDamageResult({
    this.blockDamage = false,
    this.newHp = -1,
    this.popupText,
    this.isGoldenPopup = false,
  });
}

/// Base class for all modular cat passive skills.
abstract class CatPassive {
  String get id;
  String get name;
  String get description;

  /// Resets the passive skill's progress/state when starting a new run.
  void reset();

  /// The character's maximum HP attribute.
  int get maxHP => 3;

  /// Modifies the initial HP at the start of a run.
  int modifyInitialHP(int baseHp) => maxHP;

  /// Modifies the maximum HP of the character.
  int modifyMaxHP(int baseMaxHp) => maxHP;

  /// Returns the score multiplier for this cat.
  double get scoreMultiplier => 1.0;

  /// Returns the campaign progress gain per food collected.
  int get campaignProgressPerFood => 1;

  /// Gets whether a custom shield (like Beginner's Luck) is currently active.
  bool get isShieldActive => false;

  /// Returns whether the glow indicator for this passive is active.
  bool get isGlowActive => false;

  /// The color of the glow effect around the passive button.
  Color get glowColor => const Color(0xFFFFD63D);

  /// Hook triggered whenever food (normal or golden) is eaten.
  PassiveFoodResult onFoodEaten(
    bool isGolden,
    int currentHp,
    int maxHp, {
    bool isCampaign = false,
  }) =>
      const PassiveFoodResult();

  /// Hook triggered whenever damage is about to be taken (from trash or miss).
  PassiveDamageResult onDamage(int currentHp, DamageSource source) =>
      const PassiveDamageResult();
}

/// Fallback passive for cats with no special ability (or default).
class DefaultPassive extends CatPassive {
  @override
  String get id => 'default';
  @override
  String get name => '';
  @override
  String get description => '';

  @override
  void reset() {}
}

/// White Cat Skill: Beginner's Luck
/// The first time the player collides with a trash object during a run, instead of taking damage,
/// consume the passive and immediately grant a one-hit shield.
/// The shield blocks the next source of damage, whether from trash or a missed food.
/// After the shield is consumed, the passive cannot activate again during that run.
class BeginnersLuckPassive extends CatPassive {
  @override
  String get id => 'white';
  @override
  String get name => "Beginner's Luck";
  @override
  String get description =>
      "First trash hit grants a shield. Blocks next damage source once.";

  bool _hasTrashShield = false;
  bool _trashShieldUsed = false;

  @override
  int get maxHP => 3;

  @override
  double get scoreMultiplier => 1.0;

  @override
  bool get isShieldActive => _hasTrashShield;

  @override
  bool get isGlowActive => _hasTrashShield;

  @override
  Color get glowColor => const Color(0xFF3EE6FF); // Cyan shield color

  @override
  void reset() {
    _hasTrashShield = false;
    _trashShieldUsed = false;
  }

  @override
  PassiveDamageResult onDamage(int currentHp, DamageSource source) {
    // If the one-hit shield is active, it blocks this damage (trash or miss) and breaks.
    if (_hasTrashShield) {
      _hasTrashShield = false;
      return const PassiveDamageResult(
        blockDamage: true,
        popupText: "SHIELD BROKEN",
        isGoldenPopup: false,
      );
    }

    // First collision with trash triggers the shield.
    if (source == DamageSource.trash && !_trashShieldUsed) {
      _hasTrashShield = true;
      _trashShieldUsed = true;
      return const PassiveDamageResult(
        blockDamage: true,
        popupText: "SHIELD ACTIVE!",
        isGoldenPopup: true,
      );
    }

    return const PassiveDamageResult();
  }
}

/// Orange Cat Skill: Snack Bonus
/// Every 12 food items eaten, instantly gain an additional 300 score.
/// The food counter resets after awarding the bonus.
/// This bonus is independent of the normal score gained from food.
class SnackBonusPassive extends CatPassive {
  @override
  String get id => 'orange';
  @override
  String get name => "Snack Bonus";
  @override
  String get description =>
      "Every 12 food eaten grants +300 score (Endless) or +3 progress (Campaign).";

  int _foodCounter = 0;

  @override
  int get maxHP => 4;

  @override
  double get scoreMultiplier => 2.0;

  @override
  Color get glowColor => const Color(0xFFFFB827); // Orange snack color

  @override
  void reset() {
    _foodCounter = 0;
  }

  @override
  PassiveFoodResult onFoodEaten(
    bool isGolden,
    int currentHp,
    int maxHp, {
    bool isCampaign = false,
  }) {
    _foodCounter++;
    if (_foodCounter >= 12) {
      _foodCounter = 0;
      if (isCampaign) {
        return const PassiveFoodResult(
          extraCampaignProgress: 3,
          popupText: "+3 PROGRESS",
          isGoldenPopup: true,
        );
      } else {
        return const PassiveFoodResult(
          extraScore: 300,
          popupText: "+300 BONUS",
          isGoldenPopup: true,
        );
      }
    }
    return const PassiveFoodResult();
  }
}

/// Black Cat Skill: Second Chance
/// When the cat's health reaches 0 for the first time in a run, immediately revive with 1 HP.
/// This can only happen once per run.
class SecondChancePassive extends CatPassive {
  @override
  String get id => 'black';
  @override
  String get name => "Second Chance";
  @override
  String get description =>
      "Revive with 1 HP when health hits 0 (once per run).";

  bool _hasRevived = false;

  @override
  int get maxHP => 3;

  @override
  double get scoreMultiplier => 1.5;

  @override
  bool get isGlowActive => _hasRevived;

  @override
  Color get glowColor => const Color(0xFFFF5D65); // Red heart/revive color

  @override
  void reset() {
    _hasRevived = false;
  }

  @override
  PassiveDamageResult onDamage(int currentHp, DamageSource source) {
    // Revive triggers when current HP would drop to 0.
    // In our damage logic, we call onDamage before decrementing hunger.
    // If hunger is 1, damage would reduce it to 0.
    if (currentHp <= 1 && !_hasRevived) {
      _hasRevived = true;
      return const PassiveDamageResult(
        blockDamage: true,
        newHp: 1,
        popupText: "REVIVED!",
        isGoldenPopup: true,
      );
    }
    return const PassiveDamageResult();
  }
}

/// Maine Coon Skill: Big Appetite
/// Restore 1 HP every time the player successfully eats 15 food items.
/// - Cannot exceed the character's maximum health.
/// - The food counter resets after each heal.
class BigAppetitePassive extends CatPassive {
  @override
  String get id => 'maine';
  @override
  String get name => "Big Appetite";
  @override
  String get description =>
      "Eat 15 food to restore 1 HP (up to max health).";

  int _foodCounter = 0;

  @override
  int get maxHP => 5;

  @override
  double get scoreMultiplier => 2.5;

  @override
  Color get glowColor => const Color(0xFF9DFA25); // Green health color

  @override
  void reset() {
    _foodCounter = 0;
  }

  @override
  PassiveFoodResult onFoodEaten(
    bool isGolden,
    int currentHp,
    int maxHp, {
    bool isCampaign = false,
  }) {
    _foodCounter++;

    // If at max health, cap the food counter at 15.
    // This allows the next food eaten after taking damage to trigger the heal immediately.
    if (currentHp >= maxHp) {
      if (_foodCounter > 15) {
        _foodCounter = 15;
      }
      return const PassiveFoodResult();
    }

    if (_foodCounter >= 15) {
      _foodCounter = 0;
      return const PassiveFoodResult(
        healAmount: 1,
        popupText: "+1 HP",
        isGoldenPopup: true,
      );
    }

    return const PassiveFoodResult();
  }
}

/// Persian Cat Skill: Glass Cannon
/// This cat always has only 1 maximum HP, regardless of upgrades.
/// In exchange, it permanently gains a 3x score multiplier.
/// The multiplier affects every score gained.
class GlassCannonPassive extends CatPassive {
  @override
  String get id => 'persia';
  @override
  String get name => "Glass Cannon";
  @override
  String get description =>
      "Permanently has 1 HP. Gain 3x score (Endless) or 3x progress per food (Campaign).";

  @override
  int get maxHP => 1;

  @override
  double get scoreMultiplier => 3.0;

  @override
  int get campaignProgressPerFood => 3;

  @override
  bool get isGlowActive => true; // Persia ability always glows

  @override
  Color get glowColor => const Color(0xFFE5A91A); // Golden multiplier color

  @override
  void reset() {}
}

/// Manager/Registry class for all passive skills.
class PassiveSkillManager {
  PassiveSkillManager._();

  static final Map<String, CatPassive> _passives = {
    'white': BeginnersLuckPassive(),
    'orange': SnackBonusPassive(),
    'black': SecondChancePassive(),
    'maine': BigAppetitePassive(),
    'persia': GlassCannonPassive(),
  };

  /// Returns the registered passive skill for a given character ID.
  static CatPassive getPassiveFor(String characterId) {
    return _passives[characterId] ?? DefaultPassive();
  }

  /// Resets all passive skill states (useful at startup or before runs).
  static void resetAll() {
    for (final passive in _passives.values) {
      passive.reset();
    }
  }
}
