import 'dart:io' show Platform;

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';
import '../services/ad_service.dart';
import '../services/pro_service.dart';

/// A native ad in a list, rendered by the app's own platform factory
/// ('listTile': Android ListTileNativeAdFactory and iOS
/// ListTileNativeAdFactory, both with a real MediaView for the main
/// image/video asset and a visible "Ad" badge). Collapses to nothing
/// until an ad has actually loaded, and never shows to Pro users.
class NativeAdTile extends StatefulWidget {
  const NativeAdTile({super.key});

  @override
  State<NativeAdTile> createState() => _NativeAdTileState();
}

class _NativeAdTileState extends State<NativeAdTile> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _retries = 0;

  @override
  void initState() {
    super.initState();
    ProService.proNotifier.addListener(_onProChanged);
    _maybeLoad();
  }

  void _onProChanged() {
    if (!ProService.proNotifier.value) return;
    _ad?.dispose();
    _ad = null;
    if (mounted && _loaded) setState(() => _loaded = false);
  }

  Future<void> _maybeLoad() async {
    if (_requested || !mounted) return;
    if (!AppConfig.adsEnabled || ProService.isPro) return;
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    _requested = true;
    if (!AdService.initialized) await AdService.init();
    if (!mounted || ProService.isPro) return;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeAdUnitId,
      factoryId: 'listTile',
      request: const AdRequest(nonPersonalizedAds: true),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          debugPrint('ADS: native loaded');
          if (ProService.isPro) {
            _ad?.dispose();
            _ad = null;
            return;
          }
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('ADS: native failed (${error.code}): ${error.message}');
          ad.dispose();
          if (mounted && _retries < 5) {
            _retries++;
            _requested = false;
            Future.delayed(Duration(seconds: 10 * _retries), _maybeLoad);
          }
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    ProService.proNotifier.removeListener(_onProChanged);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ProService.isPro || !_loaded || _ad == null) {
      return const SizedBox.shrink();
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(height: 260, child: AdWidget(ad: _ad!)),
    );
  }
}
