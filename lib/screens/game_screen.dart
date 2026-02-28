import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../game/game_controller.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../utils/progress_manager.dart';
import '../utils/ad_manager.dart';
import '../utils/economy.dart';
import '../widgets/grid_widget.dart';
import '../widgets/arrow_selector.dart';
import '../widgets/hud_widget.dart';
import '../widgets/result_overlay.dart';

class GameScreen extends StatefulWidget {
  final int worldIndex;
  final int levelIndex;
  const GameScreen(
      {super.key, required this.worldIndex, required this.levelIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController _ctrl;
  late WorldColors _wc;
  bool _winHandled =
      false; // prevent _onWin firing twice from Consumer rebuilds

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _ctrl = GameController();
    _wc = worldColorsFor(widget.worldIndex);
    final level =
        ProgressManager.instance.getLevel(widget.worldIndex, widget.levelIndex);
    // Save total stars for this level (used in level select display)
    ProgressManager.instance.saveTotalStars(level.id, level.totalStars);
    // Pass previous best so generator can hide already-collected stars
    final prevBest = ProgressManager.instance.starsForLevel(level.id);
    _ctrl.loadLevel(level, previousBestStars: prevBest);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // ── Win / Lose ───────────────────────────────

  int _newStarsAdded = 0;

  Future<void> _onWin() async {
    if (_winHandled) return;
    _winHandled = true;
    HapticFeedback.heavyImpact();
    _newStarsAdded = await ProgressManager.instance.completeLevel(
      _ctrl.level!.id,
      _ctrl.starsCollected,
    );
  }

  void _onLose() {
    HapticFeedback.mediumImpact();
    AdManager.instance.maybeShowInterstitial(_ctrl.failCount);
  }

  // ── Actions ───────────────────────────────────

  void _onPlay() {
    HapticFeedback.lightImpact();
    _winHandled = false;
    _ctrl.play();
  }

  void _onReset() {
    HapticFeedback.mediumImpact();
    _winHandled = false;
    _ctrl.reset();
  }

  void _onClear() {
    HapticFeedback.selectionClick();
    _ctrl.clearArrows();
  }

  void _onUndo() {
    HapticFeedback.selectionClick();
    _ctrl.undo();
  }

  void _onNextLevel() {
    final next = ProgressManager.instance.getNextLevel(_ctrl.level!.id);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (_) => GameScreen(
                worldIndex: next.worldIndex,
                levelIndex: next.id % ProgressManager.levelsPerWorld,
              )),
    );
  }

  void _onRetry() {
    _winHandled = false;
    _ctrl.reset();
  }

  // ── Buy Arrow ────────────────────────────────

  void _onTapTile(GameController ctrl, int row, int col) {
    final result = ctrl.tapTile(row, col);
    switch (result) {
      case TapResult.needsGemConfirm:
        _showGemConfirmDialog(ctrl);
        break;
      case TapResult.notEnoughGems:
        _showToast(
            'Need ${Economy.gemStarCellCost} 💎 to place here · You have ${ctrl.gemBalance} 💎\nWatch ads to earn gems!');
        break;
      default:
        break;
    }
  }

