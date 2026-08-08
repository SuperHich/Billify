// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Billify';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get navClients => 'Clients';

  @override
  String get navSettings => 'Settings';

  @override
  String get goPro => 'Go Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get upgradeBadge => 'UPGRADE';

  @override
  String get docTypeInvoice => 'Invoice';

  @override
  String get docTypeQuote => 'Quote';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusSent => 'Sent';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get filterAll => 'All';

  @override
  String get filterDrafts => 'Drafts';

  @override
  String get filterSent => 'Sent';

  @override
  String get filterPaid => 'Paid';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get filterQuotes => 'Quotes';

  @override
  String vatRateLabel(String rate) {
    return '$rate %';
  }

  @override
  String get newDocument => 'New document';

  @override
  String get invoiceSubtitle => 'Request payment from a client';

  @override
  String get quoteSubtitle => 'Send an estimate for approval';

  @override
  String get recentInvoices => 'Recent invoices';

  @override
  String get seeAll => 'See all';

  @override
  String get noDocumentsTitle => 'No documents yet';

  @override
  String get noDocumentsMessage =>
      'Create your first invoice or quote — it takes about a minute.';

  @override
  String get metricRevenueThisMonth => 'Revenue this month';

  @override
  String metricRevenueThisYear(String amount) {
    return '$amount this year';
  }

  @override
  String get metricUnpaidInvoices => 'Unpaid invoices';

  @override
  String metricPending(int count) {
    return '$count pending';
  }

  @override
  String metricPendingOverdue(int pending, int overdue) {
    return '$pending pending · $overdue overdue';
  }

  @override
  String get metricActiveQuotes => 'Active quotes';

  @override
  String metricAwaitingApproval(int count) {
    return '$count awaiting approval';
  }

  @override
  String get quotaExhausted =>
      'Free limit reached. Upgrade for unlimited documents.';

  @override
  String quotaRemaining(int remaining, int total) {
    return '$remaining of $total free documents left this month.';
  }

  @override
  String get noClient => 'No client';

  @override
  String deleteDocumentTitle(String number) {
    return 'Delete $number?';
  }

  @override
  String get deleteDocumentBodyUndo =>
      'This removes the document from this device. You can undo right after.';

  @override
  String get deleteDocumentBody =>
      'This removes the document from this device.';

  @override
  String get keep => 'Keep';

  @override
  String get delete => 'Delete';

  @override
  String documentDeleted(String number) {
    return '$number deleted';
  }

  @override
  String get undo => 'Undo';

  @override
  String markAs(String number) {
    return 'Mark $number as';
  }

  @override
  String get convertToInvoice => 'Convert to invoice';

  @override
  String get allInvoicesTitle => 'All Invoices List';

  @override
  String get noMatchingTitle => 'No matching documents';

  @override
  String get noMatchingMessage => 'Try a different search term or filter.';

  @override
  String get searchHint => 'Search by number or client';

  @override
  String get colInvoiceNumber => 'INV #';

  @override
  String get colClient => 'CLIENT';

  @override
  String get colAmount => 'AMOUNT';

  @override
  String get colDate => 'DATE';

  @override
  String get colDueDate => 'DUE DATE';

  @override
  String get colStatus => 'STATUS';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get companySection => 'Company';

  @override
  String get addCompanyDetails =>
      'Add your company details for invoices and quotes';

  @override
  String get paymentDetails => 'Payment details';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get notSet => 'Not set';

  @override
  String get billifyPro => 'Billify Pro';

  @override
  String get upgradeToPro => 'Upgrade to Pro';

  @override
  String get proActiveSubtitle => 'Unlimited documents, signatures & branding.';

  @override
  String get proUpsellSubtitle => 'Unlimited invoices, signatures, CSV export.';

  @override
  String get companyDetails => 'Company details';

  @override
  String get companyName => 'Company name';

  @override
  String get address => 'Address';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get siret => 'SIRET / company number';

  @override
  String get vatNumber => 'VAT number';

  @override
  String get bankDetails => 'Bank details';

  @override
  String get bankName => 'Bank name';

  @override
  String get saveCompanyDetails => 'Save company details';

  @override
  String get defaultCompanyName => 'Your Company';

  @override
  String get featureUnlimitedDocuments => 'Unlimited invoices & quotes';

  @override
  String get featureSignature => 'On-site digital signature';

  @override
  String get featureCustomLogo => 'Custom company logo & branding';

  @override
  String get featureCsvExport => 'CSV / accounting export';

  @override
  String get featureRemoveWatermark => 'No \"Made with Billify\" watermark';

  @override
  String quotaBlockedReason(int total) {
    return 'You have used all $total free documents this month.';
  }

  @override
  String featureIsPro(String feature) {
    return '$feature is a Pro feature.';
  }

  @override
  String get paywallHeadlineDefault => 'Invoice like a full studio';

  @override
  String paywallHeadlineDocuments(int total) {
    return 'You have used your $total free documents this month';
  }

  @override
  String get paywallHeadlineSignature => 'Get signed approvals on the spot';

  @override
  String get paywallHeadlineLogo => 'Put your own logo on every document';

  @override
  String get paywallHeadlineCsv => 'Export your books in one tap';

  @override
  String get paywallSubtitle =>
      'Unlimited invoices and quotes, your branding, signed approvals, and clean exports for your accountant.';

  @override
  String get choosePlan => 'Choose your plan';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planAnnual => 'Annual';

  @override
  String get planMonthlyCaption => 'per month, cancel anytime';

  @override
  String get planAnnualCaption => 'per year · 7-day free trial';

  @override
  String get planSaveBadge => 'SAVE 33%';

  @override
  String get startFreeTrial => 'Start 7-day free trial';

  @override
  String get continueLabel => 'Continue';

  @override
  String get restore => 'Restore';

  @override
  String get close => 'Close';

  @override
  String get terms => 'Terms';

  @override
  String get privacy => 'Privacy';

  @override
  String get plansUnavailable =>
      'Plans are unavailable right now. Check your connection.';

  @override
  String get plansLoadFailed =>
      'Plans could not be loaded. Check your connection and try again.';

  @override
  String get welcomeToPro => 'Welcome to Pro. Everything is unlocked.';

  @override
  String purchaseFailed(String error) {
    return 'Purchase failed. $error';
  }

  @override
  String get purchasesRestored => 'Purchases restored.';

  @override
  String get noSubscriptionFound =>
      'No active subscription found for this account.';

  @override
  String restoreFailed(String error) {
    return 'Restore failed. $error';
  }

  @override
  String get subscriptionLegal =>
      'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel anytime in your store account.';

  @override
  String get pickClientBeforeSaving => 'Pick a client before saving.';

  @override
  String get pickClientBeforePdf => 'Pick a client before generating the PDF.';

  @override
  String get pickClientBeforePrint => 'Pick a client before printing.';

  @override
  String documentSaved(String number) {
    return '$number saved';
  }

  @override
  String pdfFailed(String error) {
    return 'PDF could not be generated. $error';
  }

  @override
  String get print => 'Print';

  @override
  String get changeStatus => 'Change status';

  @override
  String markAsStatus(String status) {
    return 'Mark as $status';
  }

  @override
  String get clientSection => 'Client';

  @override
  String get dates => 'Dates';

  @override
  String get issueDate => 'Issue date';

  @override
  String get validUntil => 'Valid until';

  @override
  String get dueDate => 'Due date';

  @override
  String get lineItems => 'Line items';

  @override
  String get addItem => 'Add item';

  @override
  String get signatureSection => 'Signature';

  @override
  String get notesAndTerms => 'Notes & terms';

  @override
  String get notesLabel => 'Notes visible on the document';

  @override
  String get paymentTermsLabel => 'Payment terms';

  @override
  String get quickAddClient => 'Quick add client';

  @override
  String get clientOrCompanyName => 'Client or company name';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get billedTo => 'Billed to';

  @override
  String get selectClient => 'Select a client';

  @override
  String get description => 'Description';

  @override
  String get removeItem => 'Remove item';

  @override
  String get qty => 'Qty';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get vat => 'VAT';

  @override
  String itemTotals(String excl, String incl) {
    return '$excl excl. · $incl incl.';
  }

  @override
  String get subtotalExclVat => 'Subtotal excl. VAT';

  @override
  String vatLine(String rate) {
    return 'VAT $rate %';
  }

  @override
  String get totalInclVat => 'Total incl. VAT';

  @override
  String get clientSignature => 'Client signature';

  @override
  String get signaturePrompt =>
      'Capture the client’s approval on screen. The signature is embedded at the bottom of the PDF.';

  @override
  String get signAgain => 'Sign again';

  @override
  String get signNow => 'Sign now';

  @override
  String get signBelow => 'Sign below';

  @override
  String get signSheetHint =>
      'Hand the device to your client — read and approved.';

  @override
  String get clear => 'Clear';

  @override
  String get attachSignature => 'Attach signature';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get buildingPdf => 'Building PDF…';

  @override
  String get previewAndShare => 'Preview & share';

  @override
  String get livePreview => 'Live preview';

  @override
  String get livePreviewMessage =>
      'Pick a client to see the PDF update here as you edit.';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get searchClients => 'Search clients';

  @override
  String get noClientsTitle => 'No clients yet';

  @override
  String get noClientsMessage => 'Add your first client to start invoicing.';

  @override
  String get newClient => 'New client';

  @override
  String get editClient => 'Edit client';

  @override
  String deleteClientTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteClientBody =>
      'This removes the client from this device. Existing documents keep their details.';

  @override
  String get clientName => 'Name';

  @override
  String get clientCompany => 'Company';

  @override
  String get clientNotes => 'Notes';

  @override
  String get save => 'Save';

  @override
  String documentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'No documents',
    );
    return '$_temp0';
  }

  @override
  String get pdfInvoiceTitle => 'INVOICE';

  @override
  String get pdfQuoteTitle => 'QUOTE';

  @override
  String pdfContinued(String title, String number) {
    return '$title $number (continued)';
  }

  @override
  String get pdfBilledTo => 'BILLED TO';

  @override
  String get pdfIssueDate => 'Issue date';

  @override
  String get pdfDueDate => 'Due date';

  @override
  String get pdfValidUntil => 'Valid until';

  @override
  String get pdfStatus => 'Status';

  @override
  String get pdfNumber => 'Number';

  @override
  String get pdfDescription => 'Description';

  @override
  String get pdfQty => 'Qty';

  @override
  String get pdfUnitPrice => 'Unit price';

  @override
  String get pdfVat => 'VAT';

  @override
  String get pdfTotal => 'Total';

  @override
  String get pdfSubtotal => 'Subtotal excl. VAT';

  @override
  String get pdfDiscount => 'Discount';

  @override
  String get pdfNetTotal => 'Net excl. VAT';

  @override
  String get pdfVatRecap => 'VAT breakdown';

  @override
  String get pdfBase => 'Base';

  @override
  String get pdfTotalDue => 'Total incl. VAT';

  @override
  String get pdfNotes => 'Notes';

  @override
  String get pdfPaymentTerms => 'Payment terms';

  @override
  String get pdfBankDetails => 'Bank details';

  @override
  String get pdfSignature => 'Signature';

  @override
  String pdfPage(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get pdfDefaultPaymentTerms =>
      'Payment due within 30 days of the invoice date. Late payment triggers interest at three times the legal rate plus a EUR 40 recovery fee.';

  @override
  String get clientManagement => 'Client Management';

  @override
  String get noClientsShort => 'Add your first client.';

  @override
  String get selectClientMessage =>
      'Pick a client on the left to view their profile.';

  @override
  String get noEmailOnFile => 'No email on file';

  @override
  String get clientProfile => 'Client profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get deleteClient => 'Delete client';

  @override
  String get addClient => 'Add client';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get enterNameOrCompany => 'Enter a name or company.';

  @override
  String get pdfAmountDue => 'Amount due';

  @override
  String get pdfTotalExcl => 'Total excl.';

  @override
  String get pdfRate => 'Rate';

  @override
  String get pdfBaseExcl => 'Base excl.';

  @override
  String get pdfVatAmount => 'VAT amount';

  @override
  String get pdfVatSummary => 'VAT summary';

  @override
  String pdfDiscountRate(String rate) {
    return 'Discount ($rate %)';
  }

  @override
  String get pdfTotalInclUpper => 'TOTAL incl. VAT';

  @override
  String get pdfQuoteApproval => 'Client approval — sign to accept this quote.';

  @override
  String get pdfThankYou => 'Thank you for your business.';

  @override
  String pdfSignedOn(String date) {
    return 'Signed on $date';
  }

  @override
  String get pdfSignaturePlaceholder => 'Signature — read and approved';

  @override
  String pdfPageOf(int current, int total) {
    return 'Page $current / $total';
  }
}
