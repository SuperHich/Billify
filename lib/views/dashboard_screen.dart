import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../services/paywall_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'invoice_editor_screen.dart';
import 'paywall_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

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
    final invoices = ref.watch(filteredInvoicesProvider);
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
                    padding: const EdgeInsets.only(right: 8),
                    child: TextButton.icon(
                      onPressed: () => PaywallScreen.present(context),
                      icon: const Icon(Icons.workspace_premium_outlined,
                          size: 18),
                      label: const Text('Go Pro'),
                    ),
                  ),
                IconButton(
                  tooltip: 'Company settings',
                  onPressed: () => _showCompanySheet(context, ref),
                  icon: const Icon(Icons.business_outlined),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverToBoxAdapter(
              child: _MetricsRow(metrics: metrics),
            ),
            SliverToBoxAdapter(child: const _SearchField()),
            SliverToBoxAdapter(child: const _FilterBar()),
            if (!isPro)
              const SliverToBoxAdapter(child: _QuotaBanner()),
            if (invoices.isEmpty)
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
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                sliver: SliverList.separated(
                  itemCount: invoices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _InvoiceTile(invoice: invoices[index]),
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

  void _showCompanySheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CompanyProfileSheet(),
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
        decoration: const InputDecoration(
          hintText: 'Search by number or client',
          prefixIcon: Icon(Icons.search, size: 20),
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
            label: Text(filter.label),
            onSelected: (_) =>
                ref.read(invoiceFilterProvider.notifier).state = filter,
          );
        },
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

class _InvoiceTile extends ConsumerWidget {
  const _InvoiceTile({required this.invoice});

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

// ---------------------------------------------------------------------------
// Company profile editor (issuer details used on every PDF)
// ---------------------------------------------------------------------------

class CompanyProfileSheet extends ConsumerStatefulWidget {
  const CompanyProfileSheet({super.key});

  @override
  ConsumerState<CompanyProfileSheet> createState() =>
      _CompanyProfileSheetState();
}

class _CompanyProfileSheetState extends ConsumerState<CompanyProfileSheet> {
  late CompanyProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = ref.read(companyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            const SectionLabel('Company details'),
            const SizedBox(height: 14),
            _field('Company name', _profile.name,
                (v) => _profile = _profile.copyWith(name: v)),
            _field('Address', _profile.address,
                (v) => _profile = _profile.copyWith(address: v), lines: 2),
            _field('Email', _profile.email,
                (v) => _profile = _profile.copyWith(email: v),
                keyboard: TextInputType.emailAddress),
            _field('Phone', _profile.phone,
                (v) => _profile = _profile.copyWith(phone: v),
                keyboard: TextInputType.phone),
            _field('SIRET / company number', _profile.siret,
                (v) => _profile = _profile.copyWith(siret: v)),
            _field('VAT number', _profile.vatNumber,
                (v) => _profile = _profile.copyWith(vatNumber: v)),
            const SizedBox(height: 10),
            const SectionLabel('Bank details'),
            const SizedBox(height: 14),
            _field('Bank name', _profile.bankName,
                (v) => _profile = _profile.copyWith(bankName: v)),
            _field('IBAN', _profile.iban,
                (v) => _profile = _profile.copyWith(iban: v)),
            _field('BIC', _profile.bic,
                (v) => _profile = _profile.copyWith(bic: v)),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                ref.read(companyProvider.notifier).update(_profile);
                Navigator.pop(context);
              },
              child: const Text('Save company details'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    String initial,
    ValueChanged<String> onChanged, {
    int lines = 1,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: initial,
        maxLines: lines,
        keyboardType: keyboard,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }
}
