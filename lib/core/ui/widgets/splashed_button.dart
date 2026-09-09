import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

@Deprecated('Use AppPrimaryButton, AppSecondaryButton, or FilledButton.')
class SplashedButton extends StatelessWidget {
  final Widget childWidget;
  final VoidCallback onTap;
  final ShapeBorder? shape;

  const SplashedButton({
    super.key,
    required this.childWidget,
    required this.onTap,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.primary,
      clipBehavior: Clip.antiAlias,
      shape:
          shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: childWidget,
        ),
      ),
    );
  }
}
