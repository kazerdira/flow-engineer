import '../models/models.dart';

// ─────────────────────────────────────────────────────────────────
//  DIFFICULTY TABLE — ALWAYS INCREASING FLOW
//
//  Design laws (never break these):
//  1. Every level is harder than the previous — no plateaus
//  2. arrowBudget NEVER increases within a world
//  3. New mechanics introduced gently then combined mercilessly
//  4. Budget:2 is the hardest state — every arrow must do 2+ jobs
//  5. Each world has a clear identity — one dominant mechanic
//
//  World progression:
//  W0 Electric  → Pure routing, clean grid, learn the basics
//  W1 Lava      → Walls as mazes, fixed arrows as double traps
//  W2 Arctic    → Ice momentum, slides as budget savers
//  W3 Cyber     → Teleporters as mandatory shortcuts
//  W4 Void      → Fragile tiles + void, order of placement matters
//  W5 Chaos     → Multi-ball, mud timing, everything combined
// ─────────────────────────────────────────────────────────────────

class DifficultyTable {
  static DifficultyProfile getProfile(int worldIndex, int levelIndex) {
    final world = worldIndex.clamp(0, _worldProfiles.length - 1);
    final level = levelIndex.clamp(0, 19);
    return _worldProfiles[world][level];
  }

  // ── WORLD 0: Electric ─────────────────────────────────────────
  // L1: generous — just learn arrows exist
  // L3: first real think (wall + fixed arrow + tight budget)
  // L8: budget drops to 2 — every arrow must work hard
  // L16+: elite — 7x7 grid, 2 arrows, 5 traps

