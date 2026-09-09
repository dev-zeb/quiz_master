import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:quiz_master/core/theme/app_themes.dart';
import 'package:quiz_master/core/constants/storage_keys.dart';

class ThemePrefs {
  static const String _themeKey = 'selected_theme';

  Box<String> get _box => Hive.box<String>(StorageKeys.themeBoxName);

  AppTheme getTheme() {
    final stored = _box.get(_themeKey, defaultValue: AppTheme.dark.name);

    return AppTheme.values.firstWhere(
      (theme) => theme.name == stored,
      orElse: () => AppTheme.dark,
    );
  }

  Future<void> setTheme(AppTheme theme) {
    return _box.put(_themeKey, theme.name);
  }
}

ThemeMode toThemeMode(AppTheme theme) {
  return switch (theme) {
    AppTheme.light => ThemeMode.light,
    AppTheme.dark => ThemeMode.dark,
  };
}
