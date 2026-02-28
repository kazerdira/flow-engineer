import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../utils/economy.dart';

// ─────────────────────────────────────────────────────────────────
//  GAME CONTROLLER
//
//  ECONOMY RULES (enforced here, defined in Economy):
//  - Placing arrow on normal tile: free (uses arrow budget)
//  - Placing arrow on star tile (hasStar=true): costs 7 💎
//  - Buying extra arrow: costs worldIndex+1 ⭐
//  - Max 2 purchased arrows per level
//  - Star collection happens during simulation (ball passes through)
// ─────────────────────────────────────────────────────────────────

class GameController extends ChangeNotifier {

  LevelDef? _level;
  List<List<Tile>>? _currentGrid;
  List<Ball>? _simBalls;
  int _simStep = 0;
  GameStatus _status = GameStatus.idle;
  Direction _selectedDirection = Direction.right;
  int _arrowsPlaced = 0;
  int _extraArrows = 0;
  int _failCount = 0;
  Timer? _simTimer;

  final List<GridPos> _arrowHistory = [];
  int _starsCollected = 0;
  List<List<GhostStep>> _ghostPaths = [];

  // ── Pending confirmation ──────────────────────
  // When player taps a star cell, we ask for gem confirmation
  // before placing. These track the pending placement.
  GridPos? _pendingStarCell;
  bool get hasPendingStarCell => _pendingStarCell != null;
  GridPos? get pendingStarCell => _pendingStarCell;

  // ── Getters ──────────────────────────────────

  LevelDef? get level => _level;
  List<List<Tile>>? get grid => _currentGrid;
  List<Ball>? get simBalls => _simBalls;
  int get simStep => _simStep;
  GameStatus get status => _status;
  Direction get selectedDirection => _selectedDirection;
  int get failCount => _failCount;
  int get starsCollected => _starsCollected;
  int get totalStars => _level?.totalStars ?? 0;
  List<List<GhostStep>> get ghostPaths => _ghostPaths;

  int get arrowBudget => (_level?.arrowBudget ?? 0) + _extraArrows;
  int get arrowsRemaining => arrowBudget - _arrowsPlaced;
  bool get canUndo => _arrowHistory.isNotEmpty && _status == GameStatus.idle;

  // Economy pass-throughs
  int get starBalance => Economy.instance.stars;
  int get gemBalance  => Economy.instance.gems;
  bool get canBuyArrow =>
      Economy.instance.canBuyArrow(_level?.worldIndex ?? 0) &&
      Economy.instance.canBuyMoreArrows &&
      _status == GameStatus.idle;
  int get arrowCost => Economy.arrowCostInStars(_level?.worldIndex ?? 0);
  bool get canPayStarCell => Economy.instance.canPayStarCell;

  // ── Level Loading ────────────────────────────

  void loadLevel(LevelDef level, {int previousBestStars = 0}) {
    _simTimer?.cancel();
    _level = level;
    _currentGrid = _deepCopyGrid(level.grid);
    // If player already collected some stars on this level before,
    // remove those star tokens from the grid — they're already earned.
    // This prevents farming the same stars repeatedly.
    if (previousBestStars > 0) {
      int hidden = 0;
      for (int r = 0; r < level.rows && hidden < previousBestStars; r++) {
        for (int c2 = 0; c2 < level.cols && hidden < previousBestStars; c2++) {
          if (_currentGrid![r][c2].hasStar) {
            _currentGrid![r][c2] = _currentGrid![r][c2].copyWith(hasStar: false);
            hidden++;
          }
        }
      }
    }
    _simBalls = null;
    _simStep = 0;
    _status = GameStatus.idle;
    _arrowsPlaced = 0;
    _extraArrows = 0;
    _failCount = 0;
    _starsCollected = 0;
    _pendingStarCell = null;
    _arrowHistory.clear();
    Economy.instance.resetLevelSession();
    _updateGhostPaths();
    notifyListeners();
  }

  // ── Arrow Placement ──────────────────────────

