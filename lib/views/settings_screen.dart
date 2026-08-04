import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../providers/theme_provider.dart';
import '../services/paywall_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'paywall_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(proStatusProvider);
    final company = ref.watch(companyProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _SubscriptionCard(isPro: isPro),
          const SizedBox(height: 24),
          const SectionLabel('Appearance'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              // Label above the control rather than beside it: the segmented
              // button claims its intrinsic width first, which on a normal
              // phone leaves a side-by-side label so little room that "Theme"
              // wraps one letter per line. Stacking also survives long
              // translations and the 1.3x text scaling cap from main.dart.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.brightness_6_outlined,
                          size: 18, color: AppColors.slate),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Theme',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Tight width constraints make SegmentedButton divide the
                  // full row evenly between its three segments.
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.smartphone, size: 16),
                          label: Text('Auto'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined, size: 16),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined, size: 16),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (values) =>
                          ref.read(themeModeProvider.notifier).set(values.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Company'),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.business_outlined),
              title: Text(company.name),
              subtitle: Text(
                company.email.isNotEmpty
                    ? company.email
                    : 'Add your company details for invoices and quotes',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const CompanyProfileSheet(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Payment details'),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_outlined),
                  title: const Text('IBAN'),
                  subtitle:
                      Text(company.iban.isEmpty ? 'Not set' : company.iban),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tag_outlined),
                  title: const Text('BIC'),
                  subtitle: Text(company.bic.isEmpty ? 'Not set' : company.bic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.isPro});

  final bool isPro;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PaywallScreen.present(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.workspace_premium,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPro ? 'Billify Pro' : 'Upgrade to Pro',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isPro
                          ? 'Unlimited documents, signatures & branding.'
                          : 'Unlimited invoices, signatures, CSV export.',
                      style:
                          const TextStyle(color: AppColors.slate, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              if (isPro)
                const ProChip()
              else
                const Icon(Icons.chevron_right, color: AppColors.slate),
            ],
          ),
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
