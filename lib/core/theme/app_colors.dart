import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Apple iOS 27 OLED Dark Palette
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceLight = Color(0xFF2C2C2E);
  static const Color darkBorder = Color(0xFF2C2C2E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFD1D1D6);
  static const Color darkTextMuted = Color(0xFF8E8E93);

  // Apple iOS 27 Clean Light Palette (Soft, Warm, NOT blinding white)
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLight = Color(0xFFE5E5EA);
  static const Color lightBorder = Color(0xFFE5E5EA);
  static const Color lightTextPrimary = Color(0xFF1C1C1E);
  static const Color lightTextSecondary = Color(0xFF3A3A3C);
  static const Color lightTextMuted = Color(0xFF8E8E93);

  // Apple System Accents
  static const Color primary = Color(0xFF007AFF); // Apple System Blue
  static const Color secondary = Color(0xFF34C759); // Apple System Green
  static const Color emerald = Color(0xFF34C759); // Apple System Emerald
  static const Color warning = Color(0xFFFF9500); // Apple System Orange
  static const Color error = Color(0xFFFF3B30); // Apple System Red

  // Backward compatible defaults (Dark Mode)
  static const Color background = darkBackground;
  static const Color surface = darkSurface;
  static const Color surfaceLight = darkSurfaceLight;
  static const Color border = darkBorder;
  static const Color textPrimary = darkTextPrimary;
  static const Color textSecondary = darkTextSecondary;
  static const Color textMuted = darkTextMuted;

  // Context-aware dynamic resolution
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? darkBackground : lightBackground;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color surfaceInsetOf(BuildContext context) =>
      isDark(context) ? const Color(0xFF161618) : const Color(0xFFF7F7F9);

  static Color surfaceLightOf(BuildContext context) =>
      isDark(context) ? darkSurfaceLight : lightSurfaceLight;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;

  static Color textMutedOf(BuildContext context) => darkTextMuted;
}
