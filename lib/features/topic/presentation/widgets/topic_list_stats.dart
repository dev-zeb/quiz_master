import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';

class TopicListStats extends StatelessWidget {
  final List<Topic> topics;

  const TopicListStats({super.key, required this.topics});

  @override
  Widget build(BuildContext context) {
    final completedChapters = topics.fold<int>(
      0,
      (total, topic) => total + topic.completedCount,
    );

    final totalHours = topics.fold<int>(
      0,
      (total, topic) => total + topic.estimatedHours,
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _TopicStatCard(
                icon: Icons.route_rounded,
                value: '${topics.length}',
                label: 'Topics Started',
                accent: context.colors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TopicStatCard(
                icon: Icons.schedule_rounded,
                value: '$completedChapters',
                label: 'Completed Chapters',
                accent: context.appColors.accentPink,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _TopicStatCard(
                icon: Icons.route_rounded,
                value: '84%',
                label: 'Quiz Accuracy',
                accent: context.colors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TopicStatCard(
                icon: Icons.local_fire_department_outlined,
                value: '$totalHours',
                label: 'Current Streak',
                accent: context.appColors.accentPink,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TopicStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  const _TopicStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.appColors.surfaceRaised.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.09),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.appColors.onDecorativeMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.appColors.onDecorative,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
