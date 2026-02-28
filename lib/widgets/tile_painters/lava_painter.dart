import 'dart:math';
import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import 'base_painter.dart';

// ─────────────────────────────────────────────────────────────────
//  WORLD 1 — LAVA
//  Material: Volcanic basalt rock + molten magma
//  Primary: Orange #FF6D00
// ─────────────────────────────────────────────────────────────────

class LavaPainter extends BaseTilePainter {
  LavaPainter(
      {required super.wc, required super.cellSize, required super.animValue})
      : super(worldIndex: 1);

  @override
  Color get cellBaseColor => const Color(0xFF120500);

  @override
  void paintWall(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Black basalt base
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF0D0A08));
    // Rock surface crack lines — irregular, not circuit traces
    final rng = Random(rect.left.toInt() * 31 + rect.top.toInt());
    final crackPaint = Paint()
      ..color = wc.primary.withOpacity(0.12)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    // 2-3 random rock cracks per wall
    for (int i = 0; i < 3; i++) {
      final x1 = rect.left + rng.nextDouble() * cs * 0.8 + cs * 0.1;
      final y1 = rect.top + rng.nextDouble() * cs * 0.8 + cs * 0.1;
      final x2 = x1 + (rng.nextDouble() - 0.5) * cs * 0.4;
      final y2 = y1 + (rng.nextDouble() - 0.5) * cs * 0.4;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), crackPaint);
    }
    // Warm top-left highlight
    canvas.drawLine(
        rect.topLeft + const Offset(1, 1),
        rect.topRight + const Offset(-1, 1),
        Paint()
          ..color = const Color(0xFFFF6D00).withOpacity(0.07)
          ..strokeWidth = 1.0);
    // Deep bottom-right shadow
    canvas.drawLine(
        rect.bottomLeft + const Offset(1, -1),
        rect.bottomRight + const Offset(-1, -1),
        Paint()
          ..color = Colors.black.withOpacity(0.7)
          ..strokeWidth = 1.5);
    canvas.drawLine(
        rect.topRight + const Offset(-1, 1),
        rect.bottomRight + const Offset(-1, -1),
        Paint()
          ..color = Colors.black.withOpacity(0.7)
          ..strokeWidth = 1.5);
  }

  @override
  void paintIce(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // In lava world: melting ice — steam and drips
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = Colors.lightBlue.withOpacity(0.12));
    // Drip at bottom — animates downward
    final dripY = rect.bottom - cs * 0.15 + sin(animValue * 2 * pi) * cs * 0.06;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(center.dx, dripY),
            width: cs * 0.12,
            height: cs * 0.18),
        Paint()..color = Colors.lightBlue.withOpacity(0.5));
    // Steam wisps top
    final steamPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(center.dx - cs * 0.1, rect.top + cs * 0.15),
        Offset(center.dx - cs * 0.1 + sin(animValue * 2 * pi) * cs * 0.08,
            rect.top - cs * 0.05),
        steamPaint);
    canvas.drawLine(
        Offset(center.dx + cs * 0.1, rect.top + cs * 0.12),
        Offset(center.dx + cs * 0.1 + sin(animValue * 2 * pi + 1) * cs * 0.08,
            rect.top - cs * 0.05),
        steamPaint);
    drawLabel(
        canvas, center, '❄', Colors.lightBlue.withOpacity(0.6), cs * 0.28);
  }

  @override
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId) {
    final cs = cellSize;
    // Lava tube portal — magma vent aesthetic
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = wc.primary.withOpacity(0.15));
    // Rotating lava ring
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(animValue * 2 * pi * 0.8);
    // Thick glowing ring
    canvas.drawCircle(
        Offset.zero,
        cs * 0.3,
        Paint()
          ..color = wc.primary.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5);
    // Drip blobs around ring (5 of them rotating)
    for (int i = 0; i < 5; i++) {
      final angle = i * 2 * pi / 5;
      canvas.drawCircle(Offset(cos(angle) * cs * 0.3, sin(angle) * cs * 0.3),
          cs * 0.04, Paint()..color = const Color(0xFFFFCC02).withOpacity(0.8));
    }
    canvas.restore();
    // Hot white/orange core
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi);
    canvas.drawCircle(center, cs * 0.12 * pulse,
        Paint()..color = const Color(0xFFFFCC02).withOpacity(0.9));
    canvas.drawCircle(center, cs * 0.08 * pulse,
        Paint()..color = Colors.white.withOpacity(0.8));
  }

  @override
  void paintSwitch(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Stone pressure plate
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF2A1A0A));
    // Stone texture lines
    final sp = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(rect.left + cs * 0.1, rect.top + cs * 0.4),
        Offset(rect.right - cs * 0.1, rect.top + cs * 0.4), sp);
    canvas.drawLine(Offset(rect.left + cs * 0.35, rect.top + cs * 0.2),
        Offset(rect.left + cs * 0.35, rect.bottom - cs * 0.2), sp);
    // Orange pressure glow — pulsing cracks
    final pulse = 0.4 + 0.6 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center,
        cs * 0.2,
        Paint()
          ..color = wc.primary.withOpacity(pulse * 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    // Pressure indicator circle
    canvas.drawCircle(
        center,
        cs * 0.14,
        Paint()
          ..color = wc.primary.withOpacity(0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);
    canvas.drawCircle(
        center, cs * 0.07, Paint()..color = wc.primary.withOpacity(pulse));
  }

  @override
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen) {
    final cs = cellSize;
    final gateColor =
        isOpen ? const Color(0xFF00E676) : const Color(0xFFDD2C00);
    // Stone base
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()..color = const Color(0xFF1A0800).withOpacity(0.9));
    if (!isOpen) {
      // Portcullis: vertical bars
      final bp = Paint()
        ..color = gateColor.withOpacity(0.8)
        ..strokeWidth = cs * 0.08
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 3; i++) {
        final x = rect.left + cs * (0.22 + i * 0.28);
        canvas.drawLine(Offset(x, rect.top + cs * 0.1),
            Offset(x, rect.bottom - cs * 0.1), bp);
      }
      // Top crossbar
      canvas.drawLine(
          Offset(rect.left + cs * 0.1, rect.top + cs * 0.18),
          Offset(rect.right - cs * 0.1, rect.top + cs * 0.18),
          Paint()
            ..color = gateColor.withOpacity(0.6)
            ..strokeWidth = cs * 0.06
            ..strokeCap = StrokeCap.round);
    } else {
      // Bars lifted — show gap at bottom, green
      final liftPaint = Paint()
        ..color = gateColor.withOpacity(0.7)
        ..strokeWidth = cs * 0.07
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 3; i++) {
        final x = rect.left + cs * (0.22 + i * 0.28);
        canvas.drawLine(Offset(x, rect.top + cs * 0.05),
            Offset(x, rect.top + cs * 0.35), liftPaint);
      }
      drawCheckmark(canvas, center + Offset(0, cs * 0.12), cs * 0.2, gateColor);
    }
    // Glow
    final breathe = 0.5 + 0.5 * sin(animValue * 2 * pi);
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.04)),
        Paint()
          ..color = gateColor.withOpacity(breathe * 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
  }

  @override
  void paintVoid(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Tar pit — black viscous
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = const Color(0xFF0A0800));
    // Slow CW heavy swirl (opposite to electric)
    for (int ring = 1; ring <= 2; ring++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(animValue * 2 * pi * (0.4 + ring * 0.2));
      canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: cs * 0.12 * ring),
          0,
          pi * 1.5,
          false,
          Paint()
            ..color = const Color(0xFF3E2723).withOpacity(0.7 - ring * 0.2)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round);
      canvas.restore();
    }
    // Bubble pops — circles appear and fade
    final bubblePhase = (animValue * 3) % 1.0;
    if (bubblePhase < 0.6) {
      canvas.drawCircle(
          center + Offset(cs * 0.15, -cs * 0.1),
          cs * 0.05 * bubblePhase / 0.6,
          Paint()
            ..color = const Color(0xFF5D4037)
                .withOpacity((1 - bubblePhase / 0.6) * 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
    }
    canvas.drawCircle(
        center, cs * 0.08, Paint()..color = const Color(0xFF0A0800));
  }

  @override
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken) {
    final cs = cellSize;
    // Basalt crust
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
        Paint()
          ..color =
              isBroken ? const Color(0xFF1A0500) : const Color(0xFF1A0E08));
    // Hairline surface cracks
    final crackColor =
        isBroken ? const Color(0xFFFF5722) : const Color(0xFFFF8C42);
    final crackOpacity = isBroken ? 1.0 : 0.4 + 0.2 * sin(animValue * 2 * pi);
    final cp = Paint()
      ..color = crackColor.withOpacity(crackOpacity)
      ..strokeWidth = isBroken ? 1.8 : 0.9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Thin hairline pattern
    canvas.drawLine(Offset(rect.left + cs * 0.2, rect.top + cs * 0.15),
        Offset(rect.left + cs * 0.55, rect.top + cs * 0.6), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.55, rect.top + cs * 0.6),
        Offset(rect.left + cs * 0.75, rect.bottom - cs * 0.1), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.55, rect.top + cs * 0.6),
        Offset(rect.left + cs * 0.3, rect.bottom - cs * 0.15), cp);
    if (isBroken) {
      // Lava visible through cracks — orange glow underneath
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.04)),
          Paint()
            ..color = const Color(0xFFFF5722).withOpacity(0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      // Extra fissures
      final ep = Paint()
        ..color = const Color(0xFFFF3300).withOpacity(0.8)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(rect.left + cs * 0.1, rect.top + cs * 0.4),
          Offset(rect.left + cs * 0.45, rect.top + cs * 0.58), ep);
    }
  }

  @override
  void paintBall(Canvas canvas, Offset center, Color color) {
    final cs = cellSize;
    // Molten drop — dark outer shell, bright inner core
    canvas.drawCircle(
        center,
        cs * 0.27,
        Paint()
          ..color = const Color(0xFF1A0500).withOpacity(0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    // Inner lava glow
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center,
        cs * 0.23,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: [
              Colors.white.withOpacity(0.9),
              const Color(0xFFFFCC02),
              color
            ],
            stops: const [0, 0.3, 1],
          ).createShader(Rect.fromCircle(center: center, radius: cs * 0.23)));
    canvas.drawCircle(
        center,
        cs * 0.28 * pulse,
        Paint()
          ..color = color.withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
  }

  @override
  void paintTarget(Canvas canvas, Offset center, Color color, int index) {
    final cs = cellSize;
    final pulse = 0.6 + 0.4 * sin(animValue * 2 * pi + index * pi);
    // Heat shimmer rings
    canvas.drawCircle(
        center,
        cs * (0.4 + 0.05 * pulse),
        Paint()
          ..color = color.withOpacity(0.08 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(
        center,
        cs * 0.32,
        Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.drawCircle(
        center,
        cs * 0.19,
        Paint()
          ..color = color.withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    canvas.drawCircle(center, cs * 0.08,
        Paint()..color = const Color(0xFFFFCC02).withOpacity(0.9));
  }
}
