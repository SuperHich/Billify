import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../services/paywall_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'invoice_editor_screen.dart';
import 'paywall_screen.dart';

/// Summary view: headline metrics, freemium quota, and a short list of the
/// most recent documents. The full, filterable list lives in
/// [InvoicesListScreen] — [onSeeAllInvoices] jumps there when the shell
/// provides tab navigation; without it (e.g. in isolation/tests) "See all"
/// simply falls back to no-op since the tile itself is already tappable.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, this.onSeeAllInvoices});

  final VoidCallback? onSeeAllInvoices;

  Future<void> _createDocument(BuildContext context, WidgetRef ref) async {
    final gate = ref.read(paywallServiceProvider).canCreateDocument();
    if (!gate.allowed) {
      await PaywallScreen.present(context, trigger: ProFeature.unlimitedDocuments);
      if (!ref.read(paywallServiceProvider).canCreateDocument().allowed) return;
    }

    if (!context.mounted) return;
    final type = await showModalBottomSheet<DocumentType>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SectionLabel('New document'),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined,
                  color: AppColors.primary),
              title: const Text('Invoice'),
              subtitle: const Text('Request payment from a client'),
              onTap: () => Navigator.pop(ctx, DocumentType.invoice),
            ),
            ListTile(
              leading: const Icon(Icons.request_quote_outlined,
                  color: AppColors.success),
              title: const Text('Quote'),
              subtitle: const Text('Send an estimate for approval'),
              onTap: () => Navigator.pop(ctx, DocumentType.quote),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (type == null || !context.mounted) return;

    final draft = await ref.read(invoiceListProvider.notifier).createDraft(type);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => InvoiceEditorScreen(invoice: draft)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(dashboardMetricsProvider);
    final invoices = ref.watch(invoiceListProvider);
    final recent = invoices.take(5).toList();
    final isPro = ref.watch(proStatusProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              titleSpacing: 20,
              title: const Text('Pro-Invoice'),
              actions: [
                if (!isPro)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton.icon(
                      onPressed: () => PaywallScreen.present(context),
                      icon: const Icon(Icons.workspace_premium_outlined,
                          size: 18),
                      label: const Text('Go Pro'),
                    ),
                  ),
              ],
            ),
            SliverToBoxAdapter(child: _MetricsRow(metrics: metrics)),
            if (!isPro) const SliverToBoxAdapter(child: _QuotaBanner()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
                child: SectionLabel(
                  'Recent invoices',
                  trailing: recent.isEmpty
                      ? null
                      : TextButton(
                          onPressed: onSeeAllInvoices,
                          child: const Text('See all'),
                        ),
                ),
              ),
            ),
            if (recent.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  title: 'No documents yet',
                  message:
                      'Create your first invoice or quote — it takes about a minute.',
                  action: FilledButton.icon(
                    onPressed: () => _createDocument(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('New document'),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                sliver: SliverList.separated(
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      InvoiceTile(invoice: recent[index]),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createDocument(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New document'),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.metrics});

  final DashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width > 720 ? (width - 64) / 3 : 208.0;

    final cards = [
      MetricCard(
        width: cardWidth,
        label: 'Revenue this month',
        value: money(metrics.revenueThisMonth),
        caption: '${money(metrics.revenueThisYear)} this year',
        icon: Icons.trending_up_rounded,
        color: AppColors.success,
      ),
      MetricCard(
        width: cardWidth,
        label: 'Unpaid invoices',
        value: money(metrics.pendingAmount),
        caption: metrics.overdueCount > 0
            ? '${metrics.pendingCount} pending · ${metrics.overdueCount} overdue'
            : '${metrics.pendingCount} pending',
        icon: Icons.hourglass_bottom_rounded,
        color: metrics.overdueCount > 0 ? AppColors.danger : AppColors.warning,
      ),
      MetricCard(
        width: cardWidth,
        label: 'Active quotes',
        value: money(metrics.activeQuotesAmount),
        caption: '${metrics.activeQuotesCount} awaiting approval',
        icon: Icons.description_outlined,
        color: AppColors.primary,
      ),
    ];

    if (width > 720) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Row(
          children: [
            for (final card in cards)
              Expanded(child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: card,
              )),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          for (final card in cards) ...[card, const SizedBox(width: 12)],
        ],
      ),
    );
  }
}

class _QuotaBanner extends ConsumerWidget {
  const _QuotaBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(invoiceListProvider); // refresh the counter after each save
    final remaining = ref.read(paywallServiceProvider).remainingFreeDocuments;
    final exhausted = remaining == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Material(
        color: (exhausted ? AppColors.danger : AppColors.primary)
            .withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => PaywallScreen.present(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  exhausted ? Icons.lock_outline : Icons.bolt_outlined,
                  size: 18,
                  color: exhausted ? AppColors.danger : AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    exhausted
                        ? 'Free limit reached. Upgrade for unlimited documents.'
                        : '$remaining of 3 free documents left this month.',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                const ProChip(label: 'UPGRADE'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A single invoice row — client, date, amount, status. Shared by the
/// dashboard's recent list and the full invoices list.
class InvoiceTile extends ConsumerWidget {
  const InvoiceTile({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.watch(clientByIdProvider(invoice.clientId));
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(invoice.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text('Delete ${invoice.number}?'),
                content: const Text(
                    'This removes the document from this device. You can undo right after.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Keep'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) {
        final removed = invoice;
        ref.read(invoiceListProvider.notifier).delete(removed.id);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text('${removed.number} deleted'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () =>
                    ref.read(invoiceListProvider.notifier).restore(removed),
              ),
            ),
          );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => InvoiceEditorScreen(invoice: invoice),
            ),
          ),
          onLongPress: () => _showQuickActions(context, ref),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.statusColor(invoice.effectiveStatus.name)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    invoice.type == DocumentType.quote
                        ? Icons.request_quote_outlined
                        : Icons.description_outlined,
                    size: 20,
                    color: AppTheme.statusColor(invoice.effectiveStatus.name),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              invoice.number,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (invoice.isSigned) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified_outlined,
                                size: 15, color: AppColors.success),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${client?.displayName ?? 'No client'} · ${dayFormat.format(invoice.issueDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(invoice.totalTTC),
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge(status: invoice.effectiveStatus, dense: true),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showQuickActions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: SectionLabel('Mark ${invoice.number} as'),
            ),
            for (final status in InvoiceStatus.values.where(
              (s) => s != InvoiceStatus.overdue,
            ))
              ListTile(
                leading: StatusBadge(status: status, dense: true),
                title: Text(status.label),
                onTap: () {
                  ref
                      .read(invoiceListProvider.notifier)
                      .updateStatus(invoice.id, status);
                  Navigator.pop(ctx);
                },
              ),
            if (invoice.type == DocumentType.quote)
              ListTile(
                leading: const Icon(Icons.swap_horiz, color: AppColors.primary),
                title: const Text('Convert to invoice'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final created = await ref
                      .read(invoiceListProvider.notifier)
                      .convertQuoteToInvoice(invoice);
                  if (created == null && context.mounted) {
                    PaywallScreen.present(context,
                        trigger: ProFeature.unlimitedDocuments);
                  }
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
