import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../utils/progress_manager.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  final int worldIndex;
  const LevelSelectScreen({super.key, required this.worldIndex});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final wc = worldColorsFor(widget.worldIndex);
    final world = kWorlds[widget.worldIndex];
    final progress = ProgressManager.instance;
    const levelCount = ProgressManager.levelsPerWorld;

    return Scaffold(
      backgroundColor: wc.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _BgPainter(color: wc.primary)),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
                          child: const Icon(Icons.arrow_back_ios_rounded,
                              color: Colors.white54, size: 18),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WORLD ${widget.worldIndex + 1}',
                            style: GoogleFonts.rajdhani(
                              color: wc.primary.withOpacity(0.7),
                              fontSize: 11, letterSpacing: 3,
                            )),
                          Text(world.name.toUpperCase(),
                            style: GoogleFonts.rajdhani(
                              color: Colors.white, fontSize: 24,
                              fontWeight: FontWeight.w800, letterSpacing: 3,
                            )),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: levelCount,
                    itemBuilder: (context, i) {
                      final globalId = widget.worldIndex * levelCount + i;
                      final isUnlocked = progress.isLevelUnlocked(widget.worldIndex, i);
                      final stars = progress.starsForLevel(globalId);
                      final totalStars = progress.totalStarsForLevel(globalId);

                      return _LevelBtn(
                        levelNumber: i + 1,
                        isUnlocked: isUnlocked,
                        stars: stars,
                        totalStars: totalStars,
                        wc: wc,
                        onTap: isUnlocked
                            ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => GameScreen(
                                      worldIndex: widget.worldIndex,
                                      levelIndex: i,
                                    ),
                                  ),
                                )
                            : null,
                      )
                          .animate(delay: Duration(milliseconds: 30 * i))
                          .fadeIn(duration: 300.ms)
                          .scale(begin: const Offset(0.8, 0.8));
                    },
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
//  LEVEL BUTTON
//  - Locked: padlock icon
//  - Unlocked, not played: just number
//  - Played: number + ⭐ earned/total (e.g. ⭐2/3)
//  - Maxed (all stars): number + ⭐ only, gold border, no fraction
// ─────────────────────────────────────────────

class _LevelBtn extends StatelessWidget {
  final int levelNumber;
  final bool isUnlocked;
  final int stars;       // stars earned so far (0 = not played)
  final int totalStars;  // max stars possible on this level
  final WorldColors wc;
  final VoidCallback? onTap;

  const _LevelBtn({
    required this.levelNumber,
    required this.isUnlocked,
    required this.stars,
    required this.totalStars,
    required this.wc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final played   = stars > 0;
    final maxed    = totalStars > 0 && stars >= totalStars;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: maxed
              ? wc.primary.withOpacity(0.18)
              : played
                  ? wc.primary.withOpacity(0.08)
                  : isUnlocked
                      ? Colors.white.withOpacity(0.05)
                      : Colors.transparent,
          border: Border.all(
            color: maxed
                ? wc.primary.withOpacity(0.7)
                : played
                    ? wc.primary.withOpacity(0.35)
                    : isUnlocked
                        ? Colors.white24
                        : Colors.white12,
            width: maxed ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isUnlocked)
              const Icon(Icons.lock_outline, color: Colors.white24, size: 18)
            else ...[
              Text(
                '$levelNumber',
                style: GoogleFonts.rajdhani(
                  color: played ? wc.primary : Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (played) ...[
                const SizedBox(height: 2),
                // Show ⭐ earned/total — or just ⭐⭐⭐ if maxed
                maxed
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(totalStars, (_) =>
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFFD740), size: 8)),
                      )
                    : Text(
                        '⭐$stars/$totalStars',
                        style: GoogleFonts.rajdhani(
                          color: const Color(0xFFFFD740),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final Color color;
  _BgPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.5, -0.5),
        radius: 1,
        colors: [color.withOpacity(0.06), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
