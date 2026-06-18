import 'package:flutter/foundation.dart';

import '../models/level.dart';

/// Holds the mutable state of an in-progress puzzle: the bridge path the player
/// is drawing, plus the rules for extending / trimming it.
class PuzzleController extends ChangeNotifier {
  PuzzleController(this.level) {
    path = [level.start];
  }

  final Level level;
  late List<Pos> path;
  bool solved = false;
  int hintsUsed = 0;
  int resets = 0;

  bool get isComplete => solved;

  Pos get head => path.last;

  bool inPath(Pos p) => path.contains(p);

  /// Fraction of islands currently covered (for HUD progress).
  double get coverage => path.length / level.islands.length;

  void reset() {
    if (solved) return;
    path = [level.start];
    resets++;
    notifyListeners();
  }

  /// Called when the player grabs a cell to begin/continue drawing.
  /// Returns true if the touch started a meaningful interaction.
  bool grab(Pos p) {
    if (solved) return false;
    if (p == level.start) {
      path = [level.start];
      notifyListeners();
      return true;
    }
    final idx = path.indexOf(p);
    if (idx >= 0) {
      // Grab mid-path: cut the tail so the player can re-route from here.
      path = path.sublist(0, idx + 1);
      notifyListeners();
      return true;
    }
    if (p == head) return true;
    return false;
  }

  /// Try to move the path head to [p]. Handles append, backtrack, retarget and
  /// single-cell straight-line fills (for fast drags). Returns true if changed.
  bool moveTo(Pos p) {
    if (solved) return false;
    if (p == head) return false;
    if (!level.isIsland(p)) return false;

    // Backtrack onto the previous cell.
    if (path.length >= 2 && p == path[path.length - 2]) {
      path.removeLast();
      _afterChange();
      return true;
    }

    // Grabbed an earlier cell -> trim tail to it.
    final idx = path.indexOf(p);
    if (idx >= 0) {
      path = path.sublist(0, idx + 1);
      _afterChange();
      return true;
    }

    // Direct adjacency.
    if (_adjacentOpen(head, p)) {
      path.add(p);
      _afterChange();
      return true;
    }

    // One-cell straight gap (fast drag): fill the intermediate cell.
    final mid = _midpoint(head, p);
    if (mid != null &&
        !path.contains(mid) &&
        _adjacentOpen(head, mid) &&
        _adjacentOpen(mid, p)) {
      path.add(mid);
      path.add(p);
      _afterChange();
      return true;
    }
    return false;
  }

  Pos? _midpoint(Pos a, Pos b) {
    if (a.r == b.r && (a.c - b.c).abs() == 2) {
      return Pos(a.r, (a.c + b.c) ~/ 2);
    }
    if (a.c == b.c && (a.r - b.r).abs() == 2) {
      return Pos((a.r + b.r) ~/ 2, a.c);
    }
    return null;
  }

  bool _adjacentOpen(Pos a, Pos b) {
    final manhattan = (a.r - b.r).abs() + (a.c - b.c).abs();
    if (manhattan != 1) return false;
    return level.isIsland(b) && !level.isWalled(a, b);
  }

  void _afterChange() {
    if (head == level.end && path.length == level.islands.length) {
      solved = true;
    }
    notifyListeners();
  }

  /// Returns the next cell suggested by the canonical solution, given how far
  /// the current path matches it. Used by the hint button. Null if already
  /// fully matching / solved.
  Pos? hintNext() {
    final sol = level.solution;
    // longest common prefix with current path
    int k = 0;
    while (k < path.length && k < sol.length && path[k] == sol[k]) {
      k++;
    }
    if (k == 0) return sol.isNotEmpty ? sol[0] : null;
    if (k >= sol.length) return null;
    return sol[k];
  }

  /// Apply a hint: trim to the matching prefix and extend by one solution step.
  void applyHint() {
    if (solved) return;
    final sol = level.solution;
    int k = 0;
    while (k < path.length && k < sol.length && path[k] == sol[k]) {
      k++;
    }
    path = sol.sublist(0, (k + 1).clamp(1, sol.length));
    hintsUsed++;
    _afterChange();
  }

  /// Debug helper: fill the whole solution and mark solved.
  void debugSolve() {
    path = List<Pos>.from(level.solution);
    solved = true;
    notifyListeners();
  }

  int get stars {
    if (!solved) return 0;
    if (hintsUsed == 0 && resets == 0) return 3;
    if (hintsUsed <= 1) return 2;
    return 1;
  }
}
