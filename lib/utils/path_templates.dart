import 'dart:math';
import '../models/models.dart';

// ─────────────────────────────────────────────────────────────────
//  PATH TEMPLATES
//
//  Hand-designed path shapes that guarantee:
//  - Full grid coverage (ball travels across the whole board)
//  - Multiple quadrants visited (no corner camping)
//  - Interesting turn geometry (every turn is a decision point)
//  - Visual balance (elements spread evenly)
//
//  Each template is a function of grid size that returns:
//  - start position
//  - target position
//  - ordered list of GridPos cells the ball travels through
//
//  The generator picks a template, then places walls/arrows/stars
//  ALONG that pre-designed journey — not randomly.
//
//  Templates per grid size:
//  4x4 → 6 shapes (tutorial variety)
//  5x5 → 8 shapes (medium complexity)
//  6x6 → 8 shapes (hard, full traversal)
//  7x7 → 8 shapes (elite, engineered routes)
// ─────────────────────────────────────────────────────────────────

class PathTemplate {
  final String name;
  final List<GridPos> path; // ordered cells, first=start, last=target
  final int gridSize;

  const PathTemplate({
    required this.name,
    required this.path,
    required this.gridSize,
  });

  GridPos get start => path.first;
  GridPos get target => path.last;
  int get length => path.length;

  /// How many unique rows does this path visit? Higher = better coverage.
  int get rowCoverage => path.map((p) => p.row).toSet().length;

  /// How many unique cols does this path visit?
  int get colCoverage => path.map((p) => p.col).toSet().length;

  /// Number of direction changes (turns) — each is a potential decision point.
  int get turnCount {
    int turns = 0;
    for (int i = 1; i < path.length - 1; i++) {
      final dr1 = path[i].row - path[i - 1].row;
      final dc1 = path[i].col - path[i - 1].col;
      final dr2 = path[i + 1].row - path[i].row;
      final dc2 = path[i + 1].col - path[i].col;
      if (dr1 != dr2 || dc1 != dc2) turns++;
    }
    return turns;
  }

  /// Cells that are direction-change points — ideal for star/trap placement.
  List<GridPos> get turnCells {
    final result = <GridPos>[];
    for (int i = 1; i < path.length - 1; i++) {
      final dr1 = path[i].row - path[i - 1].row;
      final dc1 = path[i].col - path[i - 1].col;
      final dr2 = path[i + 1].row - path[i].row;
      final dc2 = path[i + 1].col - path[i].col;
      if (dr1 != dr2 || dc1 != dc2) result.add(path[i]);
    }
    return result;
  }
}

// ─────────────────────────────────────────────────────────────────
//  TEMPLATE LIBRARY
// ─────────────────────────────────────────────────────────────────

class PathTemplates {
  /// Get all templates for a given grid size.
  static List<PathTemplate> forSize(int size) {
    switch (size) {
      case 4: return _templates4;
      case 5: return _templates5;
      case 6: return _templates6;
      case 7: return _templates7;
      default: return _templates5;
    }
  }

  /// Pick a template for a level — deterministic based on seed.
  /// Different levels get different templates for variety.
  static PathTemplate pick(int gridSize, int seed) {
    final templates = forSize(gridSize);
    // Shuffle selection using seed so same level always gets same template
    final rng = Random(seed);
    // Weight toward templates with more turns (more interesting)
    final weighted = <PathTemplate>[];
    for (final t in templates) {
      final weight = (t.turnCount + 1).clamp(1, 6);
      for (int i = 0; i < weight; i++) weighted.add(t);
    }
    weighted.shuffle(rng);
    return weighted.first;
  }

  // ── 4×4 TEMPLATES ─────────────────────────────────────────────
  // Tutorial size. Paths simple but teach spatial reasoning.

