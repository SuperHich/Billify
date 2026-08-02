import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../services/paywall_service.dart';
import '../services/storage.dart';

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class InvoiceRepository {
  const InvoiceRepository();

  List<Invoice> readInvoices() {
    return LocalStore.invoices.values
        .map((raw) {
          try {
            return Invoice.decode(raw);
          } catch (e) {
            debugPrint('Corrupted invoice skipped: $e');
            return null;
          }
        })
        .whereType<Invoice>()
        .toList();
  }

  Future<void> writeInvoice(Invoice invoice) =>
      LocalStore.invoices.put(invoice.id, invoice.encode());

  Future<void> deleteInvoice(String id) => LocalStore.invoices.delete(id);

  List<Client> readClients() {
    return LocalStore.clients.values
        .map((raw) {
          try {
            return Client.decode(raw);
          } catch (_) {
            return null;
          }
        })
        .whereType<Client>()
        .toList();
  }

  Future<void> writeClient(Client client) =>
      LocalStore.clients.put(client.id, client.encode());

  Future<void> deleteClient(String id) => LocalStore.clients.delete(id);

  CompanyProfile readCompany() {
    final raw = LocalStore.settings.get(SettingsKeys.company) as String?;
    if (raw == null) return const CompanyProfile();
    try {
      return CompanyProfile.decode(raw);
    } catch (_) {
      return const CompanyProfile();
    }
  }

  Future<void> writeCompany(CompanyProfile profile) =>
      LocalStore.settings.put(SettingsKeys.company, profile.encode());

  /// Sequential, gap-free numbering per document type and per year, as
  /// required by French accounting rules. e.g. `FACT-2026-014`.
  Future<String> nextNumber(DocumentType type) async {
    final year = DateTime.now().year;
    final key = '${SettingsKeys.counterPrefix}${type.prefix}_$year';
    final current = (LocalStore.settings.get(key, defaultValue: 0) as int?) ?? 0;
    final next = current + 1;
    await LocalStore.settings.put(key, next);
    return '${type.prefix}-$year-${next.toString().padLeft(3, '0')}';
  }
}

final invoiceRepositoryProvider =
    Provider<InvoiceRepository>((ref) => const InvoiceRepository());

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(99999)}';

// ---------------------------------------------------------------------------
// Invoice list notifier
// ---------------------------------------------------------------------------

class InvoiceNotifier extends Notifier<List<Invoice>> {
  late final InvoiceRepository _repo;
  late final PaywallService _paywall;

  @override
  List<Invoice> build() {
    _repo = ref.read(invoiceRepositoryProvider);
    _paywall = ref.read(paywallServiceProvider);
    return _sorted(_repo.readInvoices());
  }

  List<Invoice> _sorted(List<Invoice> list) {
    list.sort((a, b) => b.issueDate.compareTo(a.issueDate));
    return list;
  }

  Invoice? byId(String id) {
    for (final invoice in state) {
      if (invoice.id == id) return invoice;
    }
    return null;
  }

  /// Builds an empty document with a reserved number. Nothing is persisted
  /// until [save] is called.
  Future<Invoice> createDraft(DocumentType type) async {
    final now = DateTime.now();
    return Invoice(
      id: newId(),
      number: await _repo.nextNumber(type),
      type: type,
      clientId: '',
      items: [InvoiceItem(id: newId(), description: '')],
      issueDate: now,
      dueDate: now.add(const Duration(days: 30)),
    );
  }

  /// Inserts or updates a document. Returns false when the free quota blocks
  /// the creation of a *new* document.
  Future<bool> save(Invoice invoice) async {
    final isNew = byId(invoice.id) == null;
    if (isNew && !_paywall.canCreateDocument().allowed) return false;

    await _repo.writeInvoice(invoice);
    if (isNew) await _paywall.registerDocumentCreated();

    final next = [...state]..removeWhere((e) => e.id == invoice.id);
    state = _sorted([...next, invoice]);
    return true;
  }

  Future<void> delete(String id) async {
    await _repo.deleteInvoice(id);
    state = state.where((e) => e.id != id).toList();
  }

