import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'webview_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String _privacyUrl =
      'https://maggmatraiils.com/privacy-policy.html';
  static const String _supportUrl = 'https://maggmatraiils.com/support.html';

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
                Text('MAGMA',
                    style: LavaText.title(46), textAlign: TextAlign.center),
                Text('TRAILS',
                    style: LavaText.title(46), textAlign: TextAlign.center),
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
                      builder: (_) =>
                          GameScreen(levelIndex: progress.unlockedLevel),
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
                _buildLegalLinks(context),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegalLinks(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegalLink(
          icon: Icons.privacy_tip_outlined,
          label: 'Privacy Policy',
          onTap: () => _open(context, 'Privacy Policy', _privacyUrl),
        ),
        Container(
          width: 1,
          height: 14,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          color: LavaColors.cream.withValues(alpha: 0.25),
        ),
        _LegalLink(
          icon: Icons.support_agent_rounded,
          label: 'Support',
          onTap: () => _open(context, 'Support', _supportUrl),
        ),
      ],
    );
  }

  void _open(BuildContext context, String title, String url) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => WebViewScreen(title: title, url: url),
    ));
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16, color: LavaColors.cream.withValues(alpha: 0.85)),
            const SizedBox(width: 6),
            Text(
              label,
              style: LavaText.body(13).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: LavaColors.cream.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
