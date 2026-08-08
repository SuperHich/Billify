
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../models/invoice_model.dart';

/// Brand palette mirrored in PDF colour space.
class PdfPalette {
  const PdfPalette._();

  static const PdfColor navy = PdfColor.fromInt(0xFF0F172A);
  static const PdfColor primary = PdfColor.fromInt(0xFF2563EB);
  static const PdfColor slate = PdfColor.fromInt(0xFF64748B);
  static const PdfColor success = PdfColor.fromInt(0xFF059669);
  static const PdfColor border = PdfColor.fromInt(0xFFE2E8F0);
  static const PdfColor surface = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor white = PdfColor.fromInt(0xFFFFFFFF);
}

class PdfService {
  PdfService({this.currencySymbol = '\u20AC'});

  final String currencySymbol;

  pw.ThemeData? _theme;

  /// Every formatter and label is derived from the [L10n] handed in per call,
  /// so a document is rendered in the language that was active when it was
  /// generated \u2014 no shared mutable locale state on the service.
  NumberFormat _money(L10n l) => NumberFormat.currency(
        locale: l.localeName,
        symbol: currencySymbol,
        decimalDigits: 2,
      );

  DateFormat _dateFormat(L10n l) => DateFormat.yMd(l.localeName);

  String _fmt(L10n l, double value) => _money(l).format(value);

  String _num(L10n l, double value) =>
      NumberFormat.decimalPattern(l.localeName).format(value);

