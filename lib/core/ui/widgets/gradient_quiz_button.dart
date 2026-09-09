import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_shadows.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

class GradientQuizButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final bool usePurpleAccent;

  const GradientQuizButton({
    super.key,
    required this.onTap,
    this.size = 56,
    this.iconSize = 28,
    this.usePurpleAccent = false,
  });

  factory GradientQuizButton.aiPurple({required VoidCallback onTap}) {
    return GradientQuizButton(onTap: onTap, usePurpleAccent: true);
  }

  factory GradientQuizButton.aiBlue({required VoidCallback onTap}) {
    return GradientQuizButton(onTap: onTap);
  }

  factory GradientQuizButton.aiNeon({required VoidCallback onTap}) {
    return GradientQuizButton(onTap: onTap);
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: usePurpleAccent
          ? <Color>[
              context.appColors.surfaceStrong,
              context.appColors.accentPurple,
            ]
          : <Color>[context.colors.primary, context.colors.secondary],
    );

    return Tooltip(
      message: 'Generate with AI',
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          boxShadow: AppShadows.glow(color: context.colors.primary),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: context.colors.onPrimary,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
