import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';

// ============================================================================
// CHOOSE MODE
// ============================================================================

Future<void> showChooseModeDialog(
  BuildContext context, {
  VoidCallback? onCampaignTap,
  VoidCallback? onEndlessTap,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0xB3031744),
    builder: (dialogContext) {
      return _GameMenuPopup(
        title: 'Choose Mode',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModeChoiceCard(
              title: 'Campaign',
              subtitle: 'Clear food targets and unlock new stages.',
              hp: 3,
              assetPath: 'assets/campaign-mode.png',
              accentColor: const Color(0xFFFFA815),
              accentDarkColor: const Color(0xFFC86A00),
              onTap: () {
                Navigator.of(dialogContext).pop();
                onCampaignTap?.call();
              },
            ),
            const SizedBox(height: 13),
            _ModeChoiceCard(
              title: 'Endless',
              subtitle: 'Keep feasting and chase your highest score.',
              hp: 5,
              assetPath: 'assets/endless-mode.png',
              accentColor: const Color(0xFF9B66ED),
              accentDarkColor: const Color(0xFF57319D),
              onTap: () {
                Navigator.of(dialogContext).pop();
                onEndlessTap?.call();
              },
            ),
          ],
        ),
      );
    },
  );
}

// ============================================================================
// SETTINGS
// ============================================================================

Future<void> showSettingsMenuDialog(BuildContext context) {
  var musicEnabled = AudioManager.musicEnabled;
  var sfxEnabled = AudioManager.sfxEnabled;

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0xB3031744),
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return _GameMenuPopup(
            title: 'Settings',
            titleIcon: Icons.settings_rounded,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SettingsRow(
                  label: 'Music',
                  icon: Icons.music_note_rounded,
                  value: musicEnabled,
                  onChanged: (value) {
                    AudioManager.setMusicEnabled(value);
                    setModalState(() {
                      musicEnabled = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _SettingsRow(
                  label: 'SFX',
                  icon: Icons.volume_up_rounded,
                  value: sfxEnabled,
                  onChanged: (value) {
                    AudioManager.setSfxEnabled(value);
                    setModalState(() {
                      sfxEnabled = value;
                    });
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

// ============================================================================
// HOW TO PLAY
// ============================================================================

Future<void> showHowToPlayDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0xB3031744),
    builder: (context) {
      return const _GameMenuPopup(
        title: 'How To Play',
        titleIcon: Icons.question_mark_rounded,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HowStep(
              number: '1',
              text: 'Tap Play to start the round.',
            ),
            SizedBox(height: 10),
            _HowStep(
              number: '2',
              text: 'Catch food before it falls away.',
            ),
            SizedBox(height: 10),
            _HowStep(
              number: '3',
              text: 'Keep your pet happy and beat the score.',
            ),
          ],
        ),
      );
    },
  );
}

// ============================================================================
// POPUP CONTAINER
// ============================================================================

class _GameMenuPopup extends StatelessWidget {
  const _GameMenuPopup({
    required this.title,
    required this.child,
    this.titleIcon,
  });

  final String title;
  final Widget child;
  final IconData? titleIcon;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 350,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 34),
              padding: const EdgeInsets.fromLTRB(
                15,
                47,
                15,
                16,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF6BE5FF),
                    Color(0xFF28AEF3),
                    Color(0xFF0874D8),
                  ],
                  stops: [0, 0.48, 1],
                ),
                borderRadius: BorderRadius.circular(23),
                border: Border.all(
                  color: const Color(0xFF064487),
                  width: 3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF0754A5),
                    blurRadius: 0,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Color(0x77000B2C),
                    blurRadius: 12,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  12,
                  15,
                  12,
                  14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3FCFF),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: const Color(0xFF1679C8),
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33004A89),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
            Positioned(
              top: 0,
              child: _PopupTitleBadge(
                title: title,
                icon: titleIcon,
              ),
            ),
            Positioned(
              top: 27,
              right: 5,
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

// ============================================================================
// TITLE BADGE
// ============================================================================

class _PopupTitleBadge extends StatelessWidget {
  const _PopupTitleBadge({
    required this.title,
    this.icon,
  });

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      constraints: const BoxConstraints(
        minWidth: 188,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 23),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFD04E),
            Color(0xFFFFAD14),
            Color(0xFFFF9200),
          ],
          stops: [0, 0.52, 1],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFF995500),
          width: 2.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFB76600),
            blurRadius: 0,
            offset: Offset(0, 5),
          ),
          BoxShadow(
            color: Color(0x6600143B),
            blurRadius: 6,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 24,
              color: Colors.white,
              shadows: const [
                Shadow(
                  color: Color(0xFF784100),
                  offset: Offset(0, 2),
                ),
              ],
            ),
            const SizedBox(width: 8),
          ],
          _PopupText(
            text: title,
            fontSize: 25,
            color: Colors.white,
            strokeColor: const Color(0xFF17365F),
            strokeWidth: 4,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODE CARD
// ============================================================================

class _ModeChoiceCard extends StatefulWidget {
  const _ModeChoiceCard({
    required this.title,
    required this.subtitle,
    required this.hp,
    required this.assetPath,
    required this.accentColor,
    required this.accentDarkColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final int hp;
  final String assetPath;
  final Color accentColor;
  final Color accentDarkColor;
  final VoidCallback onTap;

  @override
  State<_ModeChoiceCard> createState() => _ModeChoiceCardState();
}

class _ModeChoiceCardState extends State<_ModeChoiceCard> {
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
      label: '${widget.title} mode',
      child: GestureDetector(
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
          scale: _isPressed ? 0.97 : 1,
          child: SizedBox(
            // Sebelumnya 112, terlalu pendek untuk seluruh konten.
            height: 120,
            child: Stack(
              children: [
                // Dasar tombol untuk efek 3D.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 6,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF07509C),
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),

                AnimatedPositioned(
                  duration: const Duration(milliseconds: 80),
                  curve: Curves.easeOut,
                  left: 0,
                  right: 0,
                  top: _isPressed ? 5 : 0,
                  bottom: _isPressed ? 1 : 6,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5FCFF),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: const Color(0xFF0C66B7),
                        width: 2.3,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22004A86),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _ModeIcon(
                          assetPath: widget.assetPath,
                          accentColor: widget.accentColor,
                          accentDarkColor: widget.accentDarkColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: _PopupText(
                                      text: widget.title,
                                      fontSize: 19,
                                      color: const Color(0xFF113E72),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  _ArrowBadge(
                                    color: widget.accentColor,
                                    darkColor: widget.accentDarkColor,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 3),

                              // Flexible mencegah overflow pada layar kecil.
                              Flexible(
                                fit: FlexFit.loose,
                                child: Text(
                                  widget.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    height: 1.12,
                                    fontSize: 11,
                                    fontFamily: 'Fredoka',
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF55718D),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 5),

                              _HpChip(
                                hp: widget.hp,
                                color: widget.accentColor,
                                darkColor: widget.accentDarkColor,
                              ),
                            ],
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
      ),
    );
  }
}

// ============================================================================
// MODE ICON
// ============================================================================

class _ModeIcon extends StatelessWidget {
  const _ModeIcon({
    required this.assetPath,
    required this.accentColor,
    required this.accentDarkColor,
  });

  final String assetPath;
  final Color accentColor;
  final Color accentDarkColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 69,
            height: 69,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: accentColor.withOpacity(0.48),
                width: 2,
              ),
            ),
          ),
          Image.asset(
            assetPath,
            width: 65,
            height: 65,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
            gaplessPlayback: true,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// HP CHIP
// ============================================================================

class _HpChip extends StatelessWidget {
  const _HpChip({
    required this.hp,
    required this.color,
    required this.darkColor,
  });

  final int hp;
  final Color color;
  final Color darkColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 2, 8, 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.75),
          width: 1.3,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_rounded,
            color: color,
            size: 13,
            shadows: [
              Shadow(
                color: darkColor.withOpacity(0.45),
                offset: const Offset(0, 1),
              ),
            ],
          ),
          const SizedBox(width: 4),
          Text(
            '$hp Lives',
            maxLines: 1,
            style: TextStyle(
              height: 1,
              fontSize: 10.5,
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w800,
              color: darkColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ARROW
// ============================================================================

class _ArrowBadge extends StatelessWidget {
  const _ArrowBadge({
    required this.color,
    required this.darkColor,
  });

  final Color color;
  final Color darkColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 29,
      height: 29,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: darkColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.28),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.chevron_right_rounded,
        size: 24,
        color: Colors.white,
      ),
    );
  }
}

