part of game_screen;

class _GameOverPopup extends StatelessWidget {
  const _GameOverPopup({
    required this.score,
    required this.bestScore,
    required this.earnedCoins,
    required this.isNewBest,
    required this.sadPetAsset,
    required this.onRetry,
    required this.onHome,
  });

  final int score;
  final int bestScore;
  final int earnedCoins;
  final bool isNewBest;
  final String sadPetAsset;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 330,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Badan utama popup.
          Container(
            margin: const EdgeInsets.only(top: 39),
            padding: const EdgeInsets.fromLTRB(15, 49, 15, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF71E7FF),
                  Color(0xFF28ADF3),
                  Color(0xFF0874D7),
                ],
                stops: [0, 0.48, 1],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF064386),
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF07519F),
                  blurRadius: 0,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x77000829),
                  blurRadius: 14,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(15, 17, 15, 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF2FCFF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF1779C5),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33004C88),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PopupPetPreview(
                    assetPath: sadPetAsset,
                    backgroundColors: const [
                      Color(0xFFF1E5FF),
                      Color(0xFFDCC4FF),
                    ],
                    borderColor: const Color(0xFFA56CE5),
                    spriteScale: 1.78,
                    spriteOffset: const Offset(0, 5),
                  ),
                  const SizedBox(height: 5),
                  const _GameHudText(
                    text: 'Still hungry...',
                    fontSize: 16,
                    fillColor: Color(0xFF456781),
                    strokeColor: Colors.transparent,
                    strokeWidth: 0,
                  ),
                  if (isNewBest) ...[
                    const SizedBox(height: 12),
                    const _NewBestBadge(),
                  ],
                  if (earnedCoins > 0) ...[
                    const SizedBox(height: 12),
                    _EndlessCoinRewardBadge(earnedCoins: earnedCoins),
                  ],
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: _GameOverStatCard(
                          label: 'SCORE',
                          value: '$score',
                          icon: Icons.star_rounded,
                          iconColor: Color(0xFFFFCA3D),
                          backgroundColor: Color(0xFFFFF0CC),
                          borderColor: Color(0xFFFFA30B),
                          darkColor: Color(0xFFA95B00),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GameOverStatCard(
                          label: 'BEST',
                          value: '$bestScore',
                          icon: Icons.emoji_events_rounded,
                          iconColor: Color(0xFFC88CFF),
                          backgroundColor: Color(0xFFF0E5FF),
                          borderColor: Color(0xFF9460DD),
                          darkColor: Color(0xFF55308E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 19),
                  _GameOverButton(
                    label: 'TRY AGAIN',
                    icon: Icons.replay_rounded,
                    type: _GameOverButtonType.retry,
                    onTap: onRetry,
                  ),
                  const SizedBox(height: 11),
                  _GameOverButton(
                    label: 'HOME',
                    icon: Icons.home_rounded,
                    type: _GameOverButtonType.home,
                    onTap: onHome,
                  ),
                ],
              ),
            ),
          ),

          // Badge judul atas.
          const Positioned(
            top: 0,
            child: _GameOverTitleBadge(),
          ),
        ],
      ),
    );
  }
}

class _EndlessCoinRewardBadge extends StatelessWidget {
  const _EndlessCoinRewardBadge({
    required this.earnedCoins,
  });

  final int earnedCoins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFE76B),
            Color(0xFFFFB719),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFB46A00),
          width: 1.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/coin-menu.png',
            width: 22,
            height: 22,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 5),
          _GameHudText(
            text: '+$earnedCoins',
            fontSize: 17,
            fillColor: Colors.white,
            strokeColor: const Color(0xFF8A4900),
            strokeWidth: 3.1,
          ),
        ],
      ),
    );
  }
}

class _GameOverTitleBadge extends StatelessWidget {
  const _GameOverTitleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 63,
      constraints: const BoxConstraints(
        minWidth: 205,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 23),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFC94A),
            Color(0xFFFFA315),
            Color(0xFFFF8700),
          ],
          stops: [0, 0.52, 1],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF975000),
          width: 2.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFB96500),
            blurRadius: 0,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x6600153A),
            blurRadius: 6,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const _GameHudText(
        text: 'FEAST OVER',
        fontSize: 27,
        fillColor: Colors.white,
        strokeColor: Color(0xFF713600),
        strokeWidth: 4.5,
      ),
    );
  }
}

