import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'l10n/app_localizations.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'services/paywall_service.dart';
import 'services/storage.dart';
import 'theme/app_theme.dart';
import 'views/app_shell.dart';
import 'views/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Offline-first storage must be ready before the first frame so every
  // Notifier can build synchronously from disk.
  await LocalStore.init();
  // Load symbols for every shipped locale, not just French — the user can
  // switch language at runtime and DateFormat would otherwise throw.
  for (final locale in kSupportedLocales) {
    await initializeDateFormatting(locale.languageCode);
  }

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
    // null => follow the device language.
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Billify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: kSupportedLocales,
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _SplashGate(),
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

/// Plays the animated splash over the app shell, then drops it.
///
/// The shell is built underneath from the first frame rather than after the
/// animation, so provider initialisation and the first layout happen while
/// the splash is on screen and the reveal lands on a warm, settled UI.
class _SplashGate extends StatefulWidget {
  const _SplashGate();

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const AppShell(),
        if (!_splashDone)
          BillifySplash(
            onFinished: () => setState(() => _splashDone = true),
          ),
      ],
    );
  }
}
