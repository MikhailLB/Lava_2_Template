import 'dart:ui';

import '../models/level.dart';

/// Maps grid coordinates to pixel space within a board rectangle.
class BoardLayout {
  final Level level;
  final Size size;
  late final double cell;
  late final Offset origin;

  BoardLayout(this.level, this.size) {
    final padX = size.width * 0.04;
    final padY = size.height * 0.04;
    final availW = size.width - padX * 2;
    final availH = size.height - padY * 2;
    final cellW = availW / level.cols;
    final cellH = availH / level.rows;
    cell = (cellW < cellH ? cellW : cellH).clamp(1.0, double.infinity);
    final boardW = cell * level.cols;
    final boardH = cell * level.rows;
    origin = Offset(
      (size.width - boardW) / 2,
      (size.height - boardH) / 2,
    );
  }

  Offset center(Pos p) => Offset(
        origin.dx + (p.c + 0.5) * cell,
        origin.dy + (p.r + 0.5) * cell,
      );

  /// Returns the island cell under [o], or null if none / out of tolerance.
  Pos? cellAt(Offset o) {
    final cc = ((o.dx - origin.dx) / cell).floor();
    final rr = ((o.dy - origin.dy) / cell).floor();
    final p = Pos(rr, cc);
    if (!level.isIsland(p)) return null;
    return p;
  }
}
