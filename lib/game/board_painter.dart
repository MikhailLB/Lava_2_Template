import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/level.dart';
import '../theme.dart';
import 'board_layout.dart';
import 'sprite_bank.dart';

class BoardPainter extends CustomPainter {
  final Level level;
  final List<Pos> path;
  final BoardLayout layout;
  final SpriteBank bank;
  final double t; // continuous animation clock (seconds)
  final bool solved;
  final double solveT; // 0..1 win animation

  BoardPainter({
    required this.level,
    required this.path,
    required this.layout,
    required this.bank,
    required this.t,
    required this.solved,
    required this.solveT,
  });

  double get cell => layout.cell;
  double get bridgeW => cell * 0.40;

  @override
  void paint(Canvas canvas, Size size) {
    _drawIslandGlows(canvas);
    _drawIslands(canvas);
    _drawWalls(canvas);
    _drawPath(canvas);
    _drawHints(canvas);
    _drawEndpoints(canvas);
  }

  // --- islands -------------------------------------------------------------

  void _drawIslandGlows(Canvas canvas) {
    final glow = Paint()
      ..color = LavaColors.ember.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    for (final p in level.islands) {
      final c = layout.center(p);
      canvas.drawCircle(c, cell * 0.46, glow);
    }
  }

  void _drawIslands(Canvas canvas) {
    // soft contact shadow first
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    for (final p in level.islands) {
      final c = layout.center(p).translate(0, cell * 0.06);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: cell * 0.78, height: cell * 0.5),
        shadow,
      );
    }
    for (final p in level.islands) {
      final img = bank.islandShape(level.shapeOf[p] ?? 0);
      _drawContained(canvas, img, layout.center(p), cell * 0.94);
    }
  }

  // --- walls ---------------------------------------------------------------

  void _drawWalls(Canvas canvas) {
    level.walls.forEach((edge, kind) {
      final a = layout.center(edge.a);
      final b = layout.center(edge.b);
      if (kind == WallKind.broken) {
        _drawOrientedY(canvas, bank.img('bridge_broken'), (a + b) / 2,
            alongLen: _dist(a, b) * 1.02, acrossW: bridgeW * 1.05, dir: b - a);
      } else {
        // lava rift: crack runs perpendicular to the blocked passage.
        final edgeDir = (b - a);
        final perp = Offset(-edgeDir.dy, edgeDir.dx);
        _drawOrientedX(canvas, bank.img('lava_rift'), (a + b) / 2,
            lengthX: cell * 1.02, thickness: cell * 0.5, axis: perp);
      }
    });
  }

  // --- path / bridges ------------------------------------------------------

  void _drawPath(Canvas canvas) {
    if (path.length < 2) return;
    final img = bank.img('bridge_straight');
    for (int i = 0; i + 1 < path.length; i++) {
      final a = layout.center(path[i]);
      final b = layout.center(path[i + 1]);
      _drawOrientedY(canvas, img, (a + b) / 2,
          alongLen: _dist(a, b), acrossW: bridgeW, dir: b - a);
    }
  }

  // --- hints: pulse the head + show reachable neighbours -------------------

  void _drawHints(Canvas canvas) {
    if (solved) return;
    final head = path.last;
    final hc = layout.center(head);

    // pulsing ring on the current head
    final pulse = 0.5 + 0.5 * sin(t * 4.0);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 + pulse * 2
      ..color = LavaColors.lavaHot.withValues(alpha: 0.35 + pulse * 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(hc, cell * (0.36 + pulse * 0.05), ring);

    // small dots on open, not-yet-used neighbours
    if (path.length < level.islands.length) {
      final dot = Paint()
        ..color = LavaColors.lavaHot.withValues(alpha: 0.25 + pulse * 0.25);
      for (final n in level.openNeighbours(head)) {
        if (path.contains(n)) continue;
        canvas.drawCircle(layout.center(n), cell * 0.07, dot);
      }
    }
  }

  // --- flag + totem --------------------------------------------------------

  void _drawEndpoints(Canvas canvas) {
    _drawStanding(canvas, bank.img('flag_start'), layout.center(level.start),
        cell * 1.2);
    final totemScale = 1.32 + (solved ? 0.12 * sin(solveT * pi) : 0.0);
    if (solved) {
      final glow = Paint()
        ..color = LavaColors.lavaHot.withValues(alpha: 0.5 * solveT)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
      canvas.drawCircle(layout.center(level.end), cell * 0.7, glow);
    }
    _drawStanding(canvas, bank.img('totem_finish'), layout.center(level.end),
        cell * totemScale);
  }

  // --- drawing helpers -----------------------------------------------------

  void _drawContained(Canvas canvas, ui.Image img, Offset center, double box,
      {double opacity = 1}) {
    final iw = img.width.toDouble();
    final ih = img.height.toDouble();
    final s = box / max(iw, ih);
    final dst = Rect.fromCenter(center: center, width: iw * s, height: ih * s);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, iw, ih),
      dst,
      Paint()
        ..filterQuality = FilterQuality.high
        ..color = Colors.white.withValues(alpha: opacity),
    );
  }

  /// Draws [img] standing on the ground: its bottom rests slightly below the
  /// cell centre so it reads as planted on the island.
  void _drawStanding(Canvas canvas, ui.Image img, Offset center, double pixelHeight) {
    final iw = img.width.toDouble();
    final ih = img.height.toDouble();
    final h = pixelHeight;
    final w = iw * (h / ih);
    final bottom = center.dy + cell * 0.34;
    final dst = Rect.fromLTWH(center.dx - w / 2, bottom - h, w, h);
    canvas.drawImageRect(img, Rect.fromLTWH(0, 0, iw, ih), dst,
        Paint()..filterQuality = FilterQuality.high);
  }

  /// Draws a sprite whose natural "length" axis is vertical (+y), oriented so
  /// that +y maps onto [dir].
  void _drawOrientedY(Canvas canvas, ui.Image img, Offset center,
      {required double alongLen, required double acrossW, required Offset dir}) {
    final len = dir.distance;
    if (len == 0) return;
    final ux = dir.dx / len, uy = dir.dy / len;
    final r = atan2(-ux, uy);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(r);
    final dst =
        Rect.fromCenter(center: Offset.zero, width: acrossW, height: alongLen);
    canvas.drawImageRect(img, _full(img), dst,
        Paint()..filterQuality = FilterQuality.high);
    canvas.restore();
  }

  /// Draws a sprite whose natural "length" axis is horizontal (+x), oriented so
  /// that +x maps onto [axis].
  void _drawOrientedX(Canvas canvas, ui.Image img, Offset center,
      {required double lengthX, required double thickness, required Offset axis}) {
    final len = axis.distance;
    if (len == 0) return;
    final r = atan2(axis.dy, axis.dx);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(r);
    final dst =
        Rect.fromCenter(center: Offset.zero, width: lengthX, height: thickness);
    canvas.drawImageRect(img, _full(img), dst,
        Paint()..filterQuality = FilterQuality.high);
    canvas.restore();
  }

  Rect _full(ui.Image img) =>
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());

  double _dist(Offset a, Offset b) => (a - b).distance;

  @override
  bool shouldRepaint(covariant BoardPainter old) =>
      old.path != path ||
      old.t != t ||
      old.solved != solved ||
      old.solveT != solveT ||
      old.level != level;
}
