import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'audio/audio_manager.dart';
import 'campaign_page.dart';
import 'game_screen.dart';
import 'shop_menu_page.dart';
import 'widgets/menu_popup.dart';
import 'widgets/navbar_menu.dart';
import 'widgets/play_button.dart';
import 'widgets/topbar_menu.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WebPortraitFrame(child: MainMenuPage()),
    );
  }
}

class WebPortraitFrame extends StatelessWidget {
  const WebPortraitFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        if (width <= 0 || height <= 0 || width / height <= 0.62) {
          return child;
        }

        final frameWidth = (height * 0.46).clamp(320.0, 430.0);

        return ColoredBox(
          color: const Color(0xFF053A72),
          child: Center(
            child: SizedBox(
              width: frameWidth,
              height: height,
              child: ClipRect(child: child),
            ),
          ),
        );
      },
    );
  }
}

class MainMenuPage extends StatefulWidget {
  const MainMenuPage({super.key});

  @override
  State<MainMenuPage> createState() => _MainMenuPageState();
}

class _MainMenuPageState extends State<MainMenuPage> {
  @override
  void initState() {
    super.initState();
    AudioManager.playMenuBgm();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/paw_feast_mainmenu.png',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),

            // Tombol Play di depan bagian bawah mangkuk.
            Align(
              alignment: const Alignment(0, 0.55),
              child: CustomPlayButton(
                onTap: () => showChooseModeDialog(
                  context,
                  onCampaignTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const WebPortraitFrame(
                          child: CampaignPage(),
                        ),
                      ),
                    );
                  },
                  onEndlessTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const WebPortraitFrame(
                          child: GameScreen(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: MainMenuTopBar(
                onSettingsTap: () => showSettingsMenuDialog(context),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: MainMenuNavBar(
                onStoreTap: () {
                  AudioManager.playButton();

                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WebPortraitFrame(
                        child: ShopMenuPage(),
                      ),
                    ),
                  );
                },
                onHowTap: () => showHowToPlayDialog(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
