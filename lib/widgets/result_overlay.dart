import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../utils/economy.dart';

// ─────────────────────────────────────────────
//  RESULT OVERLAY
//  Win: shows stars collected, how they're earned, stars added to balance.
//  Lose: shows retry + buy-arrow-with-stars option.
// ─────────────────────────────────────────────

class ResultOverlay extends StatelessWidget {
  final bool won;
  final int starsCollected;  // tokens grabbed this run
  final int totalStars;      // total tokens on the grid
  final int newStarsAdded;   // net new stars added to balance (0 if already got better)
  final int starBalance;     // current total balance after this win
  final WorldColors wc;
  final bool rewardedReady;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final VoidCallback onWatchAd;
  final VoidCallback onBuyArrow;
  final bool canBuyArrow;

  const ResultOverlay({
    super.key,
    required this.won,
    required this.starsCollected,
    required this.totalStars,
    required this.newStarsAdded,
    required this.starBalance,
    required this.wc,
    required this.rewardedReady,
    required this.onNext,
    required this.onRetry,
    required this.onWatchAd,
    required this.onBuyArrow,
    required this.canBuyArrow,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.80),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: const Color(0xFF0A1525),
              border: Border.all(
                color: won
                    ? wc.primary.withOpacity(0.5)
                    : Colors.red.withOpacity(0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (won ? wc.primary : Colors.red).withOpacity(0.18),
                  blurRadius: 40, spreadRadius: 4,
                ),
              ],
            ),
            child: won ? _WinContent(
              starsCollected: starsCollected,
              totalStars: totalStars,
              newStarsAdded: newStarsAdded,
              starBalance: starBalance,
              wc: wc,
              onNext: onNext,
            ) : _LoseContent(
              wc: wc,
              rewardedReady: rewardedReady,
              starBalance: starBalance,
              canBuyArrow: canBuyArrow,
              onRetry: onRetry,
              onWatchAd: onWatchAd,
              onBuyArrow: onBuyArrow,
            ),
          ).animate().slideY(begin: 0.25).fadeIn(duration: 380.ms),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WIN CONTENT
// ─────────────────────────────────────────────

class _WinContent extends StatelessWidget {
  final int starsCollected;
  final int totalStars;
  final int newStarsAdded;
  final int starBalance;
  final WorldColors wc;
  final VoidCallback onNext;

