import 'package:shared_preferences/shared_preferences.dart';
import '../utils/level_generator.dart';
import '../utils/economy.dart';
import '../models/models.dart';

class ProgressManager {
  static const int levelsPerWorld = 20;
  static const int totalWorlds = 6;

  static ProgressManager? _instance;
  static ProgressManager get instance => _instance ??= ProgressManager._();
  ProgressManager._();

  late SharedPreferences _prefs;
  bool _initialized = false;
  final LevelGenerator _gen = LevelGenerator();

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    await Economy.instance.init();
    _initialized = true;
  }

  int get currentWorld => _prefs.getInt('world') ?? 0;
  int get currentLevel => _prefs.getInt('level') ?? 0;
  int get totalScore => _prefs.getInt('score') ?? 0;

  int starsForLevel(int globalId) => _prefs.getInt('stars_$globalId') ?? 0;

  bool isLevelUnlocked(int worldIndex, int levelIndex) {
    final target = _globalId(worldIndex, levelIndex);
    final unlocked = _globalId(currentWorld, currentLevel);
    return target <= unlocked;
  }

  // ── Complete Level ────────────────────────────
  // Returns how many new stars were added to balance (for UI display)

  Future<int> completeLevel(int globalId, int starsEarned) async {
    final existing = starsForLevel(globalId);

    // Save best star count for this level
    if (starsEarned > existing) {
      await _prefs.setInt('stars_$globalId', starsEarned);
    }

    // Economy handles actual currency rewards
    final newStarsAdded = await Economy.instance.earnFromLevelComplete(
      globalLevelId: globalId,
      previousBestStars: existing,
      newStarsCollected: starsEarned,
    );

    await _prefs.setInt('score', totalScore + starsEarned * 100);

    // Advance progress
    final world = globalId ~/ levelsPerWorld;
    final level = globalId % levelsPerWorld;
    final next = level + 1;

    if (next >= levelsPerWorld) {
      final nextWorld = world + 1;
      if (nextWorld < totalWorlds) {
        await _prefs.setInt('world', nextWorld);
        await _prefs.setInt('level', 0);
      }
      // Check world completion bonus — one time only
      await Economy.instance.claimWorldBonus(world);
    } else {
      if (world >= currentWorld) {
        await _prefs.setInt('world', world);
        await _prefs.setInt('level', next);
      }
    }

    return newStarsAdded;
  }

  LevelDef getLevel(int worldIndex, int levelIndex) => _gen.generate(
        worldIndex: worldIndex,
        levelIndex: levelIndex,
        globalLevelId: _globalId(worldIndex, levelIndex),
      );

  LevelDef getCurrentLevel() => getLevel(currentWorld, currentLevel);

  LevelDef getNextLevel(int currentGlobalId) {
    final world = currentGlobalId ~/ levelsPerWorld;
    final level = currentGlobalId % levelsPerWorld;
    final next = level + 1;
    if (next >= levelsPerWorld) {
      return getLevel((world + 1).clamp(0, totalWorlds - 1), 0);
    }
    return getLevel(world, next);
  }

  int _globalId(int world, int level) => world * levelsPerWorld + level;

  bool get adsRemoved => _prefs.getBool('no_ads') ?? false;
  Future<void> removeAds() => _prefs.setBool('no_ads', true);
  Future<void> resetAll() async => _prefs.clear();

  int totalStarsForLevel(int globalId) =>
      _prefs.getInt('total_stars_$globalId') ?? 0;

  Future<void> saveTotalStars(int globalId, int total) async {
    if ((_prefs.getInt('total_stars_$globalId') ?? 0) == 0) {
      await _prefs.setInt('total_stars_$globalId', total);
    }
  }
}
