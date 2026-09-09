import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

class TopicSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const TopicSectionHeader({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: context.appColors.decorativeSurface,
            border: Border.all(color: context.appColors.decorativeBorder),
          ),
          child: Icon(icon, color: context.appColors.warning, size: 17),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: context.appColors.onDecorative,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
