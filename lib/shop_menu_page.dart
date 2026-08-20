import 'package:flutter/material.dart';

import 'audio/audio_manager.dart';
import 'game/shop_manager.dart';
import 'game/passive_skills.dart';

class ShopMenuPage extends StatefulWidget {
  const ShopMenuPage({super.key});

  @override
  State<ShopMenuPage> createState() => _ShopMenuPageState();
}

class _ShopMenuPageState extends State<ShopMenuPage> {
  int _currentPetIndex = 0;

  static const List<_PetShopItem> _pets = [
    _PetShopItem(
      id: 'white',
      name: 'Snow',
      assetPath: 'assets/pets/wt.png',
      price: 0,
      hearts: 3,
      hasRevive: false,
      scoreMultiplier: 1.0,
    ),
    _PetShopItem(
      id: 'black',
      name: 'Midnight',
      assetPath: 'assets/pets/bl.png',
      price: 800,
      hearts: 3,
      hasRevive: true,
      scoreMultiplier: 1.5,
    ),
    _PetShopItem(
      id: 'orange',
      name: 'Tiger',
      assetPath: 'assets/pets/og.png',
      price: 800,
      hearts: 4,
      hasRevive: false,
      scoreMultiplier: 2.0,
    ),
    _PetShopItem(
      id: 'maine',
      name: 'Maine',
      assetPath: 'assets/pets/mc.png',
      price: 1200,
      hearts: 5,
      hasRevive: false,
      scoreMultiplier: 2.5,
    ),
    _PetShopItem(
      id: 'persia',
      name: 'Siam',
      assetPath: 'assets/pets/ps.png',
      price: 1000,
      hearts: 1,
      hasRevive: false,
      scoreMultiplier: 3.0,
    ),
  ];

  bool get _canGoLeft => _currentPetIndex > 0;
  bool get _canGoRight => _currentPetIndex < _pets.length - 1;

