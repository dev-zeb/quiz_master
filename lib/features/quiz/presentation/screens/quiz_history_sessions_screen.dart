import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/presentation/view_models/quiz_history_summary.dart';
import 'package:quiz_master/features/quiz/presentation/widgets/history_info_chip.dart';

class QuizHistorySessionsScreen extends StatelessWidget {
  const QuizHistorySessionsScreen({super.key, required this.summary});

  final QuizHistorySummary summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: customAppBar(
        context: context,
        title: 'Quiz History',
        hasBackButton: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: colorScheme.surfaceContainer,
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.quizTitle,
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All attempts for this quiz, sorted from newest to oldest.',
                    style: TextStyle(
                      color: colorScheme.primary.withValues(alpha: 0.72),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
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
          const SizedBox(height: 18),
          Text(
            'Attempts',
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...summary.attempts.asMap().entries.map((entry) {
            final index = entry.key;
            final history = entry.value;
            final isBestScore = history.scorePercent.round() ==
                summary.bestScorePercent.round();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HistoryAttemptCard(
                history: history,
                attemptLabel: 'Attempt ${summary.attemptCount - index}',
                isBestScore: isBestScore,
              ),
            );
          }),
        ],
      ),
    );
  }

  static String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    if (minutes == 0) return '${seconds}s';
    if (seconds == 0) return '${minutes}m';
    return '${minutes}m ${seconds}s';
  }
}

class _HistoryAttemptCard extends StatelessWidget {
  const _HistoryAttemptCard({
    required this.history,
    required this.attemptLabel,
    required this.isBestScore,
  });

  final QuizHistory history;
  final String attemptLabel;
  final bool isBestScore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final playedAt = DateFormat('MMM d, y - h:mm a').format(history.playedAt);

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: () => context.push('/history/detail', extra: history),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
                child: Text(
                  '${history.scorePercent.round()}%',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            attemptLabel,
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isBestScore)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.tertiary.withValues(
                                alpha: 0.18,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Best',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      playedAt,
                      style: TextStyle(
                        color: colorScheme.primary.withValues(alpha: 0.72),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        HistoryInfoChip(
                          icon: Icons.check_circle_outline_rounded,
                          label:
                              '${history.correctAnswers}/${history.totalQuestions} correct',
                        ),
                        HistoryInfoChip(
                          icon: Icons.timer_outlined,
                          label: QuizHistorySessionsScreen._formatDuration(
                            history.elapsedTimeSeconds,
                          ),
                        ),
                      ],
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
        ),
      ),
    );
  }
}
