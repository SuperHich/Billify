# Pro-Invoice PDF

Offline-first invoicing and quoting app for independent professionals. Riverpod for state, Hive for persistence, `pdf`/`printing` for the document layer, RevenueCat for subscriptions.

## Structure

```
lib/
  main.dart                       app init, ProviderScope, theme mode
  theme/app_theme.dart            Material 3 themes + brand palette
  models/invoice_model.dart       Client, InvoiceItem, Invoice, CompanyProfile
  services/
    storage.dart                  Hive boxes + keys
    pdf_service.dart              full PDF layout, print, share
    paywall_service.dart          RevenueCat SDK + freemium metering
  providers/invoice_provider.dart repository, notifiers, derived dashboard state
  views/
    dashboard_screen.dart         metrics, filters, swipe-to-delete list
    invoice_editor_screen.dart    editor, line items, signature sheet
    paywall_screen.dart           plans, features, restore
  widgets/common.dart             status badge, metric card, shared formatters
```

**Layering.** Views never touch Hive. They read notifiers; notifiers call `InvoiceRepository`; the repository is the only thing that knows about boxes. Swapping Hive for Isar means rewriting one class.

**Persistence without codegen.** Documents are stored as encoded JSON strings in `Box<String>`, keyed by id. No `build_runner`, no type adapters, no migration pain when a field is added — unknown keys are simply ignored on read, and a corrupt record is skipped rather than crashing the list.

**Money.** Every total is rounded to two decimals at the line level (`roundMoney`), then summed, so the PDF, the dashboard and the editor never disagree by a cent. A global discount is applied pro rata across VAT rates so the legal VAT recap table stays correct.

## Setup

1. `flutter pub get`
2. **RevenueCat** — put your public SDK keys in `PaywallService.androidApiKey` / `iosApiKey`, create an entitlement called `pro`, and attach an offering named `default` with `$rc_monthly` (€4.99) and `$rc_annual` (€39.99, 7-day trial) packages. Prices shown in the paywall come from the store, so they stay localised; the hardcoded values are only a fallback when the store is unreachable.
3. **iOS** — add `NSPhotoLibraryUsageDescription` (logo picking) and enable the In-App Purchase capability.
4. **Android** — `minSdkVersion 24` for `printing`, and add the Billing permission (added automatically by the plugin).

## Notes on API drift

- `DropdownButtonFormField` uses `initialValue`. On Flutter SDKs older than 3.29, rename it to `value`.
- `Color.withValues(alpha:)` needs Flutter 3.27+. On older SDKs use `withOpacity`.
- `CardThemeData` is the current type for `ThemeData.cardTheme`; older SDKs expect `CardTheme`.
- `PdfGoogleFonts.inter*` downloads a font on first use and falls back to the built-in Helvetica offline. To be fully offline, bundle a `.ttf` under `assets/fonts/` and load it with `pw.Font.ttf(await rootBundle.load(...))` in `PdfService._resolveTheme`.
- `Purchases.purchasePackage()` returns `CustomerInfo` directly on `purchases_flutter` 6.0+. On older SDKs it returns a wrapper with a `.customerInfo` getter — adjust `PaywallService.purchase` accordingly.

## Where to go next

- Recurring invoices and payment reminders (`workmanager` + local notifications).
- CSV export (already gated as a Pro feature — wire it to `share_plus`).
- Cloud sync: the repository interface is the natural seam for a Firestore or Supabase implementation.
