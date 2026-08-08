# Billify

Offline-first invoicing and quoting app for independent professionals. Riverpod for state, Hive for persistence, `pdf`/`printing` for the document layer, RevenueCat for subscriptions.

## Structure

```
lib/
  main.dart                          app init, ProviderScope, theme mode
  theme/
    app_theme.dart                   ThemeData composition (light/dark), re-exports the two below
    app_colors.dart                  brand palette — single source of truth for app + PDF layer
    app_text_theme.dart              named type scale (title/label/body) + Material TextTheme
  models/invoice_model.dart          Client, InvoiceItem, Invoice, CompanyProfile
  services/
    storage.dart                     Hive boxes + keys
    pdf_service.dart                 full PDF layout, print, share
    paywall_service.dart             RevenueCat SDK + freemium metering
  providers/
    invoice_provider.dart            repository, notifiers, derived dashboard state
    theme_provider.dart              persisted light/dark/system preference
  views/
    app_shell.dart                   adaptive navigation: bottom bar (mobile) / rail (tablet, desktop)
    dashboard_screen.dart            metrics, freemium quota, recent invoices
    invoices_list_screen.dart        full filterable list — cards (mobile) / data table (wide)
    client_list_screen.dart          client CRM: search, list, profile detail, edit form
    invoice_editor_screen.dart       editor, line items, signature sheet, live PDF preview (wide)
    settings_screen.dart             appearance, company/payment details, subscription
    paywall_screen.dart              plans, features, restore
  widgets/
    common.dart                      status badge, metric card, shared formatters
    adaptive_layout_helper.dart      breakpoints + AdaptiveLayoutBuilder(mobile/tablet/desktop)
```

**Adaptive layout.** `AdaptiveLayoutHelper` defines the breakpoints (mobile `<600`, tablet `600–1024`, desktop `≥1024`, plus a `1280` "wide desktop" threshold for the extended nav rail). `AdaptiveLayoutBuilder` picks a builder per screen size; a `tablet` builder is optional and falls back to `desktop` when omitted, since most screens only need a compact-vs-split distinction. `AppShell` is the one place that owns navigation chrome — every other screen assumes it's already inside it and only worries about its own body.

**Layering.** Views never touch Hive. They read notifiers; notifiers call `InvoiceRepository`; the repository is the only thing that knows about boxes. Swapping Hive for Isar means rewriting one class.

**Persistence without codegen.** Documents are stored as encoded JSON strings in `Box<String>`, keyed by id. No `build_runner`, no type adapters, no migration pain when a field is added — unknown keys are simply ignored on read, and a corrupt record is skipped rather than crashing the list.

**Money.** Every total is rounded to two decimals at the line level (`roundMoney`), then summed, so the PDF, the dashboard and the editor never disagree by a cent. A global discount is applied pro rata across VAT rates so the legal VAT recap table stays correct.

## Setup

1. `flutter pub get`
2. **RevenueCat** — put your public SDK keys in `PaywallService.androidApiKey` / `iosApiKey`, create an entitlement called `pro`, and attach an offering named `default` with `$rc_monthly` (€4.99) and `$rc_annual` (€39.99, 7-day trial) packages. Prices shown in the paywall come from the store, so they stay localised; the hardcoded values are only a fallback when the store is unreachable.
3. **iOS** — add `NSPhotoLibraryUsageDescription` (logo picking) and enable the In-App Purchase capability.
4. **Android** — `minSdkVersion 24` for `printing`, and add the Billing permission (added automatically by the plugin).

## Localisation (EN / FR)

Strings live in `lib/l10n/app_en.arb` (template) and `app_fr.arb`; `l10n.yaml` generates the `L10n` class into `lib/l10n/app_localizations.dart`. `flutter pub get` and `flutter run` regenerate it automatically — run `flutter gen-l10n` by hand after editing an `.arb` without a rebuild.

**To add a string:** add the key to `app_en.arb`, translate it in `app_fr.arb`, then use `context.l10n.myKey`. The `context.l10n` shorthand, plus `context.money()` / `context.day()` formatters, come from `lib/l10n/l10n_ext.dart`.

**Enums stay language-independent.** `DocumentType`, `InvoiceStatus`, `VatRate`, `InvoiceFilter` and `ProFeature` are persisted (or matched) by `.name`, so they carry no display text. Their labels are extension methods in `l10n_ext.dart` — `status.label(l)`. Adding a value there is a compile error until every language is covered, which is the point.

