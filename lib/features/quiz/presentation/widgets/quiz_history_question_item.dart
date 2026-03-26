import 'package:flutter/material.dart';
import 'package:quiz_master/core/config/theme/app_themes.dart';
import 'package:quiz_master/features/quiz/domain/entities/question.dart';
import 'package:quiz_master/features/quiz/presentation/widgets/history_info_chip.dart';

class QuizHistoryQuestionItem extends StatelessWidget {
  final Question question;
  final int questionIndex;
  final String? selectedAnswer;

  const QuizHistoryQuestionItem({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.selectedAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final correctAnswer = question.correctAnswer;
    final answerStatus = _getAnswerStatus(
      selectedAnswer,
      correctAnswer,
      colorScheme,
    );

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Q${questionIndex + 1}: ${question.text}',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 12),
            HistoryInfoChip(
              icon: answerStatus.icon,
              label: answerStatus.label,
              foregroundColor: answerStatus.foregroundColor,
              backgroundColor: answerStatus.backgroundColor,
              borderColor: answerStatus.borderColor,
              iconBackgroundColor: answerStatus.iconBackgroundColor,
            ),
            const SizedBox(height: 12),
            ...question.answers.map((ans) {
              final isCorrect = ans == correctAnswer;
              final isSelected = ans == selectedAnswer;
              final optionTone = isSelected && isCorrect
                  ? colorScheme.tertiary
                  : isSelected && !isCorrect
                      ? colorScheme.error
                      : isCorrect
                          ? colorScheme.tertiary
                          : colorScheme.primary;
              final optionIcon = isSelected && isCorrect
                  ? Icons.check_circle
                  : isSelected && !isCorrect
                      ? Icons.cancel
                      : isCorrect
                          ? Icons.check
                          : null;

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: optionTone.withValues(
                    alpha: isSelected || isCorrect ? 0.08 : 0.04,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: optionTone.withValues(
                      alpha: isSelected || isCorrect ? 0.35 : 0.10,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        ans,
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: isSelected || isCorrect ? 15.5 : 15,
                          fontWeight: isSelected ? FontWeight.w600 : null,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          'Your answer',
                          style: TextStyle(
                            color: optionTone,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    if (optionIcon != null)
                      Icon(optionIcon, size: 18, color: optionTone),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  _AnswerStatus _getAnswerStatus(
    String? selectedAnswer,
    String correctAnswer,
    ColorScheme colorScheme,
  ) {
    final isCorrect = selectedAnswer == correctAnswer;
    final isSelected = selectedAnswer != '' && selectedAnswer != null;

    if (isSelected && isCorrect) {
      return _AnswerStatus(
        label: 'Correct answer',
        foregroundColor: colorScheme.onTertiary,
        backgroundColor: colorScheme.tertiary,
        borderColor: colorScheme.tertiary,
        iconBackgroundColor: colorScheme.onTertiary.withValues(alpha: 0.18),
        icon: Icons.check_circle_rounded,
      );
    }

    if (!isSelected) {
      return _AnswerStatus(
        label: 'Skipped',
        foregroundColor: Colors.white,
        backgroundColor: AppColors.warningOrange,
        borderColor: AppColors.warningOrange,
        iconBackgroundColor: Colors.white.withValues(alpha: 0.18),
        icon: Icons.remove_circle_outline_rounded,
      );
    }

    return _AnswerStatus(
      label: 'Wrong answer',
      foregroundColor: colorScheme.onError,
      backgroundColor: colorScheme.error,
      borderColor: colorScheme.error,
      iconBackgroundColor: colorScheme.onError.withValues(alpha: 0.18),
      icon: Icons.cancel_rounded,
    );
  }
}

class _AnswerStatus {
  const _AnswerStatus({
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.icon,
  });

  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final IconData icon;
}
