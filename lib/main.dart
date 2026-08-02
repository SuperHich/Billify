import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'services/paywall_service.dart';
import 'services/storage.dart';
import 'theme/app_theme.dart';
import 'views/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Offline-first storage must be ready before the first frame so every
  // Notifier can build synchronously from disk.
  await LocalStore.init();
  await initializeDateFormatting('fr_FR');

  final container = ProviderContainer();
  // Billing is initialised eagerly but never blocks the UI: if the store is
  // unreachable the app simply runs in free mode.
  unawaited(container.read(paywallServiceProvider).init());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ProInvoiceApp(),
    ),
  );
}

class ProInvoiceApp extends ConsumerWidget {
  const ProInvoiceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep the entitlement stream alive for the whole app lifetime.
    ref.watch(isProProvider);

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Pro-Invoice PDF',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const DashboardScreen(),
      builder: (context, child) {
        // Cap text scaling so dense financial layouts never break.
        final scale = MediaQuery.textScalerOf(context).clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.3,
        );
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

/// Persisted light/dark preference.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final raw = LocalStore.settings.get(SettingsKeys.themeMode) as String?;
    return ThemeMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> set(ThemeMode mode) async {
    await LocalStore.settings.put(SettingsKeys.themeMode, mode.name);
    state = mode;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
