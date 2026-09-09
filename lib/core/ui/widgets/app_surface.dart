import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_shadows.dart';

class AppSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;

  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.borderRadius = AppRadius.lg,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? scheme.outline.withValues(alpha: 0.65),
        ),
        boxShadow: boxShadow ?? AppShadows.soft(color: scheme.primary),
      ),
      child: child,
    );
  }
}
