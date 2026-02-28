import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ─────────────────────────────────────────────────────────────────
//  HELP SCREEN
//  Launched from the (i) button on WorldSelectScreen.
//  One card per mechanic. Animated mini-demo per tile.
//  Swipe or tap arrow to navigate between cards.
// ─────────────────────────────────────────────────────────────────

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _cards = [
    _HelpCard(
      title: 'THE GOAL',
      subtitle: 'Guide the ball to the target',
      color: Color(0xFF00E5FF),
      type: _CardType.goal,
      description:
          'Place directional arrows on the grid to redirect the ball. '
          'It moves automatically — you control where it goes.',
    ),
    _HelpCard(
      title: 'ARROW BUDGET',
      subtitle: 'Always one short of obvious',
      color: Color(0xFF00E5FF),
      type: _CardType.budget,
      description:
          'You never have enough arrows for the straightforward route. '
          'Every arrow must do maximum work. Think before you place.',
    ),
    _HelpCard(
      title: 'WALL',
      subtitle: 'Ball hits it → game over',
      color: Color(0xFF607D8B),
      type: _CardType.wall,
      description:
          'Walls block the path completely. '
          'They force you to find a non-obvious route around them.',
    ),
    _HelpCard(
      title: 'ICE',
      subtitle: 'Ball ignores arrows, keeps sliding',
      color: Color(0xFF80D8FF),
      type: _CardType.ice,
      description:
          'On ice, the ball ignores any arrow you placed there — '
          'it keeps its current direction. Use ice as a free straight slide to save arrows.',
    ),
    _HelpCard(
      title: 'PORTAL',
      subtitle: 'Enters one, exits the other',
      color: Color(0xFFE040FB),
      type: _CardType.teleport,
      description:
          'Two paired portals on the grid. Ball enters one and instantly '
          'appears at the other. Use them as shortcuts — budget forces it.',
    ),
    _HelpCard(
      title: 'LEVER',
      subtitle: 'Hit it to open the Door',
      color: Color(0xFFFFD740),
      type: _CardType.switchGate,
      description:
          'The Door blocks a path like a wall — until the ball crosses '
          'the Lever. Route ball through Lever first, Door opens, path clears.',
    ),
    _HelpCard(
      title: 'DRAIN',
      subtitle: 'Erases your last placed arrow',
      color: Color(0xFF69F0AE),
      type: _CardType.void_,
      description:
          'When the ball crosses a Drain, your most recently placed arrow '
          'disappears. Placement order matters — think about which arrow you can afford to lose.',
    ),
    _HelpCard(
      title: 'CRACKED FLOOR',
      subtitle: 'Collapses after one pass',
      color: Color(0xFFFFAB00),
      type: _CardType.fragile,
      description:
          'Ball crosses it once — fine. The floor cracks. '
          'If ball returns to that cell a second time, it crashes. Plan your loops carefully.',
    ),
    _HelpCard(
      title: 'STAR TOKEN',
      subtitle: 'Collect to earn ⭐',
      color: Color(0xFFFFD740),
      type: _CardType.star,
      description:
          'Star tokens sit on the grid as optional detours. Routing through them '
          'earns gold stars. Placing an arrow on a star cell costs 7 💎.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050A1A),
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: CustomPaint(painter: _BgPainter()),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.07),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: const Icon(Icons.close_rounded,
                              color: Colors.white54, size: 20),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'HOW TO PLAY',
                        style: GoogleFonts.rajdhani(
                          color: Colors.white38,
                          fontSize: 12,
                          letterSpacing: 4,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 40),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 8),

                // Page indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_cards.length, (i) {
                    final active = i == _currentPage;
                    final color = _cards[i].color;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: active
                            ? color
                            : Colors.white.withOpacity(0.15),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 16),

                // Cards
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemCount: _cards.length,
                    itemBuilder: (context, i) {
                      return _CardPage(card: _cards[i]);
                    },
                  ),
                ),

                // Navigation buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Row(
                    children: [
                      // Back
                      if (_currentPage > 0)
                        GestureDetector(
                          onTap: () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white.withOpacity(0.05),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: const Icon(Icons.arrow_back_ios_rounded,
                                color: Colors.white38, size: 16),
                          ),
                        )
                      else
                        const SizedBox(width: 56),

                      const Spacer(),

                      // Next or Done
                      GestureDetector(
                        onTap: () {
                          if (_currentPage < _cards.length - 1) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: _cards[_currentPage].color.withOpacity(0.15),
                            border: Border.all(
                              color: _cards[_currentPage].color.withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentPage < _cards.length - 1
                                    ? 'NEXT'
                                    : 'PLAY',
                                style: GoogleFonts.rajdhani(
                                  color: _cards[_currentPage].color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _currentPage < _cards.length - 1
                                    ? Icons.arrow_forward_ios_rounded
                                    : Icons.play_arrow_rounded,
                                color: _cards[_currentPage].color,
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CARD PAGE
// ─────────────────────────────────────────────

class _CardPage extends StatelessWidget {
  final _HelpCard card;
  const _CardPage({required this.card});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Animated demo area
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withOpacity(0.03),
                border: Border.all(
                  color: card.color.withOpacity(0.2),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: _TileDemo(card: card),
              ),
            ),
          ).animate().fadeIn(duration: 400.ms).scale(
              begin: const Offset(0.95, 0.95),
              curve: Curves.easeOut),

          const SizedBox(height: 24),

          // Text content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tag
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: card.color.withOpacity(0.12),
                  border: Border.all(color: card.color.withOpacity(0.3)),
                ),
                child: Text(
                  'MECHANIC',
                  style: GoogleFonts.rajdhani(
                    color: card.color,
                    fontSize: 9,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                card.title,
                style: GoogleFonts.rajdhani(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                card.subtitle,
                style: GoogleFonts.rajdhani(
                  color: card.color,
                  fontSize: 14,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                card.description,
                style: GoogleFonts.rajdhani(
                  color: Colors.white60,
                  fontSize: 14,
                  height: 1.6,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          )
              .animate()
              .fadeIn(duration: 400.ms, delay: 150.ms)
              .slideY(begin: 0.1),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TILE DEMO — animated mini simulation per card
// ─────────────────────────────────────────────

enum _CardType { goal, budget, wall, ice, teleport, switchGate, void_, fragile, star }

class _TileDemo extends StatefulWidget {
  final _HelpCard card;
  const _TileDemo({required this.card});

  @override
  State<_TileDemo> createState() => _TileDemoState();
}

class _TileDemoState extends State<_TileDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.linear);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return CustomPaint(
          painter: _DemoPainter(
            type: widget.card.type,
            color: widget.card.color,
            progress: _anim.value,
          ),
        );
      },
    );
  }
}

class _DemoPainter extends CustomPainter {
  final _CardType type;
  final Color color;
  final double progress; // 0→1 looping

  _DemoPainter({required this.type, required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case _CardType.goal:
        _paintGoal(canvas, size);
        break;
      case _CardType.budget:
        _paintBudget(canvas, size);
        break;
      case _CardType.wall:
        _paintWall(canvas, size);
        break;
      case _CardType.ice:
        _paintIce(canvas, size);
        break;
      case _CardType.teleport:
        _paintTeleport(canvas, size);
        break;
      case _CardType.switchGate:
        _paintSwitchGate(canvas, size);
        break;
      case _CardType.void_:
        _paintVoid(canvas, size);
        break;
      case _CardType.fragile:
        _paintFragile(canvas, size);
        break;
      case _CardType.star:
        _paintStar(canvas, size);
        break;
    }
  }

  // ── GOAL: ball moves right, hits target, pulses ──
  void _paintGoal(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    // Target at (1, 4)
    final targetCenter = Offset(4.5 * cellSize, 1.5 * cellSize);
    _drawTarget(canvas, targetCenter, cellSize * 0.35, color);

    // Arrow at (1,2) pointing right
    _drawArrow(canvas, Offset(2.5 * cellSize, 1.5 * cellSize),
        cellSize * 0.3, color, 0);

    // Ball moves right from col 0→4
    final ballT = (progress * 1.2).clamp(0.0, 1.0);
    final ballX = cellSize * 0.5 + ballT * cellSize * 4;
    final ballY = 1.5 * cellSize;
    _drawBall(canvas, Offset(ballX, ballY), cellSize * 0.22, color);

    // Win pulse when ball reaches target
    if (progress > 0.85) {
      final pulse = (progress - 0.85) / 0.15;
      _drawPulse(canvas, targetCenter, cellSize * 0.5 * pulse, color);
    }
  }

  // ── BUDGET: show 3 arrows needed, only 2 available ──
  void _paintBudget(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    // Show 2 placed arrows (green) and 1 ghost (red = impossible)
    _drawArrow(canvas, Offset(1.5 * cellSize, 0.5 * cellSize),
        cellSize * 0.3, color, pi / 2); // down
    _drawArrow(canvas, Offset(3.5 * cellSize, 1.5 * cellSize),
        cellSize * 0.3, color, -pi / 2); // up

    // Ghost arrow — can't place (budget exhausted)
    final ghostOpacity = 0.3 + 0.2 * sin(progress * 2 * pi);
    _drawArrow(canvas, Offset(2.5 * cellSize, 2.5 * cellSize),
        cellSize * 0.3, Colors.red.withOpacity(ghostOpacity), 0);

    // Budget counter
    final textPainter = TextPainter(
      text: TextSpan(
        text: '2 / 3 arrows',
        style: TextStyle(
          color: color.withOpacity(0.7),
          fontSize: 12,
          fontFamily: 'Rajdhani',
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
        canvas, Offset(size.width / 2 - textPainter.width / 2, size.height - 24));
  }

  // ── WALL: ball moves right, hits wall, flashes red ──
  void _paintWall(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    // Wall at col 3
    for (int r = 0; r < 3; r++) {
      final wallRect = Rect.fromLTWH(
          3 * cellSize + 2, r * cellSize + 2, cellSize - 4, cellSize - 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(wallRect, const Radius.circular(4)),
        Paint()..color = const Color(0xFF1A2030),
      );
      // Brick lines
      final brickPaint = Paint()
        ..color = Colors.white.withOpacity(0.08)
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(3 * cellSize + 2, r * cellSize + cellSize * 0.33),
        Offset(4 * cellSize - 2, r * cellSize + cellSize * 0.33),
        brickPaint,
      );
      canvas.drawLine(
        Offset(3 * cellSize + 2, r * cellSize + cellSize * 0.66),
        Offset(4 * cellSize - 2, r * cellSize + cellSize * 0.66),
        brickPaint,
      );
    }

    // Ball moves right, stops at wall
    final crash = progress > 0.6;
    final ballT = crash ? 0.6 : progress;
    final ballX = cellSize * 0.5 + (ballT / 0.6) * cellSize * 2.5;
    final ballY = 1.5 * cellSize;

    if (crash) {
      // Flash red
      final flashOpacity = sin((progress - 0.6) / 0.4 * pi).clamp(0.0, 1.0);
      _drawBall(canvas, Offset(ballX, ballY), cellSize * 0.22,
          Color.lerp(color, Colors.red, flashOpacity)!);
    } else {
      _drawBall(canvas, Offset(ballX, ballY), cellSize * 0.22, color);
    }
  }

  // ── ICE: ball ignores arrow, slides through ──
  void _paintIce(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    // Ice cells in row 1
    for (int c = 1; c <= 3; c++) {
      final iceRect = Rect.fromLTWH(
          c * cellSize + 2, 1 * cellSize + 2, cellSize - 4, cellSize - 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(iceRect, const Radius.circular(4)),
        Paint()..color = color.withOpacity(0.1),
      );
    }

    // Arrow pointing DOWN on ice cell (col 2) — will be ignored
    final arrowOpacity = progress < 0.4 ? 1.0 : (1.0 - (progress - 0.4) / 0.2).clamp(0.0, 1.0);
    _drawArrow(canvas, Offset(2.5 * cellSize, 1.5 * cellSize),
        cellSize * 0.3, Colors.red.withOpacity(arrowOpacity * 0.7), pi / 2);

    // ICE label
    _drawLabel(canvas, Offset(2.5 * cellSize, 1.5 * cellSize - cellSize * 0.4),
        'ICE', color.withOpacity(0.5), 9);

    // Ball moves RIGHT through ice, ignoring down arrow
    final ballT = progress;
    final ballX = cellSize * 0.5 + ballT * cellSize * 4;
    final ballY = 1.5 * cellSize;
    _drawBall(canvas, Offset(ballX, ballY), cellSize * 0.22, color);

    // "IGNORED" text when ball on ice
    if (progress > 0.3 && progress < 0.7) {
      _drawLabel(canvas,
          Offset(2.5 * cellSize, 1.5 * cellSize + cellSize * 0.55),
          'IGNORED', Colors.red.withOpacity(0.7), 9);
    }
  }

  // ── TELEPORT: ball enters portal A, exits portal B ──
  void _paintTeleport(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    final portalA = Offset(1.5 * cellSize, 1.5 * cellSize);
    final portalB = Offset(3.5 * cellSize, 1.5 * cellSize);

    // Draw portals
    _drawPortal(canvas, portalA, cellSize * 0.35, color);
    _drawPortal(canvas, portalB, cellSize * 0.35, color);

    // Label
    _drawLabel(canvas, portalA - Offset(0, cellSize * 0.45), 'A', color, 11);
    _drawLabel(canvas, portalB - Offset(0, cellSize * 0.45), 'B', color, 11);

    // Ball: 0→0.45 moves to portal A, 0.45→0.55 teleports, 0.55→1 exits B
    if (progress < 0.45) {
      final t = progress / 0.45;
      final ballX = cellSize * 0.5 + t * cellSize;
      _drawBall(canvas, Offset(ballX, 1.5 * cellSize), cellSize * 0.22, color);
    } else if (progress < 0.55) {
      // Teleporting — flash effect on both portals
      final flash = sin((progress - 0.45) / 0.1 * pi);
      final flashPaint = Paint()
        ..color = color.withOpacity(flash * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(portalA, cellSize * 0.4, flashPaint);
      canvas.drawCircle(portalB, cellSize * 0.4, flashPaint);
    } else {
      final t = (progress - 0.55) / 0.45;
      final ballX = portalB.dx + t * cellSize;
      _drawBall(canvas, Offset(ballX, 1.5 * cellSize), cellSize * 0.22, color);
    }
  }

  // ── SWITCH + GATE: gate blocks, lever opens it ──
  void _paintSwitchGate(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    final isOpen = progress > 0.5;

    // Gate at col 3, row 1 — red when closed, green when open
    final gateColor = isOpen ? Colors.green : Colors.red;
    final gateRect = Rect.fromLTWH(
        3 * cellSize + 3, 1 * cellSize + 3, cellSize - 6, cellSize - 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(gateRect, const Radius.circular(4)),
      Paint()..color = gateColor.withOpacity(0.3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(gateRect, const Radius.circular(4)),
      Paint()
        ..color = gateColor.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _drawLabel(canvas, Offset(3.5 * cellSize, 1.5 * cellSize),
        isOpen ? '✓' : '✗', gateColor, 14);

    // Lever at col 1, row 1
    final leverRect = Rect.fromLTWH(
        1 * cellSize + 3, 1 * cellSize + 3, cellSize - 6, cellSize - 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(leverRect, const Radius.circular(4)),
      Paint()..color = color.withOpacity(0.2),
    );
    _drawLabel(canvas, Offset(1.5 * cellSize, 1.5 * cellSize), '⚡', color, 14);

    // Ball moves right, hits lever at 0.4, gate opens at 0.5
    final ballT = progress.clamp(0.0, 0.95);
    double ballX;
    if (ballT < 0.4) {
      ballX = cellSize * 0.5 + (ballT / 0.4) * cellSize;
    } else if (ballT < 0.5) {
      ballX = cellSize * 1.5; // on lever
    } else {
      ballX = cellSize * 1.5 + ((ballT - 0.5) / 0.45) * cellSize * 2.5;
    }
    _drawBall(canvas, Offset(ballX, 1.5 * cellSize), cellSize * 0.22, color);

    _drawLabel(canvas, Offset(3.5 * cellSize, 1.5 * cellSize + cellSize * 0.5),
        isOpen ? 'OPEN' : 'DOOR', gateColor.withOpacity(0.7), 8);
  }

  // ── VOID: ball crosses drain, arrow disappears ──
  void _paintVoid(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    // Drain at col 2
    final drainCenter = Offset(2.5 * cellSize, 1.5 * cellSize);
    final drainPaint = Paint()
      ..shader = RadialGradient(
        colors: [color.withOpacity(0.3), Colors.transparent],
      ).createShader(Rect.fromCircle(center: drainCenter, radius: cellSize * 0.4));
    canvas.drawCircle(drainCenter, cellSize * 0.4, drainPaint);
    _drawLabel(canvas, drainCenter, '⊗', color, 16);

    // Arrow placed at col 4 — disappears after ball crosses drain
    final arrowVisible = progress < 0.6 || progress > 0.9;
    if (arrowVisible) {
      final opacity = progress > 0.9 ? 1.0 : (1.0 - (progress - 0.5) / 0.15).clamp(0.0, 1.0);
      _drawArrow(canvas, Offset(4.5 * cellSize, 0.5 * cellSize),
          cellSize * 0.3, color.withOpacity(opacity), pi / 2);
    }

    // Ball moves right
    final ballX = cellSize * 0.5 + progress * cellSize * 4;
    _drawBall(canvas, Offset(ballX, 1.5 * cellSize), cellSize * 0.22, color);

    // ERASED text
    if (progress > 0.58 && progress < 0.78) {
      _drawLabel(canvas, Offset(4.5 * cellSize, 0.5 * cellSize),
          'ERASED', Colors.red.withOpacity(0.8), 8);
    }
  }

  // ── FRAGILE: ball crosses, floor cracks, second pass = wall ──
  void _paintFragile(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    final cracked = progress > 0.45;
    final fragileCenter = Offset(2.5 * cellSize, 1.5 * cellSize);

    // Fragile cell
    final fragileRect = Rect.fromLTWH(
        2 * cellSize + 2, 1 * cellSize + 2, cellSize - 4, cellSize - 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(fragileRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFF2A2200).withOpacity(0.8),
    );

    // Crack lines — appear after first pass
    if (cracked) {
      final crackOpacity = ((progress - 0.45) / 0.1).clamp(0.0, 1.0);
      final crackPaint = Paint()
        ..color = Colors.orange.withOpacity(crackOpacity * 0.9)
        ..strokeWidth = progress > 0.8 ? 2.5 : 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(fragileCenter.dx - cellSize * 0.1, fragileCenter.dy - cellSize * 0.35),
        Offset(fragileCenter.dx + cellSize * 0.1, fragileCenter.dy + cellSize * 0.35),
        crackPaint,
      );
      canvas.drawLine(
        Offset(fragileCenter.dx + cellSize * 0.1, fragileCenter.dy),
        Offset(fragileCenter.dx - cellSize * 0.25, fragileCenter.dy + cellSize * 0.35),
        crackPaint,
      );
    }

    // Ball: pass 1 (progress 0→0.45), loop back (0.45→0.7), pass 2 (0.7→0.85), crash
    double ballX, ballY;
    ballY = 1.5 * cellSize;
    if (progress < 0.45) {
      ballX = cellSize * 0.5 + (progress / 0.45) * cellSize * 4;
    } else if (progress < 0.7) {
      // Loop around — above
      ballX = 4.5 * cellSize - ((progress - 0.45) / 0.25) * cellSize * 4;
      ballY = 0.5 * cellSize;
    } else if (progress < 0.85) {
      ballX = cellSize * 0.5 + ((progress - 0.7) / 0.15) * cellSize * 2;
      ballY = 1.5 * cellSize;
    } else {
      // Crash — flash red
      ballX = 2.5 * cellSize;
      final flash = sin((progress - 0.85) / 0.15 * pi);
      _drawBall(canvas, Offset(ballX, ballY), cellSize * 0.22,
          Color.lerp(color, Colors.red, flash)!);
      _drawLabel(canvas,
          Offset(2.5 * cellSize, 1.5 * cellSize + cellSize * 0.55),
          'WALL!', Colors.red.withOpacity(0.9), 9);
      return;
    }
    _drawBall(canvas, Offset(ballX, ballY), cellSize * 0.22, color);
  }

  // ── STAR: ball collects star token ──
  void _paintStar(Canvas canvas, Size size) {
    final cellSize = size.width / 5;
    _drawGrid(canvas, size, cellSize, 5, 3);

    final starCenter = Offset(2.5 * cellSize, 1.5 * cellSize);
    final collected = progress > 0.5;

    if (!collected) {
      // Draw star token
      _drawStarShape(canvas, starCenter, cellSize * 0.3,
          Paint()..color = const Color(0xFFFFD740));
      // Glow
      final glowPaint = Paint()
        ..color = const Color(0xFFFFD740).withOpacity(0.2 + 0.1 * sin(progress * 2 * pi))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(starCenter, cellSize * 0.35, glowPaint);
    }

    // Ball moves right
    final ballX = cellSize * 0.5 + progress * cellSize * 4;
    _drawBall(canvas, Offset(ballX, 1.5 * cellSize), cellSize * 0.22, color);

    // +1⭐ popup when collected
    if (collected && progress < 0.8) {
      final popT = (progress - 0.5) / 0.3;
      final popY = starCenter.dy - popT * cellSize * 0.8;
      final popOpacity = (1.0 - popT).clamp(0.0, 1.0);
      _drawLabel(canvas, Offset(starCenter.dx, popY),
          '+1 ⭐', const Color(0xFFFFD740).withOpacity(popOpacity), 13);
    }
  }

  // ─────────────────────────────────────────────
  //  DRAWING HELPERS
  // ─────────────────────────────────────────────

  void _drawGrid(Canvas canvas, Size size, double cellSize, int cols, int rows) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.5;
    for (int c = 0; c <= cols; c++) {
      canvas.drawLine(Offset(c * cellSize, 0), Offset(c * cellSize, rows * cellSize), paint);
    }
    for (int r = 0; r <= rows; r++) {
      canvas.drawLine(Offset(0, r * cellSize), Offset(cols * cellSize, r * cellSize), paint);
    }
  }

  void _drawBall(Canvas canvas, Offset center, double radius, Color c) {
    final glow = Paint()
      ..color = c.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 1.8, glow);
    canvas.drawCircle(center, radius,
        Paint()..color = c);
  }

  void _drawTarget(Canvas canvas, Offset center, double radius, Color c) {
    canvas.drawCircle(center, radius,
        Paint()..color = c.withOpacity(0.15));
    canvas.drawCircle(center, radius,
        Paint()..color = c.withOpacity(0.6)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(center, radius * 0.4,
        Paint()..color = c.withOpacity(0.8));
  }

  void _drawArrow(Canvas canvas, Offset center, double size, Color c, double rotation) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final path = Path()
      ..moveTo(size, 0)
      ..lineTo(-size * 0.5, -size * 0.7)
      ..lineTo(-size * 0.2, 0)
      ..lineTo(-size * 0.5, size * 0.7)
      ..close();
    canvas.drawPath(path, Paint()..color = c);
    canvas.restore();
  }

  void _drawPortal(Canvas canvas, Offset center, double radius, Color c) {
    final pulse = 0.85 + 0.15 * sin(progress * 2 * pi);
    final paint = Paint()
      ..color = c.withOpacity(0.3 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius * 1.3, paint);
    canvas.drawCircle(center, radius,
        Paint()..color = c.withOpacity(0.8)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(center, radius * 0.5,
        Paint()..color = c.withOpacity(0.4));
  }

  void _drawStarShape(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 4 * pi / 5) - pi / 2;
      final innerAngle = outerAngle + 2 * pi / 10;
      final ox = center.dx + size * cos(outerAngle);
      final oy = center.dy + size * sin(outerAngle);
      final ix = center.dx + size * 0.4 * cos(innerAngle);
      final iy = center.dy + size * 0.4 * sin(innerAngle);
      if (i == 0) path.moveTo(ox, oy);
      else path.lineTo(ox, oy);
      path.lineTo(ix, iy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawPulse(Canvas canvas, Offset center, double radius, Color c) {
    canvas.drawCircle(center, radius,
        Paint()..color = c.withOpacity(0.3)..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  void _drawLabel(Canvas canvas, Offset center, String text, Color c, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: c,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DemoPainter old) =>
      old.progress != progress || old.type != type;
}

// ─────────────────────────────────────────────
//  DATA
// ─────────────────────────────────────────────

class _HelpCard {
  final String title;
  final String subtitle;
  final Color color;
  final _CardType type;
  final String description;

  const _HelpCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.type,
    required this.description,
  });
}

class _BgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.5),
        radius: 1.2,
        colors: [
          const Color(0xFF00E5FF).withOpacity(0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
