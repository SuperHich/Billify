
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:signature/signature.dart';

import '../l10n/l10n_ext.dart';
import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../services/paywall_service.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/adaptive_layout_helper.dart';
import '../widgets/common.dart';
import 'paywall_screen.dart';

class InvoiceEditorScreen extends ConsumerStatefulWidget {
  const InvoiceEditorScreen({super.key, required this.invoice});

  final Invoice invoice;

  @override
  ConsumerState<InvoiceEditorScreen> createState() =>
      _InvoiceEditorScreenState();
}

class _InvoiceEditorScreenState extends ConsumerState<InvoiceEditorScreen> {
  bool _busy = false;

  InvoiceEditorNotifier get _editor =>
      ref.read(invoiceEditorProvider(widget.invoice).notifier);

  Invoice get _current => ref.read(invoiceEditorProvider(widget.invoice));

  // -- Actions --------------------------------------------------------------

  Future<bool> _save({bool silent = false}) async {
    final l = context.l10n;
    final invoice = _current;
    if (invoice.clientId.isEmpty) {
      _toast(l.pickClientBeforeSaving);
      return false;
    }
    final ok = await ref.read(invoiceListProvider.notifier).save(invoice);
    if (!ok) {
      if (mounted) {
        await PaywallScreen.present(context,
            trigger: ProFeature.unlimitedDocuments);
      }
      return false;
    }
    if (!silent) _toast(l.documentSaved(invoice.number));
    return true;
  }