class _NewBestBadge extends StatelessWidget {
  const _NewBestBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFE76B),
            Color(0xFFFFB719),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFB46A00),
          width: 1.7,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33001338),
            blurRadius: 4,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: 17,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Color(0x887B4400),
                offset: Offset(0, 1),
              ),
            ],
          ),
          SizedBox(width: 5),
          _GameHudText(
            text: 'NEW BEST!',
            fontSize: 14,
            fillColor: Colors.white,
            strokeColor: Color(0xFF8A4900),
            strokeWidth: 2.7,
          ),
        ],
      ),
    );
  }
}

class _GameOverStatCard extends StatelessWidget {
  const _GameOverStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.darkColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final Color darkColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: Stack(
        children: [
          Positioned(
            top: 5,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: darkColor,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 5,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: borderColor,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 27,
                    color: iconColor,
                    shadows: [
                      Shadow(
                        color: darkColor.withOpacity(0.38),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: TextStyle(
                      height: 1,
                      fontFamily: 'Fredoka',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  _GameHudText(
                    text: value,
                    fontSize: 23,
                    fillColor: Colors.white,
                    strokeColor: darkColor,
                    strokeWidth: 3.6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _GameOverButtonType {
  retry,
  home,
}

class _GameOverButton extends StatefulWidget {
  const _GameOverButton({
    required this.label,
    required this.icon,
    required this.type,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final _GameOverButtonType type;
  final VoidCallback onTap;

  @override
  State<_GameOverButton> createState() => _GameOverButtonState();
}

class _GameOverButtonState extends State<_GameOverButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;

    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRetry = widget.type == _GameOverButtonType.retry;

    final colors = isRetry
        ? const [
            Color(0xFFB5FF3C),
            Color(0xFF61DD00),
            Color(0xFF2DA600),
          ]
        : const [
            Color(0xFFFFCD50),
            Color(0xFFFFA60E),
            Color(0xFFE98600),
          ];

    final darkColor =
        isRetry ? const Color(0xFF176D00) : const Color(0xFF965200);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        AudioManager.playButton();
        widget.onTap();
      },
      child: SizedBox(
        width: double.infinity,
        height: 61,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              left: 1,
              right: 1,
              top: 6,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: darkColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44001235),
                      blurRadius: 5,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 75),
              curve: Curves.easeOut,
              left: 0,
              right: 0,
              top: _pressed ? 5 : 0,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                    stops: const [0, 0.52, 1],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: darkColor,
                    width: 2.2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 5,
                      height: 17,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.icon,
                          size: 26,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: darkColor.withOpacity(0.65),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        const SizedBox(width: 7),
                        _GameHudText(
                          text: widget.label,
                          fontSize: 21,
                          fillColor: Colors.white,
                          strokeColor: darkColor,
                          strokeWidth: 3.7,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageFailedPopup extends StatelessWidget {
  const _StageFailedPopup({
    required this.stageNumber,
    required this.currentProgress,
    required this.targetProgress,
    required this.sadPetAsset,
    required this.onRetry,
    required this.onStageSelection,
  });

  final int stageNumber;
  final int currentProgress;
  final int targetProgress;
  final String sadPetAsset;
  final VoidCallback onRetry;
  final VoidCallback onStageSelection;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 330,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 39),
            padding: const EdgeInsets.fromLTRB(15, 50, 15, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF71E7FF),
                  Color(0xFF29AEF3),
                  Color(0xFF0874D7),
                ],
                stops: [0, 0.48, 1],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF064386),
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF07519F),
                  blurRadius: 0,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x77000829),
                  blurRadius: 14,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FCFF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF1779C5),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33004C88),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PopupPetPreview(
                    assetPath: sadPetAsset,
                    backgroundColors: const [
                      Color(0xFFF1E5FF),
                      Color(0xFFDCC4FF),
                    ],
                    borderColor: const Color(0xFFA56CE5),
                    spriteScale: 1.78,
                    spriteOffset: const Offset(0, 5),
                  ),
                  const SizedBox(height: 5),
                  _GameHudText(
                    text: 'STAGE $stageNumber',
                    fontSize: 15,
                    fillColor: const Color(0xFF5B7590),
                    strokeColor: Colors.transparent,
                    strokeWidth: 0,
                  ),
                  const SizedBox(height: 4),
                  const SizedBox(height: 13),
                  _FailedProgressCard(
                    current: currentProgress,
                    target: targetProgress,
                  ),
                  const SizedBox(height: 20),
                  _FailedActionButton(
                    label: 'TRY AGAIN',
                    icon: Icons.replay_rounded,
                    type: _FailedButtonType.retry,
                    onTap: onRetry,
                  ),
                  const SizedBox(height: 11),
                  _FailedActionButton(
                    label: 'STAGE SELECT',
                    icon: Icons.map_rounded,
                    type: _FailedButtonType.stageSelection,
                    onTap: onStageSelection,
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            top: 0,
            child: _StageFailedTitleBadge(),
          ),
        ],
      ),
    );
  }
}

