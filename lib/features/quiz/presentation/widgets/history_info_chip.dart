import 'package:flutter/material.dart';

class HistoryInfoChip extends StatelessWidget {
  const HistoryInfoChip({
    super.key,
    required this.icon,
    required this.label,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
    this.iconBackgroundColor,
  });

  final IconData icon;
  final String label;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fgColor = foregroundColor ?? colorScheme.primary;
    final bgColor =
        backgroundColor ?? colorScheme.primary.withValues(alpha: 0.08);
    final strokeColor =
        borderColor ?? colorScheme.primary.withValues(alpha: 0.14);
    final iconBgColor = iconBackgroundColor ??
        foregroundColor?.withValues(alpha: 0.14) ??
        colorScheme.primary.withValues(alpha: 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: strokeColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Icon(icon, size: 11, color: fgColor),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fgColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
