import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/iap_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/services/pro_service.dart';
import '../../core/theme/app_theme.dart';

/// Full-screen paywall.
///
/// Two shapes:
///  * default  - the standard offering: lifetime (highlighted anchor),
///    yearly (decoy), and the non-renewing 1-week / 1-month passes.
///  * welcome  - shown exactly once, when the first paywall is closed
///    without a purchase: the discounted welcome lifetime product.
///
/// Prices come from the live store offering when reachable; a static
/// fallback table keeps the layout complete offline. Passes are
/// NON-RENEWING: the UI never implies auto-renewal for them.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, required this.source, this.welcome = false});

  /// Where the paywall was opened from (onboarding, mock_limit, settings,
  /// feature gates). Kept for future analytics; never leaves the device.
  final String source;

  /// Welcome-offer variant (single discounted product).
  final bool welcome;

  static const _kWelcomeShownKey = 'welcomeOfferShown';

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();

  /// Shows the paywall as a full-screen route. Resolves to true when the
  /// user left with Pro active.
  static Future<bool> show(BuildContext context, {required String source}) async {
    final purchased = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PaywallPage(source: source),
      ),
    );
    if (purchased == true || ProService.isPro) return true;

    // First dismissal ever -> one welcome offer, exactly once.
    final prefs = await SharedPreferences.getInstance();
    final already = prefs.getBool(_kWelcomeShownKey) ?? false;
    if (!already && source != 'welcome') {
      await prefs.setBool(_kWelcomeShownKey, true);
      if (context.mounted) {
        final welcomePurchase =
            await Navigator.of(context, rootNavigator: true).push<bool>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PaywallPage(source: 'welcome', welcome: true),
          ),
        );
        if (welcomePurchase == true) return true;
      }
    }
    return ProService.isPro;
  }
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  Offering? _offering;
  bool _loading = true;
  bool _purchasing = false;
  String _selected = IAPConfig.proLifetime;

  /// Static fallback prices (USD) for layout when the store is unreachable.
  static const _fallbackPrices = {
    IAPConfig.pass1Week: '\$4.99',
    IAPConfig.pass1Month: '\$9.99',
    IAPConfig.proYearly: '\$19.99',
    IAPConfig.proLifetime: '\$29.99',
    IAPConfig.proLifetimeWelcome: '\$17.99',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final offering = await ProService.offering(
      widget.welcome ? IAPConfig.offeringWelcome : IAPConfig.offeringDefault,
    );
    if (!mounted) return;
    setState(() {
      _offering = offering;
      _loading = false;
      if (widget.welcome) _selected = IAPConfig.proLifetimeWelcome;
    });
  }

  Package? _packageFor(String productId) {
    final offering = _offering;
    if (offering == null) return null;
    for (final p in offering.availablePackages) {
      if (p.storeProduct.identifier == productId) return p;
    }
    return null;
  }

  String _price(String productId) =>
      _packageFor(productId)?.storeProduct.priceString ??
      _fallbackPrices[productId] ??
      '';

  Future<void> _buy() async {
    final package = _packageFor(_selected);
    if (package == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.storeUnavailable)));
      return;
    }
    setState(() => _purchasing = true);
    final ok = await ProService.purchase(package);
    if (!mounted) return;
    setState(() => _purchasing = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.purchaseNotCompleted)));
    }
  }

  Future<void> _restore() async {
    setState(() => _purchasing = true);
    final ok = await ProService.restore();
    if (!mounted) return;
    setState(() => _purchasing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? S.proActive : S.restoreNoneFound)),
    );
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      // Closing happens only through the visible X.
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 48),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          20, 0, 20, 16),
                      children: [
                        _header(theme),
                        const SizedBox(height: 20),
                        _features(theme),
                        const SizedBox(height: 20),
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (widget.welcome)
                          _welcomeProducts(theme)
                        else
                          _defaultProducts(theme),
                      ],
                    ),
                  ),
                  _footer(theme),
                ],
              ),
              PositionedDirectional(
                top: 4,
                end: 4,
                child: IconButton(
                  tooltip: S.notNow,
                  iconSize: 28,
                  icon: const Icon(Icons.close),
                  onPressed: _purchasing
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.navy, AppColors.seed],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(Icons.workspace_premium,
              color: Colors.white, size: 42),
        ),
        const SizedBox(height: 16),
        Text(
          widget.welcome ? S.proWelcomeTitle : S.proHeadline,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (widget.welcome) ...[
          const SizedBox(height: 8),
          Text(
            S.proWelcomeBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }

  Widget _features(ThemeData theme) {
    final items = [
      S.proFeatureMocks,
      S.proFeatureDrills,
      S.proFeatureReadAloud,
      S.proFeatureChallenge,
      S.proFeatureOffline,
      S.proFeatureRemoveAds,
    ];
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(Icons.check_circle,
                    size: 20, color: AppColors.seedOf(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(item, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _productCard({
    required String productId,
    required String title,
    required String subtitle,
    String? badge,
    String? struck,
    bool highlight = false,
  }) {
    final theme = Theme.of(context);
    final selected = _selected == productId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _selected = productId),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: selected ? 2.5 : 1,
              color: selected
                  ? AppColors.seedOf(context)
                  : theme.colorScheme.outline.withValues(alpha: 0.4),
            ),
            color: selected
                ? AppColors.seedOf(context).withValues(alpha: 0.08)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected
                    ? AppColors.seedOf(context)
                    : theme.colorScheme.outline,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: highlight
                                  ? AppColors.seedOf(context)
                                  : AppColors.warningOf(context),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (struck != null)
                    Text(
                      struck,
                      style: theme.textTheme.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  Text(
                    _price(productId),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _defaultProducts(ThemeData theme) {
    return Column(
      children: [
        _productCard(
          productId: IAPConfig.proLifetime,
          title: S.proLifetime,
          subtitle: S.payOnceKeepForever,
          badge: S.proBestValue,
          highlight: true,
        ),
        _productCard(
          productId: IAPConfig.proYearly,
          title: S.proYearly,
          subtitle: S.billedYearly,
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                S.passSectionLabel,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _productCard(
          productId: IAPConfig.pass1Month,
          title: S.pass1Month,
          subtitle: S.passDaysAccess(30),
        ),
        _productCard(
          productId: IAPConfig.pass1Week,
          title: S.pass1Week,
          subtitle: S.passDaysAccess(7),
        ),
      ],
    );
  }

  Widget _welcomeProducts(ThemeData theme) {
    return _productCard(
      productId: IAPConfig.proLifetimeWelcome,
      title: S.proLifetime,
      subtitle: S.payOnceKeepForever,
      badge: S.proWelcomeOff,
      struck: _fallbackPrices[IAPConfig.proLifetime],
      highlight: true,
    );
  }

  Widget _footer(ThemeData theme) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _purchasing || _loading ? null : _buy,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _purchasing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      S.continuePurchase,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _purchasing ? null : _restore,
            child: Text(S.restorePurchases),
          ),
          Text(
            S.purchaseLegal,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

/// Gate helper: returns true when Pro is active, showing the paywall first
/// when it is not. Use before Pro-only actions.
Future<bool> ensurePro(BuildContext context, {required String source}) async {
  if (ProService.isPro) return true;
  return PaywallPage.show(context, source: source);
}