  void selectDirection(Direction dir) {
    _selectedDirection = dir;
    _pendingStarCell = null;
    notifyListeners();
  }

  /// Main tap handler.
  /// Returns a TapResult so UI knows what happened.
  TapResult tapTile(int row, int col) {
    if (_status != GameStatus.idle) return TapResult.ignored;
    final level = _level;
    if (level == null) return TapResult.ignored;

    final tile = _currentGrid![row][col];
    final pos = GridPos(row, col);

    if (!tile.isPlaceable) return TapResult.ignored;

    // ── Star cell logic ──────────────────────────
    // If tile has a star and no arrow yet → need gem confirmation
    if (tile.hasStar && tile.placedArrow == Direction.none) {
      if (!Economy.instance.canPayStarCell) {
        return TapResult.notEnoughGems; // UI shows "need 7 💎"
      }
      // Set pending — UI shows confirmation dialog
      _pendingStarCell = pos;
      notifyListeners();
      return TapResult.needsGemConfirm;
    }

    // ── Normal placement ─────────────────────────
    _placeArrowAt(row, col, pos, tile);
    return TapResult.placed;
  }

  /// Called after player confirms gem payment for star cell
  Future<TapResult> confirmStarCellPlacement() async {
    final pos = _pendingStarCell;
    if (pos == null) return TapResult.ignored;
    _pendingStarCell = null;

    final paid = await Economy.instance.payForStarCell();
    if (!paid) return TapResult.notEnoughGems;

    final tile = _currentGrid![pos.row][pos.col];
    _placeArrowAt(pos.row, pos.col, pos, tile);
    notifyListeners();
    return TapResult.placed;
  }

  void cancelStarCellPlacement() {
    _pendingStarCell = null;
    notifyListeners();
  }

  void _placeArrowAt(int row, int col, GridPos pos, Tile tile) {
    if (tile.placedArrow == _selectedDirection) {
      // Toggle off
      _currentGrid![row][col] = tile.copyWith(placedArrow: Direction.none);
      _arrowsPlaced--;
      _arrowHistory.remove(pos);
    } else if (tile.placedArrow != Direction.none) {
      // Replace — no budget change
      _currentGrid![row][col] = tile.copyWith(placedArrow: _selectedDirection);
      _arrowHistory.remove(pos);
      _arrowHistory.add(pos);
    } else {
      if (_arrowsPlaced >= arrowBudget) return;
      _currentGrid![row][col] = tile.copyWith(placedArrow: _selectedDirection);
      _arrowsPlaced++;
      _arrowHistory.add(pos);
    }
    _updateGhostPaths();
    notifyListeners();
  }

  // ── Undo ─────────────────────────────────────

  void undo() {
    if (!canUndo) return;
    final lastPos = _arrowHistory.removeLast();
    final tile = _currentGrid![lastPos.row][lastPos.col];
    _currentGrid![lastPos.row][lastPos.col] =
        tile.copyWith(placedArrow: Direction.none);
    _arrowsPlaced--;
    _updateGhostPaths();
    notifyListeners();
  }

  // ── Buy Arrow ────────────────────────────────

  Future<bool> buyArrow() async {
    if (!canBuyArrow) return false;
    final success =
        await Economy.instance.spendStarsForArrow(_level?.worldIndex ?? 0);
    if (success) {
      _extraArrows++;
      Economy.instance.recordArrowPurchase();
      notifyListeners();
    }
    return success;
  }

  // ── Ghost Path ───────────────────────────────

  void _updateGhostPaths() {
    final level = _level;
    if (level == null) { _ghostPaths = []; return; }
    _ghostPaths = [
      for (int b = 0; b < level.balls.length; b++)
        _computeGhostForBall(level, b),
    ];
  }

