import 'dart:math';
import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';

// ─────────────────────────────────────────────────────────────────
//  BASE TILE PAINTER
//
//  Abstract base. Every world painter extends this.
//  Provides shared drawing utilities (arrows, balls, ghost paths,
//  targets, stars, grid lines) that all worlds share.
//
//  Each world overrides:
//    paintWall / paintIce / paintTeleport / paintSwitch /
//    paintGate / paintVoid / paintFragile / paintBall /
//    paintTarget / gridLineColor / cellBaseColor
// ─────────────────────────────────────────────────────────────────

abstract class BaseTilePainter {
  final WorldColors wc;
  final double cellSize;
  final double animValue; // 0→1 looping
  final int worldIndex;

  BaseTilePainter({
    required this.wc,
    required this.cellSize,
    required this.animValue,
    required this.worldIndex,
  });

  // ── World-specific overrides ──────────────────
  void paintWall(Canvas canvas, Rect rect, Offset center);
  void paintIce(Canvas canvas, Rect rect, Offset center);
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId);
  void paintSwitch(Canvas canvas, Rect rect, Offset center);
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen);
  void paintVoid(Canvas canvas, Rect rect, Offset center);
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken);
  void paintBall(Canvas canvas, Offset center, Color color);
  void paintTarget(Canvas canvas, Offset center, Color color, int index);

  Color get gridLineColor => wc.gridLine;
  Color get cellBaseColor => const Color(0xFF0D1826);

  // ── Shared: mud (same everywhere) ────────────
  void paintMud(Canvas canvas, Rect rect, Offset center) {
    canvas.drawRect(
        rect, Paint()..color = const Color(0xFF3E2723).withOpacity(0.55));
    final pulse = sin(animValue * 2 * pi) * 0.5 + 0.5;
    for (int ring = 1; ring <= 2; ring++) {
      canvas.drawCircle(
        center,
        cellSize * 0.1 * ring + cellSize * 0.03 * pulse,
        Paint()
          ..color = const Color(0xFF6D4C41).withOpacity(0.4 - ring * 0.1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    drawLabel(canvas, center, '≈', const Color(0xFF8D6E63).withOpacity(0.7),
        cellSize * 0.3);
  }

  // ── Shared: player arrow ──────────────────────
  void paintPlayerArrow(Canvas canvas, Offset center, Direction dir) {
    final rotation = dirToRotation(dir);
    final cs = cellSize;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Glow halo
    canvas.drawPath(
      arrowChevron(cs * 0.32),
      Paint()
        ..color = wc.primary.withOpacity(0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    // Drop shadow
    canvas.save();
    canvas.translate(1.2, 1.5);
    canvas.drawPath(arrowChevron(cs * 0.27),
        Paint()..color = Colors.black.withOpacity(0.45));
    canvas.restore();
    // Gradient fill
    canvas.drawPath(
      arrowChevron(cs * 0.27),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.92),
            wc.primary.withOpacity(0.88)
          ],
        ).createShader(Rect.fromCenter(
            center: Offset.zero, width: cs * 0.6, height: cs * 0.6)),
    );
    // Top bevel
    canvas.drawPath(
      arrowChevron(cs * 0.27),
      Paint()
        ..color = Colors.white.withOpacity(0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.restore();
  }

  // ── Shared: fixed arrow ───────────────────────
  void paintFixedArrow(Canvas canvas, Offset center, Direction dir) {
    final rotation = dirToRotation(dir);
    final cs = cellSize;
    const dangerColor = Color(0xFFFF6B35);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    canvas.drawPath(
      arrowChevron(cs * 0.26),
      Paint()
        ..color = dangerColor.withOpacity(0.07)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    drawDashedArrowOutline(canvas, cs * 0.23, dangerColor.withOpacity(0.60));
    canvas.restore();
  }

  // ── Shared: ghost paths ───────────────────────
  void paintGhostPaths(Canvas canvas, List<List<GhostStep>> ghostPaths) {
    for (int b = 0; b < ghostPaths.length; b++) {
      final path = ghostPaths[b];
      if (path.length < 2) continue;
      final ballColor = b < kBallColors.length ? kBallColors[b] : wc.primary;

      for (int i = 0; i < path.length - 1; i++) {
        final from = cellCenter(path[i].pos.row, path[i].pos.col);
        final to = cellCenter(path[i + 1].pos.row, path[i + 1].pos.col);
        final blocked = i == path.length - 2 && path.last.blocked;
        canvas.drawLine(
            from,
            to,
            Paint()
              ..color = blocked
                  ? Colors.red.withOpacity(0.35)
                  : ballColor.withOpacity(0.2)
              ..strokeWidth = cellSize * 0.11
              ..strokeCap = StrokeCap.round);
      }
      for (int i = 1; i < path.length; i++) {
        final c = cellCenter(path[i].pos.row, path[i].pos.col);
        canvas.drawCircle(
            c,
            cellSize * 0.065,
            Paint()
              ..color = path[i].blocked
                  ? Colors.red.withOpacity(0.6)
                  : ballColor.withOpacity(0.28));
      }
      if (path.isNotEmpty && path.last.blocked) {
        final c = cellCenter(path.last.pos.row, path.last.pos.col);
        final xp = Paint()
          ..color = Colors.red.withOpacity(0.85)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        final d = cellSize * 0.18;
        canvas.drawLine(c - Offset(d, d), c + Offset(d, d), xp);
        canvas.drawLine(c + Offset(-d, d), c + Offset(d, -d), xp);
      }
    }
  }

  // ── Shared: star tokens ───────────────────────
  void paintStarTokens(
      Canvas canvas, List<List<Tile>> grid, int rows, int cols) {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final tile = grid[r][c];
        if (!tile.hasStar) continue;
        final center = cellCenter(r, c);

        if (tile.starCollected) {
          drawStarShape(
              canvas,
              center,
              cellSize * 0.26,
              Paint()
                ..color = const Color(0xFFFFD740).withOpacity(0.18)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1);
        } else {
          final floatY = sin(animValue * 2 * pi) * cellSize * 0.04;
          final sc = center + Offset(0, floatY);
          canvas.drawCircle(
              sc,
              cellSize * 0.3,
              Paint()
                ..color = const Color(0xFFFFD740).withOpacity(0.2)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
          final path = starPath(sc, cellSize * 0.26);
          canvas.drawPath(
              path,
              Paint()
                ..shader = RadialGradient(
                  colors: [
                    const Color(0xFFFFEE58),
                    const Color(0xFFFFD740),
                    const Color(0xFFFFAB00)
                  ],
                ).createShader(
                    Rect.fromCircle(center: sc, radius: cellSize * 0.26)));
          canvas.drawPath(
              path,
              Paint()
                ..color = Colors.white.withOpacity(0.22)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 0.8);
          drawLabel(
              canvas,
              center + Offset(cellSize * 0.2, cellSize * 0.18 - floatY),
              '💎',
              Colors.white.withOpacity(0.65),
              cellSize * 0.15);
        }
      }
    }
  }

  // ── DRAWING UTILITIES ─────────────────────────

  Rect cellRect(int row, int col) => Rect.fromLTWH(
      col * cellSize + 1, row * cellSize + 1, cellSize - 2, cellSize - 2);

  Offset cellCenter(int row, int col) =>
      Offset(col * cellSize + cellSize / 2, row * cellSize + cellSize / 2);

  double dirToRotation(Direction dir) {
    switch (dir) {
      case Direction.right:
        return 0;
      case Direction.down:
        return pi / 2;
      case Direction.left:
        return pi;
      case Direction.up:
        return -pi / 2;
      case Direction.none:
        return 0;
    }
  }

  Path arrowChevron(double size) {
    final p = Path();
    p.moveTo(size, 0);
    p.lineTo(size * 0.1, -size * 0.52);
    p.lineTo(size * 0.1, -size * 0.22);
    p.lineTo(-size * 0.85, -size * 0.22);
    p.lineTo(-size * 0.85, size * 0.22);
    p.lineTo(size * 0.1, size * 0.22);
    p.lineTo(size * 0.1, size * 0.52);
    p.close();
    return p;
  }

  void drawDashedArrowOutline(Canvas canvas, double size, Color color) {
    final pts = [
      Offset(size, 0),
      Offset(size * 0.1, -size * 0.52),
      Offset(size * 0.1, -size * 0.22),
      Offset(-size * 0.85, -size * 0.22),
      Offset(-size * 0.85, size * 0.22),
      Offset(size * 0.1, size * 0.22),
      Offset(size * 0.1, size * 0.52),
      Offset(size, 0),
    ];
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < pts.length - 1; i++) {
      _dashLine(canvas, pts[i], pts[i + 1], paint, 3.5, 2.5);
    }
  }

  void _dashLine(Canvas canvas, Offset from, Offset to, Paint paint,
      double dash, double gap) {
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final total = sqrt(dx * dx + dy * dy);
    if (total == 0) return;
    final nx = dx / total;
    final ny = dy / total;
    double dist = 0;
    bool drawing = true;
    Offset cur = from;
    while (dist < total) {
      final segLen = drawing ? dash : gap;
      final end = min(dist + segLen, total);
      final next = Offset(from.dx + nx * end, from.dy + ny * end);
      if (drawing) canvas.drawLine(cur, next, paint);
      cur = next;
      dist = end;
      drawing = !drawing;
    }
  }

  Path starPath(Offset center, double size) {
    const pts = 5;
    final path = Path();
    for (int i = 0; i < pts * 2; i++) {
      final angle = (i * pi / pts) - pi / 2;
      final r = i.isEven ? size : size * 0.42;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      if (i == 0)
        path.moveTo(x, y);
      else
        path.lineTo(x, y);
    }
    path.close();
    return path;
  }

  void drawStarShape(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawPath(starPath(center, size), paint);
  }

  void drawLabel(
      Canvas canvas, Offset center, String text, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
          text: text, style: TextStyle(fontSize: fontSize, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void drawSnowflake(Canvas canvas, Offset center, double size, Color color,
      {int arms = 6}) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < arms; i++) {
      final angle = i * pi / (arms / 2);
      final end = center + Offset(cos(angle) * size, sin(angle) * size);
      canvas.drawLine(center, end, paint);
      final bl = size * 0.35;
      final bBase =
          center + Offset(cos(angle) * size * 0.55, sin(angle) * size * 0.55);
      canvas.drawLine(
          bBase,
          bBase +
              Offset(cos(angle + pi / 3) * bl * 0.55,
                  sin(angle + pi / 3) * bl * 0.55),
          paint);
      canvas.drawLine(
          bBase,
          bBase +
              Offset(cos(angle - pi / 3) * bl * 0.55,
                  sin(angle - pi / 3) * bl * 0.55),
          paint);
    }
  }

  void drawLightningBolt(
      Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    path.moveTo(center.dx + size * 0.15, center.dy - size);
    path.lineTo(center.dx - size * 0.2, center.dy - size * 0.05);
    path.lineTo(center.dx + size * 0.05, center.dy - size * 0.05);
    path.lineTo(center.dx - size * 0.15, center.dy + size);
    path.lineTo(center.dx + size * 0.25, center.dy + size * 0.1);
    path.lineTo(center.dx - size * 0.02, center.dy + size * 0.1);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
  }

  void drawCheckmark(Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    path.moveTo(center.dx - size * 0.5, center.dy);
    path.lineTo(center.dx - size * 0.1, center.dy + size * 0.45);
    path.lineTo(center.dx + size * 0.55, center.dy - size * 0.45);
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke);
  }

  void drawBallDirectionArrow(
      Canvas canvas, Offset center, Direction dir, Color color) {
    final arrowOffset = cellSize * 0.38;
    Offset tip;
    switch (dir) {
      case Direction.right:
        tip = center + Offset(arrowOffset, 0);
        break;
      case Direction.left:
        tip = center - Offset(arrowOffset, 0);
        break;
      case Direction.down:
        tip = center + Offset(0, arrowOffset);
        break;
      case Direction.up:
        tip = center - Offset(0, arrowOffset);
        break;
      case Direction.none:
        return;
    }
    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, paint);
    final angle = atan2(tip.dy - center.dy, tip.dx - center.dx);
    final hLen = cellSize * 0.1;
    canvas.drawLine(
        tip,
        tip - Offset(cos(angle - pi / 5) * hLen, sin(angle - pi / 5) * hLen),
        paint);
    canvas.drawLine(
        tip,
        tip - Offset(cos(angle + pi / 5) * hLen, sin(angle + pi / 5) * hLen),
        paint);
  }
}
