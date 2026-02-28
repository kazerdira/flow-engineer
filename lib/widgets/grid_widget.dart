import 'dart:math';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import 'tile_painters/base_painter.dart';
import 'tile_painters/electric_painter.dart';
import 'tile_painters/lava_painter.dart';
import 'tile_painters/world_painters.dart';

class GridWidget extends StatefulWidget {
  final LevelDef level;
  final List<List<Tile>> grid;
  final List<Ball>? simBalls;
  final List<List<GhostStep>> ghostPaths;
  final int simStep;
  final WorldColors wc;
  final void Function(int row, int col) onTap;

  const GridWidget({
    super.key,
    required this.level,
    required this.grid,
    required this.simBalls,
    required this.ghostPaths,
    required this.simStep,
    required this.wc,
    required this.onTap,
  });

  @override
  State<GridWidget> createState() => _GridWidgetState();
}

class _GridWidgetState extends State<GridWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellSize = min(
          constraints.maxWidth / widget.level.cols,
          constraints.maxHeight / widget.level.rows,
        );
        final gridW = cellSize * widget.level.cols;
        final gridH = cellSize * widget.level.rows;

        return Center(
          child: GestureDetector(
            onTapDown: (details) {
              final col = (details.localPosition.dx / cellSize).floor();
              final row = (details.localPosition.dy / cellSize).floor();
              if (row >= 0 && row < widget.level.rows &&
                  col >= 0 && col < widget.level.cols) {
                widget.onTap(row, col);
              }
            },
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final painter = _makePainter(
                  worldIndex: widget.level.worldIndex,
                  wc: widget.wc,
                  cellSize: cellSize,
                  animValue: _ctrl.value,
                );
                return CustomPaint(
                  painter: _GridPainter(
                    level: widget.level,
                    grid: widget.grid,
                    simBalls: widget.simBalls,
                    ghostPaths: widget.ghostPaths,
                    simStep: widget.simStep,
                    wc: widget.wc,
                    cellSize: cellSize,
                    tilePainter: painter,
                  ),
                  size: Size(gridW, gridH),
                );
              },
            ),
          ),
        );
      },
    );
  }

  BaseTilePainter _makePainter({
    required int worldIndex,
    required WorldColors wc,
    required double cellSize,
    required double animValue,
  }) {
    switch (worldIndex) {
      case 0:  return ElectricPainter(wc: wc, cellSize: cellSize, animValue: animValue);
      case 1:  return LavaPainter(wc: wc, cellSize: cellSize, animValue: animValue);
      case 2:  return ArcticPainter(wc: wc, cellSize: cellSize, animValue: animValue);
      case 3:  return CyberPainter(wc: wc, cellSize: cellSize, animValue: animValue);
      case 4:  return VoidWorldPainter(wc: wc, cellSize: cellSize, animValue: animValue);
      case 5:  return ChaosPainter(wc: wc, cellSize: cellSize, animValue: animValue);
      default: return ElectricPainter(wc: wc, cellSize: cellSize, animValue: animValue);
    }
  }
}

class _GridPainter extends CustomPainter {
  final LevelDef level;
  final List<List<Tile>> grid;
  final List<Ball>? simBalls;
  final List<List<GhostStep>> ghostPaths;
  final int simStep;
  final WorldColors wc;
  final double cellSize;
  final BaseTilePainter tilePainter;

  const _GridPainter({
    required this.level,
    required this.grid,
    required this.simBalls,
    required this.ghostPaths,
    required this.simStep,
    required this.wc,
    required this.cellSize,
    required this.tilePainter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawGridLines(canvas, size);
    _drawTiles(canvas);
    tilePainter.paintGhostPaths(canvas, ghostPaths);
    _drawTargets(canvas);
    _drawArrows(canvas);
    tilePainter.paintStarTokens(canvas, grid, level.rows, level.cols);
    if (simBalls != null && simBalls!.isNotEmpty) {
      _drawSimBalls(canvas);
    } else {
      _drawStartBalls(canvas);
    }
  }

  void _drawBackground(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(16)),
      Paint()..color = const Color(0xFF080F1E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(16)),
      Paint()..color = wc.primary.withOpacity(0.22)..style = PaintingStyle.stroke..strokeWidth = 1.5,
    );
    final cellPaint = Paint()..color = tilePainter.cellBaseColor;
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * cellSize + 1.5, r * cellSize + 1.5, cellSize - 3, cellSize - 3),
          cellPaint,
        );
      }
    }
  }

  void _drawGridLines(Canvas canvas, Size size) {
    final paint = Paint()..color = tilePainter.gridLineColor..strokeWidth = 0.8;
    for (int r = 0; r <= level.rows; r++) {
      canvas.drawLine(Offset(0, r * cellSize), Offset(size.width, r * cellSize), paint);
    }
    for (int c = 0; c <= level.cols; c++) {
      canvas.drawLine(Offset(c * cellSize, 0), Offset(c * cellSize, size.height), paint);
    }
  }

  void _drawTiles(Canvas canvas) {
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        final tile = grid[r][c];
        if (tile.type == TileType.empty) continue;
        final rect = tilePainter.cellRect(r, c);
        final center = tilePainter.cellCenter(r, c);
        switch (tile.type) {
          case TileType.wall:     tilePainter.paintWall(canvas, rect, center);
          case TileType.ice:      tilePainter.paintIce(canvas, rect, center);
          case TileType.mud:      tilePainter.paintMud(canvas, rect, center);
          case TileType.teleport: tilePainter.paintTeleport(canvas, rect, center, tile.teleportPairId ?? 0);
          case TileType.switch_:  tilePainter.paintSwitch(canvas, rect, center);
          case TileType.gate:     tilePainter.paintGate(canvas, rect, center, tile.gateOpen);
          case TileType.void_:    tilePainter.paintVoid(canvas, rect, center);
          case TileType.fragile:  tilePainter.paintFragile(canvas, rect, center, tile.isBroken);
          case TileType.empty:    break;
        }
      }
    }
  }

  void _drawTargets(Canvas canvas) {
    for (int i = 0; i < level.targets.length; i++) {
      final t = level.targets[i];
      final center = tilePainter.cellCenter(t.row, t.col);
      final color = i < kBallColors.length ? kBallColors[i] : wc.target;
      tilePainter.paintTarget(canvas, center, color, i);
    }
  }

  void _drawArrows(Canvas canvas) {
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        final tile = grid[r][c];
        final center = tilePainter.cellCenter(r, c);
        if (tile.fixedArrow != null && tile.fixedArrow != Direction.none) {
          tilePainter.paintFixedArrow(canvas, center, tile.fixedArrow!);
        }
        if (tile.placedArrow != Direction.none) {
          tilePainter.paintPlayerArrow(canvas, center, tile.placedArrow);
        }
      }
    }
  }

  void _drawSimBalls(Canvas canvas) {
    for (int i = 0; i < simBalls!.length; i++) {
      final ball = simBalls![i];
      final center = tilePainter.cellCenter(ball.position.row, ball.position.col);
      final color = i < kBallColors.length ? kBallColors[i] : wc.ball;
      tilePainter.paintBall(canvas, center, color);
    }
  }

  void _drawStartBalls(Canvas canvas) {
    for (int i = 0; i < level.balls.length; i++) {
      final ball = level.balls[i];
      final center = tilePainter.cellCenter(ball.position.row, ball.position.col);
      final color = i < kBallColors.length ? kBallColors[i] : wc.ball;
      tilePainter.paintBall(canvas, center, color);
      tilePainter.drawBallDirectionArrow(canvas, center, ball.direction, color);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => true;
}
