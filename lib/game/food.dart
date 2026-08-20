import 'dart:math';

enum FoodType {
  normal,
  trash,
  golden,
}

const List<String> normalAssets = [
  'assets/food/fd1.png',
  'assets/food/fd2.png',
  'assets/food/fd3.png',
  'assets/food/fd4.png',
  'assets/food/fd5.png',
  'assets/food/fd6.png',
];

const List<String> trashAssets = [
  'assets/food/trash1.png',
  'assets/food/trash2.png',
  'assets/food/trash3.png',
];

const List<String> goldenAssets = [
  'assets/food/gd1.png',
  'assets/food/gd2.png',
];

class Food {
  double x = 100;
  double y = -50;

  FoodType type = FoodType.normal;
  String assetPath = 'assets/food/fd1.png';

  final Random random = Random();

  void reset(double maxWidth,
      {required bool isEndless, bool forceNoTrash = false, double? yOffset}) {
    x = 10 + (random.nextDouble() * (maxWidth - 132));
    y = yOffset ?? -120;

    List<String> pool;
    if (forceNoTrash) {
      pool = [...normalAssets];
      if (isEndless) {
        pool.addAll(goldenAssets);
      }
    } else {
      pool = [...normalAssets, ...trashAssets];
      if (isEndless) {
        pool.addAll(goldenAssets);
      }
    }

    final String selectedAsset = pool[random.nextInt(pool.length)];
    assetPath = selectedAsset;

    if (normalAssets.contains(selectedAsset)) {
      type = FoodType.normal;
    } else if (trashAssets.contains(selectedAsset)) {
      type = FoodType.trash;
    } else if (goldenAssets.contains(selectedAsset)) {
      type = FoodType.golden;
    }
  }
}
