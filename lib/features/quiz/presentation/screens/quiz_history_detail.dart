import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/presentation/widgets/history_info_chip.dart';
import 'package:quiz_master/features/quiz/presentation/widgets/quiz_history_question_item.dart';

class QuizHistoryDetail extends StatelessWidget {
  final QuizHistory quizHistory;

  const QuizHistoryDetail({super.key, required this.quizHistory});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final formattedDate = DateFormat('MMM d, y').format(quizHistory.playedAt);
    final formattedTime = DateFormat('hh:mm a').format(quizHistory.playedAt);

    return Scaffold(
      appBar: customAppBar(
        context: context,
        title: 'Attempt Details',
        hasBackButton: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                color: colorScheme.surfaceContainer,
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Text(
                          quizHistory.quizTitle,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$formattedDate at $formattedTime',
                        style: TextStyle(
                          color: colorScheme.primary.withValues(alpha: 0.72),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          HistoryInfoChip(
                            icon: Icons.emoji_events_outlined,
                            label: 'Score ${quizHistory.scorePercent.round()}%',
                          ),
                          HistoryInfoChip(
                            icon: Icons.check_circle_outline_rounded,
                            label:
                                '${quizHistory.correctAnswers}/${quizHistory.totalQuestions} correct',
                          ),
                          HistoryInfoChip(
                            icon: Icons.timer_outlined,
                            label: _formatDuration(
                              quizHistory.elapsedTimeSeconds,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Your Answers',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                color: colorScheme.primary.withValues(alpha: 0.28),
                height: 1,
                width: double.infinity,
              ),
              const SizedBox(height: 16),
              ...List.generate(quizHistory.questions.length, (index) {
                final question = quizHistory.questions[index];
                final selectedAnswer = quizHistory.selectedAnswers[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: QuizHistoryQuestionItem(
                    question: question,
                    questionIndex: index,
                    selectedAnswer: selectedAnswer,
                  ),
                );
              }),
              const SizedBox(height: 16),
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
