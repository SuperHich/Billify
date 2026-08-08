import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../services/paywall_service.dart';
import 'app_localizations.dart';

/// `context.l10n.someKey` instead of `L10n.of(context).someKey`.
extension L10nContext on BuildContext {
  L10n get l10n => L10n.of(this);
}

/// Display names live here rather than on the enums themselves: the enums are
/// persisted by `.name`, so their identities must stay language-independent.
extension DocumentTypeL10n on DocumentType {
  String label(L10n l) => switch (this) {
        DocumentType.invoice => l.docTypeInvoice,
        DocumentType.quote => l.docTypeQuote,
      };
}

extension InvoiceStatusL10n on InvoiceStatus {
  String label(L10n l) => switch (this) {
        InvoiceStatus.draft => l.statusDraft,
        InvoiceStatus.sent => l.statusSent,
        InvoiceStatus.accepted => l.statusAccepted,
        InvoiceStatus.paid => l.statusPaid,
        InvoiceStatus.overdue => l.statusOverdue,
      };
}

extension VatRateL10n on VatRate {
  /// 20 % / 5,5 % — the decimal separator follows the active language.
  String label(L10n l) => l.vatRateLabel(
        NumberFormat.decimalPattern(l.localeName).format(rate),
      );
}

extension InvoiceFilterL10n on InvoiceFilter {
  String label(L10n l) => switch (this) {
        InvoiceFilter.all => l.filterAll,
        InvoiceFilter.draft => l.filterDrafts,
        InvoiceFilter.sent => l.filterSent,
        InvoiceFilter.paid => l.filterPaid,
        InvoiceFilter.overdue => l.filterOverdue,
        InvoiceFilter.quotes => l.filterQuotes,
      };
}

extension ProFeatureL10n on ProFeature {
  String label(L10n l) => switch (this) {
        ProFeature.unlimitedDocuments => l.featureUnlimitedDocuments,
        ProFeature.signature => l.featureSignature,
        ProFeature.customLogo => l.featureCustomLogo,
        ProFeature.csvExport => l.featureCsvExport,
        ProFeature.removeWatermark => l.featureRemoveWatermark,
      };
}
