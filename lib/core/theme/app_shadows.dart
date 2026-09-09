import 'package:flutter/material.dart';

abstract final class AppShadows {
  static List<BoxShadow> soft({required Color color}) => <BoxShadow>[
    BoxShadow(
      color: color.withValues(alpha: 0.12),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glow({required Color color}) => <BoxShadow>[
    BoxShadow(
      color: color.withValues(alpha: 0.24),
      blurRadius: 28,
      spreadRadius: 1,
    ),
  ];

  const AppShadows._();
}
