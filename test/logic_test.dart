import 'package:flutter_test/flutter_test.dart';
import 'package:lava_safe_islands/data/progress_store.dart';
import 'package:lava_safe_islands/game/puzzle_controller.dart';
import 'package:lava_safe_islands/models/level.dart';

void main() {
  test('generated levels are valid and solvable', () {
    for (int i = 0; i < ProgressStore.totalLevels; i++) {
      final lvl = LevelGenerator.generate(i);
      final sol = lvl.solution;

      // covers every island exactly once
      expect(sol.toSet().length, sol.length, reason: 'level $i has repeats');
      expect(sol.toSet(), lvl.islands, reason: 'level $i misses islands');
      expect(sol.first, lvl.start);
      expect(sol.last, lvl.end);

      // every step is an open adjacency
      for (int k = 0; k + 1 < sol.length; k++) {
        final a = sol[k], b = sol[k + 1];
        final manhattan = (a.r - b.r).abs() + (a.c - b.c).abs();
        expect(manhattan, 1, reason: 'level $i step $k not adjacent');
        expect(lvl.isWalled(a, b), false, reason: 'level $i step $k walled');
      }

      // walls never sit on the solution path
      for (int k = 0; k + 1 < sol.length; k++) {
        expect(lvl.walls.containsKey(Edge(sol[k], sol[k + 1])), false);
      }
    }
  });

  test('controller detects a win when the solution is drawn', () {
    final lvl = LevelGenerator.generate(8);
    final c = PuzzleController(lvl);
    expect(c.solved, false);
    for (int k = 1; k < lvl.solution.length; k++) {
      final moved = c.moveTo(lvl.solution[k]);
      expect(moved, true, reason: 'step $k should be accepted');
    }
    expect(c.solved, true);
    expect(c.stars, 3);
  });

  test('controller rejects walled and non-adjacent moves', () {
    final lvl = LevelGenerator.generate(10);
    final c = PuzzleController(lvl);
    // jumping to the end immediately should fail unless adjacent+open
    final far = lvl.end;
    if ((far.r - lvl.start.r).abs() + (far.c - lvl.start.c).abs() > 1) {
      expect(c.moveTo(far), false);
    }
    expect(c.path.length, 1);
  });

  test('backtracking removes the last cell', () {
    final lvl = LevelGenerator.generate(5);
    final c = PuzzleController(lvl);
    c.moveTo(lvl.solution[1]);
    c.moveTo(lvl.solution[2]);
    expect(c.path.length, 3);
    c.moveTo(lvl.solution[1]); // step back
    expect(c.path.length, 2);
  });
}
