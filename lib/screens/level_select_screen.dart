import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    return Scaffold(
      backgroundColor: LavaColors.bgDark,
      body: LavaBackground(
        embers: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconBubble(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Text('SELECT LEVEL', style: LavaText.heading(22)),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: LavaColors.lavaHot),
                        const SizedBox(width: 4),
                        Text('${progress.totalStars}', style: LavaText.heading(20)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemCount: ProgressStore.totalLevels,
                  itemBuilder: (context, i) {
                    final unlocked = i <= progress.unlockedLevel;
                    final stars = progress.starsFor(i);
                    return _LevelTile(
                      index: i,
                      unlocked: unlocked,
                      stars: stars,
                      onTap: unlocked
                          ? () async {
                              await Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => GameScreen(levelIndex: i),
                              ));
                              setState(() {});
                            }
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.index,
    required this.unlocked,
    required this.stars,
    required this.onTap,
  });
  final int index;
  final bool unlocked;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: unlocked ? kEmberGradient : kStoneGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked ? LavaColors.lavaHot.withValues(alpha: 0.7) : LavaColors.stone,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (unlocked)
              Text('${index + 1}', style: LavaText.title(24))
            else
              Icon(Icons.lock_rounded,
                  color: LavaColors.cream.withValues(alpha: 0.4), size: 26),
            if (unlocked)
              Positioned(
                bottom: 6,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    3,
                    (s) => Icon(
                      s < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 11,
                      color: s < stars
                          ? LavaColors.lavaHot
                          : Colors.black.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
