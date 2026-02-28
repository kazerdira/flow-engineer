import 'dart:math';
import '../models/models.dart';
import 'difficulty_table.dart';
import 'level_validator.dart';
import 'path_templates.dart';

class LevelGenerator {
  LevelGenerator({int? seed});

  LevelDef generate({
    required int worldIndex,
    required int levelIndex,
    required int globalLevelId,
  }) {
    final profile = DifficultyTable.getProfile(worldIndex, levelIndex);
    for (int attempt = 0; attempt < 60; attempt++) {
      final level = _build(
        profile: profile,
        worldIndex: worldIndex,
        globalLevelId: globalLevelId,
        rng: Random(globalLevelId * 7919 + attempt * 1013),
        templateSeed: globalLevelId + attempt,
      );
      if (level != null) return level;
    }
    return _fallback(profile, worldIndex, globalLevelId);
  }

  LevelDef? _build({
    required DifficultyProfile profile,
    required int worldIndex,
    required int globalLevelId,
    required Random rng,
    required int templateSeed,
  }) {
    final size = profile.gridSize;
    final grid = List.generate(size, (_) => List.generate(size, (_) => Tile()));
    final reserved = <GridPos>{};

    // ── 1. Pick path template ────────────────────
    final template = PathTemplates.pick(size, templateSeed);
    final solutionPath = template.path;
    final solutionSet = solutionPath.toSet();
    if (solutionPath.length < profile.minPathLength ~/ 2) return null;

    final startPos = template.start;
    final targetPos = template.target;
    reserved.add(startPos);
    reserved.add(targetPos);

    final balls = <Ball>[
      Ball(
        position: startPos,
        direction: _dirToward(startPos, solutionPath[1]),
        colorIndex: 0,
      ),
    ];
    final targets = <GridPos>[targetPos];

    // Multi-ball: opposite quadrant
    if (profile.isMultiBall) {
      final secondStart = _findOppositeQuadrantPos(
          size, reserved, _quadrant(startPos, size), rng);
      final secondTarget = _findOppositeQuadrantPos(
          size, reserved, _quadrant(targetPos, size), rng);
      if (secondStart == null || secondTarget == null) return null;
      reserved.add(secondStart);
      reserved.add(secondTarget);
      balls.add(Ball(
          position: secondStart,
          direction: _dirToward(secondStart, secondTarget),
          colorIndex: 1));
      targets.add(secondTarget);
    }

    // ── 2. Smart walls ───────────────────────────
    _placeSmartWalls(
      grid: grid,
      size: size,
      reserved: reserved,
      solutionPath: solutionPath,
      solutionSet: solutionSet,
      start: startPos,
      target: targetPos,
      wallCount: profile.wallCount,
      rng: rng,
    );

    // ── 3. Ice on straight runs ──────────────────
    int icePlaced = 0;
    for (final pos in _findStraightRuns(solutionPath)) {
      if (icePlaced >= profile.iceCount) break;
      if (reserved.contains(pos) || pos == startPos || targets.contains(pos))
        continue;
      grid[pos.row][pos.col] = Tile(type: TileType.ice);
      reserved.add(pos);
      icePlaced++;
    }

    // ── 4. Teleports ─────────────────────────────
    if (profile.teleportPairs > 0) {
      int tid = 0;
      for (final pair in _placeTeleports(
          solutionPath, size, reserved, profile.teleportPairs, rng)) {
        grid[pair[0].row][pair[0].col] =
            Tile(type: TileType.teleport, teleportPairId: tid);
        grid[pair[1].row][pair[1].col] =
            Tile(type: TileType.teleport, teleportPairId: tid);
        reserved.add(pair[0]);
        reserved.add(pair[1]);
        tid++;
      }
    }

    // ── 5. Void tiles ────────────────────────────
    int voidPlaced = 0;
    for (final pos in _shuffled(
        _emptyCells(grid, size, reserved)
            .where((p) => !solutionSet.contains(p))
            .toList(),
        rng)) {
      if (voidPlaced >= profile.voidCount) break;
      grid[pos.row][pos.col] = Tile(type: TileType.void_);
      reserved.add(pos);
      voidPlaced++;
    }

    // ── 6. Mud on straight runs ──────────────────
    if (profile.mudCount > 0) {
      int mudPlaced = 0;
      for (final pos in _shuffled(
          _findStraightRuns(solutionPath)
              .where((p) =>
                  !reserved.contains(p) &&
                  p != startPos &&
                  !targets.contains(p))
              .toList(),
          rng)) {
        if (mudPlaced >= profile.mudCount) break;
        grid[pos.row][pos.col] = Tile(type: TileType.mud);
        reserved.add(pos);
        mudPlaced++;
      }
    }

    // ── 7. Switch + Gate ─────────────────────────
    if (profile.switchGatePairs > 0) {
      int pairId = 0;
      for (int i = 0; i < profile.switchGatePairs; i++) {
        final alts = _findAlternativePaths(
            grid, size, startPos, targetPos, solutionPath,
            maxPaths: 4);
        if (alts.isEmpty) break;
        final altScore = <GridPos, int>{};
        for (final alt in alts) {
          for (final pos in alt) {
            if (solutionSet.contains(pos) || reserved.contains(pos)) continue;
            if (pos == startPos || targets.contains(pos)) continue;
            altScore[pos] = (altScore[pos] ?? 0) + 1;
          }
        }
        if (altScore.isEmpty) break;
        final gatePos = (altScore.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .first
            .key;
        final switchCandidates = solutionPath
            .where((p) =>
                !reserved.contains(p) &&
                p != startPos &&
                !targets.contains(p) &&
                grid[p.row][p.col].type == TileType.empty)
            .toList();
        if (switchCandidates.isEmpty) break;
        final switchPos =
            switchCandidates[rng.nextInt(switchCandidates.length)];
        grid[gatePos.row][gatePos.col] =
            Tile(type: TileType.gate, switchId: pairId, gateOpen: false);
        grid[switchPos.row][switchPos.col] =
            Tile(type: TileType.switch_, switchId: pairId);
        reserved.add(gatePos);
        reserved.add(switchPos);
        pairId++;
      }
    }

    // ── 8. Fragile — spread across quadrants ─────
    if (profile.hasFragile) {
      final fragileCount = (profile.wallCount ~/ 3).clamp(1, 3);
      int fragilePlaced = 0;
      for (final quadrantCells
          in _cellsByQuadrant(size, grid, reserved, solutionSet)) {
        if (fragilePlaced >= fragileCount || quadrantCells.isEmpty) continue;
        final pos = quadrantCells[rng.nextInt(quadrantCells.length)];
        grid[pos.row][pos.col] = Tile(type: TileType.fragile);
        reserved.add(pos);
        fragilePlaced++;
      }
    }

    // ── 9. Fixed arrows at turn cells ────────────
    _placeSmartFixedArrows(
      grid: grid,
      size: size,
      reserved: reserved,
      solutionPath: solutionPath,
      templateTurnCells: template.turnCells,
      target: targetPos,
      count: profile.fixedArrowCount,
      rng: rng,
    );

    // ── 10. Stars ────────────────────────────────
    int starsPlaced = 0;
    if (profile.starCount > 0) {
      for (final pos in _computeStarPositions(
          solutionPath,
          size,
          reserved,
          profile.starCount,
          rng,
          grid,
          targetPos,
          balls[0],
          profile.arrowBudget)) {
        grid[pos.row][pos.col] = grid[pos.row][pos.col].copyWith(hasStar: true);
        reserved.add(pos);
        starsPlaced++;
      }
    }

    // ── 11. Validate ──────────────────────────────
    final levelDef = LevelDef(
      id: globalLevelId,
      worldIndex: worldIndex,
      rows: size,
      cols: size,
      grid: grid,
      balls: balls,
      targets: targets,
      arrowBudget: profile.arrowBudget,
      profile: profile,
      totalStars: starsPlaced,
    );
    return LevelValidator.validate(levelDef).valid ? levelDef : null;
  }

  // ── SMART WALLS ──────────────────────────────────────────────

  void _placeSmartWalls({
    required List<List<Tile>> grid,
    required int size,
    required Set<GridPos> reserved,
    required List<GridPos> solutionPath,
    required Set<GridPos> solutionSet,
    required GridPos start,
    required GridPos target,
    required int wallCount,
    required Random rng,
  }) {
    int placed = 0;
    final quadrantWalls = {0: 0, 1: 0, 2: 0, 3: 0};

    for (int iteration = 0;
        iteration < wallCount * 4 && placed < wallCount;
        iteration++) {
      final alts = _findAlternativePaths(
          grid, size, start, target, solutionPath,
          maxPaths: 8);
      if (alts.isEmpty) break;

      final cellScore = <GridPos, int>{};
      for (final path in alts) {
        for (final pos in path) {
          if (solutionSet.contains(pos) || reserved.contains(pos)) continue;
          if (pos == start || pos == target) continue;
          cellScore[pos] = (cellScore[pos] ?? 0) + 1;
        }
      }
      if (cellScore.isEmpty) break;

      final sorted = cellScore.entries.toList()
        ..sort((a, b) {
          final qa = _quadrant(a.key, size);
          final qb = _quadrant(b.key, size);
          return (b.value - a.value) +
              (quadrantWalls[qb]! - quadrantWalls[qa]!) * 2;
        });

      bool wallPlaced = false;
      for (final entry in sorted.take(6)) {
        final pos = entry.key;
        grid[pos.row][pos.col] = Tile(type: TileType.wall);
        if (_bfsPath(grid, size, start, target) != null) {
          reserved.add(pos);
          quadrantWalls[_quadrant(pos, size)] =
              quadrantWalls[_quadrant(pos, size)]! + 1;
          placed++;
          wallPlaced = true;
          break;
        } else {
          grid[pos.row][pos.col] = Tile();
        }
      }

      if (!wallPlaced) {
        for (final pos in _shuffled(
                _emptyCells(grid, size, reserved)
                    .where((p) =>
                        !solutionSet.contains(p) && p != start && p != target)
                    .toList(),
                rng)
            .take(4)) {
          grid[pos.row][pos.col] = Tile(type: TileType.wall);
          if (_bfsPath(grid, size, start, target) != null) {
            reserved.add(pos);
            quadrantWalls[_quadrant(pos, size)] =
                quadrantWalls[_quadrant(pos, size)]! + 1;
            placed++;
            break;
          } else {
            grid[pos.row][pos.col] = Tile();
          }
        }
      }
    }
  }

  // ── SMART FIXED ARROWS ───────────────────────────────────────

  void _placeSmartFixedArrows({
    required List<List<Tile>> grid,
    required int size,
    required Set<GridPos> reserved,
    required List<GridPos> solutionPath,
    required List<GridPos> templateTurnCells,
    required GridPos target,
    required int count,
    required Random rng,
  }) {
    if (count == 0) return;
    int placed = 0;

    // Priority 1: adjacent to template turn cells
    final trapZone = <GridPos>[];
    for (final turnCell in templateTurnCells) {
      for (final dir in Direction.values) {
        if (dir == Direction.none) continue;
        final n = turnCell + dir.delta;
        if (_outOfBounds(n, size)) continue;
        if (solutionPath.contains(n) || reserved.contains(n)) continue;
        if (grid[n.row][n.col].type != TileType.empty) continue;
        trapZone.add(n);
      }
    }

    for (final pos in trapZone.toSet().toList()) {
      if (placed >= count || reserved.contains(pos)) break;
      final d = _mostDangerousDirection(pos, target, grid, size);
      if (d == Direction.none) continue;
      grid[pos.row][pos.col] = grid[pos.row][pos.col].copyWith(fixedArrow: d);
      reserved.add(pos);
      placed++;
    }

    // Priority 2: decoy zone
    if (placed < count) {
      for (final pos
          in _findDecoyZone(grid, size, solutionPath, target, reserved)) {
        if (placed >= count) break;
        final d = _mostDangerousDirection(pos, target, grid, size);
        if (d == Direction.none) continue;
        grid[pos.row][pos.col] = grid[pos.row][pos.col].copyWith(fixedArrow: d);
        reserved.add(pos);
        placed++;
      }
    }

    // Priority 3: any remaining empty off-path cell
    if (placed < count) {
      for (final pos in _shuffled(
          _emptyCells(grid, size, reserved)
              .where((p) => !solutionPath.contains(p))
              .toList(),
          rng)) {
        if (placed >= count) break;
        final d = _mostDangerousDirection(pos, target, grid, size);
        if (d == Direction.none) continue;
        grid[pos.row][pos.col] = grid[pos.row][pos.col].copyWith(fixedArrow: d);
        reserved.add(pos);
        placed++;
      }
    }
  }

  // ── STARS ────────────────────────────────────────────────────

  List<GridPos> _computeStarPositions(
    List<GridPos> solutionPath,
    int size,
    Set<GridPos> reserved,
    int count,
    Random rng,
    List<List<Tile>> grid,
    GridPos target,
    Ball startBall,
    int arrowBudget,
  ) {
    final result = <GridPos>[];
    final solutionSet = solutionPath.toSet();
    final usedQuadrants = <int>{};

    // Trap-front cells — highest drama
    final trapFront = <GridPos>{};
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final tile = grid[r][c];
        if (tile.fixedArrow == null || tile.fixedArrow == Direction.none)
          continue;
        final front = GridPos(r, c) + tile.fixedArrow!.delta;
        if (_outOfBounds(front, size)) continue;
        if (reserved.contains(front) || solutionSet.contains(front)) continue;
        final ft = grid[front.row][front.col].type;
        if (ft == TileType.wall ||
            ft == TileType.gate ||
            ft == TileType.teleport ||
            ft == TileType.fragile) continue;
        trapFront.add(front);
      }
    }

