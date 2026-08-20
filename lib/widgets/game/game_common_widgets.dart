part of game_screen;

class _PopupPetPreview extends StatelessWidget {
  const _PopupPetPreview({
    required this.assetPath,
    required this.backgroundColors,
    required this.borderColor,
    this.spriteScale = 1.78,
    this.spriteOffset = const Offset(0, 5),
  });

  final String assetPath;
  final List<Color> backgroundColors;
  final Color borderColor;
  final double spriteScale;
  final Offset spriteOffset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 132,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Lingkaran belakang tanpa shadow.
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: backgroundColors,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
                width: 2.3,
              ),
            ),
          ),

          // Sprite pet lebih besar dan benar-benar di tengah.
          Transform.translate(
            offset: spriteOffset,
            child: Transform.scale(
              scale: spriteScale,
              alignment: Alignment.center,
              child: SizedBox(
                width: 112,
                height: 112,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.none,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodProgressHud extends StatelessWidget {
  const _FoodProgressHud({
    required this.current,
    required this.target,
  });

  final int current;
  final int target;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 53,
      padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
      decoration: BoxDecoration(
        color: const Color(0xEE23006D),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF10003E),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66001131),
            blurRadius: 5,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 41,
            height: 41,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFD451),
                  Color(0xFFFF9D0B),
                ],
              ),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: const Color(0xFF9C5600),
                width: 1.7,
              ),
            ),
            child: Image.asset(
              'assets/food.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) {
                return const Icon(
                  Icons.restaurant_rounded,
                  color: Colors.white,
                  size: 27,
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          _GameHudText(
            text: '$current/$target',
            fontSize: 20,
            fillColor: Colors.white,
            strokeColor: const Color(0xFF0D0034),
            strokeWidth: 3.5,
          ),
        ],
      ),
    );
  }
}

class _ScoreHud extends StatelessWidget {
  const _ScoreHud({
    required this.score,
  });

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 53,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xEE23006D),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF10003E),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66001131),
            blurRadius: 5,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 29,
            color: Color(0xFFFFCC36),
            shadows: [
              Shadow(
                color: Color(0xFF9C5600),
                offset: Offset(0, 2),
              ),
            ],
          ),
          const SizedBox(width: 5),
          _GameHudText(
            text: '$score',
            fontSize: 20,
            fillColor: Colors.white,
            strokeColor: const Color(0xFF0D0034),
            strokeWidth: 3.5,
          ),
        ],
      ),
    );
  }
}

class _HeartHud extends StatelessWidget {
  const _HeartHud({
    required this.currentHP,
    required this.maxHP,
  });

  final int currentHP;
  final int maxHP;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xEAF4FBFF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF1677BE),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x5500163D),
            blurRadius: 5,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(maxHP, (index) {
          final filled = index < currentHP;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 25,
                  color: filled
                      ? const Color(0xFFB72B42)
                      : const Color(0xFF9AAFC0),
                ),
                Icon(
                  Icons.favorite_rounded,
                  size: 21,
                  color: filled
                      ? const Color(0xFFFF5265)
                      : const Color(0xFFD9E6EE),
                ),
                if (filled)
                  const Positioned(
                    top: 5,
                    left: 6,
                    child: Icon(
                      Icons.circle,
                      size: 4,
                      color: Color(0xAAFFFFFF),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _PauseButton extends StatefulWidget {
  const _PauseButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_PauseButton> createState() => _PauseButtonState();
}

class _PauseButtonState extends State<_PauseButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() => pressed = true);
      },
      onTapCancel: () {
        setState(() => pressed = false);
      },
      onTapUp: (_) {
        setState(() => pressed = false);
        AudioManager.playButton();
        widget.onTap();
      },
      child: SizedBox(
        width: 51,
        height: 56,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              left: 2,
              right: 2,
              top: 6,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF07539C),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55001234),
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              top: pressed ? 5 : 0,
              left: 0,
              right: 0,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF83ECFF),
                      Color(0xFF2CB9F5),
                      Color(0xFF087FDC),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFF07549D),
                    width: 2.2,
                  ),
                ),
                child: const Icon(
                  Icons.pause_rounded,
                  size: 31,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0x77002A59),
                      offset: Offset(0, 2),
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

class _PauseDialogButton extends StatelessWidget {
  const _PauseDialogButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = isPrimary
        ? const [
            Color(0xFFB3FF39),
            Color(0xFF60DA00),
            Color(0xFF2CA400),
          ]
        : const [
            Color(0xFFFFC84D),
            Color(0xFFFFA30B),
            Color(0xFFE98200),
          ];

    final borderColor =
        isPrimary ? const Color(0xFF176D00) : const Color(0xFF995500);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AudioManager.playButton();
        onTap();
      },
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: borderColor,
              blurRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 27,
              color: Colors.white,
            ),
            const SizedBox(width: 7),
            _GameHudText(
              text: label,
              fontSize: 21,
              fillColor: Colors.white,
              strokeColor: borderColor,
              strokeWidth: 3.5,
            ),
          ],
        ),
      ),
    );
  }
}

class _GameHudText extends StatelessWidget {
  const _GameHudText({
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
    final style = TextStyle(
      height: 1,
      fontSize: fontSize,
      fontFamily: 'Fredoka',
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          style: style.copyWith(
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
          style: style.copyWith(
            color: fillColor,
          ),
        ),
      ],
    );
  }
}