  /// Restores a document after an undo action on the dashboard.
  Future<void> restore(Invoice invoice) async {
    await _repo.writeInvoice(invoice);
    state = _sorted([...state, invoice]);
  }

  Future<void> updateStatus(String id, InvoiceStatus status) async {
    final invoice = byId(id);
    if (invoice == null) return;
    await save(invoice.copyWith(status: status));
  }

  /// Turns an accepted quote into a brand new invoice.
  Future<Invoice?> convertQuoteToInvoice(Invoice quote) async {
    if (quote.type != DocumentType.quote) return null;
    final now = DateTime.now();
    final invoice = quote.copyWith(
      id: newId(),
      number: await _repo.nextNumber(DocumentType.invoice),
      type: DocumentType.invoice,
      status: InvoiceStatus.draft,
      issueDate: now,
      dueDate: now.add(const Duration(days: 30)),
    );
    final ok = await save(invoice);
    return ok ? invoice : null;
  }
}

final invoiceListProvider =
    NotifierProvider<InvoiceNotifier, List<Invoice>>(InvoiceNotifier.new);

// ---------------------------------------------------------------------------
// Client notifier
// ---------------------------------------------------------------------------

class ClientNotifier extends Notifier<List<Client>> {
  late final InvoiceRepository _repo;