  /// Loads a Unicode-capable font once per session. Falls back to the
  /// built-in Helvetica if the font bundle cannot be resolved offline.
  Future<pw.ThemeData> _resolveTheme() async {
    if (_theme != null) return _theme!;
    try {
      _theme = pw.ThemeData.withFont(
        base: await PdfGoogleFonts.interRegular(),
        bold: await PdfGoogleFonts.interSemiBold(),
        italic: await PdfGoogleFonts.interLight(),
      );
    } catch (e) {
      debugPrint('Falling back to standard PDF fonts: $e');
      _theme = pw.ThemeData.base();
    }
    return _theme!;
  }

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  Future<Uint8List> build({
    required Invoice invoice,
    required Client client,
    required CompanyProfile company,
    required L10n l10n,
    bool showWatermark = false,
  }) async {
    final l = l10n;
    final theme = await _resolveTheme();
    final companyName =
        company.name.isEmpty ? l.defaultCompanyName : company.name;
    final doc = pw.Document(
      title: '${invoice.type.label(l)} ${invoice.number}',
      author: companyName,
      creator: 'Billify',
      theme: theme,
    );

    final logo = company.hasLogo ? pw.MemoryImage(company.logoBytes!) : null;
    final signature = invoice.isSigned
        ? pw.MemoryImage(invoice.signaturePngBytes!)
        : null;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 28),
        header: (context) => context.pageNumber == 1
            ? _header(l, invoice, company, logo)
            : _continuationHeader(l, invoice),
        footer: (context) => _footer(l, context, company),
        build: (context) => [
          pw.SizedBox(height: 18),
          _partiesBlock(l, invoice, client, company),
          pw.SizedBox(height: 22),
          _itemsTable(l, invoice),
          pw.SizedBox(height: 16),
          _totalsBlock(l, invoice),
          pw.SizedBox(height: 18),
          _paymentBlock(l, invoice, company),
          if (invoice.notes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _notesBlock(l, invoice),
          ],
          pw.SizedBox(height: 20),
          _signatureBlock(l, invoice, company, signature),
        ],
      ),
    );

    return doc.save();
  }

  Future<void> printDocument({
    required Invoice invoice,
    required Client client,
    required CompanyProfile company,
    required L10n l10n,
  }) async {
    await Printing.layoutPdf(
      name: '${invoice.type.prefix}-${invoice.number}.pdf',
      onLayout: (_) => build(
        invoice: invoice,
        client: client,
        company: company,
        l10n: l10n,
      ),
    );
  }

  Future<void> share({
    required Invoice invoice,
    required Client client,
    required CompanyProfile company,
    required L10n l10n,
  }) async {
    final bytes = await build(
      invoice: invoice,
      client: client,
      company: company,
      l10n: l10n,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${invoice.number}.pdf',
      subject:
          '${invoice.type.label(l10n)} ${invoice.number} — ${company.name}',
    );
  }

  // -------------------------------------------------------------------------
  // Layout fragments
  // -------------------------------------------------------------------------

  pw.Widget _header(
    L10n l,
    Invoice invoice,
    CompanyProfile company,
    pw.MemoryImage? logo,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Expanded(
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (logo != null) ...[
                    pw.Container(
                      width: 56,
                      height: 56,
                      child: pw.Image(logo, fit: pw.BoxFit.contain),
                    ),
                    pw.SizedBox(width: 12),
                  ],
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          company.name.isEmpty
                              ? l.defaultCompanyName
                              : company.name,
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfPalette.navy,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          _companyLines(l, company),
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            color: PdfPalette.slate,
                            lineSpacing: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 18),
            _documentBadge(l, invoice),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Container(height: 3, color: PdfPalette.primary),
      ],
    );
  }

  pw.Widget _continuationHeader(L10n l, Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 8),
      margin: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfPalette.border)),
      ),
      child: pw.Text(
        l.pdfContinued(invoice.type.label(l), invoice.number),
        style: pw.TextStyle(
          fontSize: 9,
          color: PdfPalette.slate,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  String _companyLines(L10n l, CompanyProfile company) {
    final lines = <String>[
      if (company.address.isNotEmpty) company.address.replaceAll('\n', ' · '),
      [
        if (company.phone.isNotEmpty) company.phone,
        if (company.email.isNotEmpty) company.email,
      ].join(' · '),
      [
        if (company.siret.isNotEmpty) 'SIRET ${company.siret}',
        if (company.vatNumber.isNotEmpty) '${l.pdfVat} ${company.vatNumber}',
      ].join(' · '),
    ];
    return lines.where((l) => l.trim().isNotEmpty).join('\n');
  }

  pw.Widget _documentBadge(L10n l, Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: pw.BoxDecoration(
        color: PdfPalette.navy,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            invoice.type == DocumentType.quote
                ? l.pdfQuoteTitle
                : l.pdfInvoiceTitle,
            style: pw.TextStyle(
              fontSize: 15,
              letterSpacing: 2,
              fontWeight: pw.FontWeight.bold,
              color: PdfPalette.white,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            invoice.number,
            style: const pw.TextStyle(fontSize: 10, color: PdfPalette.border),
          ),
        ],
      ),
    );
  }

  pw.Widget _partiesBlock(
    L10n l,
    Invoice invoice,
    Client client,
    CompanyProfile company,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 3,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfPalette.surface,
              borderRadius: pw.BorderRadius.circular(10),
              border: pw.Border.all(color: PdfPalette.border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _label(l.pdfBilledTo),
                pw.SizedBox(height: 6),
                pw.Text(
                  client.displayName,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfPalette.navy,
                  ),
                ),
                if (client.company.isNotEmpty && client.name.isNotEmpty)
                  pw.Text(
                    client.name,
                    style: const pw.TextStyle(
                        fontSize: 9, color: PdfPalette.slate),
                  ),
                pw.SizedBox(height: 4),
                pw.Text(
                  [
                    if (client.address.isNotEmpty) client.address,
                    if (client.email.isNotEmpty) client.email,
                    if (client.phone.isNotEmpty) client.phone,
                    if (client.vatNumber.isNotEmpty)
                      '${l.pdfVat} ${client.vatNumber}',
                  ].join('\n'),
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfPalette.slate,
                    lineSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          flex: 2,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _metaRow(
                  l.pdfIssueDate, _dateFormat(l).format(invoice.issueDate)),
              _metaRow(
                invoice.type == DocumentType.quote
                    ? l.pdfValidUntil
                    : l.pdfDueDate,
                _dateFormat(l).format(invoice.dueDate),
              ),
              _metaRow(l.pdfStatus, invoice.effectiveStatus.label(l)),
              _metaRow(l.pdfAmountDue, _fmt(l, invoice.totalTTC),
                  emphasise: true),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _label(String text) => pw.Text(
        text.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 7.5,
          letterSpacing: 1.2,
          fontWeight: pw.FontWeight.bold,
          color: PdfPalette.primary,
        ),
      );

  pw.Widget _metaRow(String label, String value, {bool emphasise = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 9, color: PdfPalette.slate),
          ),
          pw.SizedBox(width: 8),
          pw.Text(
            value,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(
              fontSize: emphasise ? 11 : 9,
              fontWeight: pw.FontWeight.bold,
              color: emphasise ? PdfPalette.primary : PdfPalette.navy,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _itemsTable(L10n l, Invoice invoice) {
    final headers = [
      l.pdfDescription,
      l.pdfQty,
      l.pdfUnitPrice,
      l.pdfVat,
      l.pdfTotalExcl,
    ];

    return pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(4.4),
        1: pw.FlexColumnWidth(0.9),
        2: pw.FlexColumnWidth(1.5),
        3: pw.FlexColumnWidth(1.0),
        4: pw.FlexColumnWidth(1.6),
      },
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfPalette.border),
        bottom: pw.BorderSide(color: PdfPalette.border),
      ),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfPalette.navy),
          children: [
            for (var i = 0; i < headers.length; i++)
              pw.Padding(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                child: pw.Text(
                  headers[i],
                  textAlign: i == 0 ? pw.TextAlign.left : pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    letterSpacing: 0.6,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfPalette.white,
                  ),
                ),
              ),
          ],
        ),
        for (final item in invoice.items)
          pw.TableRow(
            children: [
              _cell(item.description.isEmpty ? '—' : item.description,
                  align: pw.TextAlign.left, bold: true),
              _cell(_num(l, item.quantity)),
              _cell(_fmt(l, item.unitPrice)),
              _cell(item.vatRate.label(l)),
              _cell(_fmt(l, item.totalHT), bold: true),
            ],
          ),
      ],
    );
  }

  pw.Widget _cell(
    String text, {
    pw.TextAlign align = pw.TextAlign.right,
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 9.5,
          color: PdfPalette.navy,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _totalsBlock(L10n l, Invoice invoice) {
    final rows = <pw.Widget>[
      _totalRow(l.pdfSubtotal, _fmt(l, invoice.subtotalHT)),
      if (invoice.discount > 0)
        _totalRow(
          l.pdfDiscountRate(_num(l, invoice.discount)),
          '-${_fmt(l, invoice.discountAmount)}',
        ),
      for (final entry in invoice.vatBreakdown.entries)
        _totalRow(l.vatLine(_num(l, entry.key)), _fmt(l, entry.value)),
    ];

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: _vatRecapTable(l, invoice)),
        pw.SizedBox(width: 16),
        pw.Container(
          width: 232,
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: PdfPalette.surface,
            borderRadius: pw.BorderRadius.circular(10),
            border: pw.Border.all(color: PdfPalette.border),
          ),
          child: pw.Column(
            children: [
              ...rows,
              pw.SizedBox(height: 6),
              pw.Container(height: 1, color: PdfPalette.border),
              pw.SizedBox(height: 10),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration: pw.BoxDecoration(
                  color: PdfPalette.primary,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      l.pdfTotalInclUpper,
                      style: pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfPalette.white,
                      ),
                    ),
                    pw.Text(
                      _fmt(l, invoice.totalTTC),
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfPalette.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _totalRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 7),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 9, color: PdfPalette.slate)),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfPalette.navy,
            ),
          ),
        ],
      ),
    );
  }

  /// Legal VAT recap: base and tax amount per rate.
  pw.Widget _vatRecapTable(L10n l, Invoice invoice) {
    final bases = invoice.baseBreakdown;
    if (bases.isEmpty) return pw.SizedBox();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _label(l.pdfVatSummary),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: PdfPalette.border),
          columnWidths: const {
            0: pw.FlexColumnWidth(1),
            1: pw.FlexColumnWidth(1.4),
            2: pw.FlexColumnWidth(1.4),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfPalette.surface),
              children: [
                _cell(l.pdfRate, align: pw.TextAlign.left, bold: true),
                _cell(l.pdfBaseExcl, bold: true),
                _cell(l.pdfVatAmount, bold: true),
              ],
            ),
            for (final entry in bases.entries)
              pw.TableRow(
                children: [
                  _cell(l.vatRateLabel(_num(l, entry.key)),
                      align: pw.TextAlign.left),
                  _cell(_fmt(l, entry.value)),
                  _cell(_fmt(l, invoice.vatBreakdown[entry.key] ?? 0)),
                ],
              ),
          ],
        ),
      ],
    );
  }

  pw.Widget _paymentBlock(L10n l, Invoice invoice, CompanyProfile company) {
    final hasBank = company.iban.isNotEmpty || company.bic.isNotEmpty;

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (hasBank)
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfPalette.border),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _label(l.pdfBankDetails),
                  pw.SizedBox(height: 6),
                  if (company.bankName.isNotEmpty)
                    pw.Text(company.bankName,
                        style: pw.TextStyle(
                            fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  if (company.iban.isNotEmpty)
                    pw.Text('IBAN  ${company.iban}',
                        style: const pw.TextStyle(
                            fontSize: 9, color: PdfPalette.navy)),
                  if (company.bic.isNotEmpty)
                    pw.Text('BIC  ${company.bic}',
                        style: const pw.TextStyle(
                            fontSize: 9, color: PdfPalette.navy)),
                ],
              ),
            ),
          ),
        if (hasBank) pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _label(l.pdfPaymentTerms),
              pw.SizedBox(height: 6),
              pw.Text(
                // Stored per document, so an existing invoice keeps the exact
                // wording it was issued with; only an empty field falls back
                // to the current language's default.
                invoice.paymentTerms.trim().isEmpty
                    ? l.pdfDefaultPaymentTerms
                    : invoice.paymentTerms,
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfPalette.slate,
                  lineSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _notesBlock(L10n l, Invoice invoice) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfPalette.surface,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _label(l.pdfNotes),
          pw.SizedBox(height: 5),
          pw.Text(
            invoice.notes,
            style: const pw.TextStyle(
                fontSize: 9, color: PdfPalette.navy, lineSpacing: 2),
          ),
        ],
      ),
    );
  }

  pw.Widget _signatureBlock(
    L10n l,
    Invoice invoice,
    CompanyProfile company,
    pw.MemoryImage? signature,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Expanded(
          child: pw.Text(
            invoice.type == DocumentType.quote
                ? l.pdfQuoteApproval
                : l.pdfThankYou,
            style: const pw.TextStyle(fontSize: 8.5, color: PdfPalette.slate),
          ),
        ),
        pw.SizedBox(width: 20),
        pw.Container(
          width: 190,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Container(
                height: 62,
                width: double.infinity,
                alignment: pw.Alignment.center,
                child: signature != null
                    ? pw.Image(signature, fit: pw.BoxFit.contain)
                    : pw.SizedBox(),
              ),
              pw.Container(height: 1, color: PdfPalette.navy),
              pw.SizedBox(height: 4),
              pw.Text(
                signature != null
                    ? l.pdfSignedOn(_dateFormat(l).format(DateTime.now()))
                    : l.pdfSignaturePlaceholder,
                style: pw.TextStyle(
                  fontSize: 8,
                  color: signature != null
                      ? PdfPalette.success
                      : PdfPalette.slate,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _footer(L10n l, pw.Context context, CompanyProfile company) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 14),
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfPalette.border)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(
              company.legalFooter.isNotEmpty
                  ? company.legalFooter
                  : [
                      company.name,
                      if (company.siret.isNotEmpty) 'SIRET ${company.siret}',
                      if (company.website.isNotEmpty) company.website,
                    ].join(' · '),
              style: const pw.TextStyle(fontSize: 7.5, color: PdfPalette.slate),
            ),
          ),
          pw.Text(
            l.pdfPageOf(context.pageNumber, context.pagesCount),
            style: const pw.TextStyle(fontSize: 7.5, color: PdfPalette.slate),
          ),
        ],
      ),
    );
  }
}

/// Single reusable instance — keeps the loaded font cached for the session.
final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
