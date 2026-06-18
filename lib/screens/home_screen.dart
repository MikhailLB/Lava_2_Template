import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    return Scaffold(
      backgroundColor: LavaColors.bgDark,
      body: LavaBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Spacer(flex: 3),
                Image.asset('assets/totem_finish.png', height: 150),
                const SizedBox(height: 12),
                Text('LAVA SAFE', style: LavaText.title(46), textAlign: TextAlign.center),
                Text('ISLANDS', style: LavaText.title(46), textAlign: TextAlign.center),
                const SizedBox(height: 14),
                Text(
                  'Bridge every island from the flag\nto the totem — never cross the lava.',
                  textAlign: TextAlign.center,
                  style: LavaText.body(15),
                ),
                const Spacer(flex: 3),
                LavaButton(
                  label: 'PLAY',
                  icon: Icons.play_arrow_rounded,
                  width: 240,
                  height: 70,
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => GameScreen(levelIndex: progress.unlockedLevel),
                    ));
                  },
                ),
                const SizedBox(height: 16),
                LavaButton(
                  label: 'LEVELS',
                  icon: Icons.grid_view_rounded,
                  width: 240,
                  primary: false,
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const LevelSelectScreen(),
                    ));
                  },
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
