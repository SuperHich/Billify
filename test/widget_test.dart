import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:billify/l10n/app_localizations.dart';
import 'package:billify/main.dart';
import 'package:billify/services/storage.dart';
import 'package:billify/views/splash_screen.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    // Bypass Hive.initFlutter() (which needs the path_provider platform
    // channel) and point Hive at a throwaway directory instead.
    tempDir = await Directory.systemTemp.createTemp('billify_test');
    Hive.init(tempDir.path);
    await Hive.openBox<String>(HiveBoxes.invoices);
    await Hive.openBox<String>(HiveBoxes.clients);
    await Hive.openBox<dynamic>(HiveBoxes.settings);
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  /// Pumps the app and runs the ~2s splash to completion.
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ProInvoiceApp()));

    // The splash covers the shell on the first frame and, being an opaque
    // ColoredBox, swallows taps until it finishes.
    await tester.pump();
    expect(find.byType(BillifySplash), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(BillifySplash), findsNothing);
  }

  testWidgets('splash plays, then the dashboard empty state is reachable',
      (WidgetTester tester) async {
    // Assert against the catalogue rather than literals so the test tracks
    // translation edits instead of breaking on them.
    final l = lookupL10n(const Locale('en'));
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await pumpApp(tester);

    expect(find.text('Billify'), findsOneWidget);
    expect(find.text(l.noDocumentsTitle), findsOneWidget);

    await tester
        .tap(find.widgetWithText(FloatingActionButton, l.newDocument));
    await tester.pumpAndSettle();

    expect(find.text(l.docTypeInvoice), findsOneWidget);
    expect(find.text(l.docTypeQuote), findsOneWidget);
  });

  testWidgets('a persisted French preference is applied on launch',
      (WidgetTester tester) async {
    // Written before the app starts, exactly as LocaleNotifier persists it.
    // runAsync is required: the testWidgets body runs under FakeAsync, where
    // Hive's real disk write never completes and the await would hang forever.
    await tester.runAsync(
      () => LocalStore.settings.put(SettingsKeys.locale, 'fr'),
    );
    final fr = lookupL10n(const Locale('fr'));

    // Device language stays English, so a French UI can only come from the
    // stored preference winning over the system locale.
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await pumpApp(tester);

    expect(find.text(fr.noDocumentsTitle), findsOneWidget);
    expect(find.text(fr.newDocument), findsWidgets);
    expect(find.text(lookupL10n(const Locale('en')).noDocumentsTitle),
        findsNothing);
  });

  testWidgets('an untranslated device language falls back to English',
      (WidgetTester tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('de');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await pumpApp(tester);

    expect(find.text(lookupL10n(const Locale('en')).noDocumentsTitle),
        findsOneWidget);
  });
}
