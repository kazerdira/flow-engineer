import '../models/models.dart';

// ─────────────────────────────────────────────
//  VALIDATION RESULT
// ─────────────────────────────────────────────

class ValidationResult {
  final bool valid;
  final Map<GridPos, Direction>? solution;

  ValidationResult({required this.valid, required this.solution});
}

// ─────────────────────────────────────────────
//  BFS LEVEL VALIDATOR
// ─────────────────────────────────────────────

class LevelValidator {
  /// Returns true if the level has at least one valid solution.
  /// Also returns the solution arrows if found.
  static ValidationResult validate(LevelDef level) {
    // For simple single-ball levels we use a focused BFS.
    // For multi-ball levels a constraint solver is used.
    if (level.balls.length == 1) {
      return _validateSingleBall(level);
    }
    return _validateMultiBall(level);
  }

  // ── Single ball ──────────────────────────────

  static ValidationResult _validateSingleBall(LevelDef level) {
    final ball = level.balls.first;
    final target = level.targets.first;

    // State: (ballPos, direction, arrowsPlaced as sorted list of "r,c:dir")
    // We use iterative deepening to keep memory bounded.
    final emptyCells = _getEmptyCells(level);

    // Try placing 0..budget arrows (subsets of empty cells)
    for (int budget = 0; budget <= level.arrowBudget; budget++) {
      final result = _tryWithBudget(level, ball, target, emptyCells, budget);
      if (result != null)
        return ValidationResult(valid: true, solution: result);
    }

    return ValidationResult(valid: false, solution: null);
  }

  static Map<GridPos, Direction>? _tryWithBudget(
    LevelDef level,
    Ball ball,
    GridPos target,
    List<GridPos> emptyCells,
    int budget,
  ) {
    if (budget == 0) {
      // Simulate with only fixed arrows
      final path = _simulate(level, ball, target, {});
      return path != null ? {} : null;
    }

    // Generate combinations of `budget` cells from emptyCells
    // and try all direction combos — pruned heavily.
    // For production we limit search depth.
    final combos = _combinations(emptyCells, _min(budget, emptyCells.length));
    const dirs = [
      Direction.up,
      Direction.down,
      Direction.left,
      Direction.right
    ];

    for (final combo in combos) {
      final result = _tryDirections(level, ball, target, combo, dirs, 0, {});
      if (result != null) return result;
    }
    return null;
  }

  static Map<GridPos, Direction>? _tryDirections(
    LevelDef level,
    Ball ball,
    GridPos target,
    List<GridPos> cells,
    List<Direction> dirs,
    int idx,
    Map<GridPos, Direction> current,
  ) {
    if (idx == cells.length) {
      final path = _simulate(level, ball, target, current);
      return path != null ? Map<GridPos, Direction>.from(current) : null;
    }
    for (final dir in dirs) {
      current[cells[idx]] = dir;
      final result =
          _tryDirections(level, ball, target, cells, dirs, idx + 1, current);
      if (result != null) return result;
      current.remove(cells[idx]);
    }
    return null;
  }

