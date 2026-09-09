import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_colors.dart';
import 'package:quiz_master/core/theme/app_component_themes.dart';
import 'package:quiz_master/core/theme/app_text_styles.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

enum AppTheme { light, dark }

abstract final class AppThemes {
  static ThemeData get darkTheme {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.textDark,
      secondary: AppColors.secondary,
      onSecondary: AppColors.textDark,
      tertiary: AppColors.gold,
      onTertiary: AppColors.textDark,
      error: AppColors.danger,
      onError: AppColors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainer: AppColors.surfaceRaised,
      outline: AppColors.surfaceBorder,
    );

    return _buildTheme(
      scheme: scheme,
      brightness: Brightness.dark,
      scaffoldBackground: AppColors.background,
      semanticColors: AppSemanticColors.dark,
    );
  }

  static ThemeData get lightTheme {
    const scheme = ColorScheme.light(
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.white,
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.white,
      tertiary: AppColors.lightGold,
      onTertiary: AppColors.white,
      error: AppColors.lightDanger,
      onError: AppColors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainer: AppColors.lightSurfaceRaised,
      outline: AppColors.lightSurfaceBorder,
    );

    return _buildTheme(
      scheme: scheme,
      brightness: Brightness.light,
      scaffoldBackground: AppColors.lightBackground,
      semanticColors: AppSemanticColors.light,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Brightness brightness,
    required Color scaffoldBackground,
    required AppSemanticColors semanticColors,
  }) {
    final textTheme = AppTextStyles.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppComponentThemes.appBar(scheme),
      navigationBarTheme: AppComponentThemes.navigationBar(scheme),
      inputDecorationTheme: AppComponentThemes.inputDecoration(scheme),
      filledButtonTheme: AppComponentThemes.filledButton(scheme),
      outlinedButtonTheme: AppComponentThemes.outlinedButton(scheme),
      dividerColor: scheme.outline.withValues(alpha: 0.65),
      splashColor: scheme.primary.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[semanticColors],
    );
  }

  const AppThemes._();
}
