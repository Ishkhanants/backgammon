import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ads.dart';
import '../services/services.dart';

/// The home-screen banner. Its height is reserved from the first frame, so
/// nothing moves under the player's finger when the ad arrives, and the ad
/// exists only while the home screen is showing.
class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  late final Ads _ads = Services.of(context).ads;
  BannerAd? _ad;
  bool _loaded = false;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    _ads.addListener(_adsChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tickers are off while another screen covers this one.
    _showing = TickerMode.valuesOf(context).enabled;
    _sync();
  }

  void _adsChanged() => setState(_sync);

  void _sync() {
    if (!_showing || !_ads.showBanner) return _drop();
    if (_ad != null) return;
    _ad = BannerAd(
      adUnitId: AdUnits.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted && ad == _ad) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (ad == _ad) _ad = null; // Tried again on the next visit.
        },
      ),
    )..load();
  }

  void _drop() {
    _ad?.dispose();
    _ad = null;
    _loaded = false;
  }

  @override
  void dispose() {
    _ads.removeListener(_adsChanged);
    _drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SizedBox(
      height: AdSize.banner.height + 8,
      child: Center(
        child: _loaded
            ? SizedBox(
                width: AdSize.banner.width.toDouble(),
                height: AdSize.banner.height.toDouble(),
                child: AdWidget(ad: _ad!),
              )
            : null,
      ),
    ),
  );
}
