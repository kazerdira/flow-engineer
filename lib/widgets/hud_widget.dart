import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';

class HudWidget extends StatelessWidget {
  final int worldIndex;
  final int levelIndex;
  final int arrowsRemaining;
  final int starsCollected;
  final int totalStars;
  final int starBalance;
  final bool canBuyArrow;
  final int gemBalance;
  final bool rewardedReady;
  final WorldColors wc;
  final VoidCallback onBack;
  final VoidCallback onBuyArrow;
  final VoidCallback onWatchAd;

  const HudWidget({
    super.key,
    required this.worldIndex,
    required this.levelIndex,
    required this.arrowsRemaining,
    required this.starsCollected,
    required this.totalStars,
    required this.starBalance,
    required this.canBuyArrow,
    required this.gemBalance,
    required this.rewardedReady,
    required this.wc,
    required this.onBack,
    required this.onBuyArrow,
    required this.onWatchAd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Back button ──────────────────────────
          _CircleBtn(
            icon: Icons.arrow_back_ios_rounded,
            iconSize: 15,
            onTap: onBack,
          ),
          const SizedBox(width: 10),

          // ── Level info ───────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'WORLD ${worldIndex + 1}',
                style: GoogleFonts.rajdhani(
                  color: wc.primary.withOpacity(0.7),
                  fontSize: 10,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Level ${levelIndex + 1}',
                style: GoogleFonts.rajdhani(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),

          const Spacer(),

          // ── Gem / ad button ──────────────────────
          GestureDetector(
            onTap: rewardedReady ? onWatchAd : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: rewardedReady
                    ? Colors.greenAccent.withOpacity(0.12)
                    : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: rewardedReady
                      ? Colors.greenAccent.withOpacity(0.4)
                      : Colors.white12,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    rewardedReady
                        ? Icons.play_circle_outline_rounded
                        : Icons.diamond_outlined,
                    color:
                        rewardedReady ? Colors.greenAccent : Colors.blue[200],
                    size: 12,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '$gemBalance 💎',
                    style: GoogleFonts.rajdhani(
                      color:
                          rewardedReady ? Colors.greenAccent : Colors.blue[200],
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 5),

          // ── Star balance / buy arrow ─────────────
          GestureDetector(
            onTap: onBuyArrow,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: canBuyArrow
                    ? const Color(0xFFFFD740).withOpacity(0.15)
                    : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: canBuyArrow
                      ? const Color(0xFFFFD740).withOpacity(0.5)
                      : Colors.white12,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      color: Color(0xFFFFD740), size: 12),
                  const SizedBox(width: 3),
                  Text(
                    canBuyArrow ? '$starBalance →+1' : '$starBalance',
                    style: GoogleFonts.rajdhani(
                      color: const Color(0xFFFFD740),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 5),

          // ── Level stars (collected) ──────────────
          if (totalStars > 0) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                totalStars.clamp(0, 3), // never more than 3
                (i) => Icon(
                  i < starsCollected
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: i < starsCollected
                      ? const Color(0xFFFFD740)
                      : Colors.white24,
                  size: 15,
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],

          // ── Arrow counter ────────────────────────
          _ArrowCounter(count: arrowsRemaining, color: wc.primary),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback onTap;
  const _CircleBtn(
      {required this.icon, required this.iconSize, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.07),
            border: Border.all(color: Colors.white12),
          ),
          child: Icon(icon, color: Colors.white54, size: iconSize),
        ),
      );
}

class _ArrowCounter extends StatelessWidget {
  final int count;
  final Color color;
  const _ArrowCounter({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    final isLow = count <= 1;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isLow ? Colors.red.withOpacity(0.15) : color.withOpacity(0.12),
        border: Border.all(
          color: isLow ? Colors.red.withOpacity(0.5) : color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_forward_rounded,
              color: isLow ? Colors.red : color, size: 12),
          const SizedBox(width: 3),
          Text(
            '$count',
            style: GoogleFonts.rajdhani(
              color: isLow ? Colors.red : color,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