  @override
  void initState() {
    super.initState();
    AudioManager.playMenuBgm();

    final selectedIndex = _pets.indexWhere(
      (pet) => pet.id == ShopManager.selectedId,
    );
    if (selectedIndex != -1) {
      _currentPetIndex = selectedIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pets[_currentPetIndex];
    final isOwned = ShopManager.isUnlocked(pet.id);
    final isActive = ShopManager.selectedId == pet.id;

    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/shop-menu.png',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: SizedBox(height: 1),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 14,
              child: _HomeMenuButton(
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 86,
              child: _BackMenuButton(
                onTap: () => showAbilityShopDialog(context),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 21,
              right: 8,
              child: ValueListenableBuilder<int>(
                valueListenable: ShopManager.coinsNotifier,
                builder: (context, coins, _) {
                  return _ShopCoinLabel(value: coins);
                },
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 132,
              left: 0,
              right: 0,
              child: _AbilityCards(pet: pet),
            ),
            Align(
              alignment: const Alignment(0, 0.12),
              child: Transform.translate(
                // Geser turun agar kaki menyentuh podium
                offset: const Offset(0, 25),
                child: _PetPreview(pet: pet),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.66),
              child: _ShopActionBar(
                pet: pet,
                isOwned: isOwned,
                isActive: isActive,
                onTap: () {
                  setState(() {
                    if (isOwned) {
                      AudioManager.playButton();
                      ShopManager.selectCharacter(pet.id);
                      return;
                    }

                    final bought = ShopManager.buyCharacter(pet.id);
                    if (bought) {
                      AudioManager.playCoin();
                      ShopManager.selectCharacter(pet.id);
                      return;
                    }

                    AudioManager.playButton();
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Coin belum cukup'),
                          duration: Duration(milliseconds: 700),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                  });
                },
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.84),
              child: _ArrowControls(
                canGoLeft: _canGoLeft,
                canGoRight: _canGoRight,
                onLeft: () {
                  if (!_canGoLeft) return;
                  setState(() => _currentPetIndex--);
                },
                onRight: () {
                  if (!_canGoRight) return;
                  setState(() => _currentPetIndex++);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetShopItem {
  const _PetShopItem({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.price,
    required this.hearts,
    required this.hasRevive,
    required this.scoreMultiplier,
  });

  final String id;
  final String name;
  final String assetPath;
  final int price;
  final int hearts;
  final bool hasRevive;
  final double scoreMultiplier;
}

class _HomeMenuButton extends StatelessWidget {
  const _HomeMenuButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AudioManager.playButton();
        onTap();
      },
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6CE2FF),
              Color(0xFF1B9EEF),
              Color(0xFF0470D8),
            ],
          ),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: const Color(0xFF063D82),
            width: 3,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99032F72),
              blurRadius: 0,
              offset: Offset(0, 5),
            ),
            BoxShadow(
              color: Color(0x6600183A),
              blurRadius: 5,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.home_rounded,
          color: Colors.white,
          size: 40,
          shadows: [
            Shadow(
              color: Color(0xFF07325D),
              blurRadius: 0,
              offset: Offset(0, 2),
            ),
          ],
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
    if (!mounted || _isPressed == value) return;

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
      child: SizedBox(
        width: 62,
        height: 67,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Dasar tombol.
            Positioned(
              left: 2,
              right: 2,
              top: 6,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF51269D),
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),

            // Permukaan tombol.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 75),
              curve: Curves.easeOut,
              left: 0,
              right: 0,
              top: _isPressed ? 5 : 0,
              height: 62,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFD9A0FF),
                      Color(0xFF9A5CED),
                      Color(0xFF6933C3),
                    ],
                    stops: [0, 0.5, 1],
                  ),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: const Color(0xFF48208F),
                    width: 3,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 5,
                      left: 8,
                      right: 8,
                      height: 17,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 36,
                      shadows: [
                        Shadow(
                          color: Color(0x77502090),
                          offset: Offset(0, 2),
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

class _AbilityCards extends StatelessWidget {
  const _AbilityCards({required this.pet});

  final _PetShopItem pet;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _AbilityCard(
          icon: Icons.favorite_rounded,
          iconColor: const Color(0xFFFF5D65),
          label: '${pet.hearts}',
        ),
        const SizedBox(width: 12),
        _AbilityCard(
          icon: Icons.workspace_premium_rounded,
          iconColor: const Color(0xFFFFB827),
          label: pet.hasRevive ? '1' : '-',
          onTap: () => _showPassiveSkillDialog(context, pet),
        ),
        const SizedBox(width: 12),
        _AbilityCard(
          icon: Icons.star_rounded,
          iconColor: const Color(0xFFFFD63D),
          label: 'x${pet.scoreMultiplier}',
        ),
      ],
    );
  }
}

class _AbilityCard extends StatefulWidget {
  const _AbilityCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback? onTap;

  @override
  State<_AbilityCard> createState() => _AbilityCardState();
}

class _AbilityCardState extends State<_AbilityCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isClickable = widget.onTap != null;

    Widget card = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      transform: isClickable && _isPressed
          ? Matrix4.diagonal3Values(0.92, 0.92, 1.0)
          : Matrix4.identity(),
      width: 74,
      height: 96,
      padding: const EdgeInsets.fromLTRB(7, 10, 7, 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF8055D8),
          width: 3,
        ),
        boxShadow: _isPressed
            ? const [
                BoxShadow(
                  color: Color(0x99002B61),
                  blurRadius: 0,
                  offset: Offset(0, 1),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x99002B61),
                  blurRadius: 0,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 6,
                  offset: Offset(0, 5),
                ),
              ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -18,
            child: Container(
              width: 50,
              height: 16,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFB983FF),
                    Color(0xFF7850D9),
                  ],
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFF5D34B4),
                  width: 2,
                ),
              ),
              child: isClickable
                  ? const Center(
                      child: Icon(
                        Icons.touch_app_rounded,
                        color: Colors.white,
                        size: 10,
                      ),
                    )
                  : null,
            ),
          ),
          Positioned(
            top: 7,
            child: Icon(
              widget.icon,
              color: widget.iconColor,
              size: 38,
              shadows: const [
                Shadow(
                  color: Color(0x66000000),
                  blurRadius: 2,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 10,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _ShopText(
                  text: widget.label,
                  fontSize: 24,
                  strokeWidth: 5,
                  color: const Color(0xFF6D2C72),
                  isStroke: true,
                ),
                _ShopText(
                  text: widget.label,
                  fontSize: 24,
                  color: Colors.white,
                  isStroke: false,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: -20,
            child: Container(
              width: 34,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isClickable
                      ? const [
                          Color(0xFFFFB827),
                          Color(0xFFFFA408),
                        ]
                      : const [
                          Color(0xFF9D6AFF),
                          Color(0xFF7147D4),
                        ],
                ),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: isClickable
                      ? const Color(0xFF9D5B00)
                      : const Color(0xFF5633B0),
                  width: 2,
                ),
              ),
              child: Icon(
                isClickable ? Icons.bolt_rounded : Icons.pets_rounded,
                color: isClickable ? Colors.white : const Color(0xFF5A35C7),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );

    if (isClickable) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapCancel: () => setState(() => _isPressed = false),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          AudioManager.playButton();
          widget.onTap!();
        },
        child: card,
      );
    }

    return card;
  }
}

