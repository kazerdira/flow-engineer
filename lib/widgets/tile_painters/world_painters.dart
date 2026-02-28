import 'dart:math';
import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import 'base_painter.dart';

// ─────────────────────────────────────────────────────────────────
//  WORLD 2 — ARCTIC
//  Material: Thick glacial ice + permafrost
//  Primary: Ice blue #80D8FF
// ─────────────────────────────────────────────────────────────────

class ArcticPainter extends BaseTilePainter {
  ArcticPainter(
      {required super.wc, required super.cellSize, required super.animValue})
      : super(worldIndex: 2);

  @override
  Color get cellBaseColor => const Color(0xFF01050F);

  @override
  void paintWall(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Thick glacial ice block
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(cs * 0.06)),
        Paint()..color = const Color(0xFF0A1A2A));
    // Layered ice refraction lines (multiple horizontal layers)
    final rfPaint = Paint()
      ..color = wc.primary.withOpacity(0.12)
      ..strokeWidth = 0.8;
    for (int i = 1; i <= 3; i++) {
      final y = rect.top + cs * (0.22 * i);
      canvas.drawLine(Offset(rect.left + cs * 0.08, y),
          Offset(rect.right - cs * 0.08, y), rfPaint);
    }
    // Diagonal refraction
    canvas.drawLine(
        Offset(rect.left + cs * 0.1, rect.top + cs * 0.1),
        Offset(rect.left + cs * 0.45, rect.bottom - cs * 0.1),
        Paint()
          ..color = wc.primary.withOpacity(0.08)
          ..strokeWidth = 0.7);
    // Bright top highlight — like light hitting ice
    canvas.drawLine(
        rect.topLeft + const Offset(1, 1),
        rect.topRight + const Offset(-1, 1),
        Paint()
          ..color = Colors.white.withOpacity(0.22)
          ..strokeWidth = 1.5);
    // Blue bottom shadow
    canvas.drawLine(
        rect.bottomLeft + const Offset(1, -1),
        rect.bottomRight + const Offset(-1, -1),
        Paint()
          ..color = const Color(0xFF001A33).withOpacity(0.7)
          ..strokeWidth = 1.5);
  }

  @override
  void paintIce(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Mirror-smooth frozen surface
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()..color = wc.primary.withOpacity(0.09));
    // Specular oval highlight top-left
    canvas.drawOval(
        Rect.fromCenter(
            center: rect.topLeft + Offset(cs * 0.25, cs * 0.22),
            width: cs * 0.28,
            height: cs * 0.16),
        Paint()..color = Colors.white.withOpacity(0.3));
    // Clean crystal lines
    final cl = Paint()
      ..color = wc.primary.withOpacity(0.2)
      ..strokeWidth = 0.7;
    canvas.drawLine(Offset(rect.left + cs * 0.15, rect.top + cs * 0.18),
        Offset(rect.left + cs * 0.55, rect.bottom - cs * 0.12), cl);
    canvas.drawLine(Offset(rect.left + cs * 0.65, rect.top + cs * 0.1),
        Offset(rect.left + cs * 0.82, rect.bottom - cs * 0.2), cl);
    // Simple clean snowflake
    drawSnowflake(canvas, center, cs * 0.2, wc.primary.withOpacity(0.45));
  }

  @override
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId) {
    final cs = cellSize;
    final colors = [
      wc.primary,
      wc.accent,
      const Color(0xFFB3E5FC),
      Colors.white
    ];
    final color = colors[pairId % colors.length];
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = color.withOpacity(0.08));
    // Icicle spikes radiating out (8 spikes)
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4 + animValue * 2 * pi * 0.3;
      final innerR = cs * 0.2;
      final outerR = cs * 0.33 + (i.isEven ? cs * 0.04 : 0);
      canvas.drawLine(
          center + Offset(cos(angle) * innerR, sin(angle) * innerR),
          center + Offset(cos(angle) * outerR, sin(angle) * outerR),
          Paint()
            ..color = color.withOpacity(0.7)
            ..strokeWidth = i.isEven ? 2 : 1
            ..strokeCap = StrokeCap.round);
    }
    // Cold blue swirl inside
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-animValue * 2 * pi * 0.7);
    canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: cs * 0.15),
        0,
        pi * 1.6,
        false,
        Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round);
    canvas.restore();
    canvas.drawCircle(
        center, cs * 0.07, Paint()..color = Colors.white.withOpacity(0.8));
  }

  @override
  void paintSwitch(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = wc.primary.withOpacity(0.1));
    // Large detailed snowflake = trigger
    final pulse = 0.5 + 0.5 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center,
        cs * 0.24,
        Paint()
          ..color = wc.primary.withOpacity(pulse * 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    drawSnowflake(canvas, center, cs * 0.27, wc.primary.withOpacity(0.8));
    // Frost ring
    canvas.drawCircle(
        center,
        cs * 0.3,
        Paint()
          ..color = wc.primary.withOpacity(pulse * 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
  }

  @override
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen) {
    final cs = cellSize;
    final gateColor =
        isOpen ? const Color(0xFF80CBC4) : const Color(0xFFB3E5FC);
    if (!isOpen) {
      // Solid ice slab with cracks
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
          Paint()..color = const Color(0xFF0D2035));
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.05)),
          Paint()
            ..color = gateColor.withOpacity(0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8);
      // Cracks across ice
      final cp = Paint()
        ..color = gateColor.withOpacity(0.6)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(rect.left + cs * 0.2, rect.top + cs * 0.35),
          Offset(rect.right - cs * 0.15, rect.top + cs * 0.45), cp);
      canvas.drawLine(Offset(rect.left + cs * 0.35, rect.top + cs * 0.6),
          Offset(rect.right - cs * 0.2, rect.top + cs * 0.7), cp);
    } else {
      // Melted: faint outline, drip at bottom
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
          Paint()..color = const Color(0xFF00BCD4).withOpacity(0.08));
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(3), Radius.circular(cs * 0.05)),
          Paint()
            ..color = const Color(0xFF00BCD4).withOpacity(0.3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
      drawCheckmark(
          canvas, center, cs * 0.22, const Color(0xFF80CBC4).withOpacity(0.85));
    }
  }

  @override
  void paintVoid(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Black ice — looks almost normal. Most deceptive.
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()..color = const Color(0xFF040810));
    // White frost rim — makes it look like a floor tile
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.05)),
        Paint()
          ..color = Colors.white.withOpacity(0.06)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
    // Very subtle dark swirl — hard to see (intentional)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-animValue * 2 * pi * 0.3);
    canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: cs * 0.2),
        0,
        pi * 1.2,
        false,
        Paint()
          ..color = Colors.white.withOpacity(0.06)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round);
    canvas.restore();
  }

  @override
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken) {
    final cs = cellSize;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()
          ..color = isBroken
              ? const Color(0xFF0A1520)
              : const Color(0xFF0D1E2E).withOpacity(0.8));
    final crackColor = isBroken ? Colors.white : wc.primary.withOpacity(0.6);
    final crackPaint = Paint()
      ..color = crackColor.withOpacity(isBroken ? 0.8 : 0.35)
      ..strokeWidth = isBroken ? 1.2 : 0.8
      ..style = PaintingStyle.stroke;
    if (isBroken) {
      // Spider web shatter — many thin lines from center
      for (int i = 0; i < 8; i++) {
        final angle = i * pi / 4;
        final len = cs * (0.28 + (i % 3) * 0.06);
        canvas.drawLine(center,
            center + Offset(cos(angle) * len, sin(angle) * len), crackPaint);
      }
      // Concentric crack rings
      for (int r = 1; r <= 2; r++) {
        canvas.drawCircle(
            center,
            cs * 0.12 * r,
            Paint()
              ..color = Colors.white.withOpacity(0.2)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8);
      }
    } else {
      // Single main crack
      canvas.drawLine(Offset(rect.left + cs * 0.25, rect.top + cs * 0.15),
          Offset(rect.right - cs * 0.2, rect.bottom - cs * 0.15), crackPaint);
    }
  }

  @override
  void paintBall(Canvas canvas, Offset center, Color color) {
    final cs = cellSize;
    // Frozen crystal sphere
    canvas.drawCircle(
        center,
        cs * 0.27,
        Paint()
          ..color = color.withOpacity(0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawCircle(
        center,
        cs * 0.23,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.4),
            colors: [
              Colors.white.withOpacity(0.95),
              color.withOpacity(0.7),
              const Color(0xFF004D6E)
            ],
            stops: const [0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: center, radius: cs * 0.23)));
    // Internal refraction lines
    final rf = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 0.8;
    canvas.drawLine(center - Offset(cs * 0.08, cs * 0.1),
        center + Offset(cs * 0.05, cs * 0.1), rf);
    // Cold sparkle top-left
    canvas.drawCircle(center - Offset(cs * 0.08, cs * 0.08), cs * 0.025,
        Paint()..color = Colors.white.withOpacity(0.9));
  }

  @override
  void paintTarget(Canvas canvas, Offset center, Color color, int index) {
    final cs = cellSize;
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi + index * pi);
    // Clean sharp rings — ice hole aesthetic
    canvas.drawCircle(
        center,
        cs * 0.32,
        Paint()
          ..color = color.withOpacity(0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    canvas.drawCircle(
        center,
        cs * 0.22,
        Paint()
          ..color = color.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);
    canvas.drawCircle(center, cs * (0.1 + 0.03 * pulse),
        Paint()..color = Colors.white.withOpacity(0.85));
    canvas.drawCircle(
        center,
        cs * 0.32,
        Paint()
          ..color = color.withOpacity(0.08 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
  }
}

// ─────────────────────────────────────────────────────────────────
//  WORLD 3 — CYBER
//  Material: Hologram + digital glitch
//  Primary: Purple #E040FB
// ─────────────────────────────────────────────────────────────────

class CyberPainter extends BaseTilePainter {
  CyberPainter(
      {required super.wc, required super.cellSize, required super.animValue})
      : super(worldIndex: 3);

  @override
  Color get cellBaseColor => const Color(0xFF0D000F);

  @override
  void paintWall(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF12001A));
    // Horizontal scan lines
    for (int i = 0; i < 5; i++) {
      final y = rect.top + cs * (0.15 + i * 0.17);
      canvas.drawLine(
          Offset(rect.left + 1, y),
          Offset(rect.right - 1, y),
          Paint()
            ..color = wc.primary.withOpacity(0.05)
            ..strokeWidth = 0.7);
    }
    // Corner brackets (L-shapes)
    final bp = Paint()
      ..color = wc.primary.withOpacity(0.4)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.square;
    final bl = cs * 0.2;
    // Top-left
    canvas.drawLine(
        rect.topLeft + Offset(1, bl), rect.topLeft + const Offset(1, 1), bp);
    canvas.drawLine(
        rect.topLeft + const Offset(1, 1), rect.topLeft + Offset(bl, 1), bp);
    // Top-right
    canvas.drawLine(rect.topRight + Offset(-bl, 1),
        rect.topRight + const Offset(-1, 1), bp);
    canvas.drawLine(rect.topRight + const Offset(-1, 1),
        rect.topRight + Offset(-1, bl), bp);
    // Bottom-left
    canvas.drawLine(rect.bottomLeft + Offset(1, -bl),
        rect.bottomLeft + const Offset(1, -1), bp);
    canvas.drawLine(rect.bottomLeft + const Offset(1, -1),
        rect.bottomLeft + Offset(bl, -1), bp);
    // Bottom-right
    canvas.drawLine(rect.bottomRight + Offset(-bl, -1),
        rect.bottomRight + const Offset(-1, -1), bp);
    canvas.drawLine(rect.bottomRight + const Offset(-1, -1),
        rect.bottomRight + Offset(-1, -bl), bp);
    // Glitch: brief horizontal offset strip
    final glitchT = animValue;
    if (glitchT > 0.85) {
      final stripY = rect.top + cs * 0.4;
      canvas.drawRect(
          Rect.fromLTWH(
              rect.left + cs * 0.04, stripY, rect.width - cs * 0.08, cs * 0.12),
          Paint()
            ..color = wc.primary.withOpacity((glitchT - 0.85) / 0.15 * 0.15));
    }
  }

  @override
  void paintIce(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = Colors.blue.withOpacity(0.1));
    // Hexagonal grid overlay
    final hexPaint = Paint()
      ..color = wc.primary.withOpacity(0.1)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;
    for (int r = 0; r < 2; r++) {
      for (int c = 0; c < 2; c++) {
        final hc = rect.topLeft +
            Offset(cs * (0.28 + c * 0.44), cs * (0.3 + r * 0.44));
        _drawHex(canvas, hc, cs * 0.14, hexPaint);
      }
    }
    // Digital geometric snowflake (sharp lines, no branches)
    drawSnowflake(canvas, center, cs * 0.22, wc.primary.withOpacity(0.5),
        arms: 4);
  }

  void _drawHex(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final a = i * pi / 3;
      final x = center.dx + cos(a) * size;
      final y = center.dy + sin(a) * size;
      if (i == 0)
        path.moveTo(x, y);
      else
        path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId) {
    final cs = cellSize;
    final colors = [
      wc.primary,
      wc.accent,
      Colors.cyanAccent,
      Colors.pinkAccent
    ];
    final color = colors[pairId % colors.length];
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = color.withOpacity(0.1));
    // Rotating square frame (digital = square not circle)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(animValue * 2 * pi);
    final sq = cs * 0.28;
    canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: sq * 2, height: sq * 2),
        Paint()
          ..color = color.withOpacity(0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.restore();
    // Counter-rotating inner square
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-animValue * 2 * pi * 1.5 + pi / 4);
    final sq2 = cs * 0.16;
    canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: sq2 * 2, height: sq2 * 2),
        Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    canvas.restore();
    // Center dot pulse
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center, cs * 0.08 * pulse, Paint()..color = color.withOpacity(0.95));
  }

  @override
  void paintSwitch(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Hexagonal button
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = wc.primary.withOpacity(0.1));
    final pulse = 0.5 + 0.5 * sin(animValue * 2 * pi);
    // Hex border
    _drawHex(
        canvas,
        center,
        cs * 0.3,
        Paint()
          ..color = wc.primary.withOpacity(0.6 + pulse * 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);
    // Filled center
    _drawHex(canvas, center, cs * 0.18,
        Paint()..color = wc.primary.withOpacity(0.25 + pulse * 0.15));
    // Radiate outward
    canvas.drawCircle(
        center,
        cs * 0.32 * pulse,
        Paint()
          ..color = wc.primary.withOpacity(0.1)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    drawLightningBolt(canvas, center, cs * 0.18, wc.primary.withOpacity(0.9));
  }

  @override
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen) {
    final cs = cellSize;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF12001A));
    if (!isOpen) {
      // Blocky digital bars (pixel pattern)
      final barPaint = Paint()
        ..color = const Color(0xFFFF1744).withOpacity(0.8);
      for (int i = 0; i < 4; i++) {
        final y = rect.top + cs * (0.1 + i * 0.22);
        final w = (i % 2 == 0) ? rect.width - cs * 0.1 : rect.width * 0.7;
        canvas.drawRect(
            Rect.fromLTWH(rect.left + (rect.width - w) / 2, y, w, cs * 0.12),
            barPaint);
      }
    } else {
      // Green scan line sweep
      final scanY = rect.top + (rect.height * animValue);
      canvas.drawLine(
          Offset(rect.left + 2, scanY),
          Offset(rect.right - 2, scanY),
          Paint()
            ..color = const Color(0xFF00E676).withOpacity(0.8)
            ..strokeWidth = 2);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.04)),
          Paint()
            ..color = const Color(0xFF00E676).withOpacity(0.15)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
      drawCheckmark(
          canvas, center, cs * 0.22, const Color(0xFF00E676).withOpacity(0.85));
    }
  }

  @override
  void paintVoid(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Data corruption — glitch squares
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF080008));
    // Random pixel blocks that appear/disappear
    final rng = Random((animValue * 8).toInt());
    for (int i = 0; i < 6; i++) {
      final bx = rect.left + rng.nextDouble() * (cs - cs * 0.2);
      final by = rect.top + rng.nextDouble() * (cs - cs * 0.2);
      final bw = cs * (0.08 + rng.nextDouble() * 0.15);
      canvas.drawRect(
          Rect.fromLTWH(bx, by, bw, bw * 0.6),
          Paint()
            ..color = wc.primary.withOpacity(0.1 + rng.nextDouble() * 0.15));
    }
    // Center swirl
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-animValue * 2 * pi * 1.2);
    canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: cs * 0.22),
        0,
        pi * 1.5,
        false,
        Paint()
          ..color = wc.primary.withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round);
    canvas.restore();
  }

  @override
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken) {
    final cs = cellSize;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()
          ..color =
              isBroken ? const Color(0xFF1A0025) : const Color(0xFF0D0015));
    if (isBroken) {
      // Pixelated destruction — scattered blocks
      final rng = Random(42);
      for (int i = 0; i < 8; i++) {
        final bx = rect.left + rng.nextDouble() * cs * 0.8;
        final by = rect.top + rng.nextDouble() * cs * 0.8;
        canvas.drawRect(
            Rect.fromLTWH(bx, by, cs * 0.12, cs * 0.08),
            Paint()
              ..color = wc.primary.withOpacity(0.3 + rng.nextDouble() * 0.4));
      }
      canvas.drawCircle(
          center,
          cs * 0.28,
          Paint()
            ..color = wc.primary.withOpacity(0.15)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    } else {
      // Corrupted data look
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.03)),
          Paint()
            ..color = wc.primary.withOpacity(0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
      for (int i = 0; i < 3; i++) {
        final y = rect.top + cs * (0.25 + i * 0.25);
        canvas.drawLine(
            Offset(rect.left + cs * 0.1, y),
            Offset(rect.right - cs * 0.1, y),
            Paint()
              ..color = wc.primary.withOpacity(0.15 + i * 0.05)
              ..strokeWidth = 1);
      }
    }
  }

  @override
  void paintBall(Canvas canvas, Offset center, Color color) {
    final cs = cellSize;
    // Data packet — geometric with rotating inner square
    canvas.drawCircle(
        center,
        cs * 0.27,
        Paint()
          ..color = color.withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawCircle(
        center,
        cs * 0.23,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: [
              Colors.white.withOpacity(0.9),
              color,
              color.withOpacity(0.6)
            ],
            stops: const [0, 0.5, 1],
          ).createShader(Rect.fromCircle(center: center, radius: cs * 0.23)));
    // Inner rotating square
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(animValue * 2 * pi);
    canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: cs * 0.2, height: cs * 0.2),
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
    canvas.restore();
  }

  @override
  void paintTarget(Canvas canvas, Offset center, Color color, int index) {
    final cs = cellSize;
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi + index * pi);
    // Download progress ring aesthetic
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: cs * 0.3),
        -pi / 2,
        2 * pi * pulse,
        false,
        Paint()
          ..color = color.withOpacity(0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(
        center,
        cs * 0.3,
        Paint()
          ..color = color.withOpacity(0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
    canvas.drawCircle(
        center, cs * 0.07, Paint()..color = color.withOpacity(0.95));
    canvas.drawCircle(
        center,
        cs * 0.18,
        Paint()
          ..color = color.withOpacity(0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }
}

// ─────────────────────────────────────────────────────────────────
//  WORLD 4 — VOID
//  Material: Dark matter + anti-gravity
//  Primary: Green #69F0AE
// ─────────────────────────────────────────────────────────────────

class VoidWorldPainter extends BaseTilePainter {
  VoidWorldPainter(
      {required super.wc, required super.cellSize, required super.animValue})
      : super(worldIndex: 4);

  @override
  Color get cellBaseColor => const Color(0xFF000A04);

  @override
  void paintWall(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Absolute darkness — barely visible
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF030A05));
    // Very faint dark green grid lines
    final gp = Paint()
      ..color = wc.primary.withOpacity(0.06)
      ..strokeWidth = 0.7;
    canvas.drawRect(
        rect.deflate(1),
        Paint()
          ..color = wc.primary.withOpacity(0.04)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
    canvas.drawLine(Offset(rect.left + cs * 0.5, rect.top + cs * 0.1),
        Offset(rect.left + cs * 0.5, rect.bottom - cs * 0.1), gp);
    canvas.drawLine(Offset(rect.left + cs * 0.1, rect.top + cs * 0.5),
        Offset(rect.right - cs * 0.1, rect.top + cs * 0.5), gp);
    // Vignette — darkens toward center
    canvas.drawCircle(
        center,
        cs * 0.25,
        Paint()
          ..color = Colors.black.withOpacity(0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
  }

  @override
  void paintIce(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Anti-gravity: floating tile with shadow below
    final floatOffset = sin(animValue * 2 * pi) * cs * 0.04;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            rect.translate(0, floatOffset), Radius.circular(cs * 0.06)),
        Paint()..color = wc.primary.withOpacity(0.09));
    // Shadow below
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(center.dx, rect.bottom + cs * 0.04),
            width: cs * 0.6,
            height: cs * 0.06),
        Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    // Upward drifting particle
    final particleY = center.dy - (animValue * cs * 0.3) % (cs * 0.4);
    canvas.drawCircle(Offset(center.dx, particleY), cs * 0.025,
        Paint()..color = wc.primary.withOpacity(0.5));
  }

  @override
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId) {
    final cs = cellSize;
    // Dimensional rift — ellipse (perspective warp)
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = wc.primary.withOpacity(0.06));
    // Warped ellipse
    canvas.drawOval(
        Rect.fromCenter(center: center, width: cs * 0.65, height: cs * 0.45),
        Paint()
          ..color = wc.primary.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);
    // Green energy crackling at edges
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(animValue * 2 * pi * 0.5);
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset.zero, width: cs * 0.65, height: cs * 0.45),
        0,
        pi * 1.3,
        false,
        Paint()
          ..color = wc.primary.withOpacity(0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round);
    canvas.restore();
    // Dark center = nothing
    canvas.drawOval(
        Rect.fromCenter(center: center, width: cs * 0.35, height: cs * 0.22),
        Paint()..color = const Color(0xFF000A04));
  }

  @override
  void paintSwitch(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Gravity inverter
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = wc.primary.withOpacity(0.08));
    final pulse = 0.5 + 0.5 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center,
        cs * 0.22,
        Paint()
          ..color = wc.primary.withOpacity(pulse * 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    // Up/down arrows = gravity symbol
    final ap = Paint()
      ..color = wc.primary.withOpacity(0.85)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // Up arrow
    canvas.drawLine(Offset(center.dx, center.dy - cs * 0.22),
        Offset(center.dx, center.dy - cs * 0.05), ap);
    canvas.drawLine(Offset(center.dx - cs * 0.09, center.dy - cs * 0.12),
        Offset(center.dx, center.dy - cs * 0.22), ap);
    canvas.drawLine(Offset(center.dx + cs * 0.09, center.dy - cs * 0.12),
        Offset(center.dx, center.dy - cs * 0.22), ap);
    // Down arrow
    canvas.drawLine(Offset(center.dx, center.dy + cs * 0.05),
        Offset(center.dx, center.dy + cs * 0.22), ap);
    canvas.drawLine(Offset(center.dx - cs * 0.09, center.dy + cs * 0.12),
        Offset(center.dx, center.dy + cs * 0.22), ap);
    canvas.drawLine(Offset(center.dx + cs * 0.09, center.dy + cs * 0.12),
        Offset(center.dx, center.dy + cs * 0.22), ap);
  }

  @override
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen) {
    final cs = cellSize;
    if (!isOpen) {
      // Dark matter tendrils
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
          Paint()..color = const Color(0xFF0A0F08));
      final tp = Paint()
        ..color = const Color(0xFFFF1744).withOpacity(0.7)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      // Wispy tendrils
      for (int i = 0; i < 4; i++) {
        final y = rect.top + cs * (0.2 + i * 0.2);
        final wave = sin(animValue * 2 * pi + i) * cs * 0.06;
        canvas.drawLine(Offset(rect.left + cs * 0.1, y),
            Offset(rect.left + cs * 0.5 + wave, y + cs * 0.05), tp);
        canvas.drawLine(Offset(rect.left + cs * 0.5 + wave, y + cs * 0.05),
            Offset(rect.right - cs * 0.1, y), tp);
      }
    } else {
      // Dissolve — particles scatter
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
          Paint()..color = wc.primary.withOpacity(0.06));
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(3), Radius.circular(cs * 0.06)),
          Paint()
            ..color = wc.primary.withOpacity(0.3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
      drawCheckmark(canvas, center, cs * 0.22, wc.primary.withOpacity(0.85));
    }
  }

  @override
  void paintVoid(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Home world of void — deepest render
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = const Color(0xFF010602));
    // Intense spiral, near-white vanishing point center
    for (int ring = 1; ring <= 4; ring++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-animValue * 2 * pi * (0.6 + ring * 0.3));
      canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: cs * 0.09 * ring),
          0,
          pi * (1.7 - ring * 0.1),
          false,
          Paint()
            ..color = wc.primary.withOpacity(0.5 - ring * 0.08)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round);
      canvas.restore();
    }
    // Vanishing point — near-white center
    final pulse = 0.6 + 0.4 * sin(animValue * 4 * pi);
    canvas.drawCircle(center, cs * 0.06 * pulse,
        Paint()..color = Colors.white.withOpacity(0.7));
    canvas.drawCircle(
        center,
        cs * 0.12 * pulse,
        Paint()
          ..color = wc.primary.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
  }

  @override
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken) {
    final cs = cellSize;
    // Anti-matter: phased/transparent, ghost outline
    if (!isBroken) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
          Paint()..color = wc.primary.withOpacity(0.05));
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.05)),
          Paint()
            ..color = wc.primary.withOpacity(0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2);
    } else {
      // Dissolution — particles scatter outward
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
          Paint()..color = wc.primary.withOpacity(0.08));
      for (int i = 0; i < 6; i++) {
        final angle = i * pi / 3;
        final dist = cs * 0.25 + cs * 0.1 * sin(animValue * 2 * pi + i);
        canvas.drawCircle(center + Offset(cos(angle) * dist, sin(angle) * dist),
            cs * 0.03, Paint()..color = wc.primary.withOpacity(0.5));
      }
      canvas.drawCircle(
          center,
          cs * 0.3,
          Paint()
            ..color = wc.primary.withOpacity(0.1)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    }
  }

  @override
  void paintBall(Canvas canvas, Offset center, Color color) {
    final cs = cellSize;
    // Anti-matter: dark inside, glowing green edge
    canvas.drawCircle(
        center,
        cs * 0.28,
        Paint()
          ..color = color.withOpacity(0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    // Dark inner
    canvas.drawCircle(
        center, cs * 0.23, Paint()..color = const Color(0xFF010802));
    // Glowing edge ring
    final pulse = 1.0 + 0.1 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center,
        cs * 0.23 * pulse,
        Paint()
          ..color = color.withOpacity(0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
    // Thin inner highlight
    canvas.drawCircle(
        center,
        cs * 0.12,
        Paint()
          ..color = color.withOpacity(0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
  }

  @override
  void paintTarget(Canvas canvas, Offset center, Color color, int index) {
    final cs = cellSize;
    // Event horizon — pulls inward
    for (int ring = 3; ring >= 1; ring--) {
      final r = cs * 0.1 * ring;
      canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = color.withOpacity(0.15 * ring)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }
    // Dark center
    canvas.drawCircle(
        center, cs * 0.12, Paint()..color = const Color(0xFF010802));
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi + index * pi);
    canvas.drawCircle(
        center,
        cs * 0.35 * pulse,
        Paint()
          ..color = color.withOpacity(0.05)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(
        center,
        cs * 0.08,
        Paint()
          ..color = color.withOpacity(0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
  }
}

// ─────────────────────────────────────────────────────────────────
//  WORLD 5 — CHAOS
//  Material: Unstable energy — everything flickers
//  Primary: Yellow #FFD740
//  RULE: Everything flickers. Nothing feels safe.
// ─────────────────────────────────────────────────────────────────

class ChaosPainter extends BaseTilePainter {
  ChaosPainter(
      {required super.wc, required super.cellSize, required super.animValue})
      : super(worldIndex: 5);

  @override
  Color get cellBaseColor => const Color(0xFF0F0A00);

  // Chaos flicker: rapid irregular oscillation
  double get _flicker => 0.5 + 0.5 * sin(animValue * 14 * pi + 0.7);
  double get _flicker2 => 0.5 + 0.5 * sin(animValue * 11 * pi + 1.3);

  @override
  void paintWall(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Unstable energy barrier — flickers between yellow/orange
    final wallColor =
        Color.lerp(const Color(0xFF1A1200), const Color(0xFF2A1500), _flicker)!;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(cs * 0.04)),
        Paint()..color = wallColor);
    // Flickering border
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(1.5), Radius.circular(cs * 0.04)),
        Paint()
          ..color = wc.primary.withOpacity(0.15 + _flicker * 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    // Random crack that appears/disappears
    if (_flicker > 0.7) {
      canvas.drawLine(
          Offset(rect.left + cs * 0.25, rect.top + cs * 0.2),
          Offset(rect.left + cs * 0.6, rect.bottom - cs * 0.2),
          Paint()
            ..color = wc.primary.withOpacity((_flicker - 0.7) * 2)
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke);
    }
  }

  @override
  void paintIce(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Superheated plasma: flickers between blue/orange
    final iceColor = Color.lerp(Colors.blue.withOpacity(0.15),
        Colors.orange.withOpacity(0.15), _flicker)!;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()..color = iceColor);
    drawLabel(
        canvas,
        center,
        '❄',
        Color.lerp(Colors.blue, Colors.orange, _flicker)!.withOpacity(0.7),
        cs * 0.3);
  }

  @override
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId) {
    final cs = cellSize;
    // Both CW and CCW simultaneously — maximum visual chaos
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = wc.primary.withOpacity(0.1));
    for (int dir in [-1, 1]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(dir * animValue * 2 * pi * (1.0 + _flicker * 0.5));
      canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: cs * 0.3),
          0,
          pi * 1.4,
          false,
          Paint()
            ..color = (dir == 1 ? wc.primary : wc.accent).withOpacity(0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round);
      canvas.restore();
    }
    final pulse = 0.6 + 0.4 * _flicker;
    canvas.drawCircle(center, cs * 0.09 * pulse,
        Paint()..color = Colors.white.withOpacity(0.85));
  }

  @override
  void paintSwitch(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()..color = wc.primary.withOpacity(0.1 + _flicker * 0.1));
    // Random spark bursts
    final sparkColor = Color.lerp(wc.primary, wc.accent, _flicker2)!;
    for (int i = 0; i < 5; i++) {
      final angle = i * pi * 0.4 + animValue * pi;
      canvas.drawLine(
          center,
          center + Offset(cos(angle) * cs * 0.2, sin(angle) * cs * 0.2),
          Paint()
            ..color = sparkColor.withOpacity(0.6 + _flicker * 0.3)
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round);
    }
    drawLightningBolt(canvas, center, cs * 0.26, wc.primary.withOpacity(0.9));
  }

  @override
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen) {
    final cs = cellSize;
    final gateColor = isOpen
        ? const Color(0xFF00E676)
        : Color.lerp(
            const Color(0xFFFF1744), const Color(0xFFFF6D00), _flicker)!;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = gateColor.withOpacity(0.12 + _flicker * 0.08));
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.04)),
        Paint()
          ..color = gateColor.withOpacity(0.4 + _flicker * 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    if (!isOpen) {
      final bp = Paint()
        ..color = gateColor.withOpacity(0.7)
        ..strokeWidth = cs * 0.07
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 3; i++) {
        final y = rect.top + cs * (0.22 + i * 0.28) + _flicker * cs * 0.02;
        canvas.drawLine(Offset(rect.left + cs * 0.15, y),
            Offset(rect.right - cs * 0.15, y), bp);
      }
    } else {
      drawCheckmark(
          canvas, center, cs * 0.22, const Color(0xFF00E676).withOpacity(0.85));
    }
  }

  @override
  void paintVoid(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Maximum chaos: fastest rotation, most intense
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = const Color(0xFF050300));
    for (int ring = 1; ring <= 4; ring++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(
          -animValue * 2 * pi * (1.2 + ring * 0.4) * (1 + _flicker * 0.3));
      canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: cs * 0.09 * ring),
          0,
          pi * (1.5 - ring * 0.1),
          false,
          Paint()
            ..color = Color.lerp(Colors.purple, Colors.orange, _flicker)!
                .withOpacity(0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round);
      canvas.restore();
    }
    canvas.drawCircle(center, cs * 0.08, Paint()..color = Colors.black);
  }

  @override
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken) {
    final cs = cellSize;
    // In chaos: ALL tiles feel fragile. Deep cracks from start.
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()
          ..color =
              isBroken ? const Color(0xFF2A0A00) : const Color(0xFF1A1000));
    final crackColor = isBroken
        ? const Color(0xFFFF4400)
        : Color.lerp(
            const Color(0xFFFFAA00), const Color(0xFFFF6600), _flicker)!;
    final cp = Paint()
      ..color = crackColor.withOpacity(isBroken ? 0.95 : 0.5 + _flicker * 0.3)
      ..strokeWidth = isBroken ? 2.0 : 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Extensive crack network even before broken
    canvas.drawLine(Offset(rect.left + cs * 0.3, rect.top + cs * 0.1),
        Offset(rect.left + cs * 0.55, rect.top + cs * 0.55), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.55, rect.top + cs * 0.55),
        Offset(rect.left + cs * 0.75, rect.bottom - cs * 0.1), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.55, rect.top + cs * 0.55),
        Offset(rect.left + cs * 0.18, rect.bottom - cs * 0.12), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.35, rect.top + cs * 0.3),
        Offset(rect.left + cs * 0.12, rect.top + cs * 0.6), cp);
    if (isBroken) {
      canvas.drawCircle(
          center,
          cs * 0.3,
          Paint()
            ..color = const Color(0xFFFF4400).withOpacity(0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
  }

  @override
  void paintBall(Canvas canvas, Offset center, Color color) {
    final cs = cellSize;
    // Chaotic flicker — erratic glow pulse
    final flickPulse = 0.8 + 0.2 * _flicker;
    canvas.drawCircle(
        center,
        cs * 0.32 * flickPulse,
        Paint()
          ..color = color.withOpacity(0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    canvas.drawCircle(
        center,
        cs * 0.23,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: [
              Colors.white.withOpacity(0.95),
              color,
              wc.accent.withOpacity(0.7)
            ],
            stops: const [0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: center, radius: cs * 0.23)));
  }

  @override
  void paintTarget(Canvas canvas, Offset center, Color color, int index) {
    final cs = cellSize;
    // Explosive bullseye — radiating burst rings
    final pulse = 0.6 + 0.4 * _flicker;
    canvas.drawCircle(
        center,
        cs * (0.38 + 0.06 * pulse),
        Paint()
          ..color = color.withOpacity(0.12 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    // Multiple rings
    for (int r = 1; r <= 3; r++) {
      canvas.drawCircle(
          center,
          cs * 0.1 * r,
          Paint()
            ..color = color.withOpacity(0.55 - r * 0.1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5 + _flicker);
    }
    // Radiating burst lines
    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3 + animValue * pi;
      canvas.drawLine(
          center + Offset(cos(angle) * cs * 0.12, sin(angle) * cs * 0.12),
          center + Offset(cos(angle) * cs * 0.32, sin(angle) * cs * 0.32),
          Paint()
            ..color = color.withOpacity(0.3 + _flicker * 0.3)
            ..strokeWidth = 1.2
            ..strokeCap = StrokeCap.round);
    }
    canvas.drawCircle(
        center, cs * 0.07, Paint()..color = Colors.white.withOpacity(0.9));
  }
}
