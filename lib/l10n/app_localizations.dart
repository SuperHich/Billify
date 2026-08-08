import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Billify'**
  String get appTitle;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// No description provided for @navClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get navClients;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @goPro.
  ///
  /// In en, this message translates to:
  /// **'Go Pro'**
  String get goPro;

  /// No description provided for @proBadge.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proBadge;

  /// No description provided for @upgradeBadge.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE'**
  String get upgradeBadge;

  /// No description provided for @docTypeInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get docTypeInvoice;

  /// No description provided for @docTypeQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get docTypeQuote;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get statusSent;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get filterDrafts;

  /// No description provided for @filterSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get filterSent;

  /// No description provided for @filterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get filterPaid;

  /// No description provided for @filterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get filterOverdue;

  /// No description provided for @filterQuotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get filterQuotes;

  /// No description provided for @vatRateLabel.
  ///
  /// In en, this message translates to:
  /// **'{rate} %'**
  String vatRateLabel(String rate);

  /// No description provided for @newDocument.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get newDocument;

  /// No description provided for @invoiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request payment from a client'**
  String get invoiceSubtitle;

  /// No description provided for @quoteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send an estimate for approval'**
  String get quoteSubtitle;

  /// No description provided for @recentInvoices.
  ///
  /// In en, this message translates to:
  /// **'Recent invoices'**
  String get recentInvoices;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get noDocumentsTitle;

  /// No description provided for @noDocumentsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first invoice or quote — it takes about a minute.'**
  String get noDocumentsMessage;

  /// No description provided for @metricRevenueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Revenue this month'**
  String get metricRevenueThisMonth;

  /// No description provided for @metricRevenueThisYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} this year'**
  String metricRevenueThisYear(String amount);

  /// No description provided for @metricUnpaidInvoices.
  ///
  /// In en, this message translates to:
  /// **'Unpaid invoices'**
  String get metricUnpaidInvoices;

  /// No description provided for @metricPending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String metricPending(int count);

  /// No description provided for @metricPendingOverdue.
  ///
  /// In en, this message translates to:
  /// **'{pending} pending · {overdue} overdue'**
  String metricPendingOverdue(int pending, int overdue);

  /// No description provided for @metricActiveQuotes.
  ///
  /// In en, this message translates to:
  /// **'Active quotes'**
  String get metricActiveQuotes;

  /// No description provided for @metricAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting approval'**
  String metricAwaitingApproval(int count);

  /// No description provided for @quotaExhausted.
  ///
  /// In en, this message translates to:
  /// **'Free limit reached. Upgrade for unlimited documents.'**
  String get quotaExhausted;

  /// No description provided for @quotaRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {total} free documents left this month.'**
  String quotaRemaining(int remaining, int total);

  /// No description provided for @noClient.
  ///
  /// In en, this message translates to:
  /// **'No client'**
  String get noClient;

  /// No description provided for @deleteDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {number}?'**
  String deleteDocumentTitle(String number);

  /// No description provided for @deleteDocumentBodyUndo.
  ///
  /// In en, this message translates to:
  /// **'This removes the document from this device. You can undo right after.'**
  String get deleteDocumentBodyUndo;

  /// No description provided for @deleteDocumentBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the document from this device.'**
  String get deleteDocumentBody;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @documentDeleted.
  ///
  /// In en, this message translates to:
  /// **'{number} deleted'**
  String documentDeleted(String number);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @markAs.
  ///
  /// In en, this message translates to:
  /// **'Mark {number} as'**
  String markAs(String number);

  /// No description provided for @convertToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Convert to invoice'**
  String get convertToInvoice;

  /// No description provided for @allInvoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'All Invoices List'**
  String get allInvoicesTitle;

  /// No description provided for @noMatchingTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching documents'**
  String get noMatchingTitle;

  /// No description provided for @noMatchingMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or filter.'**
  String get noMatchingMessage;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by number or client'**
  String get searchHint;

  /// No description provided for @colInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'INV #'**
  String get colInvoiceNumber;

  /// No description provided for @colClient.
  ///
  /// In en, this message translates to:
  /// **'CLIENT'**
  String get colClient;

  /// No description provided for @colAmount.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get colAmount;

  /// No description provided for @colDate.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get colDate;

  /// No description provided for @colDueDate.
  ///
  /// In en, this message translates to:
  /// **'DUE DATE'**
  String get colDueDate;

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'STATUS'**
  String get colStatus;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @companySection.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companySection;

  /// No description provided for @addCompanyDetails.
  ///
  /// In en, this message translates to:
  /// **'Add your company details for invoices and quotes'**
  String get addCompanyDetails;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get paymentDetails;

  /// No description provided for @iban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get iban;

  /// No description provided for @bic.
  ///
  /// In en, this message translates to:
  /// **'BIC'**
  String get bic;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @billifyPro.
  ///
  /// In en, this message translates to:
  /// **'Billify Pro'**
  String get billifyPro;

  /// No description provided for @upgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get upgradeToPro;

  /// No description provided for @proActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited documents, signatures & branding.'**
  String get proActiveSubtitle;

  /// No description provided for @proUpsellSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited invoices, signatures, CSV export.'**
  String get proUpsellSubtitle;

  /// No description provided for @companyDetails.
  ///
  /// In en, this message translates to:
  /// **'Company details'**
  String get companyDetails;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyName;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @siret.
  ///
  /// In en, this message translates to:
  /// **'SIRET / company number'**
  String get siret;

  /// No description provided for @vatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get vatNumber;

  /// No description provided for @bankDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank details'**
  String get bankDetails;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bankName;

  /// No description provided for @saveCompanyDetails.
  ///
  /// In en, this message translates to:
  /// **'Save company details'**
  String get saveCompanyDetails;

  /// No description provided for @defaultCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Your Company'**
  String get defaultCompanyName;

  /// No description provided for @featureUnlimitedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Unlimited invoices & quotes'**
  String get featureUnlimitedDocuments;

  /// No description provided for @featureSignature.
  ///
  /// In en, this message translates to:
  /// **'On-site digital signature'**
  String get featureSignature;

  /// No description provided for @featureCustomLogo.
  ///
  /// In en, this message translates to:
  /// **'Custom company logo & branding'**
  String get featureCustomLogo;

  /// No description provided for @featureCsvExport.
  ///
  /// In en, this message translates to:
  /// **'CSV / accounting export'**
  String get featureCsvExport;

  /// No description provided for @featureRemoveWatermark.
  ///
  /// In en, this message translates to:
  /// **'No \"Made with Billify\" watermark'**
  String get featureRemoveWatermark;

  /// No description provided for @quotaBlockedReason.
  ///
  /// In en, this message translates to:
  /// **'You have used all {total} free documents this month.'**
  String quotaBlockedReason(int total);

  /// No description provided for @featureIsPro.
  ///
  /// In en, this message translates to:
  /// **'{feature} is a Pro feature.'**
  String featureIsPro(String feature);

  /// No description provided for @paywallHeadlineDefault.
  ///
  /// In en, this message translates to:
  /// **'Invoice like a full studio'**
  String get paywallHeadlineDefault;

  /// No description provided for @paywallHeadlineDocuments.
  ///
  /// In en, this message translates to:
  /// **'You have used your {total} free documents this month'**
  String paywallHeadlineDocuments(int total);

  /// No description provided for @paywallHeadlineSignature.
  ///
  /// In en, this message translates to:
  /// **'Get signed approvals on the spot'**
  String get paywallHeadlineSignature;

  /// No description provided for @paywallHeadlineLogo.
  ///
  /// In en, this message translates to:
  /// **'Put your own logo on every document'**
  String get paywallHeadlineLogo;

  /// No description provided for @paywallHeadlineCsv.
  ///
  /// In en, this message translates to:
  /// **'Export your books in one tap'**
  String get paywallHeadlineCsv;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited invoices and quotes, your branding, signed approvals, and clean exports for your accountant.'**
  String get paywallSubtitle;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get choosePlan;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get planAnnual;

  /// No description provided for @planMonthlyCaption.
  ///
  /// In en, this message translates to:
  /// **'per month, cancel anytime'**
  String get planMonthlyCaption;

  /// No description provided for @planAnnualCaption.
  ///
  /// In en, this message translates to:
  /// **'per year · 7-day free trial'**
  String get planAnnualCaption;

  /// No description provided for @planSaveBadge.
  ///
  /// In en, this message translates to:
  /// **'SAVE 33%'**
  String get planSaveBadge;

  /// No description provided for @startFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Start 7-day free trial'**
  String get startFreeTrial;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @plansUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plans are unavailable right now. Check your connection.'**
  String get plansUnavailable;

  /// No description provided for @plansLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Plans could not be loaded. Check your connection and try again.'**
  String get plansLoadFailed;

  /// No description provided for @welcomeToPro.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pro. Everything is unlocked.'**
  String get welcomeToPro;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed. {error}'**
  String purchaseFailed(String error);

  /// No description provided for @purchasesRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get purchasesRestored;

  /// No description provided for @noSubscriptionFound.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found for this account.'**
  String get noSubscriptionFound;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed. {error}'**
  String restoreFailed(String error);

  /// No description provided for @subscriptionLegal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel anytime in your store account.'**
  String get subscriptionLegal;

  /// No description provided for @pickClientBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Pick a client before saving.'**
  String get pickClientBeforeSaving;

  /// No description provided for @pickClientBeforePdf.
  ///
  /// In en, this message translates to:
  /// **'Pick a client before generating the PDF.'**
  String get pickClientBeforePdf;

  /// No description provided for @pickClientBeforePrint.
  ///
  /// In en, this message translates to:
  /// **'Pick a client before printing.'**
  String get pickClientBeforePrint;

  /// No description provided for @documentSaved.
  ///
  /// In en, this message translates to:
  /// **'{number} saved'**
  String documentSaved(String number);

  /// No description provided for @pdfFailed.
  ///
  /// In en, this message translates to:
  /// **'PDF could not be generated. {error}'**
  String pdfFailed(String error);

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeStatus;

  /// No description provided for @markAsStatus.
  ///
  /// In en, this message translates to:
  /// **'Mark as {status}'**
  String markAsStatus(String status);

  /// No description provided for @clientSection.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get clientSection;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// No description provided for @issueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get issueDate;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get validUntil;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @lineItems.
  ///
  /// In en, this message translates to:
  /// **'Line items'**
  String get lineItems;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @signatureSection.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signatureSection;

  /// No description provided for @notesAndTerms.
  ///
  /// In en, this message translates to:
  /// **'Notes & terms'**
  String get notesAndTerms;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes visible on the document'**
  String get notesLabel;

  /// No description provided for @paymentTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get paymentTermsLabel;

  /// No description provided for @quickAddClient.
  ///
  /// In en, this message translates to:
  /// **'Quick add client'**
  String get quickAddClient;

  /// No description provided for @clientOrCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Client or company name'**
  String get clientOrCompanyName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @billedTo.
  ///
  /// In en, this message translates to:
  /// **'Billed to'**
  String get billedTo;

  /// No description provided for @selectClient.
  ///
  /// In en, this message translates to:
  /// **'Select a client'**
  String get selectClient;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeItem;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vat;

  /// No description provided for @itemTotals.
  ///
  /// In en, this message translates to:
  /// **'{excl} excl. · {incl} incl.'**
  String itemTotals(String excl, String incl);

  /// No description provided for @subtotalExclVat.
  ///
  /// In en, this message translates to:
  /// **'Subtotal excl. VAT'**
  String get subtotalExclVat;

  /// No description provided for @vatLine.
  ///
  /// In en, this message translates to:
  /// **'VAT {rate} %'**
  String vatLine(String rate);

  /// No description provided for @totalInclVat.
  ///
  /// In en, this message translates to:
  /// **'Total incl. VAT'**
  String get totalInclVat;

  /// No description provided for @clientSignature.
  ///
  /// In en, this message translates to:
  /// **'Client signature'**
  String get clientSignature;

  /// No description provided for @signaturePrompt.
  ///
  /// In en, this message translates to:
  /// **'Capture the client’s approval on screen. The signature is embedded at the bottom of the PDF.'**
  String get signaturePrompt;

  /// No description provided for @signAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign again'**
  String get signAgain;

  /// No description provided for @signNow.
  ///
  /// In en, this message translates to:
  /// **'Sign now'**
  String get signNow;

  /// No description provided for @signBelow.
  ///
  /// In en, this message translates to:
  /// **'Sign below'**
  String get signBelow;

  /// No description provided for @signSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Hand the device to your client — read and approved.'**
  String get signSheetHint;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @attachSignature.
  ///
  /// In en, this message translates to:
  /// **'Attach signature'**
  String get attachSignature;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @buildingPdf.
  ///
  /// In en, this message translates to:
  /// **'Building PDF…'**
  String get buildingPdf;

  /// No description provided for @previewAndShare.
  ///
  /// In en, this message translates to:
  /// **'Preview & share'**
  String get previewAndShare;

  /// No description provided for @livePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get livePreview;

  /// No description provided for @livePreviewMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a client to see the PDF update here as you edit.'**
  String get livePreviewMessage;

  /// No description provided for @clientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientsTitle;

  /// No description provided for @searchClients.
  ///
  /// In en, this message translates to:
  /// **'Search clients'**
  String get searchClients;

  /// No description provided for @noClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get noClientsTitle;

  /// No description provided for @noClientsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first client to start invoicing.'**
  String get noClientsMessage;

  /// No description provided for @newClient.
  ///
  /// In en, this message translates to:
  /// **'New client'**
  String get newClient;

  /// No description provided for @editClient.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get editClient;

  /// No description provided for @deleteClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteClientTitle(String name);

  /// No description provided for @deleteClientBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the client from this device. Existing documents keep their details.'**
  String get deleteClientBody;

  /// No description provided for @clientName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get clientName;

  /// No description provided for @clientCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get clientCompany;

  /// No description provided for @clientNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get clientNotes;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @documentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No documents} =1{1 document} other{{count} documents}}'**
  String documentsCount(int count);

  /// No description provided for @pdfInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'INVOICE'**
  String get pdfInvoiceTitle;

  /// No description provided for @pdfQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'QUOTE'**
  String get pdfQuoteTitle;

  /// No description provided for @pdfContinued.
  ///
  /// In en, this message translates to:
  /// **'{title} {number} (continued)'**
  String pdfContinued(String title, String number);

  /// No description provided for @pdfBilledTo.
  ///
  /// In en, this message translates to:
  /// **'BILLED TO'**
  String get pdfBilledTo;

  /// No description provided for @pdfIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get pdfIssueDate;

  /// No description provided for @pdfDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get pdfDueDate;

  /// No description provided for @pdfValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get pdfValidUntil;

  /// No description provided for @pdfStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get pdfStatus;

  /// No description provided for @pdfNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get pdfNumber;

  /// No description provided for @pdfDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get pdfDescription;

  /// No description provided for @pdfQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get pdfQty;

  /// No description provided for @pdfUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get pdfUnitPrice;

  /// No description provided for @pdfVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get pdfVat;

  /// No description provided for @pdfTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pdfTotal;

  /// No description provided for @pdfSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal excl. VAT'**
  String get pdfSubtotal;

  /// No description provided for @pdfDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get pdfDiscount;

  /// No description provided for @pdfNetTotal.
  ///
  /// In en, this message translates to:
  /// **'Net excl. VAT'**
  String get pdfNetTotal;

  /// No description provided for @pdfVatRecap.
  ///
  /// In en, this message translates to:
  /// **'VAT breakdown'**
  String get pdfVatRecap;

  /// No description provided for @pdfBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get pdfBase;

  /// No description provided for @pdfTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total incl. VAT'**
  String get pdfTotalDue;

  /// No description provided for @pdfNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get pdfNotes;

  /// No description provided for @pdfPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get pdfPaymentTerms;

  /// No description provided for @pdfBankDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank details'**
  String get pdfBankDetails;

  /// No description provided for @pdfSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get pdfSignature;

  /// No description provided for @pdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pdfPage(int current, int total);

  /// No description provided for @pdfDefaultPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment due within 30 days of the invoice date. Late payment triggers interest at three times the legal rate plus a EUR 40 recovery fee.'**
  String get pdfDefaultPaymentTerms;

  /// No description provided for @clientManagement.
  ///
  /// In en, this message translates to:
  /// **'Client Management'**
  String get clientManagement;

  /// No description provided for @noClientsShort.
  ///
  /// In en, this message translates to:
  /// **'Add your first client.'**
  String get noClientsShort;

  /// No description provided for @selectClientMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a client on the left to view their profile.'**
  String get selectClientMessage;

  /// No description provided for @noEmailOnFile.
  ///
  /// In en, this message translates to:
  /// **'No email on file'**
  String get noEmailOnFile;

  /// No description provided for @clientProfile.
  ///
  /// In en, this message translates to:
  /// **'Client profile'**
  String get clientProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @deleteClient.
  ///
  /// In en, this message translates to:
  /// **'Delete client'**
  String get deleteClient;

  /// No description provided for @addClient.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get addClient;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @enterNameOrCompany.
  ///
  /// In en, this message translates to:
  /// **'Enter a name or company.'**
  String get enterNameOrCompany;

  /// No description provided for @pdfAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get pdfAmountDue;

  /// No description provided for @pdfTotalExcl.
  ///
  /// In en, this message translates to:
  /// **'Total excl.'**
  String get pdfTotalExcl;

  /// No description provided for @pdfRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get pdfRate;

  /// No description provided for @pdfBaseExcl.
  ///
  /// In en, this message translates to:
  /// **'Base excl.'**
  String get pdfBaseExcl;

  /// No description provided for @pdfVatAmount.
  ///
  /// In en, this message translates to:
  /// **'VAT amount'**
  String get pdfVatAmount;

  /// No description provided for @pdfVatSummary.
  ///
  /// In en, this message translates to:
  /// **'VAT summary'**
  String get pdfVatSummary;

  /// No description provided for @pdfDiscountRate.
  ///
  /// In en, this message translates to:
  /// **'Discount ({rate} %)'**
  String pdfDiscountRate(String rate);

  /// No description provided for @pdfTotalInclUpper.
  ///
  /// In en, this message translates to:
  /// **'TOTAL incl. VAT'**
  String get pdfTotalInclUpper;

  /// No description provided for @pdfQuoteApproval.
  ///
  /// In en, this message translates to:
  /// **'Client approval — sign to accept this quote.'**
  String get pdfQuoteApproval;

  /// No description provided for @pdfThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your business.'**
  String get pdfThankYou;

  /// No description provided for @pdfSignedOn.
  ///
  /// In en, this message translates to:
  /// **'Signed on {date}'**
  String pdfSignedOn(String date);

  /// No description provided for @pdfSignaturePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Signature — read and approved'**
  String get pdfSignaturePlaceholder;

  /// No description provided for @pdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {current} / {total}'**
  String pdfPageOf(int current, int total);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'fr':
      return L10nFr();
  }

  throw FlutterError(
      'L10n.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
