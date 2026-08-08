import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../services/storage.dart';

/// Locales the app ships translations for. Keep in sync with `lib/l10n/*.arb`.
const List<Locale> kSupportedLocales = L10n.supportedLocales;

/// Persisted language preference.
///
/// `null` means "follow the system", which is what [MaterialApp.locale]
/// expects: passing null lets Flutter resolve against [supportedLocales] and
/// fall back to the first entry when the device language isn't translated.
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final raw = LocalStore.settings.get(SettingsKeys.locale) as String?;
    if (raw == null || raw.isEmpty) return null;
    for (final locale in kSupportedLocales) {
      if (locale.languageCode == raw) return locale;
    }
    return null;
  }

  /// Pass null to follow the system language again.
  Future<void> set(Locale? locale) async {
    await LocalStore.settings
        .put(SettingsKeys.locale, locale?.languageCode ?? '');
    state = locale;
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

/// The locale actually in effect, resolved against the device when the user
/// has not picked one. Used by non-widget code (PDF generation, formatters)
/// that still needs a concrete language tag.
Locale resolveLocale(Locale? preference, Locale deviceLocale) {
  if (preference != null) return preference;
  for (final supported in kSupportedLocales) {
    if (supported.languageCode == deviceLocale.languageCode) return supported;
  }
  return kSupportedLocales.first;
}
