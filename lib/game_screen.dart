library game_screen;

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'audio/audio_manager.dart';
import 'game/pet.dart';
import 'game/food.dart';
import 'game/campaign_manager.dart';
import 'game/game_constants.dart';
import 'game/shop_manager.dart';
import 'game/passive_skills.dart';

part 'widgets/game/game_common_widgets.dart';
part 'widgets/game/game_result_popups.dart';

enum PetState { normal, happy, sad }

enum AbilityType { magnet, shield }

class _ScorePopUp {
  final String text;
  final DateTime createdAt;
  final bool isGolden;

  _ScorePopUp({
    required this.text,
    required this.isGolden,
  }) : createdAt = DateTime.now();
}

class GameScreen extends StatefulWidget {
  final bool isCampaign;
  final int stageIndex;

  const GameScreen({
    super.key,
    this.isCampaign = false,
    this.stageIndex = 0,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Pet pet = Pet();
  final List<Food> foodsList = [];
  bool isTreatRainActive = false;
  double treatRainTimeLeftMs = 0.0;
  int lastTreatRainMilestone = 0;
  final Random random = Random();

  int score = 0;
  int campaignProgress = 0;
  double passiveAbilityGlowTimeMs = 0.0;
  late int hunger; // HP (Health Points)
  PetState petState = PetState.normal;

  Timer? timer;
  Timer? petStateTimer;

  AbilityType? activeAbility;
  double activeAbilityTimeMs = 0.0;

  final List<_ScorePopUp> scorePopUps = [];

  static int highScore = 0;
  int endlessCoinsEarned = 0;

  double screenWidth = 360;
  double screenHeight = 640;
  bool isInitialized = false;
  bool isPaused = false;

  void setPetState(PetState state) {
    if (!mounted) return;
    setState(() {
      petState = state;
    });
    petStateTimer?.cancel();
    petStateTimer = Timer(const Duration(milliseconds: 1300), () {
      if (mounted) {
        setState(() {
          petState = PetState.normal;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    AudioManager.playGameplayBgm();
    // Reset all passive states and get the active passive for this run
    PassiveSkillManager.resetAll();
    final activePassive = PassiveSkillManager.getPassiveFor(ShopManager.selectedId);
    hunger = activePassive.maxHP;
    campaignProgress = 0;
    passiveAbilityGlowTimeMs = 0.0;

    foodsList.clear();
    foodsList.add(Food());
    foodsList.add(Food());
    startGameLoop();
  }

  void startGameLoop() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || isPaused) return;

      setState(() {
        // Decrement active ability duration
        if (activeAbility != null && activeAbilityTimeMs > 0) {
          activeAbilityTimeMs -= 30;
          if (activeAbilityTimeMs <= 0) {
            activeAbilityTimeMs = 0;
            activeAbility = null;
          }
        }

        // Decrement passive ability glow duration
        if (passiveAbilityGlowTimeMs > 0) {
          passiveAbilityGlowTimeMs -= 30;
          if (passiveAbilityGlowTimeMs <= 0) {
            passiveAbilityGlowTimeMs = 0;
          }
        }

        // Prune expired popups
        final now = DateTime.now();
        scorePopUps.removeWhere(
            (p) => now.difference(p.createdAt).inMilliseconds >= 1000);

        // Adjust speed based on Campaign stage multiplier or Endless score multiplier
        double speed = 4.5;
        if (widget.isCampaign) {
          double baseSpeed = 4.5 + (score * 0.12);
          final config = stagesConfig[widget.stageIndex];
          speed = baseSpeed * config.speedMultiplier;
        } else {
          double baseSpeed = 4.5;
          double multiplier = 1.0 + 0.2 * (score ~/ 500); // 500 speed up by .2
          speed = baseSpeed * multiplier;
        }

        // Manage Treat Rain Event (Endless Mode only)
        if (!widget.isCampaign) {
          int currentMilestone;
          if (score < 2000) {
            currentMilestone = 0;
          } else if (score < 5000) {
            currentMilestone = 2000;
          } else if (score < 12000) {
            currentMilestone = 5000;
          } else if (score < 20000) {
            currentMilestone = 12000;
          } else {
            currentMilestone = (score ~/ 10000) * 10000;
          }

          if (currentMilestone > 0 &&
              currentMilestone > lastTreatRainMilestone) {
            lastTreatRainMilestone = currentMilestone;
            isTreatRainActive = true;
            treatRainTimeLeftMs = 8000.0; // 8 seconds of treat rain

            // Spawn 3 extra foods for treat rain (total 5)
            while (foodsList.length < 5) {
              final newFood = Food();
              newFood.reset(screenWidth,
                  isEndless: true,
                  forceNoTrash: true,
                  yOffset: -120.0 - (foodsList.length * 150.0));
              foodsList.add(newFood);
            }
          }

          if (isTreatRainActive) {
            treatRainTimeLeftMs -= 30;
            if (treatRainTimeLeftMs <= 0) {
              isTreatRainActive = false;
              treatRainTimeLeftMs = 0.0;
            }
          }
        }

        // Responsive position of pet (300x300 size)
        double petY = screenHeight - 265;
        double petWidth = 300;

        double foodWidth = 112.0;
        double foodHeight = 112.0;

        // Iterate over all active falling foods
        for (int i = foodsList.length - 1; i >= 0; i--) {
          final foodItem = foodsList[i];
          foodItem.y += speed;

          // Magnet Pull horizontally towards the center of the cat (pet.x + 94), ONLY for edible items
          if (activeAbility == AbilityType.magnet &&
              foodItem.type != FoodType.trash) {
            double targetX = pet.x + 94;
            foodItem.x += (targetX - foodItem.x) * 0.15;
            if (foodItem.x < 10) foodItem.x = 10;
            if (foodItem.x > screenWidth - 122) foodItem.x = screenWidth - 122;
          }

          // --- CATCH (Collision Detection for 300x300 pet size) ---
          // Cat is in the center of the 300x300 bounding box.
          // Tighter body collider to exclude the tail: margins of 90 on sides (was 65).
          // For trash objects, shrink the collision zone to prevent accidental hits.
          double leftBound = pet.x + 90;
          double rightBound = pet.x + petWidth - 90;
          double topBound = petY + 105;
          double bottomBound = petY + 225;

          if (foodItem.type == FoodType.trash) {
            leftBound = pet.x + 110;
            rightBound = pet.x + petWidth - 110;
            topBound = petY + 150;
            bottomBound = petY + 200;
          }

          bool hitX = (foodItem.x + foodWidth - 20 > leftBound &&
              foodItem.x + 20 < rightBound);
          bool hitY = (foodItem.y + foodHeight >= topBound &&
              foodItem.y <= bottomBound);

          if (hitX && hitY) {
            if (foodItem.type == FoodType.trash) {
              // Caught bad item
              if (_takeDamage(DamageSource.trash)) {
                return; // exit loop as game ended
              }
            } else {
              // Caught good food
              final activePassive = PassiveSkillManager.getPassiveFor(ShopManager.selectedId);
              final maxHP = activePassive.maxHP;

              // 1. Process food eaten passive hooks (Maine Coon & Orange Cat)
              final foodResult = activePassive.onFoodEaten(
                foodItem.type == FoodType.golden,
                hunger,
                maxHP,
                isCampaign: widget.isCampaign,
              );

              if (foodResult.healAmount > 0) {
                hunger = (hunger + foodResult.healAmount).clamp(0, maxHP);
                passiveAbilityGlowTimeMs = 2000.0;
              }

              // 2. Base score and campaign progress gain
              final double multiplier = widget.isCampaign ? 1.0 : activePassive.scoreMultiplier;

              if (widget.isCampaign) {
                const int finalFoodScore = 1;
                score += finalFoodScore;

                final int progressGained = activePassive.campaignProgressPerFood;
                campaignProgress += progressGained;

                scorePopUps.add(_ScorePopUp(
                  text: '+$progressGained',
                  isGolden: progressGained > 1,
                ));

                // 3. Process extra passive campaign progress (Orange Cat Snack Bonus)
                if (foodResult.extraCampaignProgress > 0) {
                  campaignProgress += foodResult.extraCampaignProgress;
                  scorePopUps.add(_ScorePopUp(
                    text: foodResult.popupText ?? '+${foodResult.extraCampaignProgress}',
                    isGolden: foodResult.isGoldenPopup,
                  ));
                  passiveAbilityGlowTimeMs = 2000.0;
                }
              } else {
                final int basePoints = (foodItem.type == FoodType.golden) ? 100 : 50;
                final int finalFoodScore = (basePoints * multiplier).round();

                final previousScore = score;
                score += finalFoodScore;

                scorePopUps.add(_ScorePopUp(
                  text: '+$finalFoodScore',
                  isGolden: foodItem.type == FoodType.golden || multiplier > 1.0,
                ));

                // 3. Process extra passive score (Orange Cat Snack Bonus)
                if (foodResult.extraScore > 0) {
                  final int finalExtraScore = (foodResult.extraScore * multiplier).round();
                  score += finalExtraScore;
                  scorePopUps.add(_ScorePopUp(
                    text: foodResult.popupText ?? '+$finalExtraScore',
                    isGolden: foodResult.isGoldenPopup,
                  ));
                  passiveAbilityGlowTimeMs = 2000.0;
                }

                // 4. Coins rewarding step in Endless Mode
                final int earnedCoinSteps =
                    (score ~/ GameConstants.endlessCoinScoreStep) -
                        (previousScore ~/ GameConstants.endlessCoinScoreStep);
                if (earnedCoinSteps > 0) {
                  final int earnedCoins =
                      earnedCoinSteps * GameConstants.endlessCoinReward;
                  endlessCoinsEarned += earnedCoins;
                  ShopManager.addCoins(earnedCoins);
                  AudioManager.playCoin();
                }
              }

              // Show heal popup text if applicable
              if (foodResult.popupText != null && foodResult.healAmount > 0) {
                scorePopUps.add(_ScorePopUp(
                  text: foodResult.popupText!,
                  isGolden: foodResult.isGoldenPopup,
                ));
              }

              if (!widget.isCampaign && score > highScore) {
                highScore = score;
              }

              AudioManager.playEat();
              setPetState(PetState.happy);

              // Check Campaign win condition
              if (widget.isCampaign) {
                final target = stagesConfig[widget.stageIndex].targetScore;
                if (campaignProgress >= target) {
                  timer?.cancel();
                  levelCleared();
                  return; // exit loop as campaign cleared
                }
              }
            }

            // Reset this food
            if (!widget.isCampaign &&
                foodsList.length > 2 &&
                !isTreatRainActive) {
              // Remove extra foods when Treat Rain ends and they are eaten
              foodsList.removeAt(i);
            } else {
              // Stagger the reset y slightly to make them spawn in quick succession or staggered
              double yOffset = -120.0 - (random.nextDouble() * 150.0);
              foodItem.reset(screenWidth,
                  isEndless: !widget.isCampaign,
                  forceNoTrash: isTreatRainActive,
                  yOffset: yOffset);
            }
          } else {
            // --- MISS (Food hits the floor) ---
            double floorY = screenHeight - 50;
            if (foodItem.y > floorY - 20) {
              if (foodItem.type != FoodType.trash) {
                // Missed good food
                if (_takeDamage(DamageSource.miss)) {
                  return; // exit loop as game ended
                }
              }

              // Reset this food
              if (!widget.isCampaign &&
                  foodsList.length > 2 &&
                  !isTreatRainActive) {
                // Remove extra foods when Treat Rain ends and they go off screen
                foodsList.removeAt(i);
              } else {
                double yOffset = -120.0 - (random.nextDouble() * 150.0);
                foodItem.reset(screenWidth,
                    isEndless: !widget.isCampaign,
                    forceNoTrash: isTreatRainActive,
                    yOffset: yOffset);
              }
            }
          }
        }
      });
    });
  }

  /// Unified method to process taking damage (from trash or a missed food).
  /// Returns true if the game ended (so the loop caller can return/break).
  bool _takeDamage(DamageSource source) {
    if (activeAbility == AbilityType.shield) {
      // Blocked by active ability shield. No damage taken.
      return false;
    }

    final activePassive = PassiveSkillManager.getPassiveFor(ShopManager.selectedId);
    final damageResult = activePassive.onDamage(hunger, source);

    if (damageResult.blockDamage) {
      if (damageResult.newHp > 0) {
        setState(() {
          hunger = damageResult.newHp;
        });
      }
      if (damageResult.popupText != null) {
        setState(() {
          scorePopUps.add(_ScorePopUp(
            text: damageResult.popupText!,
            isGolden: damageResult.isGoldenPopup,
          ));
        });
      }
      // Damage was blocked/handled by passive (e.g. revival, or Beginner's Luck shield)
      return false;
    }

    // Default damage behavior
    AudioManager.playMiss();
    setState(() {
      hunger--;
      setPetState(PetState.sad);
    });

    if (hunger <= 0) {
      timer?.cancel();
      if (widget.isCampaign) {
        stageFailed();
      } else {
        gameOver();
      }
      return true; // Game ended
    }
    return false;
  }

  void resetRunState(int hp) {
    // Reset all passive states and get the active passive for the new run
    PassiveSkillManager.resetAll();
    final activePassive = PassiveSkillManager.getPassiveFor(ShopManager.selectedId);

    score = 0;
    campaignProgress = 0;
    passiveAbilityGlowTimeMs = 0.0;
    hunger = activePassive.maxHP;
    petState = PetState.normal;
    endlessCoinsEarned = 0;
    isPaused = false;
    isTreatRainActive = false;
    lastTreatRainMilestone = 0;
    foodsList.clear();
    foodsList.add(Food());
    foodsList.add(Food());
    for (int i = 0; i < foodsList.length; i++) {
      foodsList[i].reset(screenWidth, isEndless: !widget.isCampaign);
      if (i > 0) {
        foodsList[i].y = -350 - (i * 200.0);
      }
    }
  }

  void levelCleared() {
    timer?.cancel();
    petStateTimer?.cancel();
    AudioManager.playWin();

    final config = stagesConfig[widget.stageIndex];
    final happyPetAsset = ShopManager.selectedCharacter.happySprite;
    final earnedStars = hunger.clamp(1, 3);
    final previousBestStars = CampaignProgress.bestStarsFor(widget.stageIndex);
    final rewardCoins = previousBestStars == 0 ? config.rewardCoins : 0;
    final isLastStage = widget.stageIndex >= stagesConfig.length - 1;
    if (rewardCoins > 0) {
      ShopManager.addCoins(rewardCoins);
      AudioManager.playCoin();
    }
    CampaignProgress.saveStars(widget.stageIndex, earnedStars);

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Stage Cleared',
      barrierColor: const Color(0xB8031744),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (dialogContext, _, __) {
        return PopScope(
          canPop: false,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: _StageClearedPopup(
                    stageNumber: widget.stageIndex + 1,
                    earnedStars: earnedStars,
                    rewardCoins: rewardCoins,
                    happyPetAsset: happyPetAsset,
                    isLastStage: isLastStage,
                    onNextStage: () {
                      Navigator.of(dialogContext).pop();

                      if (!mounted) return;

                      if (isLastStage) {
                        AudioManager.playMenuBgm();
                        Navigator.of(context).pop();
                        return;
                      }

                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GameScreen(
                            isCampaign: true,
                            stageIndex: widget.stageIndex + 1,
                          ),
                        ),
                      );
                    },
                    onReplayStage: () {
                      Navigator.of(dialogContext).pop();

                      if (!mounted) return;

                      setState(() {
                        resetRunState(widget.isCampaign ? 3 : 5);
                      });

                      startGameLoop();
                    },
                    onStageSelection: () {
                      Navigator.of(dialogContext).pop();
                      AudioManager.playMenuBgm();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, __, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.72,
              end: 1,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  void stageFailed() {
    timer?.cancel();
    petStateTimer?.cancel();
    AudioManager.playLose();

    final config = stagesConfig[widget.stageIndex];
    final currentProgress = campaignProgress;
    final targetProgress = config.targetScore;
    final sadPetAsset = ShopManager.selectedCharacter.sadSprite;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Stage Failed',
      barrierColor: const Color(0xB8031744),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (dialogContext, _, __) {
        return PopScope(
          canPop: false,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: _StageFailedPopup(
                    stageNumber: widget.stageIndex + 1,
                    currentProgress: currentProgress,
                    targetProgress: targetProgress,
                    sadPetAsset: sadPetAsset,
                    onRetry: () {
                      Navigator.of(dialogContext).pop();

                      if (!mounted) return;

                      setState(() {
                        resetRunState(widget.isCampaign ? 3 : 5);
                      });

                      startGameLoop();
                    },
                    onStageSelection: () {
                      Navigator.of(dialogContext).pop();
                      AudioManager.playMenuBgm();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, __, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.72,
              end: 1,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  void gameOver() {
    timer?.cancel();
    petStateTimer?.cancel();
    AudioManager.playLose();

    final finalScore = score;
    final finalEarnedCoins = widget.isCampaign ? 0 : endlessCoinsEarned;
    final isNewBest = finalScore > 0 && finalScore >= highScore;
    final sadPetAsset = ShopManager.selectedCharacter.sadSprite;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Game Over',
      barrierColor: const Color(0xB8031744),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (dialogContext, _, __) {
        return PopScope(
          canPop: false,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: _GameOverPopup(
                    score: finalScore,
                    bestScore: highScore,
                    earnedCoins: finalEarnedCoins,
                    isNewBest: isNewBest,
                    sadPetAsset: sadPetAsset,
                    onRetry: () {
                      Navigator.of(dialogContext).pop();

                      if (!mounted) return;

                      setState(() {
                        resetRunState(widget.isCampaign ? 3 : 5);
                      });

                      startGameLoop();
                    },
                    onHome: () {
                      Navigator.of(dialogContext).pop();
                      AudioManager.playMenuBgm();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, __, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.72,
              end: 1,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  String getFoodImage() {
    if (foodsList.isNotEmpty) {
      return foodsList.first.assetPath;
    }
    return 'assets/food/fd1.png';
  }

  Future<void> pauseGame() async {
    if (isPaused) return;

    setState(() {
      isPaused = true;
    });

    timer?.cancel();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xB0031744),
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: Dialog(
            elevation: 0,
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 42),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 310),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF69E5FF),
                      Color(0xFF27ACF2),
                      Color(0xFF0873D7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFF064487),
                    width: 3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF0751A0),
                      blurRadius: 0,
                      offset: Offset(0, 7),
                    ),
                    BoxShadow(
                      color: Color(0x7700092B),
                      blurRadius: 12,
                      offset: Offset(0, 11),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2FCFF),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: const Color(0xFF1679C8),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.pause_circle_rounded,
                        size: 64,
                        color: Color(0xFF188DDC),
                        shadows: [
                          Shadow(
                            color: Color(0x44002B61),
                            blurRadius: 4,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const _GameHudText(
                        text: 'PAUSED',
                        fontSize: 29,
                        fillColor: Colors.white,
                        strokeColor: Color(0xFF124E87),
                        strokeWidth: 4.5,
                      ),
                      const SizedBox(height: 21),
                      _PauseDialogButton(
                        label: 'RESUME',
                        icon: Icons.play_arrow_rounded,
                        isPrimary: true,
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                        },
                      ),
                      const SizedBox(height: 12),
                      _PauseDialogButton(
                        label: 'EXIT',
                        icon: Icons.home_rounded,
                        isPrimary: false,
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (ModalRoute.of(context)?.isCurrent ?? false) {
      setState(() {
        isPaused = false;
      });

      startGameLoop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activePassive = PassiveSkillManager.getPassiveFor(ShopManager.selectedId);
    final maxHP = activePassive.maxHP;

    final targetFoods =
        widget.isCampaign ? stagesConfig[widget.stageIndex].targetScore : 0;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          screenWidth = width;
          screenHeight = height;

          if (!isInitialized) {
            pet.x = (width - 300) / 2;
            for (int i = 0; i < foodsList.length; i++) {
              foodsList[i].reset(width, isEndless: !widget.isCampaign);
              if (i > 0) {
                foodsList[i].y = -350 - (i * 200.0);
              }
            }
            isInitialized = true;
          }

          // Posisi pet di atas karpet bagian bawah game.png (300x300 size, positioned lower but not touching bottom).
          final petY = height - 265;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (details) {
              if (isPaused) return;

              setState(() {
                pet.x += details.delta.dx;

                // Resize cat to 300x300.
                // Allow the cat bounding box to go off-screen by 150px on both sides to completely remove visual borders.
                const double margin = 150.0;
                const double minX = -margin;
                final double maxX = screenWidth - 300 + margin;

                if (pet.x < minX) {
                  pet.x = minX;
                }

                if (pet.x > maxX) {
                  pet.x = maxX;
                }
              });
            },
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Background game.
                Positioned.fill(
                  child: Image.asset(
                    'assets/game.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.high,
                  ),
                ),

                // Gradient tipis agar HUD lebih jelas.
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 125,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x66002B64),
                            Color(0x00002B64),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Falling food.
                ...foodsList.map((foodItem) {
                  return Positioned(
                    key: ValueKey(foodItem.hashCode),
                    left: foodItem.x,
                    top: foodItem.y,
                    child: Image.asset(
                      foodItem.assetPath,
                      width: 112,
                      height: 112,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  );
                }),

                // Treat Rain Banner Overlay
                if (isTreatRainActive)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: _TreatRainBanner(),
                      ),
                    ),
                  ),

                // Pet.
                Positioned(
                  left: pet.x,
                  top: petY,
                  width: 300,
                  height: 300,
                  child: Builder(
                    builder: (context) {
                      final character = ShopManager.selectedCharacter;

                      final assetPath = switch (petState) {
                        PetState.happy => character.happySprite,
                        PetState.sad => character.sadSprite,
                        PetState.normal => character.normalSprite,
                      };

                      return Image.asset(
                        assetPath,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        gaplessPlayback: true,
                      );
                    },
                  ),
                ),

                // Active Ability Floating Overlay
                if (activeAbility != null || activePassive.isShieldActive)
                  Positioned(
                    left: pet.x + 115, // centered on 300x300 cat
                    top: petY + 65, // floating above cat
                    width: 70,
                    height: 70,
                    child: _FloatingAbilityOverlay(
                      key: ValueKey(activeAbility ?? 'passive_shield'),
                      imagePath: activeAbility == AbilityType.magnet
                          ? 'assets/ability/magnet.png'
                          : 'assets/ability/shield.png',
                    ),
                  ),

                // Floating Score Popups Stack
                ...scorePopUps.map((popUp) {
                  final ageMs =
                      DateTime.now().difference(popUp.createdAt).inMilliseconds;
                  final agePct = (ageMs / 1000.0).clamp(0.0, 1.0);
                  final opacity = 1.0 - agePct;
                  final offsetY =
                      -agePct * 60.0; // floats upwards up to 60 pixels

                  // Text style depending on whether it's golden or not
                  final TextStyle textStyle = popUp.isGolden
                      ? const TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                          color: Color(0xFFFFD700), // Gold color
                          shadows: [
                            Shadow(
                              blurRadius: 2.0,
                              color: Color(0xFF5D4037), // Dark shadow
                              offset: Offset(1.5, 1.5),
                            ),
                            Shadow(
                              blurRadius: 2.0,
                              color: Color(0xFF5D4037),
                              offset: Offset(-1.5, 1.5),
                            ),
                          ],
                        )
                      : const TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          color: Color(
                              0xFF4CAF50), // Green for normal food / campaign progress
                          shadows: [
                            Shadow(
                              blurRadius: 2.0,
                              color: Colors.black87,
                              offset: Offset(1.5, 1.5),
                            ),
                            Shadow(
                              blurRadius: 2.0,
                              color: Colors.black87,
                              offset: Offset(-1.5, 1.5),
                            ),
                          ],
                        );

                  return Positioned(
                    key: ValueKey(popUp.createdAt.microsecondsSinceEpoch),
                    top: MediaQuery.of(context).padding.top + 70 + offsetY,
                    left: 32,
                    child: Opacity(
                      opacity: opacity,
                      child: Text(
                        popUp.text,
                        style: textStyle,
                      ),
                    ),
                  );
                }),

                // HUD.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Food progress atau score.
                          if (widget.isCampaign)
                            _FoodProgressHud(
                              current: campaignProgress,
                              target: targetFoods,
                            )
                          else
                            _ScoreHud(score: score),

                          const Spacer(),

                          _HeartHud(
                            currentHP: hunger,
                            maxHP: maxHP,
                          ),

                          const SizedBox(width: 8),

                          _PauseButton(
                            onTap: pauseGame,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Active Ability triggers column (under pause button, top-right side)
                Positioned(
                  right: 12,
                  top: MediaQuery.paddingOf(context).top + 80,
                  child: Column(
                    children: [
                      _GameAbilityButton(
                        imagePath: 'assets/ability/magnet.png',
                        count: ShopManager.magnetCount,
                        isActive: activeAbility == AbilityType.magnet,
                        secondsLeft: (activeAbilityTimeMs / 1000).ceil(),
                        onTap: () {
                          if (isPaused || hunger <= 0) return;
                          if (widget.isCampaign &&
                              score >=
                                  stagesConfig[widget.stageIndex].targetScore)
                            return;
                          if (activeAbility == AbilityType.magnet) return;
                          if (ShopManager.magnetCount > 0) {
                            setState(() {
                              ShopManager.magnetCount--;
                              activeAbility = AbilityType.magnet;
                              activeAbilityTimeMs = 20000.0;
                            });
                            AudioManager.playMagnet();
                          } else {
                            AudioManager.playButton();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Beli Magnet di Shop terlebih dahulu!'),
                                  duration: Duration(milliseconds: 1000),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          }
                        },
                      ),
                      _GameAbilityButton(
                        imagePath: 'assets/ability/shield.png',
                        count: ShopManager.shieldCount,
                        isActive: activeAbility == AbilityType.shield,
                        secondsLeft: (activeAbilityTimeMs / 1000).ceil(),
                        onTap: () {
                          if (isPaused || hunger <= 0) return;
                          if (widget.isCampaign &&
                              score >=
                                  stagesConfig[widget.stageIndex].targetScore)
                            return;
                          if (activeAbility == AbilityType.shield) return;
                          if (ShopManager.shieldCount > 0) {
                            setState(() {
                              ShopManager.shieldCount--;
                              activeAbility = AbilityType.shield;
                              activeAbilityTimeMs = 20000.0;
                            });
                            AudioManager.playShield();
                          } else {
                            AudioManager.playButton();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Beli Shield di Shop terlebih dahulu!'),
                                  duration: Duration(milliseconds: 1000),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          }
                        },
                      ),
                      _GamePassiveButton(
                        passive: activePassive,
                        isGlowing: activePassive.isGlowActive ||
                            passiveAbilityGlowTimeMs > 0,
                        onTap: () {
                          _showPassiveSkillDialog(
                            context,
                            ShopManager.selectedId,
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Label stage kecil.
                if (widget.isCampaign)
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 76,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC230067),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFB184F1),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x4400143D),
                              blurRadius: 4,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: _GameHudText(
                          text: 'STAGE ${widget.stageIndex + 1}',
                          fontSize: 14,
                          fillColor: Colors.white,
                          strokeColor: const Color(0xFF31105F),
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    petStateTimer?.cancel();
    super.dispose();
  }
}

class _FloatingAbilityOverlay extends StatefulWidget {
  const _FloatingAbilityOverlay({
    required this.imagePath,
    super.key,
  });

  final String imagePath;

  @override
  State<_FloatingAbilityOverlay> createState() =>
      _FloatingAbilityOverlayState();
}

class _FloatingAbilityOverlayState extends State<_FloatingAbilityOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: Image.asset(
        widget.imagePath,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _GameAbilityButton extends StatelessWidget {
  const _GameAbilityButton({
    required this.imagePath,
    required this.count,
    required this.isActive,
    required this.secondsLeft,
    required this.onTap,
  });

  final String imagePath;
  final int count;
  final bool isActive;
  final int secondsLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4CAF50) : const Color(0xEE23006D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? const Color(0xFF81C784) : const Color(0xFF10003E),
            width: 2.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55001131),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(2.0),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                color: count == 0 && !isActive
                    ? Colors.white.withOpacity(0.4)
                    : null,
              ),
            ),
            if (!isActive)
              Positioned(
                bottom: 1,
                right: 1,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC36),
                    borderRadius: BorderRadius.circular(5),
                    border:
                        Border.all(color: const Color(0xFF10003E), width: 0.8),
                  ),
                  child: Text(
                    'x$count',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w900,
                      fontSize: 9,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                ),
              ),
            if (isActive)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${secondsLeft}s',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TreatRainBanner extends StatefulWidget {
  const _TreatRainBanner();

  @override
  State<_TreatRainBanner> createState() => _TreatRainBannerState();
}

class _TreatRainBannerState extends State<_TreatRainBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _rotateAnimation = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotateAnimation.value,
            child: child,
          ),
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'TREAT RAIN!',
            style: TextStyle(
              fontSize: 38,
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 6.0
                ..strokeJoin = StrokeJoin.round
                ..color = const Color(0xFF5D12B4),
            ),
          ),
          const Text(
            'TREAT RAIN!',
            style: TextStyle(
              fontSize: 38,
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              color: Color(0xFFFFD700), // Gold
              shadows: [
                Shadow(
                  blurRadius: 10,
                  color: Colors.amberAccent,
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GamePassiveButton extends StatelessWidget {
  const _GamePassiveButton({
    required this.passive,
    required this.isGlowing,
    required this.onTap,
  });

  final CatPassive passive;
  final bool isGlowing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glowColor = passive.glowColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xEE4D248E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isGlowing ? glowColor : const Color(0xFF3F198C),
            width: 2.2,
          ),
          boxShadow: isGlowing
              ? [
                  BoxShadow(
                    color: glowColor.withOpacity(0.8),
                    blurRadius: 10,
                    spreadRadius: 3,
                  ),
                  BoxShadow(
                    color: glowColor.withOpacity(0.4),
                    blurRadius: 16,
                    spreadRadius: 6,
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x55001131),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: const Center(
          child: Icon(
            Icons.bolt_rounded,
            color: Colors.white,
            size: 28,
            shadows: [
              Shadow(
                color: Color(0x77000000),
                blurRadius: 2,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showPassiveSkillDialog(BuildContext parentContext, String characterId) {
  final passive = PassiveSkillManager.getPassiveFor(characterId);

  showGeneralDialog<void>(
    context: parentContext,
    barrierDismissible: true,
    barrierLabel: 'Passive Skill',
    barrierColor: const Color(0xB8001738),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (dialogContext, _, __) {
      return SafeArea(
        child: Center(
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    // Main frame.
                    Container(
                      margin: const EdgeInsets.only(top: 30),
                      padding: const EdgeInsets.fromLTRB(16, 46, 16, 20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFFEEBA), // Golden passive theme
                            Color(0xFFFFD464),
                            Color(0xFFE5A91A),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: const Color(0xFF8055D8),
                          width: 3.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF5D34B4),
                            blurRadius: 0,
                            offset: Offset(0, 8),
                          ),
                          BoxShadow(
                            color: Color(0x66000829),
                            blurRadius: 12,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF5),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFF8055D8),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          passive.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Color(0xFF5D4037),
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),

                    // Title badge.
                    Positioned(
                      top: 0,
                      child: Container(
                        height: 54,
                        constraints: const BoxConstraints(minWidth: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFB983FF),
                              Color(0xFF7850D9),
                              Color(0xFF5A31B8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFF3F198C),
                            width: 2.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF3F198C),
                              blurRadius: 0,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              color: Color(0xFFFFD63D),
                              size: 24,
                            ),
                            const SizedBox(width: 4),
                            _GameHudText(
                              text: passive.name.toUpperCase(),
                              fontSize: 18,
                              fillColor: Colors.white,
                              strokeColor: const Color(0xFF3F198C),
                              strokeWidth: 4.5,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Close button.
                    Positioned(
                      top: 42,
                      right: 12,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          AudioManager.playButton();
                          Navigator.of(dialogContext).pop();
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFF8795),
                                Color(0xFFFF4D62),
                                Color(0xFFD92C42),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFF9B2033),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );

      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.76, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
