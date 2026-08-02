import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'storage.dart';

/// Features that live behind the Pro entitlement.
enum ProFeature {
  unlimitedDocuments('Unlimited invoices & quotes'),
  signature('On-site digital signature'),
  customLogo('Custom company logo & branding'),
  csvExport('CSV / accounting export'),
  removeWatermark('No "Made with Pro-Invoice" watermark');

  const ProFeature(this.label);

  final String label;
}

/// Result of a gate check, so the UI knows exactly why it was blocked.
class GateResult {
  const GateResult({required this.allowed, this.reason, this.remaining});

  final bool allowed;
  final String? reason;
  final int? remaining;

  static const GateResult pro = GateResult(allowed: true);
}

/// Thin, testable wrapper around the RevenueCat SDK.
///
/// Configure the two public SDK keys below (RevenueCat dashboard →
/// Project settings → API keys). The entitlement identifier must match the
/// one attached to your offerings.
class PaywallService {
  PaywallService();

  static const String entitlementId = 'pro';
  static const String offeringId = 'default';
  static const String androidApiKey = 'goog_YOUR_PUBLIC_SDK_KEY';
  static const String iosApiKey = 'appl_YOUR_PUBLIC_SDK_KEY';

  /// Free tier allowance.
  static const int freeMonthlyDocuments = 3;

  final StreamController<bool> _entitlementController =
      StreamController<bool>.broadcast();

  bool _isPro = false;

  bool get isPro => _isPro;

  Stream<bool> get entitlementStream => _entitlementController.stream;

  Future<void> init() async {
    try {
      await Purchases.setLogLevel(
        kDebugMode ? LogLevel.debug : LogLevel.error,
      );

      final configuration = PurchasesConfiguration(
        Platform.isIOS ? iosApiKey : androidApiKey,
      );
      await Purchases.configure(configuration);

      Purchases.addCustomerInfoUpdateListener(_onCustomerInfo);
      _onCustomerInfo(await Purchases.getCustomerInfo());
    } catch (e, s) {
      // The app must stay fully usable in free mode if the store is
      // unreachable (airplane mode, sideloaded build, simulator...).
      debugPrint('RevenueCat init failed: $e\n$s');
      _setPro(false);
    }
  }

  void _onCustomerInfo(CustomerInfo info) {
    final active = info.entitlements.all[entitlementId]?.isActive ?? false;
    _setPro(active);
  }

  void _setPro(bool value) {
    _isPro = value;
    if (!_entitlementController.isClosed) _entitlementController.add(value);
  }

  /// Identify the user once you have your own account system.
  Future<void> login(String appUserId) async {
    final result = await Purchases.logIn(appUserId);
    _onCustomerInfo(result.customerInfo);
  }

  Future<Offering?> fetchOffering() async {
    try {
      final offerings = await Purchases.getOfferings();
      return offerings.getOffering(offeringId) ?? offerings.current;
    } catch (e) {
      debugPrint('Offerings unavailable: $e');
      return null;
    }
  }

  /// Returns true when the purchase granted the entitlement.
  Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchasePackage(package);
      _onCustomerInfo(result.customerInfo);
      return _isPro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) return false;
      rethrow;
    }
  }

  Future<bool> restore() async {
    final info = await Purchases.restorePurchases();
    _onCustomerInfo(info);
    return _isPro;
  }

  // -- Freemium metering ----------------------------------------------------

  String _usageKey([DateTime? date]) {
    final now = date ?? DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    return '${SettingsKeys.usagePrefix}${now.year}_$month';
  }

  int get documentsCreatedThisMonth =>
      (LocalStore.settings.get(_usageKey(), defaultValue: 0) as int?) ?? 0;

  int get remainingFreeDocuments =>
      (freeMonthlyDocuments - documentsCreatedThisMonth).clamp(0, freeMonthlyDocuments);

  /// Call before creating a new document.
  GateResult canCreateDocument() {
    if (_isPro) return GateResult.pro;
    final remaining = remainingFreeDocuments;
    if (remaining <= 0) {
      return const GateResult(
        allowed: false,
        reason: 'You have used all 3 free documents this month.',
        remaining: 0,
      );
    }
    return GateResult(allowed: true, remaining: remaining);
  }

  /// Call after a document has actually been persisted for the first time.
  Future<void> registerDocumentCreated() async {
    if (_isPro) return;
    await LocalStore.settings
        .put(_usageKey(), documentsCreatedThisMonth + 1);
  }

  GateResult canUse(ProFeature feature) {
    if (_isPro) return GateResult.pro;
    if (feature == ProFeature.unlimitedDocuments) return canCreateDocument();
    return GateResult(
      allowed: false,
      reason: '${feature.label} is a Pro feature.',
    );
  }

  void dispose() => _entitlementController.close();
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final paywallServiceProvider = Provider<PaywallService>((ref) {
  final service = PaywallService();
  ref.onDispose(service.dispose);
  return service;
});

/// Live Pro state — rebuilds every gated widget the instant a purchase lands.
final isProProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(paywallServiceProvider);
  return service.entitlementStream;
});

/// Synchronous convenience accessor (safe default: not Pro).
final proStatusProvider = Provider<bool>((ref) {
  return ref.watch(isProProvider).maybeWhen(
        data: (value) => value,
        orElse: () => ref.watch(paywallServiceProvider).isPro,
      );
});

/// Free documents left this month, refreshed whenever invoices change.
final freeQuotaProvider = Provider<int>((ref) {
  return ref.watch(paywallServiceProvider).remainingFreeDocuments;
});
