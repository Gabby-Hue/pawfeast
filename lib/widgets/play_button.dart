import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../audio/audio_manager.dart';

class CustomPlayButton extends StatefulWidget {
  const CustomPlayButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<CustomPlayButton> createState() => _CustomPlayButtonState();
}

class _CustomPlayButtonState extends State<CustomPlayButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted || _isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.selectionClick();
    _setPressed(true);
  }

  void _handleTapUp(TapUpDetails details) {
    _setPressed(false);
    AudioManager.playButton();
    widget.onTap();
  }

  void _handleTapCancel() {
    _setPressed(false);
  }

  @override
  Widget build(BuildContext context) {
    const buttonWidth = 220.0;
    const buttonHeight = 76.0;
    const totalHeight = 86.0;

    const faceTop = 7.0;
    const pressDistance = 5.0;

    return Semantics(
      button: true,
      label: 'Play',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: SizedBox(
          width: buttonWidth,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              // Dasar putih.
              // Selalu diam dan tidak ikut turun saat tombol ditekan.
              Positioned(
                left: 0,
                right: 0,
                top: 8,
                bottom: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE5D2),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFB8AD98),
                      width: 1.4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x9983E9FF),
                        blurRadius: 9,
                        spreadRadius: 1,
                        offset: Offset(0, 7),
                      ),
                      BoxShadow(
                        color: Color(0x6600353F),
                        blurRadius: 5,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),

              // Rangka hijau tua.
              // Juga tetap diam.
              Positioned(
                left: 4,
                right: 4,
                top: 0,
                height: buttonHeight,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF53BC00),
                        Color(0xFF208200),
                        Color(0xFF075700),
                      ],
                      stops: [0, 0.62, 1],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF063B00),
                      width: 2.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x99001E00),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),

              // Permukaan hijau terang.
              // Hanya bagian ini yang bergerak turun.
              AnimatedPositioned(
                duration: Duration(
                  milliseconds: _isPressed ? 70 : 150,
                ),
                curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
                left: 12,
                right: 12,
                top: _isPressed ? faceTop + pressDistance : faceTop,
                height: 57,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFB6FF00),
                        Color(0xFF8CEA00),
                        Color(0xFF58C500),
                      ],
                      stops: [0, 0.52, 1],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFBFFF42),
                      width: 3.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isPressed
                            ? const Color(0x55E8FF91)
                            : const Color(0xAAE8FF91),
                        blurRadius: _isPressed ? 3 : 8,
                      ),
                      BoxShadow(
                        color: const Color(0x66083700),
                        blurRadius: 3,
                        offset: Offset(
                          0,
                          _isPressed ? 1 : 5,
                        ),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glossy highlight.
                      Positioned(
                        left: 8,
                        right: 8,
                        top: 6,
                        height: 20,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 70),
                          opacity: _isPressed ? 0.11 : 0.18,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                        ),
                      ),

                      // Tulisan ikut permukaan hijau karena berada di dalamnya.
                      Transform.rotate(
                        angle: -0.01,
                        child: _PlayLabelStack(),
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

class _PlayLabelStack extends StatelessWidget {
  const _PlayLabelStack();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Bayangan tulisan.
        Transform.translate(
          offset: const Offset(0, 4),
          child: const _PlayLabel(
            color: Color(0xFF0B4B00),
            isStroke: false,
          ),
        ),

        // Outline.
        const _PlayLabel(
          color: Color(0xFF126300),
          strokeWidth: 4,
          isStroke: true,
        ),

        // Isi.
        const _PlayLabel(
          color: Colors.white,
          isStroke: false,
        ),
      ],
    );
  }
}

class _PlayLabel extends StatelessWidget {
  const _PlayLabel({
    required this.color,
    required this.isStroke,
    this.strokeWidth = 0,
  });

  final Color color;
  final bool isStroke;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Play',
      maxLines: 1,
      style: TextStyle(
        height: 1,
        fontSize: 35,
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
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
