import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';
import '../game/shop_manager.dart';

class MainMenuTopBar extends StatelessWidget {
  const MainMenuTopBar({
    super.key,
    required this.onSettingsTap,
  });

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 96,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 16, // dibawahin
              child: ValueListenableBuilder<int>(
                valueListenable: ShopManager.coinsNotifier,
                builder: (context, coins, _) {
                  return _CoinLabel(value: coins);
                },
              ),
            ),
            Positioned(
              top: 21,
              right: 14,
              child: _GearButton(onTap: onSettingsTap),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinLabel extends StatelessWidget {
  const _CoinLabel({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 60,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Background coin counter bener-bener center
          Positioned(
            top: 10,
            child: Container(
              width: 160,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF24006E), // solid, no gradient
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF12003C),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x6600183A),
                    blurRadius: 4,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 8,
                    right: 8,
                    top: 4,
                    height: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const Center(
                    child: SizedBox(),
                  ),
                  Center(
                    child: _CoinValueText(text: '$value'),
                  ),
                ],
              ),
            ),
          ),

          // Coin icon dibesarin lagi
          Positioned(
            left: -2,
            top: 2,
            child: Image.asset(
              'assets/coin-menu.png',
              width: 60,
              height: 60,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBarIconButton extends StatefulWidget {
  const _TopBarIconButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_TopBarIconButton> createState() => _TopBarIconButtonState();
}

class _TopBarIconButtonState extends State<_TopBarIconButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted || _isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) {
          _setPressed(false);
          widget.onTap();
        },
        child: SizedBox(
          width: 50,
          height: 52,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned.fill(
                bottom: 2,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF69DEFF),
                        Color(0xFF209FF2),
                        Color(0xFF0872D8),
                      ],
                      stops: [0, 0.45, 1],
                    ),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: const Color(0xFF07549A),
                      width: 2,
                    ),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: Duration(milliseconds: _isPressed ? 65 : 140),
                curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
                top: _isPressed ? 6 : 3,
                left: 5,
                right: 5,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: _isPressed
                        ? const Color(0x55357FB5)
                        : const Color(0x338EEBFF),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: const Color(0xAAE9FFFF),
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 28,
                    color: Colors.white,
                    shadows: const [
                      Shadow(
                        color: Color(0x66002A59),
                        offset: Offset(0, 2),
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

class _GearButton extends StatefulWidget {
  const _GearButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_GearButton> createState() => _GearButtonState();
}

class _GearButtonState extends State<_GearButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted || _isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Settings',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) {
          _setPressed(false);
          AudioManager.playButton();
          widget.onTap();
        },
        child: SizedBox(
          width: 50,
          height: 52,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // Background utama, sama seperti navbar.
              Positioned.fill(
                bottom: 2,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF69DEFF),
                        Color(0xFF209FF2),
                        Color(0xFF0872D8),
                      ],
                      stops: [0, 0.45, 1],
                    ),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: const Color(0xFF07549A),
                      width: 2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Highlight seperti garis atas navbar.
                      Positioned(
                        top: 3,
                        left: 6,
                        right: 6,
                        height: 8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0x66E9FFFF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Isi tombol yang bergerak sedikit saat ditekan.
              AnimatedPositioned(
                duration: Duration(
                  milliseconds: _isPressed ? 65 : 140,
                ),
                curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
                top: _isPressed ? 6 : 3,
                left: 5,
                right: 5,
                height: 40,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 70),
                  decoration: BoxDecoration(
                    color: _isPressed
                        ? const Color(0x55357FB5)
                        : const Color(0x338EEBFF),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: const Color(0xAAE9FFFF),
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 70),
                      curve: Curves.easeOut,
                      scale: _isPressed ? 0.91 : 1,
                      child: Transform.scale(
                        scale: 1.18,
                        child: Image.asset(
                          'assets/gear-menu.png',
                          width: 30,
                          height: 30,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          filterQuality: FilterQuality.high,
                          isAntiAlias: true,
                          gaplessPlayback: true,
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
    );
  }
}

class _CoinValueText extends StatelessWidget {
  const _CoinValueText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: const Offset(0, 2),
          child: _OutlinedHudText(
            text: text,
            fontSize: 22,
            strokeWidth: 4,
            color: const Color(0xFF0B0020),
            isStroke: true,
          ),
        ),
        _OutlinedHudText(
          text: text,
          fontSize: 22,
          strokeWidth: 2.8,
          color: const Color(0xFF140038),
          isStroke: true,
        ),
        _OutlinedHudText(
          text: text,
          fontSize: 22,
          color: Colors.white,
          isStroke: false,
        ),
      ],
    );
  }
}

class _OutlinedHudText extends StatelessWidget {
  const _OutlinedHudText({
    required this.text,
    required this.fontSize,
    required this.color,
    required this.isStroke,
    this.strokeWidth = 0,
  });

  final String text;
  final double fontSize;
  final Color color;
  final bool isStroke;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      textAlign: TextAlign.center,
      style: TextStyle(
        height: 1,
        fontSize: fontSize,
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.normal,
        color: isStroke ? null : color,
        foreground: isStroke
            ? (Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..strokeCap = StrokeCap.round
              ..color = color)
            : null,
      ),
    );
  }
}
