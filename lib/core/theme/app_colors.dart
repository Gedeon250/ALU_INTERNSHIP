import 'package:flutter/material.dart';

/// Central color palette matching the ALU Internships brand:
/// deep navy + confident red accent, on a soft light background.
class AppColors {
  AppColors._();

  // Brand
  static const Color navy = Color(0xFF0D1B3E);
  static const Color navyDark = Color(0xFF081228);
  static const Color red = Color(0xFFB5192B);
  static const Color redDark = Color(0xFF8F1322);
  static const Color redLightBg = Color(0xFFFBE1E1);

  // Backgrounds
  static const Color background = Color(0xFFF4F6FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color chipBackground = Color(0xFFE7ECFB);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF9CA3AF);

  // Status
  static const Color success = Color(0xFF1E8E5A);
  static const Color warning = Color(0xFFB9860A);
  static const Color danger = Color(0xFFC0392B);
  static const Color verifiedGreen = Color(0xFF1E8E5A);

  // Borders / dividers
  static const Color border = Color(0xFFE5E8F0);

  // Dark mode
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF141B2E);
  static const Color darkTextPrimary = Color(0xFFEDEFF7);
  static const Color darkTextSecondary = Color(0xFFA0A6B8);
  static const Color darkBorder = Color(0xFF232C42);
}