  static final List<DifficultyProfile> _electric = [
    // L1 — "oh this is cute"
    DifficultyProfile(gridSize:4, arrowBudget:5, fixedArrowCount:0, wallCount:0, iceCount:0, voidCount:0, teleportPairs:0, starCount:0, mudCount:0, switchGatePairs:0, minPathLength:3),
    // L2 — first star, still comfortable
    DifficultyProfile(gridSize:4, arrowBudget:4, fixedArrowCount:0, wallCount:0, iceCount:0, voidCount:0, teleportPairs:0, starCount:1, mudCount:0, switchGatePairs:0, minPathLength:4),
    // L3 — "wait I have to think already?" wall + trap + budget one short
    DifficultyProfile(gridSize:5, arrowBudget:3, fixedArrowCount:1, wallCount:1, iceCount:0, voidCount:0, teleportPairs:0, starCount:1, mudCount:0, switchGatePairs:0, minPathLength:5),
    // L4 — two traps, need to read board before placing
    DifficultyProfile(gridSize:5, arrowBudget:3, fixedArrowCount:2, wallCount:2, iceCount:0, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:0, minPathLength:6),
    // L5 — "this is so clever" moment
    DifficultyProfile(gridSize:5, arrowBudget:3, fixedArrowCount:2, wallCount:3, iceCount:0, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:0, minPathLength:6),
    // L6 — larger grid, 3 traps
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:3, iceCount:0, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:0, minPathLength:7),
    // L7 — 4 walls, stars behind traps
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:0, minPathLength:8),
    // L8 — budget drops to 2. Every arrow must do 2 jobs
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:3, wallCount:4, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:0, minPathLength:8),
    // L9
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:4, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:0, minPathLength:9),
    // L10 — switch/gate introduced
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:9),
    // L11
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:10),
    // L12
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:10),
    // L13
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:11),
    // L14
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:11),
    // L15
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:12),
    // L16 — elite territory
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:7, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:12),
    // L17
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:13),
    // L18
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:13),
    // L19
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:14),
    // L20 — hardest electric
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:8, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:15),
  ];

  // ── WORLD 1: Lava ─────────────────────────────────────────────
  // Enters already at Electric L8 level. No gentle intro.
  // Fixed arrows point INTO walls — double trap from L1.
  // Switch/gates used to block tempting routes.

  static final List<DifficultyProfile> _lava = [
    DifficultyProfile(gridSize:5, arrowBudget:3, fixedArrowCount:2, wallCount:3, iceCount:0, voidCount:0, teleportPairs:0, starCount:1, mudCount:0, switchGatePairs:0, minPathLength:6),
    DifficultyProfile(gridSize:5, arrowBudget:3, fixedArrowCount:2, wallCount:3, iceCount:0, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:6),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:0, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:0, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:5, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:8),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:8),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:9),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:6, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:9),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:10),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:10),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:7, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:11),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:7, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:11),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:12),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:12),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:13),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:13),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:14),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:14),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:15),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:8, wallCount:10, iceCount:0, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:15),
  ];

  // ── WORLD 2: Arctic ───────────────────────────────────────────
  // Ice momentum = budget saver. Must USE ice not fight it.
  // Budget 2 from L6. Ice + fixed arrows = momentum traps.

  static final List<DifficultyProfile> _arctic = [
    DifficultyProfile(gridSize:5, arrowBudget:4, fixedArrowCount:2, wallCount:2, iceCount:1, voidCount:0, teleportPairs:0, starCount:1, mudCount:0, switchGatePairs:0, minPathLength:5),
    DifficultyProfile(gridSize:5, arrowBudget:4, fixedArrowCount:2, wallCount:2, iceCount:2, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:0, minPathLength:6),
    DifficultyProfile(gridSize:5, arrowBudget:3, fixedArrowCount:3, wallCount:3, iceCount:2, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:0, minPathLength:6),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:3, iceCount:3, voidCount:0, teleportPairs:0, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:3, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:7),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:4, iceCount:3, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:8),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:4, iceCount:4, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:8),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:4, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:9),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:5, iceCount:4, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:9),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:5, iceCount:5, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:10),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:5, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:10),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:5, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:2, minPathLength:11),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:6, iceCount:5, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:11),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:6, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:12),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:6, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:12),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:6, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:13),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:8, iceCount:6, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:13),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:8, iceCount:7, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:14),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:8, iceCount:7, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:14),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:7, voidCount:0, teleportPairs:0, starCount:3, mudCount:0, switchGatePairs:3, minPathLength:15),
  ];

  // ── WORLD 3: Cyber ────────────────────────────────────────────
  // Teleporters are MANDATORY — budget forces their use.
  // Switch/gate guards the non-teleport routes.
  // Mud introduced mid-world to mess with teleport timing.

  static final List<DifficultyProfile> _cyber = [
    DifficultyProfile(gridSize:5, arrowBudget:4, fixedArrowCount:2, wallCount:3, iceCount:1, voidCount:0, teleportPairs:1, starCount:1, mudCount:0, switchGatePairs:0, minPathLength:5),
    DifficultyProfile(gridSize:5, arrowBudget:4, fixedArrowCount:2, wallCount:3, iceCount:1, voidCount:0, teleportPairs:1, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:6),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:3, iceCount:2, voidCount:0, teleportPairs:1, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:2, voidCount:0, teleportPairs:1, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:2, voidCount:0, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:1, minPathLength:8),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:4, wallCount:4, iceCount:2, voidCount:0, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:2, minPathLength:8),
    DifficultyProfile(gridSize:6, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:3, voidCount:0, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:2, minPathLength:9),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:3, voidCount:0, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:2, minPathLength:9),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:3, voidCount:0, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:10),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:3, voidCount:0, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:10),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:4, voidCount:0, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:11),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:4, voidCount:0, teleportPairs:3, starCount:3, mudCount:2, switchGatePairs:3, minPathLength:11),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:7, iceCount:4, voidCount:0, teleportPairs:3, starCount:3, mudCount:2, switchGatePairs:3, minPathLength:12),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:4, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:12),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:5, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:13),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:5, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:13),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:5, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:14),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:8, iceCount:5, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:14),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:6, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:15),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:6, voidCount:0, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:15),
  ];

  // ── WORLD 4: Void ─────────────────────────────────────────────
  // Fragile tiles: pass once → becomes wall. Order matters.
  // Void tiles erase last arrow. Combined = placement ORDER is a puzzle.
  // Budget stays at 3 early to teach fragile, drops to 2 at L8.

  static final List<DifficultyProfile> _void = [
    DifficultyProfile(gridSize:5, arrowBudget:4, fixedArrowCount:2, wallCount:3, iceCount:1, voidCount:0, teleportPairs:1, starCount:1, mudCount:0, switchGatePairs:0, minPathLength:6, hasFragile:true),
    DifficultyProfile(gridSize:5, arrowBudget:4, fixedArrowCount:3, wallCount:3, iceCount:2, voidCount:0, teleportPairs:1, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:6, hasFragile:true),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:2, voidCount:0, teleportPairs:1, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7, hasFragile:true),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:3, wallCount:4, iceCount:2, voidCount:1, teleportPairs:1, starCount:2, mudCount:0, switchGatePairs:1, minPathLength:7, hasFragile:true),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:4, wallCount:4, iceCount:3, voidCount:1, teleportPairs:2, starCount:3, mudCount:0, switchGatePairs:1, minPathLength:8, hasFragile:true),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:4, wallCount:5, iceCount:3, voidCount:1, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:2, minPathLength:8, hasFragile:true),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:4, wallCount:5, iceCount:3, voidCount:2, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:2, minPathLength:9, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:4, wallCount:5, iceCount:4, voidCount:2, teleportPairs:2, starCount:3, mudCount:1, switchGatePairs:2, minPathLength:9, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:4, voidCount:2, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:10, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:4, voidCount:3, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:10, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:6, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:2, switchGatePairs:3, minPathLength:11, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:5, wallCount:7, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:2, switchGatePairs:3, minPathLength:11, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:2, switchGatePairs:3, minPathLength:12, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:7, iceCount:5, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:12, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:6, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:13, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:6, wallCount:8, iceCount:6, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:13, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:8, iceCount:6, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:14, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:6, voidCount:5, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:14, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:7, voidCount:5, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:15, hasFragile:true),
    DifficultyProfile(gridSize:7, arrowBudget:2, fixedArrowCount:7, wallCount:9, iceCount:7, voidCount:5, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:15, hasFragile:true),
  ];

  // ── WORLD 5: Chaos ────────────────────────────────────────────
  // Two balls. One budget. Every arrow must serve BOTH.
  // Mud creates timing offset between balls — use it or lose it.
  // All mechanics combined. Hardest world in the game.

  static final List<DifficultyProfile> _chaos = [
    DifficultyProfile(gridSize:5, arrowBudget:5, fixedArrowCount:2, wallCount:2, iceCount:1, voidCount:0, teleportPairs:1, starCount:1, mudCount:1, switchGatePairs:0, minPathLength:5, isMultiBall:true),
    DifficultyProfile(gridSize:5, arrowBudget:5, fixedArrowCount:2, wallCount:2, iceCount:2, voidCount:0, teleportPairs:1, starCount:2, mudCount:1, switchGatePairs:1, minPathLength:6, isMultiBall:true),
    DifficultyProfile(gridSize:6, arrowBudget:4, fixedArrowCount:3, wallCount:3, iceCount:2, voidCount:0, teleportPairs:1, starCount:2, mudCount:1, switchGatePairs:1, minPathLength:6, isMultiBall:true),
    DifficultyProfile(gridSize:6, arrowBudget:4, fixedArrowCount:3, wallCount:3, iceCount:2, voidCount:1, teleportPairs:2, starCount:2, mudCount:2, switchGatePairs:1, minPathLength:7, isMultiBall:true),
    DifficultyProfile(gridSize:6, arrowBudget:4, fixedArrowCount:3, wallCount:4, iceCount:3, voidCount:1, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:7, isMultiBall:true),
    DifficultyProfile(gridSize:6, arrowBudget:3, fixedArrowCount:4, wallCount:4, iceCount:3, voidCount:1, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:8, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:4, wallCount:5, iceCount:3, voidCount:2, teleportPairs:2, starCount:3, mudCount:2, switchGatePairs:2, minPathLength:8, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:4, wallCount:5, iceCount:4, voidCount:2, teleportPairs:2, starCount:3, mudCount:3, switchGatePairs:2, minPathLength:9, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:5, wallCount:5, iceCount:4, voidCount:2, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:9, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:5, wallCount:6, iceCount:4, voidCount:2, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:10, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:5, wallCount:6, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:10, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:5, wallCount:6, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:11, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:6, wallCount:7, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:11, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:6, wallCount:7, iceCount:5, voidCount:3, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:12, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:6, wallCount:7, iceCount:6, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:12, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:6, wallCount:8, iceCount:6, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:13, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:6, wallCount:8, iceCount:6, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:13, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:7, wallCount:8, iceCount:7, voidCount:4, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:14, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:7, wallCount:9, iceCount:7, voidCount:5, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:14, isMultiBall:true),
    DifficultyProfile(gridSize:7, arrowBudget:3, fixedArrowCount:7, wallCount:9, iceCount:7, voidCount:5, teleportPairs:3, starCount:3, mudCount:3, switchGatePairs:3, minPathLength:15, isMultiBall:true),
  ];

  static final List<List<DifficultyProfile>> _worldProfiles = [
    _electric, _lava, _arctic, _cyber, _void, _chaos,
  ];
}
