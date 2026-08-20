class GameConstants {
  const GameConstants._();

  static const int campaignHp = 3;
  static const int endlessHp = 5;

  static const Duration gameLoopInterval = Duration(milliseconds: 30);
  static const Duration petMoodDuration = Duration(milliseconds: 1300);

  static const double initialScreenWidth = 360;
  static const double initialScreenHeight = 640;

  static const double baseFallSpeed = 4.5;
  static const double fallSpeedPerScore = 0.12;

  // Ukuran area render pet. Nilai lebih besar membuat kucing terlihat besar.
  static const double petRenderWidth = 260;
  static const double petRenderHeight = 260;

  // Membolehkan bounding box pet sedikit keluar layar agar sprite yang memiliki
  // transparent padding tetap terlihat benar-benar mentok kiri dan kanan.
  static const double petLeftOverflow = 35;
  static const double petRightOverflow = 50;

  // Semakin kecil nilainya, posisi pet semakin ke bawah.
  static const double petBottomInset = 4;

  static const double petHitboxLeftPadding = 45;
  static const double petHitboxRightPadding = 45;
  static const double petHitboxTopOffset = 90;
  static const double petHitboxBottomOffset = 195;

  static const double normalFoodCollisionSize = 45;
  static const double pianoFoodCollisionSize = 70;
  static const double normalFoodRenderSize = 49;
  static const double pianoFoodRenderSize = 70;

  static const double floorBottomInset = 50;
  static const double floorMissTolerance = 20;

  static const int endlessScoreGain = 50;
  static const int endlessCoinScoreStep = 1000;
  static const int endlessCoinReward = 100;
}