  static final List<PathTemplate> _templates4 = [

    // Z-BOLT: top-left sweeps right, cuts diagonally, sweeps right again
    // ████→→→→
    // ████↓███
    // ████↓███
    // ████→→→→
    PathTemplate(
      name: 'z_bolt',
      gridSize: 4,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3),
        const GridPos(1,3), const GridPos(2,3),
        const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(3,1), const GridPos(3,2), const GridPos(3,3),
      ],
    ),

    // U-TURN: down the left, across the bottom, up the right
    // ↓███████
    // ↓███████
    // ↓███████
    // →→→→→→→↑
    PathTemplate(
      name: 'u_turn',
      gridSize: 4,
      path: [
        const GridPos(0,0), const GridPos(1,0), const GridPos(2,0), const GridPos(3,0),
        const GridPos(3,1), const GridPos(3,2), const GridPos(3,3),
        const GridPos(2,3), const GridPos(1,3), const GridPos(0,3),
      ],
    ),

    // S-CURVE: right across top, down center, left across bottom
    // →→→→████
    // ███↓████
    // ████↓███
    // ████←←←←
    PathTemplate(
      name: 's_curve',
      gridSize: 4,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3),
        const GridPos(1,3), const GridPos(2,3),
        const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(3,1), const GridPos(3,2), const GridPos(3,3),
      ],
    ),

    // DIAGONAL CROSS: cuts across from top-right to bottom-left
    // ████████→
    // ████████↓
    // ←←←←←←←←
    // ↓███████
    // end at bottom-left
    PathTemplate(
      name: 'diagonal_cross',
      gridSize: 4,
      path: [
        const GridPos(0,3), const GridPos(1,3),
        const GridPos(1,2), const GridPos(1,1), const GridPos(1,0),
        const GridPos(2,0), const GridPos(3,0),
      ],
    ),

    // SPIRAL-IN: outer ring clockwise then jump to center
    // →→→→
    // ↑██↓
    // ↑██↓
    // ←←←←
    PathTemplate(
      name: 'spiral_in',
      gridSize: 4,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3),
        const GridPos(1,3), const GridPos(2,3), const GridPos(3,3),
        const GridPos(3,2), const GridPos(3,1), const GridPos(3,0),
        const GridPos(2,0), const GridPos(1,0),
        const GridPos(1,1), const GridPos(1,2),
        const GridPos(2,2), const GridPos(2,1),
      ],
    ),

    // LIGHTNING: sharp zigzag that crosses every row
    // →→
    // ██↓
    // ←←←←
    // ██████↓
    // ████████ (wait — 4x4 so):
    PathTemplate(
      name: 'lightning',
      gridSize: 4,
      path: [
        const GridPos(0,0), const GridPos(0,1),
        const GridPos(1,1), const GridPos(2,1),
        const GridPos(2,2), const GridPos(2,3),
        const GridPos(3,3),
      ],
    ),
  ];

  // ── 5×5 TEMPLATES ─────────────────────────────────────────────
  // Medium complexity. Paths should feel like a journey.

  static final List<PathTemplate> _templates5 = [

    // LIGHTNING BOLT: dramatic diagonal zigzag
    // →→→→→
    // ████↓
    // ←←←←←
    // ↓
    // →→→→→
    PathTemplate(
      name: 'lightning_bolt',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4), const GridPos(2,4),
        const GridPos(2,3), const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(4,0),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4),
      ],
    ),

    // GRAND CROSS: horizontal sweep, vertical cut, horizontal sweep
    // →→→→→
    // ████↓
    // ████↓
    // ████↓
    // ████←←←←←
    PathTemplate(
      name: 'grand_cross',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4), const GridPos(2,4), const GridPos(3,4), const GridPos(4,4),
        const GridPos(4,3), const GridPos(4,2), const GridPos(4,1), const GridPos(4,0),
      ],
    ),

    // SNAKE: sweeps every row left-right alternating
    // →→→→→
    // ████↓
    // ←←←←←
    // ↓████
    // →→→→→
    PathTemplate(
      name: 'snake',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4),
        const GridPos(1,3), const GridPos(1,2), const GridPos(1,1), const GridPos(1,0),
        const GridPos(2,0),
        const GridPos(2,1), const GridPos(2,2), const GridPos(2,3), const GridPos(2,4),
        const GridPos(3,4),
        const GridPos(3,3), const GridPos(3,2), const GridPos(3,1), const GridPos(3,0),
        const GridPos(4,0), const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4),
      ],
    ),

    // SPIRAL INWARD: clockwise outer ring → inner ring → center
    PathTemplate(
      name: 'spiral_inward',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4), const GridPos(2,4), const GridPos(3,4), const GridPos(4,4),
        const GridPos(4,3), const GridPos(4,2), const GridPos(4,1), const GridPos(4,0),
        const GridPos(3,0), const GridPos(2,0), const GridPos(1,0),
        const GridPos(1,1), const GridPos(1,2), const GridPos(1,3),
        const GridPos(2,3), const GridPos(3,3),
        const GridPos(3,2), const GridPos(3,1),
        const GridPos(2,1), const GridPos(2,2),
      ],
    ),

    // BOOMERANG: goes far, curves back, ends near opposite corner
    // ████→→→→→
    // ████████↓
    // ←←←←←←←←
    // ↓████████
    // ████→→→→→
    PathTemplate(
      name: 'boomerang',
      gridSize: 5,
      path: [
        const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4), const GridPos(2,4),
        const GridPos(2,3), const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(4,0),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3),
      ],
    ),

    // PINCER: two arms that meet at center
    // →→→████
    // ██↓████
    // ██→→→→→
    // ██████↓
    // ███←←←←
    PathTemplate(
      name: 'pincer',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1),
        const GridPos(1,1), const GridPos(2,1),
        const GridPos(2,2), const GridPos(2,3), const GridPos(2,4),
        const GridPos(3,4), const GridPos(4,4),
        const GridPos(4,3), const GridPos(4,2), const GridPos(4,1),
      ],
    ),

    // HOURGLASS: wide at top, narrow middle, wide at bottom
    PathTemplate(
      name: 'hourglass',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4), const GridPos(1,3),
        const GridPos(2,3), const GridPos(2,2), const GridPos(2,1),
        const GridPos(3,1), const GridPos(3,0),
        const GridPos(4,0), const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4),
      ],
    ),

    // RICOCHET: bounces corner to corner across full grid
    PathTemplate(
      name: 'ricochet',
      gridSize: 5,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4),
        const GridPos(1,4), const GridPos(2,4), const GridPos(3,4), const GridPos(4,4),
        const GridPos(4,3), const GridPos(3,3), const GridPos(2,3), const GridPos(1,3),
        const GridPos(1,2), const GridPos(2,2), const GridPos(3,2), const GridPos(4,2),
        const GridPos(4,1), const GridPos(3,1), const GridPos(2,1), const GridPos(1,1),
        const GridPos(1,0), const GridPos(2,0), const GridPos(3,0), const GridPos(4,0),
      ],
    ),
  ];

  // ── 6×6 TEMPLATES ─────────────────────────────────────────────
  // Hard. Every template should feel like it was designed with intent.

  static final List<PathTemplate> _templates6 = [

    // DOUBLE-BACK: goes far, reverses, cuts, reverses again
    // →→→→→→
    // █████↓
    // ←←←←←←
    // ↓
    // →→→→→→
    // █████↓ target
    PathTemplate(
      name: 'double_back',
      gridSize: 6,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5),
        const GridPos(1,5), const GridPos(2,5),
        const GridPos(2,4), const GridPos(2,3), const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(4,0),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4), const GridPos(4,5),
        const GridPos(5,5),
      ],
    ),

    // MAZE RUNNER: complex path hitting all 4 quadrants
    PathTemplate(
      name: 'maze_runner',
      gridSize: 6,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2),
        const GridPos(1,2), const GridPos(2,2),
        const GridPos(2,3), const GridPos(2,4), const GridPos(2,5),
        const GridPos(3,5), const GridPos(4,5), const GridPos(5,5),
        const GridPos(5,4), const GridPos(5,3),
        const GridPos(4,3), const GridPos(3,3),
        const GridPos(3,2), const GridPos(3,1), const GridPos(3,0),
        const GridPos(4,0), const GridPos(5,0),
        const GridPos(5,1), const GridPos(5,2),
      ],
    ),

    // OMEGA: almost loops back — dramatic near-return
    PathTemplate(
      name: 'omega',
      gridSize: 6,
      path: [
        const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5),
        const GridPos(1,5), const GridPos(2,5), const GridPos(3,5), const GridPos(4,5), const GridPos(5,5),
        const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1), const GridPos(5,0),
        const GridPos(4,0), const GridPos(3,0), const GridPos(2,0), const GridPos(1,0), const GridPos(0,0),
        const GridPos(0,1),
        const GridPos(1,1), const GridPos(2,1),
        const GridPos(2,2), const GridPos(2,3),
        const GridPos(3,3), const GridPos(4,3),
        const GridPos(4,2), const GridPos(4,1),
      ],
    ),

    // GRAND TOUR: visits all 4 corners before reaching target
    PathTemplate(
      name: 'grand_tour',
      gridSize: 6,
      path: [
        // Start top-left, go right to top-right corner
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5),
        // Down to bottom-right corner
        const GridPos(1,5), const GridPos(2,5), const GridPos(3,5), const GridPos(4,5), const GridPos(5,5),
        // Left to bottom-left corner
        const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1), const GridPos(5,0),
        // Up and cut to center — target
        const GridPos(4,0), const GridPos(3,0),
        const GridPos(3,1), const GridPos(3,2), const GridPos(3,3),
      ],
    ),

    // HELIX: spiraling path that tightens toward center
    PathTemplate(
      name: 'helix',
      gridSize: 6,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5),
        const GridPos(1,5), const GridPos(2,5), const GridPos(3,5), const GridPos(4,5), const GridPos(5,5),
        const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1), const GridPos(5,0),
        const GridPos(4,0), const GridPos(3,0), const GridPos(2,0), const GridPos(1,0),
        const GridPos(1,1), const GridPos(1,2), const GridPos(1,3), const GridPos(1,4),
        const GridPos(2,4), const GridPos(3,4), const GridPos(4,4),
        const GridPos(4,3), const GridPos(4,2), const GridPos(4,1),
        const GridPos(3,1), const GridPos(2,1),
        const GridPos(2,2), const GridPos(2,3),
        const GridPos(3,3), const GridPos(3,2),
      ],
    ),

    // CROSS-STITCH: horizontal, vertical, horizontal in opposing directions
    PathTemplate(
      name: 'cross_stitch',
      gridSize: 6,
      path: [
        const GridPos(0,5), const GridPos(0,4), const GridPos(0,3), const GridPos(0,2), const GridPos(0,1), const GridPos(0,0),
        const GridPos(1,0), const GridPos(2,0), const GridPos(3,0),
        const GridPos(3,1), const GridPos(3,2), const GridPos(3,3), const GridPos(3,4), const GridPos(3,5),
        const GridPos(4,5), const GridPos(5,5),
        const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1), const GridPos(5,0),
      ],
    ),

    // PINBALL: rapid direction changes, never straight for long
    PathTemplate(
      name: 'pinball',
      gridSize: 6,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2),
        const GridPos(1,2), const GridPos(1,3), const GridPos(1,4), const GridPos(1,5),
        const GridPos(2,5), const GridPos(3,5),
        const GridPos(3,4), const GridPos(3,3), const GridPos(3,2), const GridPos(3,1), const GridPos(3,0),
        const GridPos(4,0), const GridPos(5,0),
        const GridPos(5,1), const GridPos(5,2), const GridPos(5,3),
        const GridPos(4,3), const GridPos(4,4), const GridPos(4,5),
        const GridPos(5,5),
      ],
    ),

    // THE ENGINEER: methodical, precise, feels like a designed circuit
    PathTemplate(
      name: 'the_engineer',
      gridSize: 6,
      path: [
        const GridPos(2,0), const GridPos(1,0), const GridPos(0,0),
        const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5),
        const GridPos(1,5), const GridPos(2,5), const GridPos(3,5),
        const GridPos(3,4), const GridPos(3,3), const GridPos(3,2), const GridPos(3,1),
        const GridPos(4,1), const GridPos(5,1),
        const GridPos(5,2), const GridPos(5,3), const GridPos(5,4), const GridPos(5,5),
        const GridPos(4,5), const GridPos(4,4), const GridPos(4,3),
      ],
    ),
  ];

  // ── 7×7 TEMPLATES ─────────────────────────────────────────────
  // Elite. These are works of art — every step feels intentional.

  static final List<PathTemplate> _templates7 = [

    // THE GRAND TOUR: visits all 4 corners, crosses center
    PathTemplate(
      name: 'grand_tour_7',
      gridSize: 7,
      path: [
        // Top-left → sweep right → top-right
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        // Down right edge → bottom-right
        const GridPos(1,6), const GridPos(2,6), const GridPos(3,6), const GridPos(4,6), const GridPos(5,6), const GridPos(6,6),
        // Left across bottom → bottom-left
        const GridPos(6,5), const GridPos(6,4), const GridPos(6,3), const GridPos(6,2), const GridPos(6,1), const GridPos(6,0),
        // Up left edge
        const GridPos(5,0), const GridPos(4,0), const GridPos(3,0),
        // Cut to center and end
        const GridPos(3,1), const GridPos(3,2), const GridPos(3,3), const GridPos(3,4),
      ],
    ),

    // FIGURE-8: two loops connected at center
    PathTemplate(
      name: 'figure_8',
      gridSize: 7,
      path: [
        // Top loop — clockwise
        const GridPos(1,1), const GridPos(1,2), const GridPos(1,3),
        const GridPos(0,3), const GridPos(0,4), const GridPos(0,5),
        const GridPos(1,5), const GridPos(2,5),
        const GridPos(2,4), const GridPos(2,3), const GridPos(2,2), const GridPos(2,1),
        const GridPos(3,1),
        // Center crossing point
        const GridPos(3,2), const GridPos(3,3), const GridPos(3,4), const GridPos(3,5),
        // Bottom loop — counter-clockwise
        const GridPos(4,5), const GridPos(5,5),
        const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4),
        const GridPos(5,4), const GridPos(6,4),
        const GridPos(6,3), const GridPos(6,2),
        const GridPos(5,2), const GridPos(5,1),
      ],
    ),

    // HELIX 7: tight spiraling path from outer edge to inner
    PathTemplate(
      name: 'helix_7',
      gridSize: 7,
      path: [
        // Outer ring clockwise
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        const GridPos(1,6), const GridPos(2,6), const GridPos(3,6), const GridPos(4,6), const GridPos(5,6), const GridPos(6,6),
        const GridPos(6,5), const GridPos(6,4), const GridPos(6,3), const GridPos(6,2), const GridPos(6,1), const GridPos(6,0),
        const GridPos(5,0), const GridPos(4,0), const GridPos(3,0), const GridPos(2,0), const GridPos(1,0),
        // Inner ring
        const GridPos(1,1), const GridPos(1,2), const GridPos(1,3), const GridPos(1,4), const GridPos(1,5),
        const GridPos(2,5), const GridPos(3,5), const GridPos(4,5), const GridPos(5,5),
        const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1),
        const GridPos(4,1), const GridPos(3,1), const GridPos(2,1),
        // Core
        const GridPos(2,2), const GridPos(2,3), const GridPos(2,4),
        const GridPos(3,4), const GridPos(4,4),
        const GridPos(4,3), const GridPos(4,2),
        const GridPos(3,2), const GridPos(3,3),
      ],
    ),

    // RICOCHET 7: bounces wall to wall with momentum
    PathTemplate(
      name: 'ricochet_7',
      gridSize: 7,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        const GridPos(1,6), const GridPos(2,6),
        const GridPos(2,5), const GridPos(2,4), const GridPos(2,3), const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(4,0),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4), const GridPos(4,5), const GridPos(4,6),
        const GridPos(5,6), const GridPos(6,6),
        const GridPos(6,5), const GridPos(6,4), const GridPos(6,3), const GridPos(6,2), const GridPos(6,1), const GridPos(6,0),
      ],
    ),

    // THE LABYRINTH: complex path that uses interior cells
    PathTemplate(
      name: 'labyrinth',
      gridSize: 7,
      path: [
        const GridPos(0,0), const GridPos(1,0), const GridPos(2,0),
        const GridPos(2,1), const GridPos(2,2), const GridPos(2,3),
        const GridPos(1,3), const GridPos(0,3),
        const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        const GridPos(1,6), const GridPos(2,6), const GridPos(3,6),
        const GridPos(3,5), const GridPos(3,4), const GridPos(3,3), const GridPos(3,2), const GridPos(3,1), const GridPos(3,0),
        const GridPos(4,0), const GridPos(5,0), const GridPos(6,0),
        const GridPos(6,1), const GridPos(6,2), const GridPos(6,3), const GridPos(6,4), const GridPos(6,5), const GridPos(6,6),
        const GridPos(5,6), const GridPos(4,6),
        const GridPos(4,5), const GridPos(4,4), const GridPos(4,3),
        const GridPos(5,3), const GridPos(5,4), const GridPos(5,5),
      ],
    ),

    // DOUBLE HELIX: two interleaved paths crossing at center
    PathTemplate(
      name: 'double_helix',
      gridSize: 7,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3),
        const GridPos(1,3), const GridPos(2,3),
        const GridPos(2,2), const GridPos(2,1), const GridPos(2,0),
        const GridPos(3,0), const GridPos(4,0),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3),
        const GridPos(3,3), const GridPos(3,4), const GridPos(3,5), const GridPos(3,6),
        const GridPos(2,6), const GridPos(1,6),
        const GridPos(1,5), const GridPos(1,4), const GridPos(1,3),
        const GridPos(0,3), const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        const GridPos(1,6), const GridPos(2,6), const GridPos(3,6),
        const GridPos(4,6), const GridPos(5,6), const GridPos(6,6),
        const GridPos(6,5), const GridPos(6,4), const GridPos(6,3),
        const GridPos(5,3), const GridPos(5,2), const GridPos(5,1), const GridPos(5,0),
        const GridPos(6,0), const GridPos(6,1), const GridPos(6,2),
      ],
    ),

    // THE CIRCUIT: looks like a PCB trace
    PathTemplate(
      name: 'circuit',
      gridSize: 7,
      path: [
        const GridPos(3,0), const GridPos(2,0), const GridPos(1,0), const GridPos(0,0),
        const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        const GridPos(1,6), const GridPos(2,6),
        const GridPos(2,5), const GridPos(2,4), const GridPos(2,3), const GridPos(2,2), const GridPos(2,1),
        const GridPos(3,1), const GridPos(4,1),
        const GridPos(4,2), const GridPos(4,3), const GridPos(4,4), const GridPos(4,5), const GridPos(4,6),
        const GridPos(5,6), const GridPos(6,6),
        const GridPos(6,5), const GridPos(6,4), const GridPos(6,3), const GridPos(6,2), const GridPos(6,1), const GridPos(6,0),
        const GridPos(5,0), const GridPos(5,1), const GridPos(5,2), const GridPos(5,3),
        const GridPos(4,3), const GridPos(3,3), const GridPos(3,4), const GridPos(3,5),
      ],
    ),

    // GRAND FINALE: the hardest path — uses almost every cell
    PathTemplate(
      name: 'grand_finale',
      gridSize: 7,
      path: [
        const GridPos(0,0), const GridPos(0,1), const GridPos(0,2), const GridPos(0,3), const GridPos(0,4), const GridPos(0,5), const GridPos(0,6),
        const GridPos(1,6),
        const GridPos(1,5), const GridPos(1,4), const GridPos(1,3), const GridPos(1,2), const GridPos(1,1), const GridPos(1,0),
        const GridPos(2,0),
        const GridPos(2,1), const GridPos(2,2), const GridPos(2,3), const GridPos(2,4), const GridPos(2,5), const GridPos(2,6),
        const GridPos(3,6),
        const GridPos(3,5), const GridPos(3,4), const GridPos(3,3), const GridPos(3,2), const GridPos(3,1), const GridPos(3,0),
        const GridPos(4,0),
        const GridPos(4,1), const GridPos(4,2), const GridPos(4,3), const GridPos(4,4), const GridPos(4,5), const GridPos(4,6),
        const GridPos(5,6),
        const GridPos(5,5), const GridPos(5,4), const GridPos(5,3), const GridPos(5,2), const GridPos(5,1), const GridPos(5,0),
        const GridPos(6,0), const GridPos(6,1), const GridPos(6,2), const GridPos(6,3),
      ],
    ),
  ];
}
