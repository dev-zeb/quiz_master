import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quiz_master/features/quiz/presentation/view_models/quiz_history_summary.dart';
import 'package:quiz_master/features/quiz/presentation/widgets/history_info_chip.dart';

class QuizHistoryListItem extends StatelessWidget {
  final QuizHistorySummary summary;

  const QuizHistoryListItem({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final date = summary.lastPlayedAt;

    final formattedDate = DateFormat('MMM d, y').format(date);
    final formattedTime = DateFormat('hh:mm a').format(date);

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: () => context.push('/history/quiz', extra: summary),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                        colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(
                      Icons.history_rounded,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.quizTitle,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Last played on $formattedDate at $formattedTime',
                          style: TextStyle(
                            color: colorScheme.primary.withValues(alpha: 0.72),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: colorScheme.primary.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  HistoryInfoChip(
                    icon: Icons.repeat_rounded,
                    label: '${summary.attemptCount} plays',
                  ),
                  HistoryInfoChip(
                    icon: Icons.bar_chart_rounded,
                    label: 'Avg ${summary.averageScorePercent.round()}%',
                  ),
                  HistoryInfoChip(
                    icon: Icons.emoji_events_outlined,
                    label: 'Best ${summary.bestScorePercent.round()}%',
                  ),
                  HistoryInfoChip(
                    icon: Icons.timer_outlined,
                    label:
                        'Avg ${_formatDuration(summary.averageElapsedSeconds)}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    if (minutes == 0) return '${seconds}s';
    if (seconds == 0) return '${minutes}m';
    return '${minutes}m ${seconds}s';
  }
}
