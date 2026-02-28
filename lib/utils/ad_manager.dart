import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'progress_manager.dart';

// ─────────────────────────────────────────────
//  AD MANAGER
//  Handles AdMob initialization, interstitials,
//  and rewarded ads.
//
//  Replace kInterstitialId and kRewardedId
//  with your real AdMob unit IDs before release.
// ─────────────────────────────────────────────

class AdManager {
  static AdManager? _instance;
  static AdManager get instance => _instance ??= AdManager._();
  AdManager._();

  // ── Ad Unit IDs ──────────────────────────────
  // Use test IDs during development!
  static const String _interstitialId =
      'ca-app-pub-3940256099942544/1033173712'; // TEST
  static const String _rewardedId =
      'ca-app-pub-3940256099942544/5224354917'; // TEST

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _interstitialReady = false;
  bool _rewardedReady = false;

  // ── Init ─────────────────────────────────────

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
    _loadRewarded();
  }

  // ── Interstitial ─────────────────────────────

  void _loadInterstitial() {
    if (ProgressManager.instance.adsRemoved) return;
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialReady = true;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (_) {
              _interstitialReady = false;
              _loadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (_) {
          _interstitialReady = false;
          Future.delayed(const Duration(seconds: 30), _loadInterstitial);
        },
      ),
    );
  }

  /// Show interstitial after [failCount] failures (every 3 fails).
  void maybeShowInterstitial(int failCount) {
    if (ProgressManager.instance.adsRemoved) return;
    if (failCount > 0 && failCount % 3 == 0 && _interstitialReady) {
      _interstitialAd?.show();
    }
  }

  // ── Rewarded ─────────────────────────────────

  void _loadRewarded() {
    if (ProgressManager.instance.adsRemoved) return;
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _rewardedReady = true;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (_) {
              _rewardedReady = false;
              _loadRewarded();
            },
          );
        },
        onAdFailedToLoad: (_) {
          _rewardedReady = false;
        },
      ),
    );
  }

  bool get rewardedReady =>
      _rewardedReady && !ProgressManager.instance.adsRemoved;

  /// Show rewarded ad. Calls [onRewarded] with extra arrows count.
  void showRewarded({required void Function(int extraArrows) onRewarded}) {
    if (!_rewardedReady) return;
    _rewardedAd?.show(
      onUserEarnedReward: (_, reward) {
        onRewarded(2); // +2 arrows
      },
    );
  }
}
