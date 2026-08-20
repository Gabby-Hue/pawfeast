class StageConfig {
  final int targetScore;
  final double speedMultiplier;
  final int rewardCoins;

  const StageConfig({
    required this.targetScore,
    required this.speedMultiplier,
    required this.rewardCoins,
  });
}

const List<StageConfig> stagesConfig = [
  StageConfig(
    targetScore: 15,
    speedMultiplier: 1.0,
    rewardCoins: 200,
  ),
  StageConfig(
    targetScore: 25,
    speedMultiplier: 1.35,
    rewardCoins: 300,
  ),
  StageConfig(
    targetScore: 35,
    speedMultiplier: 1.7,
    rewardCoins: 400,
  ),
  StageConfig(
    targetScore: 40,
    speedMultiplier: 1.9,
    rewardCoins: 500,
  ),
  StageConfig(
    targetScore: 45,
    speedMultiplier: 2.1,
    rewardCoins: 600,
  ),
  StageConfig(
    targetScore: 50,
    speedMultiplier: 2.3,
    rewardCoins: 700,
  ),
  StageConfig(
    targetScore: 55,
    speedMultiplier: 2.5,
    rewardCoins: 800,
  ),
  StageConfig(
    targetScore: 60,
    speedMultiplier: 2.7,
    rewardCoins: 900,
  ),
  StageConfig(
    targetScore: 70,
    speedMultiplier: 3.0,
    rewardCoins: 1000,
  ),
];

class CampaignProgress {
  static List<int> stageStars = List.filled(9, 0); // 0 means not cleared

  static int bestStarsFor(int index) {
    if (index < 0 || index >= stageStars.length) return 0;
    return stageStars[index];
  }

  static bool isUnlocked(int index) {
    if (index == 0) return true;
    if (index < 0 || index >= stageStars.length) return false;
    return stageStars[index - 1] > 0;
  }

  static void saveStars(int index, int stars) {
    if (index >= 0 && index < stageStars.length) {
      if (stars > stageStars[index]) {
        stageStars[index] = stars;
      }
    }
  }
}
