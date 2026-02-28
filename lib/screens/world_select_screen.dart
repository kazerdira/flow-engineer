import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../utils/progress_manager.dart';
import 'level_select_screen.dart';
import 'help_screen.dart';

class WorldSelectScreen extends StatefulWidget {
  const WorldSelectScreen({super.key});

  @override
  State<WorldSelectScreen> createState() => _WorldSelectScreenState();
}

class _WorldSelectScreenState extends State<WorldSelectScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    setState(() {}); // refresh when navigating back
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressManager.instance;

    return Scaffold(
      backgroundColor: const Color(0xFF050A1A),
      body: Stack(
        children: [
          // Subtle background glow
          Positioned.fill(
            child: CustomPaint(
              painter: _StarfieldPainter(),
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FLOW',
                            style: GoogleFonts.rajdhani(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 8,
                              height: 1,
                            ),
                          ),
                          Text(
                            'ENGINEER',
                            style: GoogleFonts.rajdhani(
                              color: const Color(0xFF00E5FF),
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 12,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2),
                    ),
                    // Help button
                    Positioned(
                      top: 32,
                      right: 24,
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HelpScreen()),
                        ),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF00E5FF).withOpacity(0.08),
                            border: Border.all(
                              color: const Color(0xFF00E5FF).withOpacity(0.3),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'i',
                              style: GoogleFonts.rajdhani(
                                color: const Color(0xFF00E5FF),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 600.ms, delay: 300.ms),
                    ),
                    const SizedBox(height: 48),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'SELECT WORLD',
                        style: GoogleFonts.rajdhani(
                          color: Colors.white38,
                          fontSize: 12,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: kWorlds.length,
                        itemBuilder: (context, i) {
                          final world = kWorlds[i];
                          final wc = kWorldColors[i];
                          final isUnlocked = progress.isLevelUnlocked(i, 0);
                          final completedLevels = _countCompleted(i);

                          return _WorldCard(
                            index: i,
                            world: world,
                            wc: wc,
                            isUnlocked: isUnlocked,
                            completedLevels: completedLevels,
                            totalLevels: ProgressManager.levelsPerWorld,
                          )
                              .animate(delay: Duration(milliseconds: 100 * i))
                              .fadeIn(duration: 400.ms)
                              .slideX(begin: 0.2);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _countCompleted(int worldIndex) {
    int count = 0;
    for (int l = 0; l < ProgressManager.levelsPerWorld; l++) {
      if (ProgressManager.instance.starsForLevel(
            worldIndex * ProgressManager.levelsPerWorld + l,
          ) >
          0) count++;
    }
    return count;
  }
}

class _WorldCard extends StatelessWidget {
  final int index;
  final WorldConfig world;
  final WorldColors wc;
  final bool isUnlocked;
  final int completedLevels;
  final int totalLevels;

  const _WorldCard({
    required this.index,
    required this.world,
    required this.wc,
    required this.isUnlocked,
    required this.completedLevels,
    required this.totalLevels,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isUnlocked
          ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LevelSelectScreen(worldIndex: index),
                ),
              )
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isUnlocked
              ? wc.primary.withOpacity(0.07)
              : Colors.white.withOpacity(0.03),
          border: Border.all(
            color: isUnlocked ? wc.primary.withOpacity(0.3) : Colors.white12,
          ),
        ),
        child: Row(
          children: [
            // World number circle
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isUnlocked
                    ? wc.primary.withOpacity(0.15)
                    : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color:
                      isUnlocked ? wc.primary.withOpacity(0.5) : Colors.white12,
                ),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: GoogleFonts.rajdhani(
                    color: isUnlocked ? wc.primary : Colors.white24,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    world.name.toUpperCase(),
                    style: GoogleFonts.rajdhani(
                      color: isUnlocked ? Colors.white : Colors.white38,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    world.newMechanic,
                    style: GoogleFonts.rajdhani(
                      color: isUnlocked ? Colors.white54 : Colors.white24,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isUnlocked) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: completedLevels / totalLevels,
                        backgroundColor: wc.primary.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation(wc.primary),
                        minHeight: 3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completedLevels / $totalLevels levels',
                      style: GoogleFonts.rajdhani(
                        color: wc.primary.withOpacity(0.6),
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Lock / arrow
            Icon(
              isUnlocked
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.lock_outline_rounded,
              color: isUnlocked ? wc.primary.withOpacity(0.7) : Colors.white24,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.03);
    final rng = UniqueKey().hashCode;
    for (int i = 0; i < 80; i++) {
      final x = ((rng * (i + 1) * 7919) % size.width.toInt()).toDouble();
      final y = ((rng * (i + 1) * 6271) % size.height.toInt()).toDouble();
      canvas.drawCircle(Offset(x, y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