  List<GhostStep> _computeGhostForBall(LevelDef level, int ballIndex) {
    final ball = level.balls[ballIndex];
    final target = level.targets[ballIndex];
    final grid = _currentGrid!;

    GridPos pos = ball.position;
    Direction dir = ball.direction;
    final visited = <String>{};
    final steps = <GhostStep>[GhostStep(pos)];

    for (int i = 0; i < 200; i++) {
      if (pos == target) break;
      final key = '$pos:$dir';
      if (visited.contains(key)) break;
      visited.add(key);

      final tile = grid[pos.row][pos.col];
      if (tile.type == TileType.wall) {
        steps.last = GhostStep(pos, blocked: true); break;
      }
      if (tile.type == TileType.fragile && tile.isBroken) {
        steps.last = GhostStep(pos, blocked: true); break;
      }

      if (tile.type == TileType.teleport && tile.teleportPairId != null) {
        final exit = _findTeleportExit(grid, level, pos, tile.teleportPairId!);
        if (exit != null) { pos = exit; steps.add(GhostStep(pos)); continue; }
      }

      if (tile.type != TileType.ice) {
        final arrow = tile.placedArrow != Direction.none
            ? tile.placedArrow
            : tile.fixedArrow ?? Direction.none;
        if (arrow != Direction.none) dir = arrow;
      }

      final next = pos + dir.delta;
      if (_outOfBounds(next, level)) {
        steps.add(GhostStep(pos, blocked: true)); break;
      }
      if (grid[next.row][next.col].type == TileType.wall) {
        steps.add(GhostStep(next, blocked: true)); break;
      }
      pos = next;
      steps.add(GhostStep(pos));
    }
    return steps;
  }

  // ── Simulation ───────────────────────────────

  void play() {
    if (_status != GameStatus.idle) return;
    _ghostPaths = [];
    _status = GameStatus.playing;
    _starsCollected = 0;
    _simBalls = _level!.balls.map((b) => b.copyWith()).toList();
    _simStep = 0;
    // Reset star collection + fragile state
    for (int r = 0; r < _level!.rows; r++) {
      for (int c2 = 0; c2 < _level!.cols; c2++) {
        final t = _currentGrid![r][c2];
        if (t.hasStar && t.starCollected) {
          _currentGrid![r][c2] = t.copyWith(starCollected: false);
        }
        if (t.type == TileType.fragile && t.isBroken) {
          _currentGrid![r][c2] = t.copyWith(isBroken: false);
        }
      }
    }
    notifyListeners();
    _simTimer = Timer.periodic(const Duration(milliseconds: 180), _tick);
  }

  void _tick(Timer timer) {
    final level = _level!;
    bool anyMoving = false;
    bool anyFailed = false;
    final allReached = List.filled(level.balls.length, false);

    for (int i = 0; i < _simBalls!.length; i++) {
      Ball ball = _simBalls![i];
      final target = level.targets[i];

      if (ball.position == target) { allReached[i] = true; continue; }

      anyMoving = true;
      final pos = ball.position;
      final tile = _currentGrid![pos.row][pos.col];

      if (tile.type == TileType.wall) { anyFailed = true; break; }
      if (tile.type == TileType.fragile && tile.isBroken) { anyFailed = true; break; }
      if (tile.type == TileType.gate && !tile.gateOpen) { anyFailed = true; break; }

      // Star collection — ball passes through, earns ⭐ to balance
      if (tile.hasStar && !tile.starCollected) {
        _currentGrid![pos.row][pos.col] = tile.copyWith(starCollected: true);
        _starsCollected++;
        // Award star immediately to balance — but only if not already earned
        // (actual "new vs existing" diff is calculated in ProgressManager on win)
      }

      // Fragile tile — first pass cracks it, second pass it's a wall
      if (tile.type == TileType.fragile && !tile.isBroken) {
        _currentGrid![pos.row][pos.col] = tile.copyWith(isBroken: true);
        // Ball passes through this time — next time it's blocked
      }

      // Void tile — erase last placed arrow
      if (tile.type == TileType.void_) { _eraseLastArrow(); }

      // Switch
      if (tile.type == TileType.switch_ && tile.switchId != null) {
        _toggleGate(tile.switchId!);
      }

      // Teleport
      if (tile.type == TileType.teleport && tile.teleportPairId != null) {
        final exit = _findTeleportExit(_currentGrid!, level, pos, tile.teleportPairId!);
        if (exit != null) {
          _simBalls![i] = ball.copyWith(position: exit);
          notifyListeners(); continue;
        }
      }

      // Direction
      Direction dir = ball.direction;
      if (tile.type != TileType.ice) {
        final arrow = tile.placedArrow != Direction.none
            ? tile.placedArrow
            : tile.fixedArrow ?? Direction.none;
        if (arrow != Direction.none) {
          dir = arrow;
          ball = ball.copyWith(direction: dir, lastArrowPos: pos);
        }
      }

      final next = pos + dir.delta;
      if (_outOfBounds(next, level)) { anyFailed = true; break; }

      final nextTile = _currentGrid![next.row][next.col];
      if (nextTile.type == TileType.wall) { anyFailed = true; break; }
      if (nextTile.type == TileType.gate && !nextTile.gateOpen) {
        anyFailed = true; break;
      }

      _simBalls![i] = ball.copyWith(position: next, direction: dir);
    }

    _simStep++;

    if (anyFailed || _simStep > 500) {
      timer.cancel();
      _status = GameStatus.lost;
      _failCount++;
      notifyListeners();
      return;
    }

    if (!anyMoving || allReached.every((r) => r)) {
      timer.cancel();
      _status = GameStatus.won;
      notifyListeners();
      return;
    }

    notifyListeners();
  }

