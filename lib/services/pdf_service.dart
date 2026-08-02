import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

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
  PdfService({this.locale = 'fr_FR', this.currencySymbol = '\u20AC'});

  final String locale;
  final String currencySymbol;

  pw.ThemeData? _theme;

  NumberFormat get _money =>
      NumberFormat.currency(locale: locale, symbol: currencySymbol, decimalDigits: 2);

  DateFormat get _date => DateFormat('dd/MM/yyyy', locale);

  String _fmt(double value) => _money.format(value);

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
    bool showWatermark = false,
  }) async {
    final theme = await _resolveTheme();
    final doc = pw.Document(
      title: '${invoice.type.label} ${invoice.number}',
      author: company.name,
      creator: 'Pro-Invoice PDF',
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
            ? _header(invoice, company, logo)
            : _continuationHeader(invoice),
        footer: (context) => _footer(context, company),
        build: (context) => [
          pw.SizedBox(height: 18),
          _partiesBlock(invoice, client, company),
          pw.SizedBox(height: 22),
          _itemsTable(invoice),
          pw.SizedBox(height: 16),
          _totalsBlock(invoice),
          pw.SizedBox(height: 18),
          _paymentBlock(invoice, company),
          if (invoice.notes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _notesBlock(invoice),
          ],
          pw.SizedBox(height: 20),
          _signatureBlock(invoice, company, signature),
        ],
      ),
    );

    return doc.save();
  }

  Future<void> printDocument({
    required Invoice invoice,
    required Client client,
    required CompanyProfile company,
  }) async {
    await Printing.layoutPdf(
      name: '${invoice.type.prefix}-${invoice.number}.pdf',
      onLayout: (_) => build(
        invoice: invoice,
        client: client,
        company: company,
      ),
    );
  }

  Future<void> share({
    required Invoice invoice,
    required Client client,
    required CompanyProfile company,
  }) async {
    final bytes = await build(
      invoice: invoice,
      client: client,
      company: company,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${invoice.number}.pdf',
      subject: '${invoice.type.label} ${invoice.number} — ${company.name}',
    );
  }

  // -------------------------------------------------------------------------
  // Layout fragments
  // -------------------------------------------------------------------------

  pw.Widget _header(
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
                          company.name,
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfPalette.navy,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          _companyLines(company),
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
            _documentBadge(invoice),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Container(height: 3, color: PdfPalette.primary),
      ],
    );
  }

  pw.Widget _continuationHeader(Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 8),
      margin: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfPalette.border)),
      ),
      child: pw.Text(
        '${invoice.type.label} ${invoice.number} (continued)',
        style: pw.TextStyle(
          fontSize: 9,
          color: PdfPalette.slate,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  String _companyLines(CompanyProfile company) {
    final lines = <String>[
      if (company.address.isNotEmpty) company.address.replaceAll('\n', ' · '),
      [
        if (company.phone.isNotEmpty) company.phone,
        if (company.email.isNotEmpty) company.email,
      ].join(' · '),
      [
        if (company.siret.isNotEmpty) 'SIRET ${company.siret}',
        if (company.vatNumber.isNotEmpty) 'VAT ${company.vatNumber}',
      ].join(' · '),
    ];
    return lines.where((l) => l.trim().isNotEmpty).join('\n');
  }

  pw.Widget _documentBadge(Invoice invoice) {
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
            invoice.type.label.toUpperCase(),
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
                _label('Billed to'),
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
                    if (client.vatNumber.isNotEmpty) 'VAT ${client.vatNumber}',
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
              _metaRow('Issue date', _date.format(invoice.issueDate)),
              _metaRow(
                invoice.type == DocumentType.quote ? 'Valid until' : 'Due date',
                _date.format(invoice.dueDate),
              ),
              _metaRow('Status', invoice.effectiveStatus.label),
              _metaRow('Amount due', _fmt(invoice.totalTTC), emphasise: true),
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

  pw.Widget _itemsTable(Invoice invoice) {
    const headers = ['Description', 'Qty', 'Unit price', 'VAT', 'Total excl.'];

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
              _cell(_trimNumber(item.quantity)),
              _cell(_fmt(item.unitPrice)),
              _cell(item.vatRate.label),
              _cell(_fmt(item.totalHT), bold: true),
            ],
          ),
      ],
    );
  }

  String _trimNumber(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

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

  pw.Widget _totalsBlock(Invoice invoice) {
    final rows = <pw.Widget>[
      _totalRow('Subtotal excl. VAT', _fmt(invoice.subtotalHT)),
      if (invoice.discount > 0)
        _totalRow(
          'Discount (${_trimNumber(invoice.discount)} %)',
          '-${_fmt(invoice.discountAmount)}',
        ),
      for (final entry in invoice.vatBreakdown.entries)
        _totalRow('VAT ${_trimNumber(entry.key)} %', _fmt(entry.value)),
    ];

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: _vatRecapTable(invoice)),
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
                      'TOTAL incl. VAT',
                      style: pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfPalette.white,
                      ),
                    ),
                    pw.Text(
                      _fmt(invoice.totalTTC),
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
  pw.Widget _vatRecapTable(Invoice invoice) {
    final bases = invoice.baseBreakdown;
    if (bases.isEmpty) return pw.SizedBox();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _label('VAT summary'),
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
                _cell('Rate', align: pw.TextAlign.left, bold: true),
                _cell('Base excl.', bold: true),
                _cell('VAT amount', bold: true),
              ],
            ),
            for (final entry in bases.entries)
              pw.TableRow(
                children: [
                  _cell('${_trimNumber(entry.key)} %',
                      align: pw.TextAlign.left),
                  _cell(_fmt(entry.value)),
                  _cell(_fmt(invoice.vatBreakdown[entry.key] ?? 0)),
                ],
              ),
          ],
        ),
      ],
    );
  }

  pw.Widget _paymentBlock(Invoice invoice, CompanyProfile company) {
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
                  _label('Bank details'),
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
              _label('Payment terms'),
              pw.SizedBox(height: 6),
              pw.Text(
                invoice.paymentTerms,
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

  pw.Widget _notesBlock(Invoice invoice) {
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
          _label('Notes'),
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
                ? 'Client approval — sign to accept this quote.'
                : 'Thank you for your business.',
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
                    ? 'Signed on ${_date.format(DateTime.now())}'
                    : 'Signature — read and approved',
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

  pw.Widget _footer(pw.Context context, CompanyProfile company) {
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
            'Page ${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 7.5, color: PdfPalette.slate),
          ),
        ],
      ),
    );
  }
}

/// Single reusable instance — keeps the loaded font cached for the session.
final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
