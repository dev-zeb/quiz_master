import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_radius.dart';

abstract final class AppComponentThemes {
  static AppBarTheme appBar(ColorScheme scheme) {
    return AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    );
  }

  static NavigationBarThemeData navigationBar(ColorScheme scheme) {
    return NavigationBarThemeData(
      height: 72,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondary.withValues(alpha: 0.16),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected
              ? scheme.secondary
              : scheme.onSurface.withValues(alpha: 0.58),
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected
              ? scheme.secondary
              : scheme.onSurface.withValues(alpha: 0.58),
        );
      }),
    );
  }

  static InputDecorationTheme inputDecoration(ColorScheme scheme) {
    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.48)),
      labelStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.72)),
      errorStyle: TextStyle(color: scheme.error),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(scheme.outline.withValues(alpha: 0.65)),
      enabledBorder: border(scheme.outline.withValues(alpha: 0.65)),
      focusedBorder: border(scheme.primary, width: 1.5),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, width: 1.5),
    );
  }

  static FilledButtonThemeData filledButton(ColorScheme scheme) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.outline.withValues(alpha: 0.35),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.42),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }

  static OutlinedButtonThemeData outlinedButton(ColorScheme scheme) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.primary),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }

  const AppComponentThemes._();
}
