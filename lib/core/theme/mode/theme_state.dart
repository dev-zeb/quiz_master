import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_themes.dart';

class ThemeState extends Equatable {
  final AppTheme theme;

  const ThemeState({required this.theme});

  const ThemeState.dark() : theme = AppTheme.dark;

  bool get isDark => theme == AppTheme.dark;

  ThemeMode get themeMode {
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  List<Object?> get props => <Object?>[theme];
}
