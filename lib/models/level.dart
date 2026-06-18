import 'dart:math';

/// A grid coordinate (row, col).
class Pos {
  final int r;
  final int c;
  const Pos(this.r, this.c);

  @override
  bool operator ==(Object other) => other is Pos && other.r == r && other.c == c;

  @override
  int get hashCode => r * 1000 + c;

  Pos shifted(int dr, int dc) => Pos(r + dr, c + dc);

  @override
  String toString() => '($r,$c)';
}

/// Undirected edge between two adjacent cells, stored canonically.
class Edge {
  final Pos a;
  final Pos b;
  const Edge._(this.a, this.b);

  factory Edge(Pos x, Pos y) {
    final first = (x.r < y.r || (x.r == y.r && x.c <= y.c));
    return first ? Edge._(x, y) : Edge._(y, x);
  }

  @override
  bool operator ==(Object other) => other is Edge && other.a == a && other.b == b;

  @override
  int get hashCode => a.hashCode * 1000003 ^ b.hashCode;
}

enum WallKind { rift, broken }

/// A fully described, guaranteed-solvable puzzle.
class Level {
  final int index;
  final int rows;
  final int cols;
  final Set<Pos> islands;
  final Pos start;
  final Pos end;
  final Map<Edge, WallKind> walls;
  final Map<Pos, int> shapeOf; // island sprite variant per cell
  final List<Pos> solution; // a valid Hamiltonian path start..end

  const Level({
    required this.index,
    required this.rows,
    required this.cols,
    required this.islands,
    required this.start,
    required this.end,
    required this.walls,
    required this.shapeOf,
    required this.solution,
  });

  bool isIsland(Pos p) => islands.contains(p);
  bool isWalled(Pos a, Pos b) => walls.containsKey(Edge(a, b));

  /// Adjacent island neighbours of [p] that are not blocked by a wall.
  List<Pos> openNeighbours(Pos p) {
    const deltas = [Pos(-1, 0), Pos(1, 0), Pos(0, -1), Pos(0, 1)];
    final res = <Pos>[];
    for (final d in deltas) {
      final n = Pos(p.r + d.r, p.c + d.c);
      if (islands.contains(n) && !isWalled(p, n)) res.add(n);
    }
    return res;
  }
}

/// Generates reproducible, always-solvable levels.
///
/// The solution is a self-avoiding walk through a subset of grid cells, so a
/// Hamiltonian path from [start] to [end] always exists. Extra lava rifts are
/// added on some non-solution adjacencies for theme and constraint.
class LevelGenerator {
  static const _shapeWeights = <int, int>{
    // index -> weight (0 round, 1 hex, 2 small)
    0: 4,
    1: 3,
    2: 3,
  };

  static Level generate(int index) {
    final spec = _specFor(index);
    // Deterministic per level, with fallback reseeding if a walk gets stuck.
    for (int salt = 0; salt < 200; salt++) {
      final rng = Random(index * 100003 + salt * 7919 + 17);
      final walk = _selfAvoidingWalk(spec.rows, spec.cols, spec.cells, rng);
      if (walk == null) continue;
      return _buildLevel(index, spec, walk, rng);
    }
    // Extremely unlikely fallback: a simple snake over a small grid.
    return _snakeFallback(index, spec);
  }

  static _Spec _specFor(int index) {
    // Smooth difficulty curve.
    final t = index;
    int rows, cols, cells;
    if (t < 3) {
      rows = 3;
      cols = 3;
      cells = 6 + t; // 6,7,8
    } else if (t < 7) {
      rows = 4;
      cols = 4;
      cells = 10 + (t - 3); // 10..13
    } else if (t < 12) {
      rows = 5;
      cols = 4;
      cells = 14 + (t - 7); // 14..18
    } else if (t < 18) {
      rows = 5;
      cols = 5;
      cells = 18 + (t - 12); // 18..23
    } else if (t < 26) {
      rows = 6;
      cols = 5;
      cells = 24 + (t - 18); // 24..31
    } else {
      rows = 6;
      cols = 6;
      cells = 30 + min(6, (t - 26)); // 30..36
    }
    cells = min(cells, rows * cols);
    final wallChance = (0.22 + index * 0.012).clamp(0.22, 0.55);
    return _Spec(rows, cols, cells, wallChance);
  }