class _PetPreview extends StatelessWidget {
  const _PetPreview({
    required this.pet,
    super.key,
  });

  final _PetShopItem pet;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 290,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Bayangan di atas podium
          Positioned(
            bottom: 12,
            child: Container(
              width: 130,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.15),
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 10,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.8,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Transform.scale(
                key: ValueKey(pet.assetPath),

                // Karena PNG punya banyak transparent padding
                scale: 2.15,

                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  pet.assetPath,
                  width: 260,
                  height: 260,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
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

class _ShopActionBar extends StatelessWidget {
  const _ShopActionBar({
    required this.pet,
    required this.isOwned,
    required this.isActive,
    required this.onTap,
  });

  final _PetShopItem pet;
  final bool isOwned;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = isActive ? 'ACTIVE' : (isOwned ? 'SELECT' : 'BUY');

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!isOwned) ...[
          _PriceBadge(price: pet.price),
          const SizedBox(width: 10),
        ],
        _ActionButton(
          label: label,
          isActive: isActive,
          onTap: isActive ? null : onTap,
        ),
      ],
    );
  }
}

class _PriceBadge extends StatelessWidget {
  const _PriceBadge({required this.price});

  final int price;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      width: 126,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFC53C),
            Color(0xFFFFA408),
            Color(0xFFE98700),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF9D5B00),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88003177),
            blurRadius: 0,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/coin-menu.png',
            width: 26,
            height: 26,
          ),
          const SizedBox(width: 5),
          _ShopText(
            text: '$price',
            fontSize: 25,
            color: Colors.white,
            isStroke: false,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 54,
        width: 132,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isActive
                ? const [
                    Color(0xFF3EE6FF),
                    Color(0xFF159BE9),
                    Color(0xFF0072D6),
                  ]
                : const [
                    Color(0xFF9DFA25),
                    Color(0xFF51C900),
                    Color(0xFF249100),
                  ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? const Color(0xFF075EAD) : const Color(0xFF176D00),
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x88003177),
              blurRadius: 0,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            _ShopText(
              text: label,
              fontSize: 25,
              strokeWidth: 5,
              color: const Color(0xFF0E4E00),
              isStroke: true,
            ),
            _ShopText(
              text: label,
              fontSize: 25,
              color: Colors.white,
              isStroke: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrowControls extends StatelessWidget {
  const _ArrowControls({
    required this.canGoLeft,
    required this.canGoRight,
    required this.onLeft,
    required this.onRight,
  });

  final bool canGoLeft;
  final bool canGoRight;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ArrowButton(
          icon: Icons.arrow_back_rounded,
          enabled: canGoLeft,
          onTap: onLeft,
        ),
        const SizedBox(width: 34),
        _ArrowButton(
          icon: Icons.arrow_forward_rounded,
          enabled: canGoRight,
          onTap: onRight,
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.72,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled
            ? () {
                AudioManager.playButton();
                onTap();
              }
            : null,
        child: Container(
          width: 82,
          height: 58,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: enabled
                  ? const [
                      Color(0xFF47DFFF),
                      Color(0xFF0E9FEA),
                      Color(0xFF0878D7),
                    ]
                  : const [
                      Color(0xFFE2E2E2),
                      Color(0xFFA9A9A9),
                      Color(0xFF777777),
                    ],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color:
                  enabled ? const Color(0xFF075EAD) : const Color(0xFF6D6D6D),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    enabled ? const Color(0x88003177) : const Color(0x77606060),
                blurRadius: 0,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 42,
            shadows: const [
              Shadow(
                color: Color(0x66000000),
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

class _ShopText extends StatelessWidget {
  const _ShopText({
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
      style: TextStyle(
        height: 1,
        fontSize: fontSize,
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w900,
        letterSpacing: 0,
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

class _ShopCoinLabel extends StatelessWidget {
  const _ShopCoinLabel({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerRight,
        children: [
          // Background coin counter
          Positioned(
            right: 0,
            top: 8,
            child: Container(
              width: 120,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF24006E),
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
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: _ShopCoinValueText(text: '$value'),
                ),
              ),
            ),
          ),

          // Coin icon
          Positioned(
            left: 7,
            top: 2,
            child: Image.asset(
              'assets/coin-menu.png',
              width: 50,
              height: 50,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopCoinValueText extends StatelessWidget {
  const _ShopCoinValueText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: const Offset(0, 1.5),
          child: _OutlinedShopCoinText(
            text: text,
            fontSize: 18,
            strokeWidth: 3.5,
            color: const Color(0xFF0B0020),
            isStroke: true,
          ),
        ),
        _OutlinedShopCoinText(
          text: text,
          fontSize: 18,
          strokeWidth: 2.2,
          color: const Color(0xFF140038),
          isStroke: true,
        ),
        _OutlinedShopCoinText(
          text: text,
          fontSize: 18,
          color: Colors.white,
          isStroke: false,
        ),
      ],
    );
  }
}

class _OutlinedShopCoinText extends StatelessWidget {
  const _OutlinedShopCoinText({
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

void showAbilityShopDialog(BuildContext parentContext) {
  showGeneralDialog<void>(
    context: parentContext,
    barrierDismissible: true,
    barrierLabel: 'Ability Shop',
    barrierColor: const Color(0xB8001738),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (dialogContext, _, __) {
      return SafeArea(
        child: Center(
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              void purchaseAbility({
                required bool Function() action,
                required String abilityName,
              }) {
                final purchased = action();

                if (purchased) {
                  AudioManager.playCoin();
                  setDialogState(() {});

                  ScaffoldMessenger.of(parentContext)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          '$abilityName berhasil dibeli!',
                        ),
                        duration: const Duration(milliseconds: 900),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                } else {
                  AudioManager.playButton();
                  ScaffoldMessenger.of(parentContext)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Coin belum cukup!'),
                        duration: Duration(milliseconds: 900),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                }
              }

              return Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 22,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 342,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        // Frame utama.
                        Container(
                          margin: const EdgeInsets.only(top: 30),
                          padding: const EdgeInsets.fromLTRB(
                            13,
                            46,
                            13,
                            14,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF73E7FF),
                                Color(0xFF28ADF2),
                                Color(0xFF0873D7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(25),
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
                                color: Color(0x66000829),
                                blurRadius: 12,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(
                              13,
                              16,
                              13,
                              13,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4FCFF),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFF1779C5),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _AbilityShopCardVertical(
                                  name: 'Magnet',
                                  description: 'Pulls nearby food for 20s.',
                                  imagePath: 'assets/ability/magnet.png',
                                  cost: 200,
                                  count: ShopManager.magnetCount,
                                  accentColor: const Color(0xFFFF6478),
                                  accentDarkColor: const Color(0xFFAE304B),
                                  onBuy: () {
                                    purchaseAbility(
                                      action: ShopManager.buyMagnet,
                                      abilityName: 'Magnet',
                                    );
                                  },
                                ),
                                const SizedBox(height: 13),
                                _AbilityShopCardVertical(
                                  name: 'Shield',
                                  description: 'Prevents HP loss for 20s.',
                                  imagePath: 'assets/ability/shield.png',
                                  cost: 500,
                                  count: ShopManager.shieldCount,
                                  accentColor: const Color(0xFF4FAAF7),
                                  accentDarkColor: const Color(0xFF2364AE),
                                  onBuy: () {
                                    purchaseAbility(
                                      action: ShopManager.buyShield,
                                      abilityName: 'Shield',
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Badge judul.
                        Positioned(
                          top: 0,
                          child: Container(
                            height: 59,
                            constraints: const BoxConstraints(
                              minWidth: 225,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFFDFA6FF),
                                  Color(0xFFA15FEC),
                                  Color(0xFF7139C8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFF4D248E),
                                width: 2.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xFF522894),
                                  blurRadius: 0,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Stack(
                              alignment: Alignment.center,
                              children: [
                                _ShopText(
                                  text: 'ABILITY SHOP',
                                  fontSize: 24,
                                  strokeWidth: 5,
                                  color: Color(0xFF502082),
                                  isStroke: true,
                                ),
                                _ShopText(
                                  text: 'ABILITY SHOP',
                                  fontSize: 24,
                                  color: Colors.white,
                                  isStroke: false,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Tombol close.
                        Positioned(
                          top: 42,
                          right: 13,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              AudioManager.playButton();
                              Navigator.of(dialogContext).pop();
                            },
                            child: Container(
                              width: 36,
                              height: 36,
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
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: const Color(0xFF9B2033),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 23,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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
          scale: Tween<double>(
            begin: 0.76,
            end: 1,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _AbilityShopCardVertical extends StatelessWidget {
  const _AbilityShopCardVertical({
    required this.name,
    required this.description,
    required this.imagePath,
    required this.cost,
    required this.count,
    required this.accentColor,
    required this.accentDarkColor,
    required this.onBuy,
  });

  final String name;
  final String description;
  final String imagePath;
  final int cost;
  final int count;
  final Color accentColor;
  final Color accentDarkColor;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 120,
      ),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.10),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: accentColor,
          width: 2.2,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 77,
            height: 82,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.78),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: accentColor.withOpacity(0.65),
                      width: 1.7,
                    ),
                  ),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    height: 24,
                    constraints: const BoxConstraints(
                      minWidth: 38,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD84E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFA66300),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      'x$count',
                      style: const TextStyle(
                        height: 1,
                        fontFamily: 'Fredoka',
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF5D3500),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.toUpperCase(),
                  style: TextStyle(
                    height: 1,
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: accentDarkColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    height: 1.15,
                    fontFamily: 'Fredoka',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5C6F82),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _AbilityBuyButton(
            cost: cost,
            onTap: onBuy,
          ),
        ],
      ),
    );
  }
}

class _AbilityBuyButton extends StatefulWidget {
  const _AbilityBuyButton({
    required this.cost,
    required this.onTap,
  });

  final int cost;
  final VoidCallback onTap;

  @override
  State<_AbilityBuyButton> createState() => _AbilityBuyButtonState();
}

class _AbilityBuyButtonState extends State<_AbilityBuyButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;

    setState(() {
      _pressed = value;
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
        widget.onTap();
      },
      child: SizedBox(
        width: 72,
        height: 58,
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
                  color: const Color(0xFF187000),
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              left: 0,
              right: 0,
              top: _pressed ? 5 : 0,
              height: 52,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFBCFF43),
                      Color(0xFF65DC00),
                      Color(0xFF31A600),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: const Color(0xFF187000),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: const [
                        _ShopText(
                          text: 'BUY',
                          fontSize: 14,
                          strokeWidth: 3,
                          color: Color(0xFF145A00),
                          isStroke: true,
                        ),
                        _ShopText(
                          text: 'BUY',
                          fontSize: 14,
                          color: Color(0xFFFFF9D9),
                          isStroke: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/coin-menu.png',
                          width: 15,
                          height: 15,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${widget.cost}',
                          style: const TextStyle(
                            height: 1,
                            fontFamily: 'Fredoka',
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFF9E8),
                          ),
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

void _showPassiveSkillDialog(BuildContext parentContext, _PetShopItem pet) {
  final passive = PassiveSkillManager.getPassiveFor(pet.id);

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
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                _ShopText(
                                  text: passive.name.toUpperCase(),
                                  fontSize: 18,
                                  strokeWidth: 4.5,
                                  color: const Color(0xFF3F198C),
                                  isStroke: true,
                                ),
                                _ShopText(
                                  text: passive.name.toUpperCase(),
                                  fontSize: 18,
                                  color: Colors.white,
                                  isStroke: false,
                                ),
                              ],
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
