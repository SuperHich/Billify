import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:pro_invoice_pdf/main.dart';
import 'package:pro_invoice_pdf/services/storage.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    // Bypass Hive.initFlutter() (which needs the path_provider platform
    // channel) and point Hive at a throwaway directory instead.
    tempDir = await Directory.systemTemp.createTemp('pro_invoice_pdf_test');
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

  testWidgets('Dashboard shows the empty state and the new-document sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ProInvoiceApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pro-Invoice'), findsOneWidget);
    expect(find.text('No documents yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'New document'));
    await tester.pumpAndSettle();

    expect(find.text('Invoice'), findsOneWidget);
    expect(find.text('Quote'), findsOneWidget);
  });
}
