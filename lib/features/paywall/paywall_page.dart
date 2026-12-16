import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/config/iap_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/services/pro_service.dart';
import '../../core/theme/app_theme.dart';

/// Full-screen paywall: Lifetime, Yearly and the short-term passes from
/// the default offering. Prices always come from the store offering; no
/// placeholder prices, no countdowns. Close (X) and restore always visible.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, required this.source});

  /// Where the paywall was opened from (onboarding, mock_limit, settings,
  /// feature gates). Kept for future analytics; never leaves the device.
  final String source;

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

    return ProService.isPro;
  }
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  Offering? _offering;
  Offering? _welcomeOffering;
  bool _showingDiscount = false;
  bool _loading = true;
  bool _purchasing = false;
  String _selected = IAPConfig.proLifetime;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final offering = await ProService.offering(
      IAPConfig.offeringDefault,
    );
    final welcome = await ProService.offering(
      IAPConfig.offeringWelcome,
    );
    if (!mounted) return;
    setState(() {
      _offering = offering;
      _welcomeOffering = welcome;
      _loading = false;
    });
  }

  Package? get _discountPackage {
    final offering = _welcomeOffering;
    if (offering == null) return null;
    for (final pkg in offering.availablePackages) {
      final id = pkg.storeProduct.identifier;
      if (id == IAPConfig.proLifetimeWelcome ||
          id.startsWith('${IAPConfig.proLifetimeWelcome}:') ||
          pkg.identifier == IAPConfig.proLifetimeWelcome) {
        return pkg;
      }
    }
    return null;
  }

  /// Owner rule: closing the first paywall immediately shows the real
  /// discount offer; closing that goes back/home. When the store has no
  /// discount product, close normally (never invent a price).
  void _close() {
    if (!_showingDiscount && _discountPackage != null) {
      setState(() {
        _showingDiscount = true;
        _selected = IAPConfig.proLifetimeWelcome;
      });
      return;
    }
    Navigator.of(context).pop(false);
  }

  Package? _packageFor(String productId) {
    final offering = _offering;
    if (offering == null) return null;
    for (final p in offering.availablePackages) {
      final id = p.storeProduct.identifier;
      if (id == productId ||
          id.startsWith('$productId:') ||
          p.identifier == productId) {
        return p;
      }
    }
    return null;
  }

  String _price(String productId) {
    if (productId == IAPConfig.proLifetimeWelcome) {
      return _discountPackage?.storeProduct.priceString ?? '...';
    }
    return _packageFor(productId)?.storeProduct.priceString ?? '...';
  }

  Future<void> _buy() async {
    final package = _showingDiscount
        ? _discountPackage
        : _packageFor(_selected);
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
                        if (_showingDiscount) ...[
                          const SizedBox(height: 8),
                          Text(
                            S.proWelcomeBody,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                        const SizedBox(height: 20),
                        _features(theme),
                        const SizedBox(height: 20),
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (_showingDiscount)
                          _productCard(
                            productId: IAPConfig.proLifetimeWelcome,
                            title: S.proLifetime,
                            subtitle: S.payOnceKeepForever,
                            badge: S.proWelcomeOff,
                            struck: _packageFor(IAPConfig.proLifetime) ==
                                    null
                                ? null
                                : _price(IAPConfig.proLifetime),
                            highlight: true,
                          )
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
                  onPressed: _purchasing ? null : _close,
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
          _showingDiscount ? S.proWelcomeTitle : S.proHeadline,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
        const SizedBox(height: 8),
        Text(S.passSectionLabel, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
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

  Widget _footer(ThemeData theme) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _purchasing ||
                      _loading ||
                      (_showingDiscount
                          ? _discountPackage == null
                          : _packageFor(_selected) == null)
                  ? null
                  : _buy,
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
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () =>
                    launchUrl(Uri.parse(AppConfig.privacyPolicyUrl)),
                child: Text(S.privacyPolicy),
              ),
              TextButton(
                onPressed: () =>
                    launchUrl(Uri.parse(AppConfig.termsOfUseUrl)),
                child: Text(S.termsOfUse),
              ),
            ],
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
