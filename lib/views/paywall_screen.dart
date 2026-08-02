import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../services/paywall_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Fallback pricing shown when the store is unreachable. Real prices always
/// come from RevenueCat so they stay localised and in sync with the stores.
class _PlanFallback {
  const _PlanFallback(this.title, this.price, this.caption, this.badge);

  final String title;
  final String price;
  final String caption;
  final String? badge;
}

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.trigger});

  /// The gated feature the user just bumped into, used to tailor the headline.
  final ProFeature? trigger;

  /// Presents the paywall modally and resolves once it is dismissed.
  static Future<void> present(BuildContext context, {ProFeature? trigger}) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PaywallScreen(trigger: trigger),
      ),
    );
  }

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  Offering? _offering;
  Package? _selected;
  bool _loading = true;
  bool _working = false;

  static const _fallbackMonthly =
      _PlanFallback('Monthly', '€4.99', 'per month, cancel anytime', null);
  static const _fallbackAnnual = _PlanFallback(
      'Annual', '€39.99', 'per year · 7-day free trial', 'SAVE 33%');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final offering = await ref.read(paywallServiceProvider).fetchOffering();
    if (!mounted) return;
    setState(() {
      _offering = offering;
      _selected = offering?.annual ?? offering?.monthly;
      _loading = false;
    });
  }

  Future<void> _purchase() async {
    final package = _selected;
    if (package == null) {
      _toast('Plans are unavailable right now. Check your connection.');
      return;
    }
    setState(() => _working = true);
    try {
      final success = await ref.read(paywallServiceProvider).purchase(package);
      if (!mounted) return;
      if (success) {
        Navigator.of(context).pop();
        _toast('Welcome to Pro. Everything is unlocked.');
      }
    } catch (e) {
      _toast('Purchase failed. $e');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _working = true);
    try {
      final restored = await ref.read(paywallServiceProvider).restore();
      if (!mounted) return;
      if (restored) {
        Navigator.of(context).pop();
        _toast('Purchases restored.');
      } else {
        _toast('No active subscription found for this account.');
      }
    } catch (e) {
      _toast('Restore failed. $e');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String get _headline {
    switch (widget.trigger) {
      case ProFeature.unlimitedDocuments:
        return 'You have used your 3 free documents this month';
      case ProFeature.signature:
        return 'Get signed approvals on the spot';
      case ProFeature.customLogo:
        return 'Put your own logo on every document';
      case ProFeature.csvExport:
        return 'Export your books in one tap';
      default:
        return 'Invoice like a full studio';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthly = _offering?.monthly;
    final annual = _offering?.annual;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close),
          tooltip: 'Close',
        ),
        actions: [
          TextButton(
            onPressed: _working ? null : _restore,
            child: const Text('Restore'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, Color(0xFF7C3AED)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.workspace_premium,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Pro-Invoice Pro',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _headline,
                    style: theme.textTheme.headlineSmall?.copyWith(fontSize: 27),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unlimited invoices and quotes, your branding, signed approvals, and clean exports for your accountant.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.slate, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          for (final feature in ProFeature.values)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle,
                                      size: 19, color: AppColors.success),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      feature.label,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionLabel('Choose your plan'),
                  const SizedBox(height: 12),
                  _PlanTile(
                    title: annual?.storeProduct.title ?? _fallbackAnnual.title,
                    price:
                        annual?.storeProduct.priceString ?? _fallbackAnnual.price,
                    caption: _fallbackAnnual.caption,
                    badge: _fallbackAnnual.badge,
                    selected: _selected != null && _selected == annual,
                    enabled: annual != null,
                    onTap: annual == null
                        ? null
                        : () => setState(() => _selected = annual),
                  ),
                  const SizedBox(height: 12),
                  _PlanTile(
                    title: monthly?.storeProduct.title ?? _fallbackMonthly.title,
                    price: monthly?.storeProduct.priceString ??
                        _fallbackMonthly.price,
                    caption: _fallbackMonthly.caption,
                    badge: null,
                    selected: _selected != null && _selected == monthly,
                    enabled: monthly != null,
                    onTap: monthly == null
                        ? null
                        : () => setState(() => _selected = monthly),
                  ),
                  if (_offering == null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Plans could not be loaded. Check your connection and try again.',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _working ? null : _purchase,
                    child: _working
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            _selected == _offering?.annual
                                ? 'Start 7-day free trial'
                                : 'Continue',
                          ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel anytime in your store account.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.slate,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () {},
                        child: const Text('Terms', style: TextStyle(fontSize: 12)),
                      ),
                      const Text('·', style: TextStyle(color: AppColors.slate)),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Privacy',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.title,
    required this.price,
    required this.caption,
    required this.selected,
    required this.enabled,
    this.badge,
    this.onTap,
  });

  final String title;
  final String price;
  final String caption;
  final String? badge;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.07)
            : theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : theme.colorScheme.outlineVariant,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? AppColors.primary : AppColors.slate,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            ProChip(label: badge!),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        caption,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  price,
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
