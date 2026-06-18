import 'package:shared_preferences/shared_preferences.dart';

/// Persists how far the player has progressed and per-level star ratings.
class ProgressStore {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  static const _kUnlocked = 'unlocked_level';
  static const _kStarsPrefix = 'stars_';
  static const int totalLevels = 40;

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  int get unlockedLevel => _prefs?.getInt(_kUnlocked) ?? 0;

  int starsFor(int level) => _prefs?.getInt('$_kStarsPrefix$level') ?? 0;

  Future<void> recordWin(int level, int stars) async {
    await init();
    final prev = starsFor(level);
    if (stars > prev) {
      await _prefs!.setInt('$_kStarsPrefix$level', stars);
    }
    final next = level + 1;
    if (next > unlockedLevel && next < totalLevels) {
      await _prefs!.setInt(_kUnlocked, next);
    }
  }

  int get totalStars {
    int sum = 0;
    for (int i = 0; i < totalLevels; i++) {
      sum += starsFor(i);
    }
    return sum;
  }
}
