import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_colors.dart';

abstract final class AppGradients {
  static const LinearGradient hubBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      AppColors.background,
      AppColors.backgroundMiddle,
      AppColors.backgroundEnd,
    ],
  );

  static const LinearGradient detailBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      AppColors.backgroundAlt,
      AppColors.detailMiddle,
      AppColors.detailEnd,
    ],
  );

  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppColors.primary, AppColors.secondary],
  );

  static const LinearGradient purple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppColors.surfaceStrong, AppColors.purple],
  );

  static const LinearGradient warm = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppColors.gold, AppColors.pink],
  );

  const AppGradients._();
}
