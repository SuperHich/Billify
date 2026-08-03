import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

const _navItems = [
  _NavItem(Icons.home_outlined, Icons.home, 'Dashboard'),
  _NavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'Invoices'),
  _NavItem(Icons.groups_outlined, Icons.groups, 'Clients'),
  _NavItem(Icons.settings_outlined, Icons.settings, 'Settings'),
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
            for (final item in _navItems)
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
                              'Pro-Invoice',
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
                                      label: const Text('Go Pro'),
                                    ),
                                  )
                                : IconButton.filled(
                                    tooltip: 'Go Pro',
                                    onPressed: () => setState(() => _index = 3),
                                    icon: const Icon(
                                        Icons.workspace_premium_outlined),
                                  ),
                          ),
                        ),
                      )
                    : null,
                destinations: [
                  for (final item in _navItems)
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