  // ── Helpers ──────────────────────────────────

  void _eraseLastArrow() {
    for (int i = _arrowHistory.length - 1; i >= 0; i--) {
      final pos = _arrowHistory[i];
      final tile = _currentGrid![pos.row][pos.col];
      if (tile.placedArrow != Direction.none) {
        _currentGrid![pos.row][pos.col] = tile.copyWith(placedArrow: Direction.none);
        _arrowHistory.removeAt(i);
        _arrowsPlaced--;
        return;
      }
    }
  }

  void _toggleGate(int switchId) {
    for (int r = 0; r < _currentGrid!.length; r++) {
      for (int c = 0; c < _currentGrid![r].length; c++) {
        if (_currentGrid![r][c].type == TileType.gate &&
            _currentGrid![r][c].switchId == switchId) {
          _currentGrid![r][c] =
              _currentGrid![r][c].copyWith(gateOpen: !_currentGrid![r][c].gateOpen);
        }
      }
    }
  }

  GridPos? _findTeleportExit(
      List<List<Tile>> grid, LevelDef level, GridPos entry, int pairId) {
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        if (grid[r][c].type == TileType.teleport &&
            grid[r][c].teleportPairId == pairId &&
            GridPos(r, c) != entry) return GridPos(r, c);
      }
    }
    return null;
  }

  bool _outOfBounds(GridPos pos, LevelDef level) =>
      pos.row < 0 || pos.row >= level.rows ||
      pos.col < 0 || pos.col >= level.cols;

  List<List<Tile>> _deepCopyGrid(List<List<Tile>> grid) =>
      grid.map((row) => row.map((t) => t.copyWith()).toList()).toList();

  void reset() {
    _simTimer?.cancel();
    if (_level != null) {
      _currentGrid = _deepCopyGrid(_level!.grid);
      _simBalls = null;
      _simStep = 0;
      _status = GameStatus.idle;
      _arrowsPlaced = 0;
      _starsCollected = 0;
      _pendingStarCell = null;
      _arrowHistory.clear();
      _updateGhostPaths();
      notifyListeners();
    }
  }

  void clearArrows() {
    if (_status != GameStatus.idle) return;
    _currentGrid = _deepCopyGrid(_level!.grid);
    _arrowsPlaced = 0;
    _arrowHistory.clear();
    _updateGhostPaths();
    notifyListeners();
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    super.dispose();
  }
}

// ── Tap result ────────────────────────────────
enum TapResult {
  placed,           // arrow placed normally
  needsGemConfirm,  // star cell — show confirmation dialog
  notEnoughGems,    // star cell — not enough 💎
  ignored,          // tile not placeable
}