  @override
  List<Client> build() {
    _repo = ref.read(invoiceRepositoryProvider);
    final clients = _repo.readClients();
    clients.sort((a, b) =>
        a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    return clients;
  }

  Client? byId(String id) {
    for (final client in state) {
      if (client.id == id) return client;
    }
    return null;
  }

  Future<Client> upsert(Client client) async {
    await _repo.writeClient(client);
    final next = [...state]..removeWhere((e) => e.id == client.id);
    next.add(client);
    next.sort((a, b) =>
        a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    state = next;
    return client;
  }

  Future<Client> quickAdd(String name) =>
      upsert(Client(id: newId(), name: name.trim()));

  Future<void> delete(String id) async {
    await _repo.deleteClient(id);
    state = state.where((e) => e.id != id).toList();
  }
}

final clientListProvider =
    NotifierProvider<ClientNotifier, List<Client>>(ClientNotifier.new);

final clientByIdProvider = Provider.family<Client?, String>((ref, id) {
  return ref.watch(clientListProvider).where((c) => c.id == id).firstOrNull;
});

// ---------------------------------------------------------------------------
// Company profile
// ---------------------------------------------------------------------------

class CompanyNotifier extends Notifier<CompanyProfile> {
  @override
  CompanyProfile build() => ref.read(invoiceRepositoryProvider).readCompany();

  Future<void> update(CompanyProfile profile) async {
    await ref.read(invoiceRepositoryProvider).writeCompany(profile);
    state = profile;
  }
}

final companyProvider =
    NotifierProvider<CompanyNotifier, CompanyProfile>(CompanyNotifier.new);

// ---------------------------------------------------------------------------
// Filtering + derived dashboard state
// ---------------------------------------------------------------------------

enum InvoiceFilter {
  all('All'),
  draft('Drafts'),
  sent('Sent'),
  paid('Paid'),
  overdue('Overdue'),
  quotes('Quotes');

  const InvoiceFilter(this.label);

  final String label;
}

final invoiceFilterProvider =
    StateProvider<InvoiceFilter>((ref) => InvoiceFilter.all);

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredInvoicesProvider = Provider<List<Invoice>>((ref) {
  final invoices = ref.watch(invoiceListProvider);
  final filter = ref.watch(invoiceFilterProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final clients = ref.watch(clientListProvider);

  String clientName(String id) {
    for (final c in clients) {
      if (c.id == id) return c.displayName.toLowerCase();
    }
    return '';
  }

  return invoices.where((invoice) {
    final status = invoice.effectiveStatus;
    final matchesFilter = switch (filter) {
      InvoiceFilter.all => true,
      InvoiceFilter.draft => status == InvoiceStatus.draft,
      InvoiceFilter.sent => status == InvoiceStatus.sent,
      InvoiceFilter.paid => status == InvoiceStatus.paid,
      InvoiceFilter.overdue => status == InvoiceStatus.overdue,
      InvoiceFilter.quotes => invoice.type == DocumentType.quote,
    };
    if (!matchesFilter) return false;
    if (query.isEmpty) return true;
    return invoice.number.toLowerCase().contains(query) ||
        clientName(invoice.clientId).contains(query);
  }).toList();
});

class DashboardMetrics {
  const DashboardMetrics({
    required this.revenueThisMonth,
    required this.revenueThisYear,
    required this.pendingAmount,
    required this.pendingCount,
    required this.overdueCount,
    required this.activeQuotesAmount,
    required this.activeQuotesCount,
  });

  final double revenueThisMonth;
  final double revenueThisYear;
  final double pendingAmount;
  final int pendingCount;
  final int overdueCount;
  final double activeQuotesAmount;
  final int activeQuotesCount;
}

final dashboardMetricsProvider = Provider<DashboardMetrics>((ref) {
  final invoices = ref.watch(invoiceListProvider);
  final now = DateTime.now();

  double monthRevenue = 0;
  double yearRevenue = 0;
  double pending = 0;
  int pendingCount = 0;
  int overdueCount = 0;
  double quotesAmount = 0;
  int quotesCount = 0;

  for (final invoice in invoices) {
    final status = invoice.effectiveStatus;

    if (invoice.type == DocumentType.invoice && status == InvoiceStatus.paid) {
      if (invoice.issueDate.year == now.year) {
        yearRevenue += invoice.totalTTC;
        if (invoice.issueDate.month == now.month) {
          monthRevenue += invoice.totalTTC;
        }
      }
    }

    if (invoice.isUnpaid) {
      pending += invoice.totalTTC;
      pendingCount++;
      if (status == InvoiceStatus.overdue) overdueCount++;
    }

    if (invoice.type == DocumentType.quote &&
        (status == InvoiceStatus.sent || status == InvoiceStatus.draft)) {
      quotesAmount += invoice.totalTTC;
      quotesCount++;
    }
  }

  return DashboardMetrics(
    revenueThisMonth: roundMoney(monthRevenue),
    revenueThisYear: roundMoney(yearRevenue),
    pendingAmount: roundMoney(pending),
    pendingCount: pendingCount,
    overdueCount: overdueCount,
    activeQuotesAmount: roundMoney(quotesAmount),
    activeQuotesCount: quotesCount,
  );
});

// ---------------------------------------------------------------------------
// Editor state (draft being edited, kept out of the persisted list)
// ---------------------------------------------------------------------------

class InvoiceEditorNotifier extends AutoDisposeFamilyNotifier<Invoice, Invoice> {
  @override
  Invoice build(Invoice arg) => arg;

  void setClient(String clientId) =>
      state = state.copyWith(clientId: clientId);

  void setType(DocumentType type) => state = state.copyWith(type: type);

  void setStatus(InvoiceStatus status) => state = state.copyWith(status: status);

  void setIssueDate(DateTime date) => state = state.copyWith(issueDate: date);

  void setDueDate(DateTime date) => state = state.copyWith(dueDate: date);

  void setNotes(String notes) => state = state.copyWith(notes: notes);

  void setPaymentTerms(String terms) =>
      state = state.copyWith(paymentTerms: terms);

  void setDiscount(double percent) =>
      state = state.copyWith(discount: percent.clamp(0, 100));

  void addItem() => state = state.copyWith(
        items: [...state.items, InvoiceItem(id: newId(), description: '')],
      );

  void removeItem(String itemId) => state = state.copyWith(
        items: state.items.where((e) => e.id != itemId).toList(),
      );

  void updateItem(InvoiceItem item) => state = state.copyWith(
        items: [
          for (final existing in state.items)
            if (existing.id == item.id) item else existing,
        ],
      );

  void setSignature(Uint8List? bytes) => state = bytes == null
      ? state.copyWith(clearSignature: true)
      : state.copyWith(signaturePngBytes: bytes);
}

final invoiceEditorProvider = NotifierProvider.autoDispose
    .family<InvoiceEditorNotifier, Invoice, Invoice>(
  InvoiceEditorNotifier.new,
);

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
