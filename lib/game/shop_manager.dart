import 'package:flutter/foundation.dart';
import 'passive_skills.dart';

class CharacterInfo {
  final String id;
  final String name;
  final String normalSprite;
  final String happySprite;
  final String sadSprite;
  final int price;

  const CharacterInfo({
    required this.id,
    required this.name,
    required this.normalSprite,
    required this.happySprite,
    required this.sadSprite,
    required this.price,
  });

  CatPassive get passive => PassiveSkillManager.getPassiveFor(id);
}

const List<CharacterInfo> gameCharacters = [
  CharacterInfo(
    id: 'white',
    name: 'White',
    normalSprite: 'assets/pets/white/wt.png',
    happySprite: 'assets/pets/white/wt_happy.png',
    sadSprite: 'assets/pets/white/wt_sad.png',
    price: 0,
  ),
  CharacterInfo(
    id: 'orange',
    name: 'Orange',
    normalSprite: 'assets/pets/orange/og.png',
    happySprite: 'assets/pets/orange/og_happy.png',
    sadSprite: 'assets/pets/orange/og_sad.png',
    price: 800,
  ),
  CharacterInfo(
    id: 'black',
    name: 'Black',
    normalSprite: 'assets/pets/black/bl.png',
    happySprite: 'assets/pets/black/bl_happy.png',
    sadSprite: 'assets/pets/black/bl_sad.png',
    price: 800,
  ),
  CharacterInfo(
    id: 'maine',
    name: 'Maine',
    normalSprite: 'assets/pets/maine/mc.png',
    happySprite: 'assets/pets/maine/mc_happy.png',
    sadSprite: 'assets/pets/maine/mc_sad.png',
    price: 1200,
  ),
  CharacterInfo(
    id: 'persia',
    name: 'Persia',
    normalSprite: 'assets/pets/persia/ps.png',
    happySprite: 'assets/pets/persia/ps_happy.png',
    sadSprite: 'assets/pets/persia/ps_sad.png',
    price: 1000,
  ),
];

class ShopManager {
  static int _coins = 5475;
  static final ValueNotifier<int> coinsNotifier = ValueNotifier<int>(_coins);
  static List<String> unlockedIds = ['white'];
  static String selectedId = 'white';

  static int magnetCount = 0;
  static int shieldCount = 0;

  static int get coins => _coins;

  static void _setCoins(int value) {
    _coins = value < 0 ? 0 : value;
    coinsNotifier.value = _coins;
  }

  static CharacterInfo get selectedCharacter {
    return gameCharacters.firstWhere((c) => c.id == selectedId,
        orElse: () => gameCharacters[0]);
  }

  static bool isUnlocked(String id) => unlockedIds.contains(id);

  static bool buyCharacter(String id) {
    final char = gameCharacters.firstWhere((c) => c.id == id);
    if (_coins >= char.price && !isUnlocked(id)) {
      _setCoins(_coins - char.price);
      unlockedIds.add(id);
      return true;
    }
    return false;
  }

  static void selectCharacter(String id) {
    if (isUnlocked(id)) {
      selectedId = id;
    }
  }

  static bool buyMagnet() {
    if (_coins >= 200) {
      _setCoins(_coins - 200);
      magnetCount++;
      return true;
    }
    return false;
  }

  static bool buyShield() {
    if (_coins >= 500) {
      _setCoins(_coins - 500);
      shieldCount++;
      return true;
    }
    return false;
  }

  static void addCoins(int amount) {
    if (amount <= 0) return;
    _setCoins(_coins + amount);
  }
}