  Future<void> _previewAndShare() async {
    final l = context.l10n;
    if (!await _save(silent: true)) return;

    final invoice = _current;
    final client = ref.read(clientByIdProvider(invoice.clientId));
    if (client == null) {
      _toast(l.pickClientBeforePdf);
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(pdfServiceProvider).share(
            invoice: invoice,
            client: client,
            company: ref.read(companyProvider),
            l10n: l,
          );
    } catch (e) {
      _toast(l.pdfFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _print() async {
    final l = context.l10n;
    final invoice = _current;
    final client = ref.read(clientByIdProvider(invoice.clientId));
    if (client == null) {
      _toast(l.pickClientBeforePrint);
      return;
    }
    await ref.read(pdfServiceProvider).printDocument(
          invoice: invoice,
          client: client,
          company: ref.read(companyProvider),
          l10n: l,
        );
  }

  Future<void> _captureSignature() async {
    final gate = ref.read(paywallServiceProvider).canUse(ProFeature.signature);
    if (!gate.allowed) {
      await PaywallScreen.present(context, trigger: ProFeature.signature);
      if (!ref.read(paywallServiceProvider).canUse(ProFeature.signature).allowed) {
        return;
      }
    }
    if (!mounted) return;

    final bytes = await showModalBottomSheet<Uint8List?>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const SignatureSheet(),
    );
    if (bytes != null) _editor.setSignature(bytes);
  }

  Future<void> _pickDate({required bool isIssue}) async {
    final invoice = _current;
    final initial = isIssue ? invoice.issueDate : invoice.dueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 3),
      lastDate: DateTime(initial.year + 5),
    );
    if (picked == null) return;
    if (isIssue) {
      _editor.setIssueDate(picked);
    } else {
      _editor.setDueDate(picked);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // -- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final invoice = ref.watch(invoiceEditorProvider(widget.invoice));
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final client = ref.watch(clientByIdProvider(invoice.clientId));
    final company = ref.watch(companyProvider);
    final l = context.l10n;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(invoice.number),
        actions: [
          IconButton(
            tooltip: l.print,
            onPressed: _print,
            icon: const Icon(Icons.print_outlined),
          ),
          PopupMenuButton<InvoiceStatus>(
            tooltip: l.changeStatus,
            icon: const Icon(Icons.more_vert),
            onSelected: _editor.setStatus,
            itemBuilder: (context) => [
              for (final status in InvoiceStatus.values
                  .where((s) => s != InvoiceStatus.overdue))
                PopupMenuItem(
                  value: status,
                  child: Row(
                    children: [
                      StatusBadge(status: status, dense: true),
                      const SizedBox(width: 10),
                      Text(l.markAsStatus(status.label(l).toLowerCase())),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: AdaptiveLayoutBuilder(
        mobile: (context) => SafeArea(
          bottom: false,
          child: _buildForm(invoice, bottomInset),
        ),
        desktop: (context) => Row(
          children: [
            Expanded(
              flex: 5,
              child: SafeArea(
                bottom: false,
                right: false,
                child: _buildForm(invoice, bottomInset),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              flex: 4,
              child: SafeArea(
                bottom: false,
                left: false,
                child: _PdfPreviewPane(
                  invoice: invoice,
                  client: client,
                  company: company,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _ActionBar(
        busy: _busy,
        total: invoice.totalTTC,
        onSaveDraft: () async {
          if (await _save()) {
            if (mounted) Navigator.of(context).pop();
          }
        },
        onShare: _previewAndShare,
      ),
    );
  }

  Widget _buildForm(Invoice invoice, double bottomInset) {
    final l = context.l10n;
    return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(16, 12, 16, 160 + bottomInset),
          children: [
            _DocumentTypeSelector(
              type: invoice.type,
              onChanged: _editor.setType,
            ),
            const SizedBox(height: 18),
            SectionLabel(l.clientSection),
            const SizedBox(height: 10),
            _ClientSelector(
              selectedId: invoice.clientId,
              onSelected: _editor.setClient,
            ),
            const SizedBox(height: 18),
            SectionLabel(l.dates),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _DateTile(
                    label: l.issueDate,
                    date: invoice.issueDate,
                    onTap: () => _pickDate(isIssue: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateTile(
                    label: invoice.type == DocumentType.quote
                        ? l.validUntil
                        : l.dueDate,
                    date: invoice.dueDate,
                    onTap: () => _pickDate(isIssue: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SectionLabel(
              l.lineItems,
              trailing: TextButton.icon(
                onPressed: _editor.addItem,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l.addItem),
              ),
            ),
            const SizedBox(height: 4),
            for (final item in invoice.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ItemCard(
                  key: ValueKey(item.id),
                  item: item,
                  onChanged: _editor.updateItem,
                  onRemove: invoice.items.length > 1
                      ? () => _editor.removeItem(item.id)
                      : null,
                ),
              ),
            const SizedBox(height: 10),
            _TotalsCard(invoice: invoice),
            const SizedBox(height: 22),
            SectionLabel(l.signatureSection),
            const SizedBox(height: 10),
            _SignatureCard(
              invoice: invoice,
              onCapture: _captureSignature,
              onClear: () => _editor.setSignature(null),
            ),
            const SizedBox(height: 22),
            SectionLabel(l.notesAndTerms),
            const SizedBox(height: 10),
            TextFormField(
              initialValue: invoice.notes,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.notesLabel,
                alignLabelWithHint: true,
              ),
              onChanged: _editor.setNotes,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: invoice.paymentTerms,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l.paymentTermsLabel,
                alignLabelWithHint: true,
              ),
              onChanged: _editor.setPaymentTerms,
            ),
          ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _DocumentTypeSelector extends StatelessWidget {
  const _DocumentTypeSelector({required this.type, required this.onChanged});

  final DocumentType type;
  final ValueChanged<DocumentType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SegmentedButton<DocumentType>(
      segments: [
        ButtonSegment(
          value: DocumentType.invoice,
          label: Text(l.docTypeInvoice),
          icon: const Icon(Icons.description_outlined, size: 18),
        ),
        ButtonSegment(
          value: DocumentType.quote,
          label: Text(l.docTypeQuote),
          icon: const Icon(Icons.request_quote_outlined, size: 18),
        ),
      ],
      selected: {type},
      showSelectedIcon: false,
      onSelectionChanged: (values) => onChanged(values.first),
    );
  }
}

class _ClientSelector extends ConsumerWidget {
  const _ClientSelector({required this.selectedId, required this.onSelected});

  final String selectedId;
  final ValueChanged<String> onSelected;

  Future<void> _quickAdd(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final controller = TextEditingController();
    final client = await showDialog<Client>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.quickAddClient),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l.clientOrCompanyName),
          onSubmitted: (_) => Navigator.pop(ctx),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              final created =
                  await ref.read(clientListProvider.notifier).quickAdd(name);
              if (ctx.mounted) Navigator.pop(ctx, created);
            },
            child: Text(l.add),
          ),
        ],
      ),
    );
    if (client != null) onSelected(client.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientListProvider);
    final value = clients.any((c) => c.id == selectedId) ? selectedId : null;
    final l = context.l10n;

    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l.billedTo,
              prefixIcon: const Icon(Icons.person_outline, size: 20),
            ),
            hint: Text(l.selectClient),
            items: [
              for (final client in clients)
                DropdownMenuItem(
                  value: client.id,
                  child: Text(client.displayName,
                      overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) {
              if (id != null) onSelected(id);
            },
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 52,
          width: 52,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => _quickAdd(context, ref),
            child: const Icon(Icons.person_add_alt_1_outlined, size: 20),
          ),
        ),
      ],
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(
          context.day(date),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ItemCard extends StatefulWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.onChanged,
    this.onRemove,
  });

  final InvoiceItem item;
  final ValueChanged<InvoiceItem> onChanged;
  final VoidCallback? onRemove;

  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  late final TextEditingController _description =
      TextEditingController(text: widget.item.description);
  late final TextEditingController _quantity =
      TextEditingController(text: _fmtNum(widget.item.quantity));
  late final TextEditingController _price =
      TextEditingController(text: _fmtNum(widget.item.unitPrice));

  static String _fmtNum(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';

  static double _parse(String raw) =>
      double.tryParse(raw.replaceAll(',', '.').trim()) ?? 0;

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final l = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _description,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l.description,
                      isDense: true,
                    ),
                    onChanged: (value) =>
                        widget.onChanged(item.copyWith(description: value)),
                  ),
                ),
                if (widget.onRemove != null)
                  IconButton(
                    tooltip: l.removeItem,
                    onPressed: widget.onRemove,
                    icon: const Icon(Icons.close, size: 18),
                    color: AppColors.slate,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _quantity,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration:
                        InputDecoration(labelText: l.qty, isDense: true),
                    onChanged: (value) => widget
                        .onChanged(item.copyWith(quantity: _parse(value))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l.unitPrice,
                      isDense: true,
                      prefixText: '$kCurrencySymbol ',
                    ),
                    onChanged: (value) => widget
                        .onChanged(item.copyWith(unitPrice: _parse(value))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<VatRate>(
                    initialValue: item.vatRate,
                    isExpanded: true,
                    decoration:
                        InputDecoration(labelText: l.vat, isDense: true),
                    items: [
                      for (final rate in VatRate.values)
                        DropdownMenuItem(
                            value: rate, child: Text(rate.label(l))),
                    ],
                    onChanged: (rate) {
                      if (rate != null) {
                        widget.onChanged(item.copyWith(vatRate: rate));
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                l.itemTotals(
                  context.money(item.totalHT),
                  context.money(item.totalTTC),
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row(context, l.subtotalExclVat,
                context.money(invoice.subtotalHT)),
            for (final entry in invoice.vatBreakdown.entries)
              _row(
                context,
                l.vatLine(NumberFormat.decimalPattern(l.localeName)
                    .format(entry.key)),
                context.money(entry.value),
              ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l.totalInclVat,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15),
                ),
                Text(
                  context.money(invoice.totalTTC),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.slate)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SignatureCard extends ConsumerWidget {
  const _SignatureCard({
    required this.invoice,
    required this.onCapture,
    required this.onClear,
  });

  final Invoice invoice;
  final VoidCallback onCapture;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(proStatusProvider);
    final l = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.draw_outlined,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.clientSignature,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (!isPro) const ProChip(),
              ],
            ),
            const SizedBox(height: 10),
            if (invoice.isSigned)
              Container(
                height: 110,
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Image.memory(invoice.signaturePngBytes!,
                    fit: BoxFit.contain),
              )
            else
              Text(
                l.signaturePrompt,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.slate),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCapture,
                    icon: Icon(
                      invoice.isSigned ? Icons.refresh : Icons.edit_outlined,
                      size: 18,
                    ),
                    label: Text(invoice.isSigned ? l.signAgain : l.signNow),
                  ),
                ),
                if (invoice.isSigned) ...[
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    onPressed: onClear,
                    icon: const Icon(Icons.delete_outline, size: 20),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.busy,
    required this.total,
    required this.onSaveDraft,
    required this.onShare,
  });

  final bool busy;
  final double total;
  final VoidCallback onSaveDraft;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onSaveDraft,
                  child: Text(l.saveDraft),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: busy ? null : onShare,
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.ios_share, size: 18),
                  label: Text(busy ? l.buildingPdf : l.previewAndShare),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live PDF preview shown alongside the form on tablet/desktop. Rebuilds
/// whenever the invoice, client or company data changes, via a [ValueKey]
/// derived from their encoded content — the `printing` package regenerates
/// the preview whenever it sees a new [PdfPreview] widget instance.
class _PdfPreviewPane extends ConsumerWidget {
  const _PdfPreviewPane({
    required this.invoice,
    required this.client,
    required this.company,
  });

  final Invoice invoice;
  final Client? client;
  final CompanyProfile company;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = this.client;
    final l = context.l10n;
    if (client == null) {
      return EmptyState(
        icon: Icons.picture_as_pdf_outlined,
        title: l.livePreview,
        message: l.livePreviewMessage,
      );
    }

    return ColoredBox(
      color: AppColors.surfaceLight,
      child: PdfPreview(
        // The locale is part of the key so switching language regenerates
        // the preview instead of showing the previous language's PDF.
        key: ValueKey(
            '${invoice.encode()}|${client.encode()}|${company.encode()}|${l.localeName}'),
        build: (format) => ref.read(pdfServiceProvider).build(
              invoice: invoice,
              client: client,
              company: company,
              l10n: l,
            ),
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        allowPrinting: false,
        allowSharing: false,
        useActions: false,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Signature capture sheet
// ---------------------------------------------------------------------------

class SignatureSheet extends StatefulWidget {
  const SignatureSheet({super.key});

  @override
  State<SignatureSheet> createState() => _SignatureSheetState();
}

class _SignatureSheetState extends State<SignatureSheet> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 2.6,
    penColor: AppColors.navy,
    exportBackgroundColor: const Color(0x00FFFFFF),
    exportPenColor: AppColors.navy,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_controller.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final bytes = await _controller.toPngBytes(height: 320, width: 900);
    if (mounted) Navigator.pop(context, bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SectionLabel(l.signBelow),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.signSheetHint,
                style: const TextStyle(fontSize: 12, color: AppColors.slate),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              clipBehavior: Clip.antiAlias,
              child: Signature(
                controller: _controller,
                height: 240,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(_controller.clear),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l.clear),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _confirm,
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(l.attachSignature),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
