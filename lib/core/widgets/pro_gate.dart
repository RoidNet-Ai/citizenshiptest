import 'package:material_ui/material_ui.dart';

import '../../features/paywall/paywall_page.dart';
import '../l10n/strings.dart';
import '../services/pro_service.dart';
import '../theme/app_theme.dart';

/// Wraps a Pro-only page body: shows [child] for Pro users, otherwise a
/// lock card with an upgrade button that opens the paywall. Rebuilds live
/// when a purchase completes (proNotifier).
class ProGate extends StatelessWidget {
  const ProGate({super.key, required this.source, required this.child});

  /// Paywall source label ('listen', 'mistakes', 'challenge', ...).
  final String source;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ProService.proNotifier,
      builder: (context, isPro, _) {
        if (isPro) return child;
        final theme = Theme.of(context);
        return Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 48),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.navy, AppColors.seed],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        S.proLockTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        S.proLockBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () =>
                            PaywallPage.show(context, source: source),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(S.upgradeToPro),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