  const _WinContent({
    required this.starsCollected,
    required this.totalStars,
    required this.newStarsAdded,
    required this.starBalance,
    required this.wc,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Text('SOLVED!',
          style: GoogleFonts.rajdhani(
            color: wc.primary,
            fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 4,
          ),
        ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8)),

        const SizedBox(height: 20),

        // Star tokens — shows each slot, filled or empty, with label
        _StarTokenRow(
          collected: starsCollected,
          total: totalStars > 0 ? totalStars : 3,
          wc: wc,
        ),

        const SizedBox(height: 8),

        // Explanation of how stars work
        _StarExplanation(
          starsCollected: starsCollected,
          totalStars: totalStars,
        ),

        const SizedBox(height: 20),

        // Stars earned this run added to balance
        if (newStarsAdded > 0)
          _EarnedBadge(
            newStars: newStarsAdded,
            balance: starBalance,
          ).animate(delay: 600.ms).fadeIn().slideY(begin: 0.3),

        const SizedBox(height: 24),

        // Star economy hint
        if (starBalance >= Economy.gemStarCellCost)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'You have $starBalance ⭐  — tap the star counter in-game to buy +1 arrow (costs ${Economy.gemStarCellCost} ⭐)',
              textAlign: TextAlign.center,
              style: GoogleFonts.rajdhani(
                color: Colors.white38,
                fontSize: 12, letterSpacing: 0.5,
              ),
            ),
          ),

        // Next level
        _GlowButton(
          label: 'NEXT LEVEL',
          color: wc.primary,
          icon: Icons.arrow_forward_rounded,
          onTap: onNext,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  LOSE CONTENT
// ─────────────────────────────────────────────

class _LoseContent extends StatelessWidget {
  final WorldColors wc;
  final bool rewardedReady;
  final int starBalance;
  final bool canBuyArrow;
  final VoidCallback onRetry;
  final VoidCallback onWatchAd;
  final VoidCallback onBuyArrow;

  const _LoseContent({
    required this.wc,
    required this.rewardedReady,
    required this.starBalance,
    required this.canBuyArrow,
    required this.onRetry,
    required this.onWatchAd,
    required this.onBuyArrow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('TRY AGAIN',
          style: GoogleFonts.rajdhani(
            color: Colors.red,
            fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 4,
          ),
        ).animate().fadeIn(duration: 300.ms),

        const SizedBox(height: 8),

        Text('The ball didn\'t make it.',
          style: GoogleFonts.rajdhani(
            color: Colors.white38, fontSize: 14, letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 28),

        // Retry
        _GlowButton(
          label: 'RETRY',
          color: Colors.white,
          icon: Icons.refresh_rounded,
          onTap: onRetry,
        ),

        const SizedBox(height: 12),

        // Buy arrow with stars
        if (canBuyArrow) ...[
          _GlowButton(
            label: 'BUY +1 ARROW',
            color: const Color(0xFFFFD740),
            icon: Icons.star_rounded,
            onTap: onBuyArrow,
            subtitle: 'Costs ${Economy.gemStarCellCost} ⭐   You have $starBalance ⭐',
          ),
          const SizedBox(height: 12),
        ] else if (starBalance > 0) ...[
          // Show balance but can't buy (not enough or maxed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Need ${Economy.gemStarCellCost} ⭐ to buy an arrow · You have $starBalance ⭐\nCollect star tokens in levels to earn more.',
              textAlign: TextAlign.center,
              style: GoogleFonts.rajdhani(
                color: Colors.white30, fontSize: 12, letterSpacing: 0.5,
              ),
            ),
          ),
        ] else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Collect ⭐ tokens on the grid to earn stars.\nSpend stars to buy extra arrows.',
              textAlign: TextAlign.center,
              style: GoogleFonts.rajdhani(
                color: Colors.white30, fontSize: 12, letterSpacing: 0.5,
              ),
            ),
          ),
        ],

        // Watch ad for stars
        if (rewardedReady)
          _GlowButton(
            label: 'WATCH AD',
            color: Colors.greenAccent,
            icon: Icons.play_circle_outline_rounded,
            onTap: onWatchAd,
            subtitle: 'Earn +6 ⭐ free',
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  STAR TOKEN ROW
//  Shows each star slot — filled (gold) or empty (outline)
//  with a label explaining what each one requires
// ─────────────────────────────────────────────

class _StarTokenRow extends StatelessWidget {
  final int collected;
  final int total;
  final WorldColors wc;

  const _StarTokenRow({
    required this.collected,
    required this.total,
    required this.wc,
  });

  static const _labels = ['Easy route', 'Side detour', 'Expert path'];

  @override
  Widget build(BuildContext context) {
    final count = total.clamp(1, 3);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (i) {
            final earned = i < collected;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  Icon(
                    earned ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: earned ? const Color(0xFFFFD740) : Colors.white24,
                    size: 44,
                  ).animate(delay: Duration(milliseconds: 150 + i * 200))
                      .scale(
                        begin: const Offset(0.3, 0.3),
                        curve: Curves.elasticOut,
                        duration: 600.ms,
                      )
                      .fadeIn(),
                  const SizedBox(height: 4),
                  Text(
                    count > 1 && i < _labels.length ? _labels[i] : '',
                    style: GoogleFonts.rajdhani(
                      color: earned
                          ? const Color(0xFFFFD740).withOpacity(0.8)
                          : Colors.white24,
                      fontSize: 10, letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  STAR EXPLANATION
//  Plain text telling player exactly what they got and what's possible
// ─────────────────────────────────────────────

class _StarExplanation extends StatelessWidget {
  final int starsCollected;
  final int totalStars;

  const _StarExplanation({
    required this.starsCollected,
    required this.totalStars,
  });

  @override
  Widget build(BuildContext context) {
    String msg;
    if (totalStars == 0) {
      msg = 'Complete! No star tokens on this level.';
    } else if (starsCollected == 0) {
      msg = 'You reached the target — but missed all $totalStars star tokens.\nRoute your ball through the ⭐ to collect them.';
    } else if (starsCollected < totalStars) {
      final missed = totalStars - starsCollected;
      msg = '$starsCollected of $totalStars stars collected.\n$missed more to grab — replay to find the clever route.';
    } else {
      msg = 'Perfect — all $totalStars stars collected!';
    }

    return Text(
      msg,
      textAlign: TextAlign.center,
      style: GoogleFonts.rajdhani(
        color: Colors.white54,
        fontSize: 13, letterSpacing: 0.3, height: 1.5,
      ),
    ).animate(delay: 500.ms).fadeIn();
  }
}

// ─────────────────────────────────────────────
//  EARNED BADGE
//  Shows "+2 ⭐ added  →  Balance: 8 ⭐"
// ─────────────────────────────────────────────

class _EarnedBadge extends StatelessWidget {
  final int newStars;
  final int balance;

  const _EarnedBadge({required this.newStars, required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFFFFD740).withOpacity(0.12),
        border: Border.all(color: const Color(0xFFFFD740).withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '+$newStars ⭐  added',
            style: GoogleFonts.rajdhani(
              color: const Color(0xFFFFD740),
              fontSize: 16, fontWeight: FontWeight.w700,
            ),
          ),
          Container(
            width: 1, height: 18,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: const Color(0xFFFFD740).withOpacity(0.3),
          ),
          Text(
            'Balance: $balance ⭐',
            style: GoogleFonts.rajdhani(
              color: const Color(0xFFFFD740).withOpacity(0.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHARED BUTTON
// ─────────────────────────────────────────────

class _GlowButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;

  const _GlowButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withOpacity(0.12),
          border: Border.all(color: color.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.18), blurRadius: 16, spreadRadius: 1),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 10),
                Text(label,
                  style: GoogleFonts.rajdhani(
                    color: color, fontSize: 17,
                    fontWeight: FontWeight.w700, letterSpacing: 2,
                  )),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(subtitle!,
                style: GoogleFonts.rajdhani(
                  color: color.withOpacity(0.55),
                  fontSize: 12, letterSpacing: 0.5,
                )),
            ],
          ],
        ),
      ),
    );
  }
}