**Language preference.** `localeProvider` (Hive-backed, `SettingsKeys.locale`) mirrors `themeModeProvider`. `null` means "follow the device", which is what `MaterialApp.locale` expects; the Settings screen offers System / English / Français. A device language with no translation falls back to English.

**Money and dates follow the language, not the country.** The app bills in euros throughout; only separators and symbol placement change (`1 234,56 €` vs `€1,234.56`). `main()` calls `initializeDateFormatting` for every shipped locale because the language can change at runtime.

**PDFs are generated in the active language.** `PdfService.build/share/printDocument` take a required `L10n`, so a document renders in the language that was active when it was created — the service holds no locale state. `paymentTerms` is stored per document: an empty value falls back to the current language's legal wording, a filled one is reproduced verbatim so a reissued invoice never silently changes its terms.

## App icon

Android uses an **adaptive icon** (`mipmap-anydpi-v26/ic_launcher.xml`): a full-bleed gradient `background` layer (`drawable/ic_launcher_background.xml`), a transparent `foreground` layer, and a `monochrome` layer for Android 13+ themed icons. The foreground artwork stays inside the 72/108dp safe zone so no launcher mask clips it — without those layers the launcher falls back to shrinking the legacy PNG onto a white plate, which is what makes an icon look tiny on the home screen. The per-density `ic_launcher.png` files remain for pre-API-26 devices.

iOS icons are flattened against the gradient and saved without an alpha channel, which the App Store requires.

## Splash screen

Three stages hand off to each other on the same `#0B1120` navy, so there is no colour flash between them:

1. **Native window splash.** Android 12+ uses the SplashScreen API (`values-v31/styles.xml`, plus `values-night-v31` because the night qualifier outranks the version qualifier and would otherwise win). Older Android uses `drawable-v21/launch_background.xml`; iOS uses `LaunchScreen.storyboard`. Declaring `windowSplashScreenAnimatedIcon` matters: without it Android 12+ synthesises a splash from the launcher icon and masks it to a circle showing only the inner 2/3, which is what makes an icon look cropped on launch.
2. **`BillifySplash`** (`views/splash_screen.dart`) — the document card eases in, three invoice lines write themselves left-to-right in a stagger, a total bar follows, then the checkmark pops in on an elastic curve. Geometry lives in `_Mark` as fractions of the mark's bounding box, mirroring the icon generator so the splash and the launcher icon read as the same mark.
3. **`_SplashGate`** (`main.dart`) builds `AppShell` underneath from the first frame, so providers initialise and the first layout happens while the splash plays; the splash then fades out onto a warm UI.

## Notes on API drift

- `DropdownButtonFormField` uses `initialValue`. On Flutter SDKs older than 3.29, rename it to `value`.
- `Color.withValues(alpha:)` needs Flutter 3.27+. On older SDKs use `withOpacity`.
- `CardThemeData` is the current type for `ThemeData.cardTheme`; older SDKs expect `CardTheme`.
- `PdfGoogleFonts.inter*` downloads a font on first use and falls back to the built-in Helvetica offline. To be fully offline, bundle a `.ttf` under `assets/fonts/` and load it with `pw.Font.ttf(await rootBundle.load(...))` in `PdfService._resolveTheme`.
- `Purchases.purchasePackage()` returns `CustomerInfo` directly on `purchases_flutter` 6.0+. On older SDKs it returns a wrapper with a `.customerInfo` getter — adjust `PaywallService.purchase` accordingly.
- `ChipThemeData.labelStyle` **replaces** the Material 3 default rather than merging with it. A `labelStyle` without an explicit `color` leaves the chip label with no colour at all and it renders in the engine's default — invisible on a light chip. The same applies to `side`; both are state-resolved in `AppTheme` via `WidgetStateColor` / `WidgetStateBorderSide`.
- `PdfPreview` (from `printing`) is keyed on the encoded invoice/client/company so it regenerates on every edit; only the parameters used in `_PdfPreviewPane` (`build`, `canChangeOrientation`, `canChangePageFormat`, `canDebug`, `allowPrinting`, `allowSharing`, `useActions`) are guaranteed stable across `printing` versions — check the changelog before adding more.

## Where to go next

- Recurring invoices and payment reminders (`workmanager` + local notifications).
- CSV export (already gated as a Pro feature — wire it to `share_plus`).
- Cloud sync: the repository interface is the natural seam for a Firestore or Supabase implementation.
