import 'dart:math';
import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import 'base_painter.dart';

// ─────────────────────────────────────────────────────────────────
//  WORLD 0 — ELECTRIC
//  Material: Tempered glass + neon PCB circuit board
//  Primary: Cyan #00E5FF
// ─────────────────────────────────────────────────────────────────

class ElectricPainter extends BaseTilePainter {
  ElectricPainter(
      {required super.wc, required super.cellSize, required super.animValue})
      : super(worldIndex: 0);

  @override
  void paintWall(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Dark glass base
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(cs * 0.06)),
      Paint()..color = const Color(0xFF111D2E),
    );
    // Top-left light bevel
    canvas.drawLine(
        rect.topLeft + const Offset(1, 1),
        rect.topRight + const Offset(-1, 1),
        Paint()
          ..color = Colors.white.withOpacity(0.09)
          ..strokeWidth = 1.2);
    canvas.drawLine(
        rect.topLeft + const Offset(1, 1),
        rect.bottomLeft + const Offset(1, -1),
        Paint()
          ..color = Colors.white.withOpacity(0.09)
          ..strokeWidth = 1.2);
    // Bottom-right shadow
    canvas.drawLine(
        rect.bottomLeft + const Offset(1, -1),
        rect.bottomRight + const Offset(-1, -1),
        Paint()
          ..color = Colors.black.withOpacity(0.5)
          ..strokeWidth = 1.2);
    canvas.drawLine(
        rect.topRight + const Offset(-1, 1),
        rect.bottomRight + const Offset(-1, -1),
        Paint()
          ..color = Colors.black.withOpacity(0.5)
          ..strokeWidth = 1.2);
    // PCB circuit traces — L-shaped lines
    final tracePaint = Paint()
      ..color = wc.primary.withOpacity(0.07)
      ..strokeWidth = 0.9;
    // Horizontal trace
    canvas.drawLine(Offset(rect.left + cs * 0.12, rect.top + cs * 0.35),
        Offset(rect.left + cs * 0.6, rect.top + cs * 0.35), tracePaint);
    canvas.drawLine(Offset(rect.left + cs * 0.6, rect.top + cs * 0.35),
        Offset(rect.left + cs * 0.6, rect.top + cs * 0.65), tracePaint);
    // Vertical trace right side
    canvas.drawLine(Offset(rect.left + cs * 0.78, rect.top + cs * 0.18),
        Offset(rect.left + cs * 0.78, rect.top + cs * 0.55), tracePaint);
    // Solder dots at trace ends
    final dotPaint = Paint()..color = wc.primary.withOpacity(0.14);
    for (final off in [
      Offset(cs * 0.12, cs * 0.35),
      Offset(cs * 0.6, cs * 0.65),
      Offset(cs * 0.78, cs * 0.18),
      Offset(cs * 0.78, cs * 0.55),
    ]) {
      canvas.drawCircle(rect.topLeft + off, 1.4, dotPaint);
    }
  }

  @override
  void paintIce(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    // Frosted glass base
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
      Paint()..color = wc.primary.withOpacity(0.07),
    );
    // Animated shimmer sweep L→R
    final shimmerX = rect.left - cs * 0.3 + (rect.width + cs * 0.6) * animValue;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(
      Rect.fromLTWH(shimmerX - cs * 0.25, rect.top, cs * 0.5, rect.height),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            wc.primary.withOpacity(0.2),
            Colors.transparent
          ],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromLTWH(
            shimmerX - cs * 0.25, rect.top, cs * 0.5, rect.height)),
    );
    canvas.restore();
    // Refraction lines
    final rf = Paint()
      ..color = wc.primary.withOpacity(0.18)
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(rect.left + cs * 0.18, rect.top + cs * 0.1),
        Offset(rect.left + cs * 0.38, rect.bottom - cs * 0.1), rf);
    canvas.drawLine(Offset(rect.left + cs * 0.55, rect.top + cs * 0.2),
        Offset(rect.left + cs * 0.75, rect.bottom - cs * 0.15), rf);
    // Snowflake
    drawSnowflake(canvas, center, cs * 0.22, wc.primary.withOpacity(0.55));
    // Specular highlight top-left
    canvas.drawLine(
        rect.topLeft + const Offset(2, 2),
        rect.topLeft + Offset(cs * 0.3, 2),
        Paint()
          ..color = Colors.white.withOpacity(0.14)
          ..strokeWidth = 1.2);
  }

  @override
  void paintTeleport(Canvas canvas, Rect rect, Offset center, int pairId) {
    final cs = cellSize;
    final portalColors = [
      wc.primary,
      wc.accent,
      Colors.purpleAccent,
      Colors.greenAccent
    ];
    final color = portalColors[pairId % portalColors.length];
    // Glow base
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = color.withOpacity(0.1));
    // Outer rotating arc
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(animValue * 2 * pi);
    canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: cs * 0.32),
        0,
        pi * 1.45,
        false,
        Paint()
          ..color = color.withOpacity(0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round);
    canvas.restore();
    // Inner counter-rotating arc
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-animValue * 2 * pi * 1.4);
    canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: cs * 0.19),
        0,
        pi * 1.1,
        false,
        Paint()
          ..color = color.withOpacity(0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round);
    canvas.restore();
    // Pulsing center
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center, cs * 0.09 * pulse, Paint()..color = color.withOpacity(0.95));
    canvas.drawCircle(
        center,
        cs * 0.17 * pulse,
        Paint()
          ..color = color.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
  }

  @override
  void paintSwitch(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = const Color(0xFFFFD740).withOpacity(0.1));
    // Breathing gold border
    final pulse = 0.4 + 0.6 * sin(animValue * 2 * pi);
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.06)),
        Paint()
          ..color = const Color(0xFFFFD740).withOpacity(pulse * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    // Spark glow
    canvas.drawCircle(
        center,
        cs * 0.22,
        Paint()
          ..color = const Color(0xFFFFD740).withOpacity(pulse * 0.13)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    // Lightning bolt
    drawLightningBolt(
        canvas, center, cs * 0.27, const Color(0xFFFFD740).withOpacity(0.9));
  }

  @override
  void paintGate(Canvas canvas, Rect rect, Offset center, bool isOpen) {
    final cs = cellSize;
    final gateColor =
        isOpen ? const Color(0xFF00E676) : const Color(0xFFFF1744);
    final breathe = 0.5 + 0.5 * sin(animValue * 2 * pi);
    // Base
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()..color = gateColor.withOpacity(0.12 + breathe * 0.06));
    // Breathing border
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(cs * 0.05)),
        Paint()
          ..color = gateColor.withOpacity(0.5 + breathe * 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    // Glow
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(4), Radius.circular(cs * 0.04)),
        Paint()
          ..color = gateColor.withOpacity(breathe * 0.14)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    if (!isOpen) {
      // 3 horizontal bars = locked
      final bp = Paint()
        ..color = gateColor.withOpacity(0.75)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 3; i++) {
        final y = rect.top + cs * (0.25 + i * 0.25);
        canvas.drawLine(Offset(rect.left + cs * 0.18, y),
            Offset(rect.right - cs * 0.18, y), bp);
      }
    } else {
      drawCheckmark(
          canvas, center, cs * 0.22, const Color(0xFF00E676).withOpacity(0.85));
    }
  }

  @override
  void paintVoid(Canvas canvas, Rect rect, Offset center) {
    final cs = cellSize;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.08)),
        Paint()..color = const Color(0xFF0A0018));
    // 3 CCW rotating arcs at different speeds
    for (int ring = 1; ring <= 3; ring++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-animValue * 2 * pi * (0.7 + ring * 0.25));
      canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: cs * 0.1 * ring),
          0,
          pi * (1.6 - ring * 0.15),
          false,
          Paint()
            ..color = Colors.purple.withOpacity(0.55 - ring * 0.1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round);
      canvas.restore();
    }
    // Black center hole
    canvas.drawCircle(center, cs * 0.09, Paint()..color = Colors.black);
    // Outer purple haze
    canvas.drawCircle(
        center,
        cs * 0.35,
        Paint()
          ..color = Colors.purple.withOpacity(0.07)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
  }

  @override
  void paintFragile(Canvas canvas, Rect rect, Offset center, bool isBroken) {
    final cs = cellSize;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.06)),
        Paint()
          ..color = isBroken
              ? const Color(0xFF3A1500).withOpacity(0.95)
              : const Color(0xFF221A00).withOpacity(0.8));
    final crackColor =
        isBroken ? const Color(0xFFFF6600) : const Color(0xFFFFAA00);
    final crackOpacity = isBroken ? 0.9 : 0.35 + 0.15 * sin(animValue * 2 * pi);
    final cp = Paint()
      ..color = crackColor.withOpacity(crackOpacity)
      ..strokeWidth = isBroken ? 2.0 : 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(rect.left + cs * 0.35, rect.top + cs * 0.08),
        Offset(rect.left + cs * 0.52, rect.top + cs * 0.5), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.52, rect.top + cs * 0.5),
        Offset(rect.left + cs * 0.72, rect.bottom - cs * 0.08), cp);
    canvas.drawLine(Offset(rect.left + cs * 0.52, rect.top + cs * 0.5),
        Offset(rect.left + cs * 0.22, rect.bottom - cs * 0.12), cp);
    if (isBroken) {
      final ep = Paint()
        ..color = const Color(0xFFFF4400).withOpacity(0.7)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(rect.left + cs * 0.15, rect.top + cs * 0.3),
          Offset(rect.left + cs * 0.48, rect.top + cs * 0.5), ep);
      canvas.drawLine(Offset(rect.left + cs * 0.55, rect.top + cs * 0.52),
          Offset(rect.right - cs * 0.1, rect.top + cs * 0.3), ep);
      canvas.drawCircle(
          center,
          cs * 0.3,
          Paint()
            ..color = const Color(0xFFFF4400).withOpacity(0.11)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    }
  }

  @override
  void paintBall(Canvas canvas, Offset center, Color color) {
    final cs = cellSize;
    final pulse = 1.0 + 0.06 * sin(animValue * 2 * pi);
    canvas.drawCircle(
        center,
        cs * 0.3 * pulse,
        Paint()
          ..color = color.withOpacity(0.32)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    final specAngle = animValue * 2 * pi;
    canvas.drawCircle(
        center,
        cs * 0.23,
        Paint()
          ..shader = RadialGradient(
            center: Alignment(
                -0.3 + cos(specAngle) * 0.35, -0.3 + sin(specAngle) * 0.35),
            colors: [
              Colors.white.withOpacity(0.95),
              color,
              color.withOpacity(0.7)
            ],
            stops: const [0, 0.5, 1],
          ).createShader(Rect.fromCircle(center: center, radius: cs * 0.23)));
  }

  @override
  void paintTarget(Canvas canvas, Offset center, Color color, int index) {
    final cs = cellSize;
    final pulse = 0.7 + 0.3 * sin(animValue * 2 * pi + index * pi);
    canvas.drawCircle(
        center,
        cs * (0.36 + 0.04 * pulse),
        Paint()
          ..color = color.withOpacity(0.1 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(
        center,
        cs * 0.3,
        Paint()
          ..color = color.withOpacity(0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);
    canvas.drawCircle(
        center,
        cs * 0.18,
        Paint()
          ..color = color.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
    canvas.drawCircle(center, cs * 0.07, Paint()..color = color);
  }
}
