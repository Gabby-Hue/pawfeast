import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/audio_manager.dart';

class MainMenuNavBar extends StatelessWidget {
  const MainMenuNavBar({
    super.key,
    this.onStoreTap,
    this.onHomeTap,
    required this.onHowTap,
  });

  final VoidCallback? onStoreTap;
  final VoidCallback? onHomeTap;
  final VoidCallback onHowTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 120,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Background navbar.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 86,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF69DEFF),
                      Color(0xFF209FF2),
                      Color(0xFF0872D8),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFE9FFFF),
                      width: 3,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x66001948),
                      blurRadius: 7,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: _NavIconButton(
                          assetPath: 'assets/store-menu.png',
                          iconSize: 58,
                          assetScale: 1.25,
                          horizontalOffset: -8,
                          pressedRotation: -0.035,
                          onTap: onStoreTap,
                        ),
                      ),
                      const SizedBox(width: 126),
                      Expanded(
                        child: _NavIconButton(
                          assetPath: 'assets/how-menu.png',
                          iconSize: 58,
                          assetScale: 1.12,
                          horizontalOffset: 0,
                          pressedRotation: 0.035,
                          onTap: onHowTap,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Tombol home menempel ke bagian bawah navbar.
            Positioned(
              bottom: 0,
              child: _HomeNavButton(
                assetPath: 'assets/home-menu.png',
                onTap: onHomeTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIconButton extends StatefulWidget {
  const _NavIconButton({
    required this.assetPath,
    required this.iconSize,
    required this.assetScale,
    required this.horizontalOffset,
    required this.pressedRotation,
    this.onTap,
  });

  final String assetPath;
  final double iconSize;
  final double assetScale;
  final double horizontalOffset;
  final double pressedRotation;
  final VoidCallback? onTap;

  @override
  State<_NavIconButton> createState() => _NavIconButtonState();
}

class _NavIconButtonState extends State<_NavIconButton> {
  bool _isPressed = false;
  bool _isOpening = false;

  void _setPressed(bool value) {
    if (!mounted || _isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap == null || _isOpening) return;

    HapticFeedback.selectionClick();
    _setPressed(true);
  }

  Future<void> _handleTapUp(TapUpDetails details) async {
    if (widget.onTap == null || _isOpening) return;

    _setPressed(false);
    _isOpening = true;

    // Sedikit delay agar animasi pelepasan terlihat.
    await Future<void>.delayed(
      const Duration(milliseconds: 70),
    );

    if (!mounted) return;

    AudioManager.playButton();
    widget.onTap?.call();
    _isOpening = false;
  }

  void _handleTapCancel() {
    _setPressed(false);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? _handleTapDown : null,
        onTapUp: enabled ? _handleTapUp : null,
        onTapCancel: enabled ? _handleTapCancel : null,
        child: SizedBox(
          height: 72,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                end: _isPressed ? 1 : 0,
              ),
              duration: Duration(
                milliseconds: _isPressed ? 65 : 150,
              ),
              curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
              builder: (context, value, child) {
                final scale = 1 - (0.08 * value);
                final verticalOffset = 3.5 * value;
                final rotation = widget.pressedRotation * value;

                return Transform.translate(
                  offset: Offset(
                    widget.horizontalOffset,
                    verticalOffset,
                  ),
                  child: Transform.rotate(
                    angle: rotation,
                    child: Transform.scale(
                      scale: scale,
                      child: Image.asset(
                        widget.assetPath,
                        width: widget.iconSize,
                        height: widget.iconSize,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                        gaplessPlayback: true,
                        opacity: AlwaysStoppedAnimation<double>(
                          enabled ? 1 : 0.55,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeNavButton extends StatelessWidget {
  const _HomeNavButton({
    required this.assetPath,
    this.onTap,
  });

  final String assetPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AudioManager.playButton();
          onTap?.call();
        },
        child: Container(
          width: 118,
          height: 116,
          decoration: BoxDecoration(
            color: const Color(0xFFD8F5FA),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(23),
            ),
            border: const Border(
              top: BorderSide(
                color: Color(0xFF123B64),
                width: 2.2,
              ),
              left: BorderSide(
                color: Color(0xFF123B64),
                width: 2.2,
              ),
              right: BorderSide(
                color: Color(0xFF123B64),
                width: 2.2,
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55001A3A),
                blurRadius: 5,
                offset: Offset(0, 1),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFCE50),
                  Color(0xFFFFAD13),
                  Color(0xFFFF9200),
                ],
                stops: [0, 0.48, 1],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              border: const Border(
                top: BorderSide(
                  color: Color(0xFFB66B00),
                  width: 2,
                ),
                left: BorderSide(
                  color: Color(0xFFB66B00),
                  width: 2,
                ),
                right: BorderSide(
                  color: Color(0xFFB66B00),
                  width: 2,
                ),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Highlight bagian atas tombol.
                Positioned(
                  top: 7,
                  left: 8,
                  right: 8,
                  height: 34,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.26),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(13),
                      ),
                    ),
                  ),
                ),

                // Ikon home.
                Transform.translate(
                  offset: const Offset(0, -4),
                  child: Transform.scale(
                    scale: 1.18,
                    child: Image.asset(
                      assetPath,
                      width: 78,
                      height: 78,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                      gaplessPlayback: true,
                    ),
                  ),
                ),

                // Garis kecil agar tombol terlihat menyatu dengan navbar.
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 0,
                  height: 5,
                  child: Container(
                    color: const Color(0xFFFF9200),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