class _StageFailedTitleBadge extends StatelessWidget {
  const _StageFailedTitleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 63,
      constraints: const BoxConstraints(
        minWidth: 218,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 23),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFF9365),
            Color(0xFFFF6548),
            Color(0xFFE94336),
          ],
          stops: [0, 0.52, 1],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF9E2D27),
          width: 2.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFB9332B),
            blurRadius: 0,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x6600153A),
            blurRadius: 6,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const _GameHudText(
        text: 'STAGE FAILED',
        fontSize: 26,
        fillColor: Colors.white,
        strokeColor: Color(0xFF76221F),
        strokeWidth: 4.5,
      ),
    );
  }
}

class _FailedProgressCard extends StatelessWidget {
  const _FailedProgressCard({
    required this.current,
    required this.target,
  });

  final int current;
  final int target;

  double get progress {
    if (target <= 0) return 0;

    return (current / target).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 116,
      child: Stack(
        children: [
          Positioned(
            top: 6,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFA85600),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFFFA20D),
                  width: 2.2,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 47,
                        height: 47,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFFD756),
                              Color(0xFFFF9D0B),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: const Color(0xFFA65B00),
                            width: 1.8,
                          ),
                        ),
                        child: Image.asset(
                          'assets/food.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) {
                            return const Icon(
                              Icons.restaurant_rounded,
                              size: 30,
                              color: Colors.white,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PROGRESS',
                              style: TextStyle(
                                height: 1,
                                fontFamily: 'Fredoka',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF9B5A16),
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _GameHudText(
                              text: '$current/$target',
                              fontSize: 23,
                              fillColor: Colors.white,
                              strokeColor: const Color(0xFF754000),
                              strokeWidth: 3.7,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Container(
                    height: 13,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2BD84),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFC18435),
                        width: 1.4,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: progress,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFE45E),
                                Color(0xFFFFA40D),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _FailedButtonType {
  retry,
  stageSelection,
}

class _FailedActionButton extends StatefulWidget {
  const _FailedActionButton({
    required this.label,
    required this.icon,
    required this.type,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final _FailedButtonType type;
  final VoidCallback onTap;

  @override
  State<_FailedActionButton> createState() => _FailedActionButtonState();
}

class _FailedActionButtonState extends State<_FailedActionButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;

    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final retry = widget.type == _FailedButtonType.retry;

    final colors = retry
        ? const [
            Color(0xFFB5FF3C),
            Color(0xFF61DD00),
            Color(0xFF2DA600),
          ]
        : const [
            Color(0xFFB68BFF),
            Color(0xFF8656DD),
            Color(0xFF6134B5),
          ];

    final darkColor = retry ? const Color(0xFF176D00) : const Color(0xFF48258F);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        AudioManager.playButton();
        widget.onTap();
      },
      child: SizedBox(
        width: double.infinity,
        height: 61,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              left: 1,
              right: 1,
              top: 6,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: darkColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44001235),
                      blurRadius: 5,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 75),
              curve: Curves.easeOut,
              left: 0,
              right: 0,
              top: _pressed ? 5 : 0,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                    stops: const [0, 0.52, 1],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: darkColor,
                    width: 2.2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 5,
                      height: 17,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.icon,
                          size: 25,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: darkColor.withOpacity(0.65),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        const SizedBox(width: 7),
                        _GameHudText(
                          text: widget.label,
                          fontSize: 20,
                          fillColor: Colors.white,
                          strokeColor: darkColor,
                          strokeWidth: 3.7,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageClearedPopup extends StatelessWidget {
  const _StageClearedPopup({
    required this.stageNumber,
    required this.earnedStars,
    required this.rewardCoins,
    required this.happyPetAsset,
    required this.isLastStage,
    required this.onNextStage,
    required this.onReplayStage,
    required this.onStageSelection,
  });

  final int stageNumber;
  final int earnedStars;
  final int rewardCoins;
  final String happyPetAsset;
  final bool isLastStage;
  final VoidCallback onNextStage;
  final VoidCallback onReplayStage;
  final VoidCallback onStageSelection;

  String get resultText {
    switch (earnedStars) {
      case 3:
        return 'Perfect Clear!';
      case 2:
        return 'Great Job!';
      default:
        return 'Stage Complete!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 332,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 39),
            padding: const EdgeInsets.fromLTRB(15, 50, 15, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF71E7FF),
                  Color(0xFF29AEF3),
                  Color(0xFF0874D7),
                ],
                stops: [0, 0.48, 1],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF064386),
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF07519F),
                  blurRadius: 0,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x77000829),
                  blurRadius: 14,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FCFF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF1779C5),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33004C88),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PopupPetPreview(
                    assetPath: happyPetAsset,
                    backgroundColors: const [
                      Color(0xFFE9FFF8),
                      Color(0xFFC9FFF0),
                    ],
                    borderColor: const Color(0xFF4BC8B0),
                    spriteScale: 1.78,
                    spriteOffset: const Offset(0, 5),
                  ),
                  const SizedBox(height: 5),
                  _GameHudText(
                    text: 'STAGE $stageNumber',
                    fontSize: 15,
                    fillColor: const Color(0xFF5B7590),
                    strokeColor: Colors.transparent,
                    strokeWidth: 0,
                  ),
                  const SizedBox(height: 4),
                  const SizedBox(height: 13),
                  _ClearedStarsCard(
                    earnedStars: earnedStars,
                    resultText: resultText,
                  ),
                  if (rewardCoins > 0) ...[
                    const SizedBox(height: 12),
                    _FirstClearRewardCard(
                      rewardCoins: rewardCoins,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _ClearedActionButton(
                    label: isLastStage ? 'FINISH' : 'NEXT STAGE',
                    icon: isLastStage
                        ? Icons.emoji_events_rounded
                        : Icons.arrow_forward_rounded,
                    type: _ClearedButtonType.next,
                    onTap: onNextStage,
                  ),
                  const SizedBox(height: 11),
                  _ClearedActionButton(
                    label: 'REPLAY STAGE',
                    icon: Icons.replay_rounded,
                    type: _ClearedButtonType.replay,
                    onTap: onReplayStage,
                  ),
                  const SizedBox(height: 11),
                  _ClearedActionButton(
                    label: 'STAGE SELECT',
                    icon: Icons.map_rounded,
                    type: _ClearedButtonType.stageSelection,
                    onTap: onStageSelection,
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            top: 0,
            child: _StageClearedTitleBadge(),
          ),
        ],
      ),
    );
  }
}

