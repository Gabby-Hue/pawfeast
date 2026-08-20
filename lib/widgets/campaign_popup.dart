import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';

Future<void> showCampaignStagePopup(
  BuildContext context, {
  required int stageNumber,
  required int bestStars,
  required int targetFoods,
  int currentFoods = 0,
  String foodAssetPath = 'assets/food.png',
  VoidCallback? onPlay,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0xB0031744),
    builder: (dialogContext) {
      return _CampaignStagePopup(
        stageNumber: stageNumber,
        bestStars: bestStars,
        currentFoods: currentFoods,
        targetFoods: targetFoods,
        foodAssetPath: foodAssetPath,
        onPlay: onPlay ??
            () {
              Navigator.of(dialogContext).pop();
            },
      );
    },
  );
}

class _CampaignStagePopup extends StatelessWidget {
  const _CampaignStagePopup({
    required this.stageNumber,
    required this.bestStars,
    required this.currentFoods,
    required this.targetFoods,
    required this.foodAssetPath,
    required this.onPlay,
  });

  final int stageNumber;
  final int bestStars;
  final int currentFoods;
  final int targetFoods;
  final String foodAssetPath;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 30),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 340,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Badan utama popup.
            Container(
              margin: const EdgeInsets.only(top: 35),
              padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF65E2FF),
                    Color(0xFF26A9F2),
                    Color(0xFF0874D7),
                  ],
                  stops: [0, 0.50, 1],
                ),
                borderRadius: BorderRadius.circular(23),
                border: Border.all(
                  color: const Color(0xFF064487),
                  width: 3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF044C9A),
                    blurRadius: 0,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Color(0x77000C2D),
                    blurRadius: 12,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(15, 19, 15, 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1FCFF),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: const Color(0xFF1476C4),
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3300508C),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StageStars(
                      bestStars: bestStars,
                    ),
                    const SizedBox(height: 17),
                    SizedBox(
                      width: double.infinity,
                      child: _ObjectiveCard(
                        currentFoods: currentFoods,
                        targetFoods: targetFoods,
                        foodAssetPath: foodAssetPath,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _PlayStageButton(
                      onTap: onPlay,
                    ),
                  ],
                ),
              ),
            ),

            // Judul stage tanpa ikon flag.
            Positioned(
              top: 0,
              child: _StageTitleBadge(
                stageNumber: stageNumber,
              ),
            ),

            // Tombol close.
            Positioned(
              top: 28,
              right: 7,
              child: _CloseButton(
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// STAGE TITLE
// -----------------------------------------------------------------------------

class _StageTitleBadge extends StatelessWidget {
  const _StageTitleBadge({
    required this.stageNumber,
  });

  final int stageNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: 165,
      ),
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 25),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFCF4E),
            Color(0xFFFFAC15),
            Color(0xFFFF9100),
          ],
          stops: [0, 0.52, 1],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFF9D5900),
          width: 2.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFB86800),
            blurRadius: 0,
            offset: Offset(0, 5),
          ),
          BoxShadow(
            color: Color(0x6600153E),
            blurRadius: 6,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: _OutlinedGameText(
        text: 'Stage $stageNumber',
        fontSize: 27,
        fillColor: Colors.white,
        strokeColor: const Color(0xFF183A68),
        strokeWidth: 4.5,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// STARS
// -----------------------------------------------------------------------------

class _StageStars extends StatelessWidget {
  const _StageStars({
    required this.bestStars,
  });

  final int bestStars;

  @override
  Widget build(BuildContext context) {
    final filledStars = bestStars.clamp(0, 3);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _StageStar(
          size: 40,
          isFilled: filledStars >= 1,
        ),
        const SizedBox(width: 10),
        _StageStar(
          size: 47,
          isFilled: filledStars >= 2,
        ),
        const SizedBox(width: 10),
        _StageStar(
          size: 40,
          isFilled: filledStars >= 3,
        ),
      ],
    );
  }
}

class _StageStar extends StatelessWidget {
  const _StageStar({
    required this.size,
    required this.isFilled,
  });

  final double size;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final shadowColor =
        isFilled ? const Color(0xFFC56D00) : const Color(0xFF7799B5);
    final outlineColor =
        isFilled ? const Color(0xFFFF8A00) : const Color(0xFFAED3EC);
    final fillColor =
        isFilled ? const Color(0xFFFFD84B) : const Color(0xFFF4FBFF);

