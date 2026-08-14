import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextStyle get _baseInter => GoogleFonts.inter(
        color: AppColors.textPrimary,
      );

  static TextStyle get _baseMono => GoogleFonts.jetBrainsMono(
        color: AppColors.textPrimary,
      );

  static TextStyle get headlineLarge => _baseInter.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      );

  static TextStyle get headlineMedium => _baseInter.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      );

  static TextStyle get headlineSmall => _baseInter.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get titleLarge => _baseInter.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get titleMedium => _baseInter.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get titleSmall => _baseInter.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get bodyLarge => _baseInter.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        height: 1.5,
      );

  static TextStyle get bodyMedium => _baseInter.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        height: 1.4,
      );

  static TextStyle get bodySmall => _baseInter.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: AppColors.textSecondary,
      );

  static TextStyle get labelLarge => _baseInter.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get labelMedium => _baseInter.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get labelSmall => _baseInter.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      );

  // Monospace variants
  static TextStyle get monoLarge => _baseMono.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get monoMedium => _baseMono.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get monoSmall => _baseMono.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get monoLabel => _baseMono.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.2,
      );
}
