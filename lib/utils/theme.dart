import 'package:flutter/material.dart';
import '../models/models.dart';

// ─────────────────────────────────────────────
//  APP THEME
// ─────────────────────────────────────────────

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050A1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Color(0xFF0091EA),
          surface: Color(0xFF0D1B2A),
        ),
        fontFamily: 'Rajdhani', // loaded from google_fonts
      );
}

// ─────────────────────────────────────────────
//  WORLD COLORS
// ─────────────────────────────────────────────

class WorldColors {
  final Color primary;
  final Color accent;
  final Color bg;
  final Color gridLine;
  final Color ball;
  final Color target;
  final List<Color> trailColors;

  const WorldColors({
    required this.primary,
    required this.accent,
    required this.bg,
    required this.gridLine,
    required this.ball,
    required this.target,
    required this.trailColors,
  });
}

const List<WorldColors> kWorldColors = [
  // World 0 — Electric
  WorldColors(
    primary: Color(0xFF00E5FF),
    accent: Color(0xFF0091EA),
    bg: Color(0xFF050A1A),
    gridLine: Color(0x5500E5FF),
    ball: Color(0xFF00E5FF),
    target: Color(0xFF40CFEF),
    trailColors: [Color(0x8800E5FF), Color(0x4400E5FF), Color(0x1100E5FF)],
  ),
  // World 1 — Lava
  WorldColors(
    primary: Color(0xFFFF6D00),
    accent: Color(0xFFDD2C00),
    bg: Color(0xFF120500),
    gridLine: Color(0x55FF6D00),
    ball: Color(0xFFFF6D00),
    target: Color(0xFFFF8F00),
    trailColors: [Color(0x88FF6D00), Color(0x44FF6D00), Color(0x11FF6D00)],
  ),
  // World 2 — Arctic
  WorldColors(
    primary: Color(0xFF80D8FF),
    accent: Color(0xFF40C4FF),
    bg: Color(0xFF01050F),
    gridLine: Color(0x5580D8FF),
    ball: Color(0xFF80D8FF),
    target: Color(0xFFB3E5FC),
    trailColors: [Color(0x8880D8FF), Color(0x4480D8FF), Color(0x1180D8FF)],
  ),
  // World 3 — Cyber
  WorldColors(
    primary: Color(0xFFE040FB),
    accent: Color(0xFFAA00FF),
    bg: Color(0xFF0D000F),
    gridLine: Color(0x55E040FB),
    ball: Color(0xFFE040FB),
    target: Color(0xFFEA80FC),
    trailColors: [Color(0x88E040FB), Color(0x44E040FB), Color(0x11E040FB)],
  ),
  // World 4 — Void
  WorldColors(
    primary: Color(0xFF69F0AE),
    accent: Color(0xFF00C853),
    bg: Color(0xFF000A04),
    gridLine: Color(0x5569F0AE),
    ball: Color(0xFF69F0AE),
    target: Color(0xFFB9F6CA),
    trailColors: [Color(0x8869F0AE), Color(0x4469F0AE), Color(0x1169F0AE)],
  ),
  // World 5 — Chaos
  WorldColors(
    primary: Color(0xFFFFD740),
    accent: Color(0xFFFFAB00),
    bg: Color(0xFF0F0A00),
    gridLine: Color(0x55FFD740),
    ball: Color(0xFFFFD740),
    target: Color(0xFFFFE57F),
    trailColors: [Color(0x88FFD740), Color(0x44FFD740), Color(0x11FFD740)],
  ),
];

// Ball colors for multi-ball levels
const List<Color> kBallColors = [
  Color(0xFF00E5FF),
  Color(0xFFFF6D00),
  Color(0xFFE040FB),
  Color(0xFF69F0AE),
];

WorldColors worldColorsFor(int worldIndex) =>
    kWorldColors[worldIndex.clamp(0, kWorldColors.length - 1)];

// ─────────────────────────────────────────────
//  TILE COLORS
// ─────────────────────────────────────────────

Color tileColorFor(TileType type, WorldColors wc) {
  switch (type) {
    case TileType.empty:
      return Colors.transparent;
    case TileType.wall:
      return const Color(0xFF1A2030);
    case TileType.ice:
      return wc.primary.withOpacity(0.08);
    case TileType.mud:
      return const Color(0xFF3E2723).withOpacity(0.6);
    case TileType.teleport:
      return wc.accent.withOpacity(0.25);
    case TileType.switch_:
      return const Color(0xFFFFD740).withOpacity(0.25);
    case TileType.gate:
      return const Color(0xFFFF1744).withOpacity(0.3);
    case TileType.void_:
      return const Color(0xFF1A0030).withOpacity(0.8);
    case TileType.fragile:
      return const Color(0xFF1A0030).withOpacity(0.8);
  }
}