// ============================================================================
// SETTINGS ROW
// ============================================================================

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF0D67B8),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33003565),
            blurRadius: 3,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFD8F5FF),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: const Color(0xFF6ECDED),
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF1475BD),
              size: 27,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _PopupText(
              text: label,
              fontSize: 19,
              color: const Color(0xFF123E70),
            ),
          ),
          _SwitchPill(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SWITCH
// ============================================================================

class _SwitchPill extends StatelessWidget {
  const _SwitchPill({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AudioManager.playButton();
        onChanged(!value);
      },
      child: Container(
        width: 75,
        height: 38,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: value ? const Color(0xFF24CB3D) : const Color(0xFF8793A5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? const Color(0xFF08751A) : const Color(0xFF4C5665),
            width: 2,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// HOW STEP
// ============================================================================

class _HowStep extends StatelessWidget {
  const _HowStep({
    required this.number,
    required this.text,
  });

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 9, 12, 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBFF),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFF77C9ED),
          width: 1.7,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFD34C),
                  Color(0xFFFF9E0B),
                ],
              ),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: const Color(0xFF995500),
                width: 1.7,
              ),
            ),
            child: _PopupText(
              text: number,
              fontSize: 19,
              color: Colors.white,
              strokeColor: const Color(0xFF754000),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                color: Color(0xFF274A6D),
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CLOSE BUTTON
// ============================================================================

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });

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
                Color(0xFF59EF67),
                Color(0xFF18C437),
                Color(0xFF079B22),
              ],
            ),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: const Color(0xFF08731B),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF08731B),
                blurRadius: 0,
                offset: Offset(0, 4),
              ),
              BoxShadow(
                color: Color(0x55000820),
                blurRadius: 4,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.close_rounded,
            size: 29,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Color(0xFF075116),
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// TEXT
// ============================================================================

class _PopupText extends StatelessWidget {
  const _PopupText({
    required this.text,
    required this.fontSize,
    required this.color,
    this.strokeColor,
    this.strokeWidth = 0,
  });

  final String text;
  final double fontSize;
  final Color color;
  final Color? strokeColor;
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

    if (strokeColor == null || strokeWidth <= 0) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(color: color),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..strokeCap = StrokeCap.round
              ..color = strokeColor!,
          ),
        ),
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(color: color),
        ),
      ],
    );
  }
}
