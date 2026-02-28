import 'dart:math';

// ─────────────────────────────────────────────
//  ENUMS
// ─────────────────────────────────────────────

enum Direction { up, down, left, right, none }

enum TileType {
  empty,
  wall,
  ice, // ball ignores arrows, keeps momentum
  mud, // slows ball
  teleport, // warps to paired tile
  switch_, // toggles paired gate
  gate, // blocked until switch hit
  void_,
  fragile, // erases last placed arrow when ball passes through
  // NOTE: stars are NOT a TileType anymore.
  // They are a bool hasStar on any tile — so you can place arrows on them.
}

enum GameStatus { idle, playing, won, lost }

// ─────────────────────────────────────────────
//  POSITION
// ─────────────────────────────────────────────

class GridPos {
  final int row;
  final int col;
  const GridPos(this.row, this.col);

  GridPos operator +(GridPos other) =>
      GridPos(row + other.row, col + other.col);

  @override
  bool operator ==(Object other) =>
      other is GridPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => '($row,$col)';
}

// ─────────────────────────────────────────────
//  TILE
//
//  hasStar: a gold star token sits on this tile.
//  The tile type stays whatever it is (empty, ice, etc).
//  Player CAN place arrows on any tile with hasStar — but
//  placing on a star cell costs 7 💎 (handled by controller).
//  Ball collects the star by passing through.
// ─────────────────────────────────────────────

class Tile {
  final TileType type;
  Direction placedArrow;
  Direction? fixedArrow;
  int? teleportPairId;
  int? switchId;
  bool gateOpen;
  bool hasStar; // gold star token on this cell
  bool starCollected; // collected this simulation run
  bool isBroken;
  // fragile tile already cracked — next pass = wall

  Tile({
    this.type = TileType.empty,
    this.placedArrow = Direction.none,
    this.fixedArrow,
    this.teleportPairId,
    this.switchId,
    this.gateOpen = false,
    this.hasStar = false,
    this.starCollected = false,
    this.isBroken = false,
  });

  Tile copyWith({
    TileType? type,
    Direction? placedArrow,
    Direction? fixedArrow,
    int? teleportPairId,
    int? switchId,
    bool? gateOpen,
    bool? hasStar,
    bool? starCollected,
    bool? isBroken,
  }) =>
      Tile(
        type: type ?? this.type,
        placedArrow: placedArrow ?? this.placedArrow,
        fixedArrow: fixedArrow ?? this.fixedArrow,
        teleportPairId: teleportPairId ?? this.teleportPairId,
        switchId: switchId ?? this.switchId,
        gateOpen: gateOpen ?? this.gateOpen,
        hasStar: hasStar ?? this.hasStar,
        starCollected: starCollected ?? this.starCollected,
        isBroken: isBroken ?? this.isBroken,
      );

  Direction get effectiveArrow => placedArrow != Direction.none
      ? placedArrow
      : fixedArrow ?? Direction.none;

  bool get isPlaceable =>
      type != TileType.wall &&
      type != TileType.teleport &&
      type != TileType.gate &&
      !(type == TileType.fragile && isBroken) &&
      fixedArrow == null;
}

// ─────────────────────────────────────────────
//  BALL
// ─────────────────────────────────────────────

class Ball {
  GridPos position;
  Direction direction;
  int colorIndex;
  GridPos? lastArrowPos;

  Ball({
    required this.position,
    required this.direction,
    this.colorIndex = 0,
    this.lastArrowPos,
  });

  Ball copyWith({
    GridPos? position,
    Direction? direction,
    int? colorIndex,
    GridPos? lastArrowPos,
    bool clearLastArrow = false,
  }) =>
      Ball(
        position: position ?? this.position,
        direction: direction ?? this.direction,
        colorIndex: colorIndex ?? this.colorIndex,
        lastArrowPos:
            clearLastArrow ? null : (lastArrowPos ?? this.lastArrowPos),
      );
}

// ─────────────────────────────────────────────
//  GHOST STEP
// ─────────────────────────────────────────────

class GhostStep {
  final GridPos pos;
  final bool blocked;
  const GhostStep(this.pos, {this.blocked = false});
}

// ─────────────────────────────────────────────
//  DIFFICULTY PROFILE
// ─────────────────────────────────────────────

class DifficultyProfile {
  final int gridSize;
  final int arrowBudget;
  final int fixedArrowCount;
  final int wallCount;
  final int iceCount;
  final int voidCount;
  final int teleportPairs;
  final int starCount;
  final int minPathLength;
  final int mudCount; // mud tiles on solution path — slows ball
  final int switchGatePairs; // switch+gate pairs blocking tempting routes
  final bool hasFragile; // fragile tiles: pass once → becomes wall
  final bool isMultiBall;