class _StageClearedTitleBadge extends StatelessWidget {
  const _StageClearedTitleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 63,
      constraints: const BoxConstraints(
        minWidth: 230,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 23),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF61F3D5),
            Color(0xFF28C7B2),
            Color(0xFF18A292),
          ],
          stops: [0, 0.52, 1],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF11766C),
          width: 2.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF0E897E),
            blurRadius: 0,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x6600153A),
            blurRadius: 6,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const _GameHudText(
        text: 'STAGE CLEARED!',
        fontSize: 25,
        fillColor: Colors.white,
        strokeColor: Color(0xFF0F6D65),
        strokeWidth: 4.5,
      ),
    );
  }
}

class _ClearedStarsCard extends StatelessWidget {
  const _ClearedStarsCard({
    required this.earnedStars,
    required this.resultText,
  });

  final int earnedStars;
  final String resultText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: Stack(
        children: [
          Positioned(
            top: 6,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0D8D7C),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8FFF9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF28B9A6),
                  width: 2.2,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      final filled = index < earnedStars;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Icon(
                          Icons.star_rounded,
                          size: 44,
                          color: filled
                              ? const Color(0xFFFFA300)
                              : const Color(0xFFD9DDE3),
                          shadows: [
                            Shadow(
                              color: filled
                                  ? const Color(0xFFB16400)
                                  : const Color(0xFF9BA4AF),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    resultText,
                    style: const TextStyle(
                      height: 1,
                      fontFamily: 'Fredoka',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF148E81),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Earned $earnedStars ${earnedStars == 1 ? 'Star' : 'Stars'}!',
                    style: const TextStyle(
                      height: 1,
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4E6E86),
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FirstClearRewardCard extends StatelessWidget {
  const _FirstClearRewardCard({
    required this.rewardCoins,
  });

  final int rewardCoins;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.fromLTRB(12, 7, 13, 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFA516),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFDA55),
              Color(0xFFFFAD17),
              Color(0xFFFF9300),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF9B5A00),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/coin-menu.png',
              width: 31,
              height: 31,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(width: 7),
            const _GameHudText(
              text: 'REWARD',
              fontSize: 18,
              fillColor: Colors.white,
              strokeColor: Color(0xFF855000),
              strokeWidth: 3.6,
            ),
            const SizedBox(width: 8),
            _GameHudText(
              text: 'x$rewardCoins',
              fontSize: 19,
              fillColor: Colors.white,
              strokeColor: const Color(0xFF855000),
              strokeWidth: 3.7,
            ),
          ],
        ),
      ),
    );
  }
}

