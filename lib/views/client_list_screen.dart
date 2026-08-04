import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/adaptive_layout_helper.dart';
import '../widgets/common.dart';

/// Client CRM: search, list, profile detail and a create/edit form. Wide
/// screens show a persistent list + detail split; mobile pushes the detail
/// screen instead.
class ClientListScreen extends ConsumerStatefulWidget {
  const ClientListScreen({super.key});

  @override
  ConsumerState<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends ConsumerState<ClientListScreen> {
  String _query = '';
  Client? _selected;

  Future<void> _newClient(BuildContext context) async {
    final created = await showModalBottomSheet<Client>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ClientEditSheet(),
    );
    if (created != null) setState(() => _selected = created);
  }

  @override
  Widget build(BuildContext context) {
    final clients = ref.watch(clientListProvider);
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? clients
        : clients
            .where((c) =>
                c.displayName.toLowerCase().contains(query) ||
                c.email.toLowerCase().contains(query))
            .toList();

    return AdaptiveLayoutBuilder(
      mobile: (context) => Scaffold(
        appBar: AppBar(title: const Text('Client Management')),
        body: Column(
          children: [
            _SearchField(onChanged: (v) => setState(() => _query = v)),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.groups_outlined,
                      title: 'No clients yet',
                      message: 'Add your first client to start invoicing.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _ClientListTile(
                        client: filtered[index],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ClientDetailScreen(client: filtered[index]),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _newClient(context),
          child: const Icon(Icons.person_add_alt_1_outlined),
        ),
      ),
      desktop: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Client Management'),
          actions: [
            IconButton(
              tooltip: 'New client',
              onPressed: () => _newClient(context),
              icon: const Icon(Icons.person_add_alt_1_outlined),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Row(
          children: [
            SizedBox(
              width: 340,
              child: Column(
                children: [
                  _SearchField(onChanged: (v) => setState(() => _query = v)),
                  Expanded(
                    child: filtered.isEmpty
                        ? const EmptyState(
                            icon: Icons.groups_outlined,
                            title: 'No clients yet',
                            message: 'Add your first client.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) => _ClientListTile(
                              client: filtered[index],
                              selected: filtered[index].id == _selected?.id,
                              onTap: () => setState(
                                  () => _selected = filtered[index]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _selected == null
                  ? const EmptyState(
                      icon: Icons.person_outline,
                      title: 'Select a client',
                      message: 'Pick a client on the left to view their profile.',
                    )
                  : ClientDetailScreen(
                      key: ValueKey(_selected!.id),
                      client: _selected!,
                      embedded: true,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: 'Search clients',
          prefixIcon: Icon(Icons.search, size: 20),
        ),
      ),
    );
  }
}

class _ClientAvatar extends StatelessWidget {
  const _ClientAvatar({required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? '?'
        : name
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class _ClientListTile extends StatelessWidget {
  const _ClientListTile({
    required this.client,
    required this.onTap,
    this.selected = false,
  });

  final Client client;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? AppColors.primary.withValues(alpha: 0.07) : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _ClientAvatar(name: client.displayName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(client.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      client.email.isNotEmpty ? client.email : 'No email on file',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.slate),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.slate),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detail
// ---------------------------------------------------------------------------

class ClientDetailScreen extends ConsumerWidget {
  const ClientDetailScreen({
    super.key,
    required this.client,
    this.embedded = false,
  });

  final Client client;

  /// True when shown inline in the desktop split view (no own Scaffold/AppBar).
  final bool embedded;

  Future<void> _edit(BuildContext context) async {
    await showModalBottomSheet<Client>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ClientEditSheet(existing: client),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Delete ${client.displayName}?'),
            content: const Text(
                'This removes the client from this device. Existing invoices keep their data.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    await ref.read(clientListProvider.notifier).delete(client.id);
    if (context.mounted && !embedded) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current =
        ref.watch(clientListProvider.select((list) => list.where((c) => c.id == client.id).firstOrNullOrClient(client)));

    final body = ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Center(
          child: Column(
            children: [
              _ClientAvatar(name: current.displayName, size: 72),
              const SizedBox(height: 12),
              Text(current.displayName,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 2),
              const Text('Client profile',
                  style: TextStyle(color: AppColors.slate, fontSize: 12.5)),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(icon: Icons.person_outline, label: 'Name', value: current.name),
                if (current.company.isNotEmpty)
                  _InfoRow(
                      icon: Icons.apartment_outlined,
                      label: 'Company',
                      value: current.company),
                _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: current.address.isEmpty ? '—' : current.address),
                _InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: current.phone.isEmpty ? '—' : current.phone),
                _InfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: current.email.isEmpty ? '—' : current.email,
                    isLast: current.vatNumber.isEmpty),
                if (current.vatNumber.isNotEmpty)
                  _InfoRow(
                      icon: Icons.badge_outlined,
                      label: 'VAT number',
                      value: current.vatNumber,
                      isLast: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Edit profile'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _delete(context, ref),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Delete client'),
        ),
      ],
    );

    if (embedded) return body;

    return Scaffold(
      appBar: AppBar(title: Text(current.displayName)),
      body: body,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.slate),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(fontSize: 11.5, color: AppColors.slate)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Create / edit form
// ---------------------------------------------------------------------------

class ClientEditSheet extends ConsumerStatefulWidget {
  const ClientEditSheet({super.key, this.existing});

  final Client? existing;

  @override
  ConsumerState<ClientEditSheet> createState() => _ClientEditSheetState();
}

class _ClientEditSheetState extends ConsumerState<ClientEditSheet> {
  late Client _client = widget.existing ??
      Client(id: newId(), name: '');

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final isNew = widget.existing == null;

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
            SectionLabel(isNew ? 'New client' : 'Edit client'),
            const SizedBox(height: 14),
            _field('Name', _client.name,
                (v) => _client = _client.copyWith(name: v)),
            _field('Company', _client.company,
                (v) => _client = _client.copyWith(company: v)),
            _field('Email', _client.email,
                (v) => _client = _client.copyWith(email: v),
                keyboard: TextInputType.emailAddress),
            _field('Phone', _client.phone,
                (v) => _client = _client.copyWith(phone: v),
                keyboard: TextInputType.phone),
            _field('Address', _client.address,
                (v) => _client = _client.copyWith(address: v), lines: 2),
            _field('VAT number', _client.vatNumber,
                (v) => _client = _client.copyWith(vatNumber: v)),
            _field('Notes', _client.notes,
                (v) => _client = _client.copyWith(notes: v), lines: 3),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                if (_client.name.trim().isEmpty &&
                    _client.company.trim().isEmpty) {
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(const SnackBar(
                        content: Text('Enter a name or company.')));
                  return;
                }
                final saved =
                    await ref.read(clientListProvider.notifier).upsert(_client);
                if (context.mounted) Navigator.pop(context, saved);
              },
              child: Text(isNew ? 'Add client' : 'Save changes'),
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
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }
}

extension _ClientListLookup on Iterable<Client> {
  Client firstOrNullOrClient(Client fallback) {
    for (final c in this) {
      if (c.id == fallback.id) return c;
    }
    return fallback;
  }
}