  const DifficultyProfile({
    required this.gridSize,
    required this.arrowBudget,
    required this.fixedArrowCount,
    required this.wallCount,
    required this.iceCount,
    required this.voidCount,
    required this.teleportPairs,
    required this.starCount,
    required this.minPathLength,
    this.mudCount = 0,
    this.switchGatePairs = 0,
    this.hasFragile = false,
    this.isMultiBall = false,
  });
}

// ─────────────────────────────────────────────
//  LEVEL DEFINITION
// ─────────────────────────────────────────────

class LevelDef {
  final int id;
  final int worldIndex;
  final int rows;
  final int cols;
  final List<List<Tile>> grid;
  final List<Ball> balls;
  final List<GridPos> targets;
  final int arrowBudget;
  final int totalStars;
  final DifficultyProfile profile;

  const LevelDef({
    required this.id,
    required this.worldIndex,
    required this.rows,
    required this.cols,
    required this.grid,
    required this.balls,
    required this.targets,
    required this.arrowBudget,
    required this.profile,
    this.totalStars = 0,
  });
}

// ─────────────────────────────────────────────
//  WORLD CONFIG
// ─────────────────────────────────────────────

class WorldConfig {
  final String name;
  final int primaryColor;
  final int accentColor;
  final int bgColor;
  final String newMechanic;

  const WorldConfig({
    required this.name,
    required this.primaryColor,
    required this.accentColor,
    required this.bgColor,
    required this.newMechanic,
  });
}

const List<WorldConfig> kWorlds = [
  WorldConfig(
      name: 'Electric',
      primaryColor: 0xFF00E5FF,
      accentColor: 0xFF0091EA,
      bgColor: 0xFF050A1A,
      newMechanic: 'Place arrows to guide the ball to the target.'),
  WorldConfig(
      name: 'Lava',
      primaryColor: 0xFFFF6D00,
      accentColor: 0xFFDD2C00,
      bgColor: 0xFF120500,
      newMechanic: 'Pre-set arrows are traps. Think around them.'),
  WorldConfig(
      name: 'Arctic',
      primaryColor: 0xFF80D8FF,
      accentColor: 0xFF40C4FF,
      bgColor: 0xFF01050F,
      newMechanic: 'Ice tiles ignore arrows — momentum carries through.'),
  WorldConfig(
      name: 'Cyber',
      primaryColor: 0xFFE040FB,
      accentColor: 0xFFAA00FF,
      bgColor: 0xFF0D000F,
      newMechanic: 'Teleporters warp the ball. Use them strategically.'),
  WorldConfig(
      name: 'Void',
      primaryColor: 0xFF69F0AE,
      accentColor: 0xFF00C853,
      bgColor: 0xFF000A04,
      newMechanic: 'Void tiles erase your last arrow. Place carefully.'),
  WorldConfig(
      name: 'Chaos',
      primaryColor: 0xFFFFD740,
      accentColor: 0xFFFFAB00,
      bgColor: 0xFF0F0A00,
      newMechanic: 'Two balls, one budget. Every arrow must do double duty.'),
];

// ─────────────────────────────────────────────
//  DIRECTION HELPERS
// ─────────────────────────────────────────────

extension DirectionExt on Direction {
  GridPos get delta {
    switch (this) {
      case Direction.up:
        return const GridPos(-1, 0);
      case Direction.down:
        return const GridPos(1, 0);
      case Direction.left:
        return const GridPos(0, -1);
      case Direction.right:
        return const GridPos(0, 1);
      case Direction.none:
        return const GridPos(0, 0);
    }
  }

  Direction get opposite {
    switch (this) {
      case Direction.up:
        return Direction.down;
      case Direction.down:
        return Direction.up;
      case Direction.left:
        return Direction.right;
      case Direction.right:
        return Direction.left;
      case Direction.none:
        return Direction.none;
    }
  }

  double get rotation {
    switch (this) {
      case Direction.up:
        return -pi / 2;
      case Direction.down:
        return pi / 2;
      case Direction.left:
        return pi;
      case Direction.right:
        return 0;
      case Direction.none:
        return 0;
    }
  }

  String get label {
    switch (this) {
      case Direction.up:
        return '↑';
      case Direction.down:
        return '↓';
      case Direction.left:
        return '←';
      case Direction.right:
        return '→';
      case Direction.none:
        return '';
    }
  }
}
