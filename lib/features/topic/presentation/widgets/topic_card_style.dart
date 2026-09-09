import 'package:flutter/material.dart';

class TopicCardStyle {
  final Gradient? backgroundGradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? glowColor;
  final IconData? icon;
  final IconData? watermarkIcon;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final Color? progressColor;
  final double borderRadius;

  const TopicCardStyle({
    this.backgroundGradient,
    this.backgroundColor,
    this.borderColor,
    this.glowColor,
    this.icon,
    this.watermarkIcon,
    this.titleStyle,
    this.descriptionStyle,
    this.progressColor,
    this.borderRadius = 21,
  });
}
