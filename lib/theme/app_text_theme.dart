import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Named type scale used across the app, on top of the light/dark
/// [TextTheme] that [ThemeData] provides. Use these for anything that
/// needs to match the design system regardless of the current brightness
/// (e.g. text painted on a fixed-color card or the PDF-preview chrome).
class AppTextStyles {
  const AppTextStyles._();

  /// Screen and section titles ("Dashboard", "All Invoices List"...).
  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
    letterSpacing: -0.3,
  );

  /// Field labels, client names, status text.
  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Body copy — invoice details, addresses, captions.
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.slate,
  );
}

/// Builds the Material [TextTheme] consumed by [ThemeData.textTheme].
class AppTextTheme {
  const AppTextTheme._();

  static TextTheme build(Brightness brightness) {
    final onSurface =
        brightness == Brightness.dark ? const Color(0xFFE2E8F0) : AppColors.navy;

    return TextTheme(
      headlineSmall: AppTextStyles.title.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      titleLarge: AppTextStyles.title.copyWith(color: onSurface),
      titleMedium: AppTextStyles.title.copyWith(
        fontSize: 16,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      labelLarge: AppTextStyles.label.copyWith(color: onSurface),
      bodyLarge: AppTextStyles.body.copyWith(fontSize: 15, color: onSurface),
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.body.copyWith(fontSize: 12.5),
    );
  }
}