  void _showGemConfirmDialog(GameController ctrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0A1525),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: const Color(0xFFFFD740).withOpacity(0.4)),
        ),
        title: const Text('⭐ Star Cell',
            style: TextStyle(
                color: Color(0xFFFFD740), fontWeight: FontWeight.w700)),
        content: Text(
          'Placing an arrow here costs ${Economy.gemStarCellCost} 💎\n'
          'You have ${ctrl.gemBalance} 💎\n\n'
          'The ball will collect the star when it passes through.',
          style: const TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ctrl.cancelStarCellPlacement();
              Navigator.pop(context);
            },
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final result = await ctrl.confirmStarCellPlacement();
              if (result == TapResult.notEnoughGems) {
                _showToast('Not enough 💎');
              }
            },
            child: const Text('Pay ${Economy.gemStarCellCost} 💎',
                style: TextStyle(
                    color: Color(0xFFFFD740), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _onBuyArrow() async {
    final balance = Economy.instance.stars;
    final cost = _ctrl.arrowCost;

    if (!_ctrl.canBuyArrow) {
      _showToast(balance < cost
          ? 'Need \$cost ⭐ — you have $balance'
          : 'Max 2 purchases per level');
      return;
    }

    final success = await _ctrl.buyArrow();
    if (success) {
      HapticFeedback.heavyImpact();
      _showToast('+1 arrow purchased!');
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      backgroundColor: _wc.primary.withOpacity(0.9),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 200),
    ));
  }

  // ── Ad reward ────────────────────────────────

  void _onWatchAd() {
    AdManager.instance.showRewarded(
      onRewarded: (extra) async {
        await Economy.instance.earnGemsFromAd();
        _showToast('+${Economy.gemPerAd} 💎 added!');
      },
    );
  }

  // ── Build ────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _ctrl,
      child: Scaffold(
        backgroundColor: _wc.bg,
        body: Stack(
          children: [
            _BackgroundGlow(wc: _wc),
            SafeArea(
              child: Consumer<GameController>(
                builder: (context, ctrl, _) {
                  const panelH = 130.0;
                  return Stack(
                    children: [
                      // ── Grid area ──────────────────────────
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        bottom: ctrl.status == GameStatus.idle ? panelH : 0,
                        child: Column(
                          children: [
                            HudWidget(
                              worldIndex: widget.worldIndex,
                              levelIndex: widget.levelIndex,
                              arrowsRemaining: ctrl.arrowsRemaining,
                              starsCollected: ctrl.starsCollected,
                              totalStars: ctrl.totalStars,
                              starBalance: ctrl.starBalance,
                              gemBalance: ctrl.gemBalance,
                              canBuyArrow: ctrl.canBuyArrow,
                              rewardedReady: AdManager.instance.rewardedReady,
                              wc: _wc,
                              onBack: () => Navigator.pop(context),
                              onBuyArrow: _onBuyArrow,
                              onWatchAd: _onWatchAd,
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: ctrl.level == null
                                    ? const SizedBox()
                                    : GridWidget(
                                        level: ctrl.level!,
                                        grid: ctrl.grid!,
                                        simBalls: ctrl.simBalls,
                                        ghostPaths: ctrl.ghostPaths,
                                        simStep: ctrl.simStep,
                                        wc: _wc,
                                        onTap: (r, c2) =>
                                            _onTapTile(ctrl, r, c2),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Bottom controls ────────────────────
                      if (ctrl.status == GameStatus.idle)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: panelH,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  _wc.bg.withOpacity(0),
                                  _wc.bg.withOpacity(0.95),
                                  _wc.bg,
                                ],
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ArrowSelector(
                                  selected: ctrl.selectedDirection,
                                  wc: _wc,
                                  onSelect: ctrl.selectDirection,
                                ),
                                const SizedBox(height: 12),
                                _ActionButtons(
                                  wc: _wc,
                                  canUndo: ctrl.canUndo,
                                  onPlay: _onPlay,
                                  onReset: _onReset,
                                  onClear: _onClear,
                                  onUndo: _onUndo,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            // ── Result overlay ─────────────────────
            Consumer<GameController>(
              builder: (_, ctrl, __) {
                if (ctrl.status == GameStatus.won) {
                  _onWin();
                  return ResultOverlay(
                    won: true,
                    starsCollected: ctrl.starsCollected,
                    totalStars: ctrl.totalStars,
                    newStarsAdded: _newStarsAdded,
                    starBalance: ctrl.starBalance,
                    wc: _wc,
                    rewardedReady: AdManager.instance.rewardedReady,
                    onNext: _onNextLevel,
                    onRetry: _onRetry,
                    onWatchAd: _onWatchAd,
                    onBuyArrow: _onBuyArrow,
                    canBuyArrow: ctrl.canBuyArrow,
                  );
                }
                if (ctrl.status == GameStatus.lost) {
                  _onLose();
                  return ResultOverlay(
                    won: false,
                    starsCollected: 0,
                    totalStars: ctrl.totalStars,
                    newStarsAdded: 0,
                    starBalance: ctrl.starBalance,
                    wc: _wc,
                    rewardedReady: AdManager.instance.rewardedReady,
                    onNext: _onNextLevel,
                    onRetry: _onRetry,
                    onWatchAd: _onWatchAd,
                    onBuyArrow: _onBuyArrow,
                    canBuyArrow: ctrl.canBuyArrow,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Background ──────────────────────────────────

class _BackgroundGlow extends StatelessWidget {
  final WorldColors wc;
  const _BackgroundGlow({required this.wc});

  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: CustomPaint(painter: _GlowPainter(color: wc.primary)),
      );
}

class _GlowPainter extends CustomPainter {
  final Color color;
  _GlowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 0.8,
        colors: [color.withOpacity(0.08), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.color != color;
}

// ── Action buttons ──────────────────────────────

class _ActionButtons extends StatelessWidget {
  final WorldColors wc;
  final bool canUndo;
  final VoidCallback onPlay;
  final VoidCallback onReset;
  final VoidCallback onClear;
  final VoidCallback onUndo;

  const _ActionButtons({
    required this.wc,
    required this.canUndo,
    required this.onPlay,
    required this.onReset,
    required this.onClear,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _IconBtn(
            icon: Icons.refresh_rounded, color: Colors.white54, onTap: onReset),
        const SizedBox(width: 8),
        _IconBtn(
          icon: Icons.undo_rounded,
          color: canUndo ? Colors.white70 : Colors.white24,
          onTap: canUndo ? onUndo : () {},
        ),
        const SizedBox(width: 10),
        // Play — big glowing button
        GestureDetector(
          onTap: onPlay,
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: wc.primary,
              boxShadow: [
                BoxShadow(
                    color: wc.primary.withOpacity(0.55),
                    blurRadius: 22,
                    spreadRadius: 3),
              ],
            ),
            child: const Icon(Icons.play_arrow_rounded,
                color: Colors.black, size: 34),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .shimmer(duration: 2200.ms, color: Colors.white24),
        const SizedBox(width: 10),
        _IconBtn(
            icon: Icons.delete_outline_rounded,
            color: Colors.white54,
            onTap: onClear),
        const SizedBox(width: 8),
        const SizedBox(width: 40),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _IconBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.07),
            border: Border.all(color: Colors.white12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      );
}
