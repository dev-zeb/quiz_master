import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quiz_master/core/theme/app_colors.dart';

abstract final class AppTextStyles {
  static TextTheme textTheme = GoogleFonts.interTextTheme().copyWith(
    displaySmall: GoogleFonts.inter(
      color: AppColors.textPrimary,
      fontSize: 32,
      fontWeight: FontWeight.w900,
      height: 1.1,
    ),
    headlineSmall: GoogleFonts.inter(
      color: AppColors.textPrimary,
      fontSize: 24,
      fontWeight: FontWeight.w900,
      height: 1.18,
    ),
    titleLarge: GoogleFonts.inter(
      color: AppColors.textPrimary,
      fontSize: 20,
      fontWeight: FontWeight.w800,
    ),
    titleMedium: GoogleFonts.inter(
      color: AppColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    ),
    titleSmall: GoogleFonts.inter(
      color: AppColors.textSecondary,
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: GoogleFonts.inter(
      color: AppColors.textSecondary,
      fontSize: 16,
      height: 1.5,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: GoogleFonts.inter(
      color: AppColors.textSecondary,
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w500,
    ),
    bodySmall: GoogleFonts.inter(
      color: AppColors.textMuted,
      fontSize: 12,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
    labelLarge: GoogleFonts.inter(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    ),
  );

  const AppTextStyles._();
}
