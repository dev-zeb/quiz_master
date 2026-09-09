import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_colors.dart';

abstract final class AppBackgroundColors {
  // Dark hub.
  static const Color hubBase = AppColors.background;
  static const Color hubGradientStart = AppColors.background;
  static const Color hubGradientMiddle = AppColors.backgroundMiddle;
  static const Color hubGradientEnd = AppColors.backgroundEnd;
  static const Color hubBlueGlow = AppColors.primary;
  static const Color hubPinkGlow = AppColors.pink;

  // Light hub.
  static const Color hubLightBase = AppColors.lightBackground;
  static const Color hubLightGradientStart = AppColors.lightBackground;
  static const Color hubLightGradientMiddle = AppColors.lightBackgroundMiddle;
  static const Color hubLightGradientEnd = AppColors.lightBackgroundEnd;
  static const Color hubLightBlueGlow = AppColors.primary;
  static const Color hubLightPinkGlow = AppColors.pink;

  // Dark skill-tree background.
  static const Color detailBase = AppColors.backgroundAlt;
  static const Color detailGradientStart = AppColors.backgroundAlt;
  static const Color detailGradientMiddle = AppColors.detailMiddle;
  static const Color detailGradientEnd = AppColors.detailEnd;
  static const Color detailBlueGlow = AppColors.primary;

  // Light skill-tree background.
  static const Color detailLightBase = AppColors.lightBackgroundAlt;
  static const Color detailLightGradientStart = AppColors.lightBackgroundAlt;
  static const Color detailLightGradientMiddle =
      AppColors.lightBackgroundMiddle;
  static const Color detailLightGradientEnd = AppColors.lightBackgroundEnd;
  static const Color detailLightBlueGlow = AppColors.primary;

  const AppBackgroundColors._();
}
