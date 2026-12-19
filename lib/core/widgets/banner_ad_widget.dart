import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';
import '../services/ad_service.dart';
import '../services/pro_service.dart';

/// Adaptive AdMob banner. Collapses to zero size while loading, on any
/// failure, for premium users, in tests, and when ads are disabled -
/// no blank space is ever reserved (store design policy).
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _banner;
  bool _loaded = false;
  int _retryDelay = 2;
  int _retries = 0;

  @override
  void initState() {
    super.initState();
    ProService.proNotifier.addListener(_onProChanged);
  }

  /// Pro turning on after the banner loaded: drop the ad immediately.
  void _onProChanged() {
    if (!ProService.proNotifier.value) return;
    _banner?.dispose();
    _banner = null;
    if (mounted && _loaded) setState(() => _loaded = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_banner == null && !_loaded) {
      _maybeLoad();
    }
  }

  Future<void> _maybeLoad() async {
    if (!AppConfig.adsEnabled) return;
    if (ProService.isPro) return;
    // Widget tests have no ad plugin: collapse without touching channels.
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    // Wait out the consent flow on first launch instead of giving up.
    if (!AdService.initialized) {
      await AdService.init();
    }
    if (await AdService.isPremiumUser()) return;
    if (!mounted) return;

    final width = MediaQuery.sizeOf(context).width.truncate();
    final size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;

    final banner = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          // Pro may have turned on while the ad was loading.
          if (ProService.isPro) {
            ad.dispose();
            return;
          }
          if (mounted) {
            setState(() {
              _banner = ad as BannerAd;
              _loaded = true;
            });
          }
          debugPrint('ADS: banner loaded');
          _retryDelay = 2;
          _retries = 0;
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('ADS: banner failed to load: $error');
          ad.dispose();
          // Give up after 5 retries instead of retrying forever.
          if (_retries >= 5) return;
          _retries++;
          Future.delayed(Duration(seconds: _retryDelay), () {
            if (mounted) _maybeLoad();
          });
          _retryDelay = (_retryDelay * 2).clamp(2, 64);
        },
      ),
    );
    _banner = banner;
    banner.load();
  }

  @override
  void dispose() {
    ProService.proNotifier.removeListener(_onProChanged);
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ProService.isPro || !_loaded || _banner == null) {
      return const SizedBox.shrink();
    }
    final ad = _banner!;
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
