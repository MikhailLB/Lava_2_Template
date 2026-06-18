import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lava_safe_islands/game/board_layout.dart';
import 'package:lava_safe_islands/game/board_painter.dart';
import 'package:lava_safe_islands/game/sprite_bank.dart';
import 'package:lava_safe_islands/models/level.dart';
import 'package:lava_safe_islands/theme.dart';

Future<void> _dump(String name, Level level, List<Pos> path,
    {bool solved = false}) async {
  const size = Size(720, 960);
  final layout = BoardLayout(level, size);
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(Offset.zero & size, Paint()..color = LavaColors.bgDeep);
  BoardPainter(
    level: level,
    path: path,
    layout: layout,
    bank: SpriteBank.instance,
    t: 0.6,
    solved: solved,
    solveT: solved ? 1.0 : 0.0,
  ).paint(canvas, size);
  final pic = recorder.endRecording();
  final img = await pic.toImage(size.width.toInt(), size.height.toInt());
  final bytes = await img.toByteData(format: ImageByteFormat.png);
  Directory('build').createSync(recursive: true);
  File('build/$name').writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('render board previews', () async {
    await SpriteBank.instance.load();

    final l1 = LevelGenerator.generate(5);
    await _dump('preview_solved.png', l1, l1.solution, solved: true);
    await _dump('preview_partial.png', l1, l1.solution.sublist(0, (l1.solution.length / 2).ceil()));

    final l2 = LevelGenerator.generate(20);
    await _dump('preview_big_solved.png', l2, l2.solution, solved: true);
    await _dump('preview_big_empty.png', l2, [l2.start]);
  });
}
