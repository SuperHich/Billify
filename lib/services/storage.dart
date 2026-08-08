import 'package:hive_flutter/hive_flutter.dart';

/// Box names. Documents are persisted as encoded JSON strings, which keeps the
/// schema flexible and removes the build_runner/type-adapter step entirely.
class HiveBoxes {
  const HiveBoxes._();

  static const String invoices = 'box_invoices';
  static const String clients = 'box_clients';
  static const String settings = 'box_settings';
}

class SettingsKeys {
  const SettingsKeys._();

  static const String company = 'company_profile';
  static const String themeMode = 'theme_mode';
  static const String locale = 'locale'; // '' = follow system, else 'en' / 'fr'
  static const String usagePrefix = 'usage_'; // usage_2026_08 -> int
  static const String counterPrefix = 'counter_'; // counter_FACT_2026 -> int
}

/// Opens every box the app needs. Called once from `main()` before `runApp`.
class LocalStore {
  const LocalStore._();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(HiveBoxes.invoices),
      Hive.openBox<String>(HiveBoxes.clients),
      Hive.openBox<dynamic>(HiveBoxes.settings),
    ]);
  }

  static Box<String> get invoices => Hive.box<String>(HiveBoxes.invoices);

  static Box<String> get clients => Hive.box<String>(HiveBoxes.clients);

  static Box<dynamic> get settings => Hive.box<dynamic>(HiveBoxes.settings);
}