    for (int tier = 1; tier <= count; tier++) {
      List<GridPos> candidates = [];

      if (tier == 1 && trapFront.isNotEmpty) {
        candidates = _shuffled(
            trapFront
                .where((p) => !usedQuadrants.contains(_quadrant(p, size)))
                .toList(),
            rng);
        if (candidates.isEmpty) candidates = _shuffled(trapFront.toList(), rng);
      }

      if (candidates.isEmpty) {
        final dist = <GridPos>[];
        for (int r = 0; r < size; r++) {
          for (int c = 0; c < size; c++) {
            final pos = GridPos(r, c);
            if (reserved.contains(pos) || solutionSet.contains(pos)) continue;
            final t = grid[r][c].type;
            if (t == TileType.wall ||
                t == TileType.gate ||
                t == TileType.teleport ||
                t == TileType.fragile) continue;
            final minDist = solutionPath
                .map((p) => _manhattan(p, pos))
                .reduce((a, b) => a < b ? a : b);
            if (minDist >= 1 && minDist <= 2) dist.add(pos);
          }
        }
        candidates = _shuffled(
            dist
                .where((p) => !usedQuadrants.contains(_quadrant(p, size)))
                .toList(),
            rng);
        if (candidates.isEmpty) candidates = _shuffled(dist, rng);
      }

      for (final pos in candidates) {
        if (_isStarReachable(grid, size, startBall, pos, target, arrowBudget)) {
          result.add(pos);
          reserved.add(pos);
          usedQuadrants.add(_quadrant(pos, size));
          trapFront.remove(pos);
          break;
        }
      }
    }
    return result;
  }

  // ── HELPERS ──────────────────────────────────────────────────

  int _quadrant(GridPos pos, int size) {
    final half = size ~/ 2;
    return (pos.row < half ? 0 : 2) + (pos.col < half ? 0 : 1);
  }

  List<List<GridPos>> _cellsByQuadrant(int size, List<List<Tile>> grid,
      Set<GridPos> reserved, Set<GridPos> solutionSet) {
    final q = [<GridPos>[], <GridPos>[], <GridPos>[], <GridPos>[]];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final pos = GridPos(r, c);
        if (reserved.contains(pos) || solutionSet.contains(pos)) continue;
        if (grid[r][c].type != TileType.empty) continue;
        q[_quadrant(pos, size)].add(pos);
      }
    }
    return q;
  }

  GridPos? _findOppositeQuadrantPos(
      int size, Set<GridPos> reserved, int fromQuadrant, Random rng) {
    final targetQ = (fromQuadrant + 2) % 4;
    final candidates = <GridPos>[];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final pos = GridPos(r, c);
        if (!reserved.contains(pos) && _quadrant(pos, size) == targetQ)
          candidates.add(pos);
      }
    }
    if (candidates.isEmpty) return null;
    candidates.shuffle(rng);
    return candidates.first;
  }

  List<List<GridPos>> _findAlternativePaths(List<List<Tile>> grid, int size,
      GridPos start, GridPos target, List<GridPos> solutionPath,
      {int maxPaths = 8}) {
    final solutionSet = solutionPath.toSet();
    final alternatives = <List<GridPos>>[];
    final maxLen = (solutionPath.length * 1.6).ceil();
    final queue = <List<GridPos>>[
      [start]
    ];
    int explored = 0;

    while (
        queue.isNotEmpty && alternatives.length < maxPaths && explored < 600) {
      explored++;
      final path = queue.removeAt(0);
      if (path.length > maxLen) continue;
      final pos = path.last;
      if (pos == target) {
        if (!_setsEqual(path.toSet(), solutionSet)) alternatives.add(path);
        continue;
      }
      for (final dir in [
        Direction.up,
        Direction.down,
        Direction.left,
        Direction.right
      ]) {
        final next = pos + dir.delta;
        if (_outOfBounds(next, size)) continue;
        if (grid[next.row][next.col].type == TileType.wall) continue;
        if (grid[next.row][next.col].type == TileType.fragile &&
            grid[next.row][next.col].isBroken) continue;
        if (path.contains(next)) continue;
        queue.add([...path, next]);
      }
    }
    return alternatives;
  }

  bool _setsEqual(Set<GridPos> a, Set<GridPos> b) =>
      a.length == b.length && a.containsAll(b);

  bool _isStarReachable(List<List<Tile>> grid, int size, Ball startBall,
      GridPos starPos, GridPos target, int arrowBudget) {
    final toStar = _bfsPath(grid, size, startBall.position, starPos);
    if (toStar == null) return false;
    final toTarget = _bfsPath(grid, size, starPos, target);
    if (toTarget == null) return false;
    return (toStar.length + toTarget.length) <= (arrowBudget + 2) * 3;
  }

  List<List<GridPos>> _placeTeleports(List<GridPos> solutionPath, int size,
      Set<GridPos> reserved, int pairCount, Random rng) {
    final result = <List<GridPos>>[];
    if (solutionPath.length < 4) return result;
    final third = solutionPath.length ~/ 3;
    final entries = _shuffled(
        solutionPath
            .sublist(1, third + 1)
            .where((p) => !reserved.contains(p))
            .toList(),
        rng);
    final exits = _shuffled(
        solutionPath
            .sublist(solutionPath.length - third - 1, solutionPath.length - 1)
            .where((p) => !reserved.contains(p))
            .toList(),
        rng);
    for (int i = 0;
        i < pairCount && i < entries.length && i < exits.length;
        i++) {
      result.add([entries[i], exits[i]]);
    }
    return result;
  }

  List<GridPos> _findDecoyZone(List<List<Tile>> grid, int size,
      List<GridPos> solutionPath, GridPos target, Set<GridPos> reserved) {
    final solutionSet = solutionPath.toSet();
    final zone = <GridPos>[];
    for (final pathCell in solutionPath) {
      for (final dir in Direction.values) {
        if (dir == Direction.none) continue;
        final n = pathCell + dir.delta;
        if (_outOfBounds(n, size)) continue;
        if (solutionSet.contains(n) || reserved.contains(n)) continue;
        if (grid[n.row][n.col].type != TileType.empty) continue;
        zone.add(n);
      }
    }
    zone.sort((a, b) => _manhattan(a, target).compareTo(_manhattan(b, target)));
    return zone.toSet().toList();
  }

  Direction _mostDangerousDirection(
      GridPos pos, GridPos target, List<List<Tile>> grid, int size) {
    Direction best = Direction.none;
    int bestScore = -1;
    for (final dir in [
      Direction.up,
      Direction.down,
      Direction.left,
      Direction.right
    ]) {
      if (dir == _dirToward(pos, target)) continue;
      final next = pos + dir.delta;
      final score = _outOfBounds(next, size)
          ? 100
          : grid[next.row][next.col].type == TileType.wall
              ? 90
              : _manhattan(next, target) * 3;
      if (score > bestScore) {
        bestScore = score;
        best = dir;
      }
    }
    return best;
  }

  List<GridPos>? _bfsPath(
      List<List<Tile>> grid, int size, GridPos start, GridPos target) {
    final queue = <List<GridPos>>[
      [start]
    ];
    final visited = <GridPos>{start};
    while (queue.isNotEmpty) {
      final path = queue.removeAt(0);
      final pos = path.last;
      if (pos == target) return path;
      for (final dir in [
        Direction.up,
        Direction.down,
        Direction.left,
        Direction.right
      ]) {
        final next = pos + dir.delta;
        if (_outOfBounds(next, size) || visited.contains(next)) continue;
        if (grid[next.row][next.col].type == TileType.wall) continue;
        if (grid[next.row][next.col].type == TileType.fragile &&
            grid[next.row][next.col].isBroken) continue;
        visited.add(next);
        queue.add([...path, next]);
      }
    }
    return null;
  }

  List<GridPos> _findStraightRuns(List<GridPos> path) {
    final result = <GridPos>[];
    for (int i = 1; i < path.length - 1; i++) {
      final d1r = path[i].row - path[i - 1].row;
      final d1c = path[i].col - path[i - 1].col;
      final d2r = path[i + 1].row - path[i].row;
      final d2c = path[i + 1].col - path[i].col;
      if (d1r == d2r && d1c == d2c) result.add(path[i]);
    }
    return result;
  }

  List<GridPos> _emptyCells(
      List<List<Tile>> grid, int size, Set<GridPos> reserved) {
    final result = <GridPos>[];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final pos = GridPos(r, c);
        if (!reserved.contains(pos) && grid[r][c].type == TileType.empty)
          result.add(pos);
      }
    }
    return result;
  }

  bool _outOfBounds(GridPos pos, int size) =>
      pos.row < 0 || pos.row >= size || pos.col < 0 || pos.col >= size;

  Direction _dirToward(GridPos from, GridPos to) {
    final dr = to.row - from.row;
    final dc = to.col - from.col;
    if (dr.abs() >= dc.abs()) return dr > 0 ? Direction.down : Direction.up;
    return dc > 0 ? Direction.right : Direction.left;
  }

  int _manhattan(GridPos a, GridPos b) =>
      (a.row - b.row).abs() + (a.col - b.col).abs();

  List<T> _shuffled<T>(List<T> list, Random rng) =>
      (List<T>.from(list)..shuffle(rng));

  LevelDef _fallback(DifficultyProfile profile, int worldIndex, int id) {
    final size = profile.gridSize;
    final grid = List.generate(size, (_) => List.generate(size, (_) => Tile()));
    return LevelDef(
      id: id,
      worldIndex: worldIndex,
      rows: size,
      cols: size,
      grid: grid,
      balls: [Ball(position: const GridPos(0, 0), direction: Direction.right)],
      targets: [GridPos(0, size - 1)],
      arrowBudget: profile.arrowBudget,
      profile: profile,
      totalStars: 0,
    );
  }
}
