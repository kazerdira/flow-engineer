import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────
//  ECONOMY
//
//  TWO completely separate currencies. Never mixed. Never confused.
//
//  ⭐ GOLD STAR
//  - Source 1: collect star token on grid during gameplay
//  - Source 2: complete a level (win) — 1 star, ONE TIME ONLY
//  - Source 3: convert gems → 12 💎 = 1 ⭐
//  - Spend: buy 1 extra arrow (cost scales per world)
//    World 1: 1⭐  World 2: 2⭐  World 3: 3⭐ ... World 6: 6⭐
//  - Replay logic: only earn new stars above your previous best
//
//  💎 GEM
//  - Source 1: watch ad → +5 💎 (available from level 1, day 1)
//  - Source 2: complete a world → +100 💎 (ONE TIME per world, never again)
//  - Spend 1: place arrow on a star cell → costs 7 💎
//  - Spend 2: convert to star → 12 💎 = 1 ⭐
//
//  SEPARATION OF CONCERN:
//  - Economy owns ALL currency logic
//  - GameController calls Economy methods, never touches prefs directly
//  - ProgressManager calls Economy for rewards, never calculates currency
//  - UI reads from Economy getters only
// ─────────────────────────────────────────────────────────────────

class Economy {
  // ── Costs — single source of truth ───────────
  static const int gemPerAd          = 5;    // watching one ad
  static const int gemPerWorldBonus  = 100;  // completing a world first time
  static const int gemToStarCost     = 12;   // convert gems to 1 star
  static const int gemStarCellCost   = 7;    // place arrow ON a star cell
  static const int maxArrowsPerLevel = 2;    // prevent brute forcing

  /// Arrow cost in stars scales with world difficulty
  /// World 0→1⭐  World 1→2⭐  ...  World 5→6⭐
  static int arrowCostInStars(int worldIndex) => worldIndex + 1;

  // ── Singleton ─────────────────────────────────
  static Economy? _instance;
  static Economy get instance => _instance ??= Economy._();
  Economy._();

  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // ─────────────────────────────────────────────
  //  BALANCES
  // ─────────────────────────────────────────────

  int get stars => _prefs.getInt('balance_stars') ?? 0;
  int get gems  => _prefs.getInt('balance_gems')  ?? 25; // start with 25 gems

  Future<void> _setStars(int v) => _prefs.setInt('balance_stars', v);
  Future<void> _setGems(int v)  => _prefs.setInt('balance_gems',  v);

  // ─────────────────────────────────────────────
  //  EARNING
  // ─────────────────────────────────────────────

  /// Player collected a star token on the grid
  Future<void> earnStarFromGrid() async {
    await _setStars(stars + 1);
  }

  /// Player won a level — give 1 star ONE TIME ONLY
  /// previousBestStars = stars saved for this level before this run
  /// newStars = stars collected this run
  /// Returns how many NEW stars were added to balance
  Future<int> earnFromLevelComplete({
    required int globalLevelId,
    required int previousBestStars,
    required int newStarsCollected,
  }) async {
    int added = 0;

    // Completion bonus: 1 star, only if never completed before
    final wasNeverCompleted = previousBestStars == 0;
    if (wasNeverCompleted) {
      await _setStars(stars + 1);
      added += 1;
    }

    // Grid token stars: only earn the DIFFERENCE above previous best
    final tokenDiff = newStarsCollected - previousBestStars;
    if (tokenDiff > 0) {
      await _setStars(stars + tokenDiff);
      added += tokenDiff;
    }

    return added;
  }

  /// Player watched an ad
  Future<void> earnGemsFromAd() async {
    await _setGems(gems + gemPerAd);
  }

  /// Player completed a world for the first time
  /// Returns true if bonus was given (false if already claimed)
  Future<bool> claimWorldBonus(int worldIndex) async {
    final key = 'world_bonus_$worldIndex';
    if (_prefs.getBool(key) ?? false) return false; // already claimed
    await _prefs.setBool(key, true);
    await _setGems(gems + gemPerWorldBonus);
    return true;
  }

  bool hasClaimedWorldBonus(int worldIndex) =>
      _prefs.getBool('world_bonus_$worldIndex') ?? false;

  // ─────────────────────────────────────────────
  //  SPENDING — STARS
  // ─────────────────────────────────────────────

  bool canBuyArrow(int worldIndex) => stars >= arrowCostInStars(worldIndex);

  /// Returns true if purchase succeeded
  Future<bool> spendStarsForArrow(int worldIndex) async {
    final cost = arrowCostInStars(worldIndex);
    if (stars < cost) return false;
    await _setStars(stars - cost);
    return true;
  }

  // ─────────────────────────────────────────────
  //  SPENDING — GEMS
  // ─────────────────────────────────────────────

  bool get canConvertGemsToStar => gems >= gemToStarCost;

  /// Convert 12 gems to 1 star
  Future<bool> convertGemsToStar() async {
    if (!canConvertGemsToStar) return false;
    await _setGems(gems - gemToStarCost);
    await _setStars(stars + 1);
    return true;
  }

  bool get canPayStarCell => gems >= gemStarCellCost;

  /// Pay 7 gems to place arrow on a star cell
  Future<bool> payForStarCell() async {
    if (!canPayStarCell) return false;
    await _setGems(gems - gemStarCellCost);
    return true;
  }

  // ─────────────────────────────────────────────
  //  PER-LEVEL TRACKING
  //  Prevents buying infinite arrows on one level
  // ─────────────────────────────────────────────

  int _arrowsBoughtThisLevel = 0;

  void resetLevelSession() {
    _arrowsBoughtThisLevel = 0;
  }

  bool get canBuyMoreArrows => _arrowsBoughtThisLevel < maxArrowsPerLevel;

  void recordArrowPurchase() {
    _arrowsBoughtThisLevel++;
  }
}
