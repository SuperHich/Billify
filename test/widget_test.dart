import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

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

  testWidgets('splash plays, then the dashboard empty state is reachable',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ProInvoiceApp()),
    );

    // The splash covers the shell on the first frame and, being an opaque
    // ColoredBox, swallows taps until it finishes.
    await tester.pump();
    expect(find.byType(BillifySplash), findsOneWidget);

    // Runs the ~2s splash animation to completion and removes the overlay.
    await tester.pumpAndSettle();
    expect(find.byType(BillifySplash), findsNothing);

    expect(find.text('Billify'), findsOneWidget);
    expect(find.text('No documents yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'New document'));
    await tester.pumpAndSettle();

    expect(find.text('Invoice'), findsOneWidget);
    expect(find.text('Quote'), findsOneWidget);
  });
}
