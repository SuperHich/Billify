import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../services/paywall_service.dart';
import '../widgets/adaptive_layout_helper.dart';
import 'client_list_screen.dart';
import 'dashboard_screen.dart';
import 'invoices_list_screen.dart';
import 'settings_screen.dart';

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Rebuilt per frame so the labels follow the active language.
List<_NavItem> _navItemsOf(L10n l) => [
      _NavItem(Icons.home_outlined, Icons.home, l.navDashboard),
      _NavItem(Icons.receipt_long_outlined, Icons.receipt_long, l.navInvoices),
      _NavItem(Icons.groups_outlined, Icons.groups, l.navClients),
      _NavItem(Icons.settings_outlined, Icons.settings, l.navSettings),
    ];

/// Adaptive app-wide navigation: bottom [NavigationBar] on mobile, a
/// [NavigationRail] (collapsed on tablet, extended on desktop) alongside a
/// detail pane everywhere wider. Every destination stays mounted in an
/// [IndexedStack] so scroll position and in-flight edits survive tab swaps.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  void _goToInvoices() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final navItems = _navItemsOf(l);
    final pages = [
      DashboardScreen(onSeeAllInvoices: _goToInvoices),
      const InvoicesListScreen(),
      const ClientListScreen(),
      const SettingsScreen(),
    ];

    return AdaptiveLayoutBuilder(
      mobile: (context) => Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (final item in navItems)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
          ],
        ),
      ),
      desktop: (context) {
        final extended =
            MediaQuery.sizeOf(context).width >= AdaptiveBreakpoints.wideDesktop;
        final isPro = ref.watch(proStatusProvider);

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                extended: extended,
                minExtendedWidth: 200,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: extended
                      ? Row(
                          children: [
                            const SizedBox(width: 8),
                            const Icon(Icons.receipt_long, size: 22),
                            const SizedBox(width: 10),
                            Text(
                              'Billify',
                              style:
                                  Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        )
                      : const Icon(Icons.receipt_long, size: 22),
                ),
                trailing: !isPro
                    ? Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: extended
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: FilledButton.icon(
                                      onPressed: () => setState(() => _index = 3),
                                      icon: const Icon(
                                          Icons.workspace_premium_outlined,
                                          size: 18),
                                      label: Text(l.goPro),
                                    ),
                                  )
                                : IconButton.filled(
                                    tooltip: l.goPro,
                                    onPressed: () => setState(() => _index = 3),
                                    icon: const Icon(
                                        Icons.workspace_premium_outlined),
                                  ),
                          ),
                        ),
                      )
                    : null,
                destinations: [
                  for (final item in navItems)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: IndexedStack(index: _index, children: pages)),
            ],
          ),
        );
      },
    );
  }
}
