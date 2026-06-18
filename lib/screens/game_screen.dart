import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../game/board_view.dart';
import '../game/puzzle_controller.dart';
import '../models/level.dart';
import '../theme.dart';
import '../widgets/common.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.levelIndex, this.debugAutoSolve = false});
  final int levelIndex;
  final bool debugAutoSolve;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late PuzzleController _controller;
  late Level _level;
  bool _showWin = false;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.debugAutoSolve) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _controller.debugSolve());
    }
  }

  void _load() {
    _level = LevelGenerator.generate(widget.levelIndex);
    _controller = PuzzleController(_level);
    _showWin = false;
  }

  void _onSolved() async {
    await ProgressStore.instance.recordWin(widget.levelIndex, _controller.stars);
    await Future.delayed(const Duration(milliseconds: 750));
    if (mounted) setState(() => _showWin = true);
  }

  void _restart() {
    setState(() => _controller.reset());
  }

  void _next() {
    final next = widget.levelIndex + 1;
    if (next >= ProgressStore.totalLevels) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => GameScreen(levelIndex: next),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LavaColors.bgDark,
      body: LavaBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildHud(),
                  _buildProgressBar(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: BoardView(
                        key: ValueKey(widget.levelIndex),
                        controller: _controller,
                        onChanged: () => setState(() {}),
                        onSolved: _onSolved,
                      ),
                    ),
                  ),
                  _buildHintText(),
                  const SizedBox(height: 8),
                ],
              ),
              if (_showWin) _buildWinOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHud() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          IconBubble(
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            decoration: BoxDecoration(
              gradient: kStoneGradient,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: LavaColors.stoneLight, width: 2),
            ),
            child: Text('LEVEL ${widget.levelIndex + 1}', style: LavaText.heading(18)),
          ),
          const Spacer(),
          IconBubble(icon: Icons.lightbulb_rounded, onTap: _onHint),
          const SizedBox(width: 10),
          IconBubble(icon: Icons.refresh_rounded, onTap: _restart),
        ],
      ),
    );
  }

  void _onHint() {
    if (_controller.solved) return;
    setState(() => _controller.applyHint());
  }

  Widget _buildProgressBar() {
    final cov = _controller.coverage.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(height: 12, color: Colors.black.withValues(alpha: 0.4)),
                FractionallySizedBox(
                  widthFactor: cov,
                  child: Container(
                    height: 12,
                    decoration: const BoxDecoration(gradient: kEmberGradient),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_controller.path.length} / ${_level.islands.length} islands',
            style: LavaText.body(12),
          ),
        ],
      ),
    );
  }

  Widget _buildHintText() {
    final text = _controller.solved
        ? 'Path complete!'
        : 'Drag from the flag through every island to the totem.';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(text, textAlign: TextAlign.center, style: LavaText.body(13)),
    );
  }

  Widget _buildWinOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.66),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutBack,
            builder: (context, v, child) =>
                Transform.scale(scale: 0.7 + 0.3 * v.clamp(0.0, 1.0), child: child),
            child: _winPanel(),
          ),
        ),
      ),
    );
  }

  Widget _winPanel() {
    return Container(
      width: 336,
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      decoration: BoxDecoration(
        gradient: kStoneGradient,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: LavaColors.ember.withValues(alpha: 0.8), width: 3),
        boxShadow: const [
          BoxShadow(color: LavaColors.rim, blurRadius: 40, spreadRadius: -8),
          BoxShadow(color: Colors.black87, blurRadius: 20, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('LEVEL CLEARED', style: LavaText.title(26)),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1100),
            builder: (context, v, _) => StarsRow(count: _controller.stars, size: 46, animateT: v),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconBubble(
                icon: Icons.grid_view_rounded,
                size: 52,
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
              const SizedBox(width: 12),
              IconBubble(icon: Icons.refresh_rounded, size: 52, onTap: () {
                setState(() => _load());
              }),
              const SizedBox(width: 12),
              Expanded(
                child: LavaButton(
                  label: 'NEXT',
                  icon: Icons.arrow_forward_rounded,
                  height: 56,
                  onTap: _next,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