  /// Simulate ball movement with given arrow placements.
  /// Returns the path taken if target is reached, null if loop or wall.
  static List<GridPos>? _simulate(
    LevelDef level,
    Ball startBall,
    GridPos target,
    Map<GridPos, Direction> extraArrows,
  ) {
    GridPos pos = startBall.position;
    Direction dir = startBall.direction;
    final visited = <String>{};
    final path = <GridPos>[pos];
    final gateStates = <int, bool>{};

    // Init gate states from level
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        final tile = level.grid[r][c];
        if (tile.type == TileType.gate && tile.switchId != null) {
          gateStates[tile.switchId!] = tile.gateOpen;
        }
      }
    }

    for (int step = 0; step < 500; step++) {
      if (pos == target) return path;

      final stateKey = '$pos:$dir:${gateStates.toString()}';
      if (visited.contains(stateKey)) return null; // infinite loop
      visited.add(stateKey);

      final tile = level.grid[pos.row][pos.col];

      // Wall check
      if (tile.type == TileType.wall) return null;

      // Closed gate check
      if (tile.type == TileType.gate) {
        final isOpen = gateStates[tile.switchId] ?? tile.gateOpen;
        if (!isOpen) return null;
      }

      // Switch tile — toggle gate
      if (tile.type == TileType.switch_ && tile.switchId != null) {
        gateStates[tile.switchId!] = !(gateStates[tile.switchId!] ?? false);
      }

      // Teleport
      if (tile.type == TileType.teleport && tile.teleportPairId != null) {
        final exitPos = _findTeleportExit(level, pos, tile.teleportPairId!);
        if (exitPos != null) {
          pos = exitPos;
          path.add(pos);
          continue;
        }
      }

      // Ice tile: skip arrow, keep direction
      if (tile.type != TileType.ice) {
        // Check for arrow (extra > fixed > none)
        final arrow = extraArrows[pos] ?? tile.effectiveArrow;
        if (arrow != Direction.none) dir = arrow;
      }

      // Mud tile: counts as 2 steps but we just move normally (simplified)
      // In actual gameplay the animation slows down

      // Move
      final next = pos + dir.delta;

      // Out of bounds = lost
      if (next.row < 0 ||
          next.row >= level.rows ||
          next.col < 0 ||
          next.col >= level.cols) {
        return null;
      }

      pos = next;
      path.add(pos);
    }

    return null; // exceeded max steps
  }

  // ── Multi-ball ───────────────────────────────

  static ValidationResult _validateMultiBall(LevelDef level) {
    // Simplified: check if there's ANY arrow set that solves all balls.
    // Uses same BFS but shared arrow budget.
    final emptyCells = _getEmptyCells(level);

    for (int budget = 0; budget <= level.arrowBudget; budget++) {
      final combos = _combinations(emptyCells, _min(budget, emptyCells.length));
      const dirs = [
        Direction.up,
        Direction.down,
        Direction.left,
        Direction.right
      ];

      for (final combo in combos) {
        final result = _tryDirectionsMulti(level, combo, dirs, 0, {});
        if (result != null)
          return ValidationResult(valid: true, solution: result);
      }
    }
    return ValidationResult(valid: false, solution: null);
  }

  static Map<GridPos, Direction>? _tryDirectionsMulti(
    LevelDef level,
    List<GridPos> cells,
    List<Direction> dirs,
    int idx,
    Map<GridPos, Direction> current,
  ) {
    if (idx == cells.length) {
      // Check all balls reach their targets
      for (int i = 0; i < level.balls.length; i++) {
        final path =
            _simulate(level, level.balls[i], level.targets[i], current);
        if (path == null) return null;
      }
      return Map<GridPos, Direction>.from(current);
    }
    for (final dir in dirs) {
      current[cells[idx]] = dir;
      final result = _tryDirectionsMulti(level, cells, dirs, idx + 1, current);
      if (result != null) return result;
      current.remove(cells[idx]);
    }
    return null;
  }

  // ── Helpers ──────────────────────────────────

  static List<GridPos> _getEmptyCells(LevelDef level) {
    final cells = <GridPos>[];
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        final tile = level.grid[r][c];
        if (tile.type == TileType.empty && tile.fixedArrow == null) {
          cells.add(GridPos(r, c));
        }
      }
    }
    return cells;
  }

  static GridPos? _findTeleportExit(LevelDef level, GridPos entry, int pairId) {
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        final tile = level.grid[r][c];
        if (tile.type == TileType.teleport &&
            tile.teleportPairId == pairId &&
            GridPos(r, c) != entry) {
          return GridPos(r, c);
        }
      }
    }
    return null;
  }

  // ── Combinations (fully typed, no generics) ──

  static List<List<GridPos>> _combinations(List<GridPos> list, int k) {
    if (k == 0) return [<GridPos>[]];
    if (k > list.length) return [];
    final result = <List<GridPos>>[];
    _combHelper(list, k, 0, <GridPos>[], result);
    return result;
  }

  static void _combHelper(
    List<GridPos> list,
    int k,
    int start,
    List<GridPos> current,
    List<List<GridPos>> result,
  ) {
    if (result.length > 5000) return;
    if (current.length == k) {
      result.add(List<GridPos>.from(current));
      return;
    }
    for (int i = start; i < list.length; i++) {
      current.add(list[i]);
      _combHelper(list, k, i + 1, current, result);
      current.removeLast();
    }
  }
}

int _min(int a, int b) => a < b ? a : b;