    return SizedBox(
      width: size + 8,
      height: size + 9,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Bayangan bawah.
          Transform.translate(
            offset: const Offset(0, 4),
            child: Icon(
              Icons.star_rounded,
              size: size + 7,
              color: shadowColor,
            ),
          ),

          // Outline.
          Icon(
            Icons.star_rounded,
            size: size + 6,
            color: outlineColor,
          ),

          // Isi bintang.
          Icon(
            Icons.star_rounded,
            size: size,
            color: fillColor,
          ),

          // Highlight kecil.
          Positioned(
            top: size * 0.18,
            left: size * 0.27,
            child: Container(
              width: size * 0.18,
              height: size * 0.10,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// OBJECTIVE
// -----------------------------------------------------------------------------

class _ObjectiveCard extends StatelessWidget {
  const _ObjectiveCard({
    required this.currentFoods,
    required this.targetFoods,
    required this.foodAssetPath,
  });

  final int currentFoods;
  final int targetFoods;
  final String foodAssetPath;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Target',
      backgroundColor: const Color(0xFFFFF1D2),
      borderColor: const Color(0xFFFFA20C),
      bottomColor: const Color(0xFFD77900),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SquareIconBox(
            backgroundColors: const [
              Color(0xFFFFD655),
              Color(0xFFFFA60D),
            ],
            borderColor: const Color(0xFFA65A00),
            child: Image.asset(
              foodAssetPath,
              width: 39,
              height: 39,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.restaurant_rounded,
                  size: 35,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0x77000000),
                      offset: Offset(0, 2),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          _OutlinedGameText(
            text: '$currentFoods/$targetFoods',
            fontSize: 23,
            fillColor: Colors.white,
            strokeColor: const Color(0xFF6D3A00),
            strokeWidth: 4,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.backgroundColor,
    required this.borderColor,
    required this.bottomColor,
    required this.child,
  });

  final String title;
  final Color backgroundColor;
  final Color borderColor;
  final Color bottomColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 153,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 4,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: bottomColor,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 5,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 9, 8, 9),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: borderColor,
                  width: 2.2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _OutlinedGameText(
                    text: title,
                    fontSize: 17,
                    fillColor: Colors.white,
                    strokeColor: borderColor.withOpacity(0.95),
                    strokeWidth: 3.5,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Center(
                      child: child,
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

class _SquareIconBox extends StatelessWidget {
  const _SquareIconBox({
    required this.backgroundColors,
    required this.borderColor,
    required this.child,
  });

  final List<Color> backgroundColors;
  final Color borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 55,
      height: 55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: backgroundColors,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.35),
            blurRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// -----------------------------------------------------------------------------
// PLAY BUTTON
// -----------------------------------------------------------------------------

class _PlayStageButton extends StatefulWidget {
  const _PlayStageButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_PlayStageButton> createState() => _PlayStageButtonState();
}

class _PlayStageButtonState extends State<_PlayStageButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        AudioManager.playButton();
        widget.onTap();
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        scale: _isPressed ? 0.96 : 1,
        child: SizedBox(
          width: 158,
          height: 61,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 5,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF146E00),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55001C4E),
                        blurRadius: 5,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 80),
                curve: Curves.easeOut,
                top: _isPressed ? 5 : 0,
                left: 0,
                right: 0,
                height: 56,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFB0FF39),
                        Color(0xFF5EDA00),
                        Color(0xFF2BA300),
                      ],
                      stops: [0, 0.52, 1],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF176D00),
                      width: 2.3,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 10,
                        right: 10,
                        top: 5,
                        height: 18,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Center(
                        child: _OutlinedGameText(
                          text: 'PLAY',
                          fontSize: 28,
                          fillColor: Colors.white,
                          strokeColor: const Color(0xFF155800),
                          strokeWidth: 4.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// CLOSE BUTTON
// -----------------------------------------------------------------------------

class _CloseButton extends StatefulWidget {
  const _CloseButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        AudioManager.playButton();
        widget.onTap();
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 70),
        scale: _isPressed ? 0.91 : 1,
        child: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF55EF63),
                Color(0xFF13BD30),
                Color(0xFF099B22),
              ],
            ),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: const Color(0xFF08721B),
              width: 2.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF08721B),
                blurRadius: 0,
                offset: Offset(0, 4),
              ),
              BoxShadow(
                color: Color(0x55000B25),
                blurRadius: 5,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.close_rounded,
            size: 30,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Color(0xFF075015),
                blurRadius: 0,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// OUTLINED TEXT
// -----------------------------------------------------------------------------

class _OutlinedGameText extends StatelessWidget {
  const _OutlinedGameText({
    required this.text,
    required this.fontSize,
    required this.fillColor,
    required this.strokeColor,
    required this.strokeWidth,
  });

  final String text;
  final double fontSize;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
            height: 1,
            fontSize: fontSize,
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..strokeCap = StrokeCap.round
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
            height: 1,
            fontSize: fontSize,
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: fillColor,
          ),
        ),
      ],
    );
  }
}