  static List<Pos>? _selfAvoidingWalk(int rows, int cols, int target, Random rng) {
    final all = <Pos>[
      for (int r = 0; r < rows; r++)
        for (int c = 0; c < cols; c++) Pos(r, c)
    ];
    final startCell = all[rng.nextInt(all.length)];
    final path = <Pos>[startCell];
    final used = <Pos>{startCell};

    bool dfs() {
      if (path.length == target) return true;
      final cur = path.last;
      final cands = _freeNeighbours(cur, rows, cols, used);
      if (cands.isEmpty) return false;
      // Warnsdorff: prefer moves that keep the most flexibility but with
      // randomness so layouts vary. Sort by onward-degree, shuffle ties.
      cands.shuffle(rng);
      cands.sort((x, y) {
        final dx = _freeNeighbours(x, rows, cols, used).length;
        final dy = _freeNeighbours(y, rows, cols, used).length;
        return dx.compareTo(dy);
      });
      for (final n in cands) {
        path.add(n);
        used.add(n);
        if (dfs()) return true;
        path.removeLast();
        used.remove(n);
      }
      return false;
    }

    return dfs() ? path : null;
  }

  static List<Pos> _freeNeighbours(Pos p, int rows, int cols, Set<Pos> used) {
    const deltas = [Pos(-1, 0), Pos(1, 0), Pos(0, -1), Pos(0, 1)];
    final res = <Pos>[];
    for (final d in deltas) {
      final n = Pos(p.r + d.r, p.c + d.c);
      if (n.r < 0 || n.c < 0 || n.r >= rows || n.c >= cols) continue;
      if (used.contains(n)) continue;
      res.add(n);
    }
    return res;
  }

  static Level _buildLevel(int index, _Spec spec, List<Pos> walk, Random rng) {
    final islands = walk.toSet();
    final solutionEdges = <Edge>{};
    for (int i = 0; i + 1 < walk.length; i++) {
      solutionEdges.add(Edge(walk[i], walk[i + 1]));
    }

    // Candidate walls: adjacencies among islands that are NOT on the solution.
    final walls = <Edge, WallKind>{};
    const deltas = [Pos(1, 0), Pos(0, 1)];
    for (final p in islands) {
      for (final d in deltas) {
        final n = Pos(p.r + d.r, p.c + d.c);
        if (!islands.contains(n)) continue;
        final e = Edge(p, n);
        if (solutionEdges.contains(e)) continue;
        if (rng.nextDouble() < spec.wallChance) {
          walls[e] = rng.nextDouble() < 0.32 ? WallKind.broken : WallKind.rift;
        }
      }
    }

    final shapeOf = <Pos, int>{};
    for (final p in islands) {
      shapeOf[p] = _weightedShape(rng);
    }

    return Level(
      index: index,
      rows: spec.rows,
      cols: spec.cols,
      islands: islands,
      start: walk.first,
      end: walk.last,
      walls: walls,
      shapeOf: shapeOf,
      solution: walk,
    );
  }

  static int _weightedShape(Random rng) {
    final total = _shapeWeights.values.reduce((a, b) => a + b);
    int roll = rng.nextInt(total);
    for (final entry in _shapeWeights.entries) {
      if (roll < entry.value) return entry.key;
      roll -= entry.value;
    }
    return 0;
  }

  static Level _snakeFallback(int index, _Spec spec) {
    final walk = <Pos>[];
    for (int r = 0; r < spec.rows; r++) {
      if (r.isEven) {
        for (int c = 0; c < spec.cols; c++) {
          walk.add(Pos(r, c));
        }
      } else {
        for (int c = spec.cols - 1; c >= 0; c--) {
          walk.add(Pos(r, c));
        }
      }
    }
    final islands = walk.toSet();
    final shapeOf = {for (final p in islands) p: 0};
    return Level(
      index: index,
      rows: spec.rows,
      cols: spec.cols,
      islands: islands,
      start: walk.first,
      end: walk.last,
      walls: const {},
      shapeOf: shapeOf,
      solution: walk,
    );
  }
}

class _Spec {
  final int rows;
  final int cols;
  final int cells;
  final double wallChance;
  const _Spec(this.rows, this.cols, this.cells, this.wallChance);
}
