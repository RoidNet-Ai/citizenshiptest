import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/services/ad_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  double _progress = 0;
  String _status = S.loading;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  /// Apple App Tracking Transparency: ask FIRST, while the app is active
  /// (1.2s delay per review guidance), and only then touch the ads SDK.
  /// When the user declines, AdMob cannot read the IDFA and serves
  /// non-personalized ads automatically - no personalized-ads request can
  /// be made without ATT authorization.
  Future<void> _initAdsAfterAtt() async {
    if (!kIsWeb && Platform.isIOS) {
      try {
        await Future.delayed(const Duration(milliseconds: 1200));
        await AppTrackingTransparency.requestTrackingAuthorization();
      } catch (_) {
        // ATT unavailable (older iOS): proceed without tracking.
      }
    }
    try {
      await AdService.init();
      await AdService.showAppOpenAd();
    } catch (_) {
      // Ads are best-effort: no plugin (tests, desktop) must not block boot.
    }
  }

  Future<void> _boot() async {
    final started = DateTime.now();
    if (AppConfig.adsEnabled) {
      // Runs alongside content loading; ATT strictly precedes ads init.
      unawaited(_initAdsAfterAtt());
    }
    try {
      await ref.read(banksProvider.future);
      if (mounted) setState(() => _progress = 0.7);
      await ref.read(statesProvider.future);
    } catch (_) {
      // Banks are bundled assets; a failure here is unrecoverable, but we
      // still route on so the error is visible downstream instead of a hang.
    }
    final elapsed = DateTime.now().difference(started);
    const minDelay = Duration(milliseconds: 1800);
    if (elapsed < minDelay) {
      await Future.delayed(minDelay - elapsed);
    }
    if (!mounted) return;
    setState(() {
      _progress = 1;
      _status = S.ready;
    });
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    final onboarded = ref.read(appProvider).onboarded;
    context.go(onboarded ? '/home' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.navy, Color(0xFF0D1B36)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: AppColors.accentDark,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Citizenship Test',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'PREP 2027',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white70,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 180,
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _status,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