enum _ClearedButtonType {
  next,
  replay,
  stageSelection,
}

class _ClearedActionButton extends StatefulWidget {
  const _ClearedActionButton({
    required this.label,
    required this.icon,
    required this.type,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final _ClearedButtonType type;
  final VoidCallback onTap;

  @override
  State<_ClearedActionButton> createState() => _ClearedActionButtonState();
}

class _ClearedActionButtonState extends State<_ClearedActionButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;
    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    late final List<Color> colors;
    late final Color darkColor;

    switch (widget.type) {
      case _ClearedButtonType.next:
        colors = const [
          Color(0xFF61F3D5),
          Color(0xFF28C7B2),
          Color(0xFF18A292),
        ];
        darkColor = const Color(0xFF11766C);
        break;
      case _ClearedButtonType.replay:
        colors = const [
          Color(0xFFFFD05A),
          Color(0xFFFFA60D),
          Color(0xFFE78300),
        ];
        darkColor = const Color(0xFF9A5600);
        break;
      case _ClearedButtonType.stageSelection:
        colors = const [
          Color(0xFFB68BFF),
          Color(0xFF8656DD),
          Color(0xFF6134B5),
        ];
        darkColor = const Color(0xFF48258F);
        break;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        AudioManager.playButton();
        widget.onTap();
      },
      child: SizedBox(
        width: double.infinity,
        height: 61,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              left: 1,
              right: 1,
              top: 6,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: darkColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44001235),
                      blurRadius: 5,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 75),
              curve: Curves.easeOut,
              left: 0,
              right: 0,
              top: _pressed ? 5 : 0,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                    stops: const [0, 0.52, 1],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: darkColor,
                    width: 2.2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 5,
                      height: 17,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.icon,
                          size: 25,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: darkColor.withOpacity(0.65),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        const SizedBox(width: 7),
                        _GameHudText(
                          text: widget.label,
                          fontSize: 20,
                          fillColor: Colors.white,
                          strokeColor: darkColor,
                          strokeWidth: 3.7,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
