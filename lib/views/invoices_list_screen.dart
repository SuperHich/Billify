import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n_ext.dart';
import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/adaptive_layout_helper.dart';
import '../widgets/common.dart';
import 'dashboard_screen.dart';
import 'invoice_editor_screen.dart';

/// The full, filterable invoice/quote database. Mobile shows a searchable
/// card list; tablet and desktop switch to a dense data table, matching the
/// split-view convention used across the rest of the app on wide screens.
class InvoicesListScreen extends ConsumerWidget {
  const InvoicesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(filteredInvoicesProvider);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.allInvoicesTitle)),
      body: Column(
        children: [
          const _SearchField(),
          const _FilterBar(),
          Expanded(
            child: invoices.isEmpty
                ? EmptyState(
                    title: l.noMatchingTitle,
                    message: l.noMatchingMessage,
                  )
                : AdaptiveLayoutBuilder(
                    mobile: (_) => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: invoices.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          InvoiceTile(invoice: invoices[index]),
                    ),
                    desktop: (_) => _InvoiceDataTable(invoices: invoices),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        onChanged: (value) =>
            ref.read(searchQueryProvider.notifier).state = value,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: context.l10n.searchHint,
          prefixIcon: const Icon(Icons.search, size: 20),
        ),
      ),
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(invoiceFilterProvider);
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        itemCount: InvoiceFilter.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = InvoiceFilter.values[index];
          return FilterChip(
            selected: selected == filter,
            showCheckmark: false,
            label: Text(filter.label(context.l10n)),
            onSelected: (_) =>
                ref.read(invoiceFilterProvider.notifier).state = filter,
          );
        },
      ),
    );
  }
}

/// Dense table used on tablet/desktop: Inv #, Client, Amount, Date, Due
/// date, Status.
class _InvoiceDataTable extends ConsumerWidget {
  const _InvoiceDataTable({required this.invoices});

  final List<Invoice> invoices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _TableHeaderRow(),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: invoices.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) =>
                  _TableRow(invoice: invoices[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeaderRow extends StatelessWidget {
  const _TableHeaderRow();

  static const _style = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
    color: AppColors.slate,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(l.colInvoiceNumber, style: _style)),
          Expanded(flex: 3, child: Text(l.colClient, style: _style)),
          Expanded(flex: 2, child: Text(l.colAmount, style: _style)),
          Expanded(flex: 2, child: Text(l.colDate, style: _style)),
          Expanded(flex: 2, child: Text(l.colDueDate, style: _style)),
          Expanded(flex: 2, child: Text(l.colStatus, style: _style)),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _TableRow extends ConsumerWidget {
  const _TableRow({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.watch(clientByIdProvider(invoice.clientId));

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => InvoiceEditorScreen(invoice: invoice)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(invoice.number,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Expanded(
              flex: 3,
              child: Text(
                client?.displayName ?? context.l10n.noClient,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(context.money(invoice.totalTTC),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Expanded(flex: 2, child: Text(context.day(invoice.issueDate))),
            Expanded(flex: 2, child: Text(context.day(invoice.dueDate))),
            Expanded(
              flex: 2,
              child: StatusBadge(status: invoice.effectiveStatus, dense: true),
            ),
            SizedBox(
              width: 40,
              child: IconButton(
                tooltip: context.l10n.delete,
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l.deleteDocumentTitle(invoice.number)),
            content: Text(l.deleteDocumentBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l.keep),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l.delete),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed) {
      ref.read(invoiceListProvider.notifier).delete(invoice.id);
    }
  }
}
