import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/level.dart';
import 'board_layout.dart';
import 'board_painter.dart';
import 'puzzle_controller.dart';
import 'sprite_bank.dart';

/// Interactive puzzle board: renders the level and lets the player draw the
/// bridge route by dragging across islands.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSolved,
  });

  final PuzzleController controller;
  final VoidCallback onChanged;
  final VoidCallback onSolved;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> with TickerProviderStateMixin {
  late final AnimationController _clock;
  late final AnimationController _solve;
  BoardLayout? _layout;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 100),
    )..repeat();
    _solve = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (widget.controller.solved && !_solve.isAnimating && _solve.value == 0) {
      _solve.forward();
      HapticFeedback.heavyImpact();
      widget.onSolved();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _clock.dispose();
    _solve.dispose();
    super.dispose();
  }

  void _handleAt(Offset local, {required bool start}) {
    final layout = _layout;
    if (layout == null) return;
    final p = layout.cellAt(local);
    if (p == null) return;
    final c = widget.controller;
    final changed = start ? c.grab(p) : c.moveTo(p);
    if (changed && !start) {
      HapticFeedback.selectionClick();
    }
    if (changed) widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final bank = SpriteBank.instance;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = BoardLayout(widget.controller.level, size);
        _layout = layout;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (d) => _handleAt(d.localPosition, start: true),
          onPanUpdate: (d) => _handleAt(d.localPosition, start: false),
          onTapDown: (d) => _handleAt(d.localPosition, start: true),
          child: AnimatedBuilder(
            animation: Listenable.merge([_clock, _solve, widget.controller]),
            builder: (context, _) {
              return CustomPaint(
                size: size,
                painter: BoardPainter(
                  level: widget.controller.level,
                  path: List<Pos>.from(widget.controller.path),
                  layout: layout,
                  bank: bank,
                  t: _clock.value * 100,
                  solved: widget.controller.solved,
                  solveT: _solve.value,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
