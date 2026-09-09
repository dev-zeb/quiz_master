import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';

class ResumeChapterData {
  final Topic topic;
  final Chapter chapter;

  const ResumeChapterData({required this.topic, required this.chapter});
}

class TopicContinueCard extends StatelessWidget {
  final Topic topic;
  final Chapter chapter;
  final VoidCallback onContinue;

  const TopicContinueCard({
    super.key,
    required this.topic,
    required this.chapter,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (chapter.status) {
      ChapterStatus.locked => 'Locked',
      ChapterStatus.notStarted => 'Ready to start',
      ChapterStatus.inProgress => 'In progress',
      ChapterStatus.completed => 'Completed',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            context.appColors.surfaceStrong,
            context.appColors.accentPurple,
            context.appColors.ambientBlue.withValues(alpha: 0.35),
          ],
        ),
        border: Border.all(color: context.appColors.decorativeBorder),
        boxShadow: [
          BoxShadow(
            color: context.colors.primary.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: <Color>[
                  context.appColors.warning,
                  context.appColors.accentPink,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: context.appColors.warning.withValues(alpha: 0.22),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: context.colors.onTertiary,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Continue your journey',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.colors.secondary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  chapter.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.appColors.onDecorative,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${topic.title} • $statusLabel'
                  ' • ${chapter.estimatedMinutes} min',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.appColors.onDecorativeMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: onContinue,
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.warning,
              foregroundColor: context.colors.onTertiary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
            child: const Text('Continue Reading'),
          ),
        ],
      ),
    );
  }
}
