import 'package:flutter/material.dart';

import 'audio/audio_manager.dart';
import 'game/campaign_manager.dart';
import 'game_screen.dart';
import 'widgets/campaign_popup.dart';

class CampaignPage extends StatefulWidget {
  const CampaignPage({super.key});

  @override
  State<CampaignPage> createState() => _CampaignPageState();
}

class _CampaignPageState extends State<CampaignPage> {
  static const double _stageHitboxSize = 58;

  static const List<_StagePoint> _stagePoints = [
    // Urutan stage dari bawah menuju atas.
    _StagePoint(
      number: 1,
      x: 0.52,
      y: 0.855,
    ),
    _StagePoint(
      number: 2,
      x: 0.56,
      y: 0.720,
    ),
    _StagePoint(
      number: 3,
      x: 0.40,
      y: 0.620,
    ),
    _StagePoint(
      number: 4,
      x: 0.58,
      y: 0.540,
    ),
    _StagePoint(
      number: 5,
      x: 0.47,
      y: 0.435,
    ),
    _StagePoint(
      number: 6,
      x: 0.65,
      y: 0.350,
    ),
    _StagePoint(
      number: 7,
      x: 0.55,
      y: 0.264,
    ),
    _StagePoint(
      number: 8,
      x: 0.38,
      y: 0.188,
    ),
    _StagePoint(
      number: 9,
      x: 0.47,
      y: 0.090,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            // Background campaign.
            Positioned.fill(
              child: Image.asset(
                'assets/campaign.png',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.high,
              ),
            ),

            // Semua stage.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final stage in _stagePoints)
                        Positioned(
                          left: constraints.maxWidth * stage.x -
                              _stageHitboxSize / 2,
                          top: constraints.maxHeight * stage.y -
                              _stageHitboxSize / 2,
                          child: Builder(
                            builder: (context) {
                              final stageIndex = stage.number - 1;
                              final isUnlocked =
                                  CampaignProgress.isUnlocked(stageIndex);

                              return _StageButton(
                                number: stage.number,
                                isUnlocked: isUnlocked,
                                size: _stageHitboxSize,
                                onTap: () {
                                  _handleStageTap(
                                    context,
                                    stage: stage,
                                    isUnlocked: isUnlocked,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            // Back button.
            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 14,
              child: _BackMenuButton(
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleStageTap(
    BuildContext context, {
    required _StagePoint stage,
    required bool isUnlocked,
  }) {
    if (!isUnlocked) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Selesaikan Stage ${stage.number - 1} terlebih dahulu',
            ),
            duration: const Duration(milliseconds: 900),
            behavior: SnackBarBehavior.floating,
          ),
        );

      return;
    }

    showCampaignStagePopup(
      context,
      stageNumber: stage.number,
      bestStars: CampaignProgress.bestStarsFor(stage.number - 1),
      targetFoods: stagesConfig[stage.number - 1].targetScore,
      onPlay: () async {
        Navigator.of(context).pop();

        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GameScreen(
              isCampaign: true,
              stageIndex: stage.number - 1,
            ),
          ),
        );
        if (mounted) setState(() {});
      },
    );
  }
}

class _StagePoint {
  const _StagePoint({
    required this.number,
    required this.x,
    required this.y,
  });

  final int number;

  /// Posisi horizontal dari 0 sampai 1.
  final double x;

  /// Posisi vertikal dari 0 sampai 1.
  final double y;
}

class _StageButton extends StatefulWidget {
  const _StageButton({
    required this.number,
    required this.isUnlocked,
    required this.size,
    required this.onTap,
  });

  final int number;
  final bool isUnlocked;
  final double size;
  final VoidCallback onTap;

  @override
  State<_StageButton> createState() => _StageButtonState();
}

class _StageButtonState extends State<_StageButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.isUnlocked
          ? 'Stage ${widget.number}'
          : 'Stage ${widget.number} terkunci',
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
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
          scale: _isPressed ? 0.88 : 1,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Center(
              child: widget.isUnlocked
                  ? _UnlockedStageNumber(
                      number: widget.number,
                    )
                  : const _LockedStageIcon(),
            ),
          ),
        ),
      ),
    );
  }
}

class _UnlockedStageNumber extends StatelessWidget {
  const _UnlockedStageNumber({
    required this.number,
  });

  final int number;

  @override
  Widget build(BuildContext context) {
    final text = '$number';

    return Transform.translate(
      // Angka dibuat tepat di tengah paw button.
      offset: const Offset(0, -1),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Bayangan angka.
          Transform.translate(
            offset: const Offset(0, 2.5),
            child: _StageText(
              text: text,
              fontSize: 27,
              strokeWidth: 4,
              color: const Color(0xFF4D246D),
              isStroke: true,
            ),
          ),

          // Outline utama.
          _StageText(
            text: text,
            fontSize: 27,
            strokeWidth: 3,
            color: const Color(0xFF7640A9),
            isStroke: true,
          ),

          // Isi angka.
          _StageText(
            text: text,
            fontSize: 27,
            color: Colors.white,
            isStroke: false,
          ),
        ],
      ),
    );
  }
}

class _LockedStageIcon extends StatelessWidget {
  const _LockedStageIcon();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      // lock.png digeser sedikit ke bawah agar visualnya center.
      offset: const Offset(0, 4),
      child: Transform.scale(
        // Membantu jika lock.png memiliki transparent padding.
        scale: 1.15,
        child: Image.asset(
          'assets/lock.png',
          width: 40,
          height: 40,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          isAntiAlias: true,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

class _BackMenuButton extends StatefulWidget {
  const _BackMenuButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_BackMenuButton> createState() => _BackMenuButtonState();
}

class _BackMenuButtonState extends State<_BackMenuButton> {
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
        scale: _isPressed ? 0.93 : 1,
        child: SizedBox(
          width: 66,
          height: 70,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // Bagian bawah untuk efek tombol 3D.
              Positioned(
                left: 3,
                right: 3,
                top: 6,
                height: 61,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF064B9E),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x6600183A),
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
                left: 1,
                right: 1,
                top: _isPressed ? 6 : 0,
                height: 62,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF7BEAFF),
                        Color(0xFF27AAF3),
                        Color(0xFF0873D9),
                      ],
                      stops: [0, 0.5, 1],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF063D82),
                      width: 3,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 43,
                      shadows: [
                        Shadow(
                          color: Color(0xFF07325D),
                          blurRadius: 0,
                          offset: Offset(0, 2),
                        ),
                      ],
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

class _StageText extends StatelessWidget {
  const _StageText({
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
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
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
