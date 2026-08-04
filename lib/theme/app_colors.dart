import 'package:flutter/material.dart';

/// Brand palette — single source of truth for the whole app and the PDF layer.
class AppColors {
  const AppColors._();

  static const Color navy = Color(0xFF0F172A); // Corporate Navy (primary)
  static const Color primary = Color(0xFF2563EB); // Cobalt Blue (accent)

  /// Darker cobalt for text sitting on a light tint of [primary]. [primary]
  /// itself only reaches ~4.4:1 on a 12% tint, just under the 4.5:1 the WCAG
  /// AA threshold asks of normal-size text; this reaches ~5.6:1.
  static const Color primaryDark = Color(0xFF1D4ED8);

  /// Lifted cobalt for text on a dark tint of [primary], where [primary] is
  /// too dim to read. ~5.6:1 on a 26% tint over [surfaceDark].
  static const Color primaryLight = Color(0xFF93B4FC);

  static const Color textPrimary = Color(0xFF334155); // Slate Dark (text)
  static const Color slate = Color(0xFF64748B); // Slate Gray (secondary text)
  static const Color success = Color(0xFF059669); // Paid

  static const Color danger = Color(0xFFDC2626); // Overdue
  static const Color warning = Color(0xFFD97706);
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);
}
