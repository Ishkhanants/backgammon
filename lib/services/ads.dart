import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'store.dart';

/// Ad unit IDs come from `--dart-define-from-file=config/release.json`.
/// The defaults are Google's public test units, which never earn or bill.
abstract final class AdUnits {
  static const interstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712',
  );
  static const rewarded = String.fromEnvironment(
    'ADMOB_REWARDED',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917',
  );
  static const banner = String.fromEnvironment(
    'ADMOB_BANNER',
    defaultValue: 'ca-app-pub-3940256099942544/9214589741',
  );
}

/// `--dart-define=CONSENT_TEST=true` acts as if the player were in Europe, to see
/// the consent form. Google honours it on emulators only.
const _consentTest = bool.fromEnvironment('CONSENT_TEST');

/// Ads, always after consent and never during a game.
class Ads extends ChangeNotifier {
  Ads(this._store);

  static const firstGamesWithoutAds = 3;
  static const minGap = Duration(minutes: 4);
  static const hintsPerReward = 3;

  final Store _store;
  final Stopwatch _sinceAd = Stopwatch()..start();
  bool _ready = false;
  bool _starting = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  Future<void>? _rewardedLoading;

  /// Whether the law where the player lives requires a consent button.
  bool privacyOptions = false;

  bool get showBanner => _ready && !_store.premium;

  /// Asks for consent where required, then starts the ad SDK.
  void start() {
    if (_store.premium) return;
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(
        consentDebugSettings: _consentTest
            ? ConsentDebugSettings(debugGeography: DebugGeography.debugGeographyEea)
            : null,
      ),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => _begin()),
      (_) => _begin(), // Offline: consent given earlier still stands.
    );
  }

  Future<void> _begin() async {
    final info = ConsentInformation.instance;
    privacyOptions =
        await info.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
    notifyListeners();
    if (_ready || _starting || !await info.canRequestAds()) return;
    _starting = true;
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    await MobileAds.instance.initialize();
    _ready = true;
    notifyListeners();
    _loadInterstitial();
    _loadRewarded();
  }

  void showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((_) => _begin());

  void _loadInterstitial() {
    if (!_ready || _store.premium || _interstitial != null) return;
    InterstitialAd.load(
      adUnitId: AdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  /// Completes when an ad is ready or could not be had.
  Future<void> _loadRewarded() {
    if (!_ready || _store.premium || _rewarded != null) return Future.value();
    if (_rewardedLoading case final loading?) return loading;
    final done = Completer<void>();
    void finish([RewardedAd? ad]) {
      _rewarded = ad;
      _rewardedLoading = null;
      done.complete();
    }

    RewardedAd.load(
      adUnitId: AdUnits.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: finish,
        onAdFailedToLoad: (_) => finish(),
      ),
    );
    return _rewardedLoading = done.future;
  }

  /// Call when the player leaves the score screen; Play forbids full-screen
  /// ads at the start of a game. Completes once the ad, if any, is closed.
  Future<void> betweenGames() async {
    final ad = _interstitial;
    if (_store.premium ||
        _store.gamesFinished < firstGamesWithoutAds ||
        _sinceAd.elapsed < minGap) {
      return;
    }
    if (ad == null) return _loadInterstitial();
    _interstitial = null;
    await _present(ad, (callbacks) {
      ad.fullScreenContentCallback = callbacks;
      ad.show();
    });
    _loadInterstitial();
  }

  /// Shows a rewarded ad: true if the reward was earned, false if the ad was
  /// closed early, null if none could be loaded.
  Future<bool?> earnReward() async {
    await _loadRewarded().timeout(const Duration(seconds: 10), onTimeout: () {});
    final ad = _rewarded;
    if (ad == null) return null;
    _rewarded = null;
    var earned = false;
    await _present(ad, (callbacks) {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: callbacks.onAdDismissedFullScreenContent,
        onAdFailedToShowFullScreenContent: callbacks.onAdFailedToShowFullScreenContent,
      );
      ad.show(onUserEarnedReward: (_, _) => earned = true);
    });
    _loadRewarded();
    return earned;
  }

  Future<void> _present<T extends Ad>(
    T ad,
    void Function(FullScreenContentCallback<T>) show,
  ) {
    final closed = Completer<void>();
    void finish(Ad ad) {
      ad.dispose();
      _sinceAd.reset();
      if (!closed.isCompleted) closed.complete();
    }

    show(
      FullScreenContentCallback<T>(
        onAdDismissedFullScreenContent: finish,
        onAdFailedToShowFullScreenContent: (ad, _) => finish(ad),
      ),
    );
    return closed.future;
  }
}
