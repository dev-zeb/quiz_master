import 'package:flutter/material.dart';
import 'package:quiz_master/features/quiz/domain/entities/question.dart';

class QuizHistoryQuestionItem extends StatelessWidget {
  final Question question;
  final int questionIndex;
  final List<String> selectedAnswer;

  const QuizHistoryQuestionItem({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.selectedAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final correctAnswers = question.effectiveCorrectAnswers;
    final res = _getAnswerInfoText(selectedAnswer, question, colorScheme);
    final String answerInfo = res[0];
    final Color backgroundColor = res[1];

    Color? fontColor;
    double? fontSize;

    return Card(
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
            if (question.isFillInBlank)
              _buildFillInBlankAnswer(context, colorScheme)
            else
              ...question.answers.map((ans) {
                final isCorrect = correctAnswers.contains(ans);
                final isSelected = selectedAnswer.contains(ans);

                Color bg;
                Icon? icon;

                fontSize = 15;
                fontColor = colorScheme.primary;
                if (isSelected && isCorrect) {
                  bg = colorScheme.tertiary;
                  fontColor = colorScheme.onTertiary;
                  fontSize = 16;
                  icon = Icon(
                    Icons.check_circle,
                    color: colorScheme.onTertiary,
                  );
                } else if (isSelected && !isCorrect) {
                  bg = colorScheme.error;
                  fontColor = colorScheme.onError;
                  icon = Icon(Icons.cancel, color: colorScheme.onError);
                } else if (isCorrect) {
                  bg = colorScheme.tertiary.withValues(alpha: 0.2);
                  icon = Icon(Icons.check, color: colorScheme.tertiary);
                } else {
                  bg = colorScheme.primary.withValues(alpha: 0.05);
                  icon = null;
                }

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          ans,
                          style: TextStyle(
                            color: fontColor,
                            fontSize: fontSize,
                          ),
                        ),
                      ),
                      ?icon,
                      if (icon != null) const SizedBox(width: 8),
                    ],
                  ),
                );
              }),
            Padding(
              padding: EdgeInsets.only(top: 8.0, left: 8),
              child: Text(
                answerInfo,
                style: TextStyle(color: backgroundColor, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFillInBlankAnswer(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final isCorrect = question.isAnswerCorrect(selectedAnswer);
    final selectedText = selectedAnswer.isEmpty
        ? 'Not answered'
        : selectedAnswer.first;
    final bg = isCorrect
        ? colorScheme.tertiary.withValues(alpha: 0.2)
        : colorScheme.error.withValues(alpha: 0.18);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _answerLine(
            label: 'Your answer',
            value: selectedText,
            color: isCorrect ? colorScheme.tertiary : colorScheme.error,
          ),
          const SizedBox(height: 8),
          _answerLine(
            label: 'Correct answer',
            value: question.effectiveCorrectAnswers.join(', '),
            color: colorScheme.tertiary,
          ),
        ],
      ),
    );
  }

  Widget _answerLine({
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Text(value, style: TextStyle(color: color)),
        ),
      ],
    );
  }

  List<dynamic> _getAnswerInfoText(
    List<String> selectedAnswer,
    Question question,
    ColorScheme colorScheme,
  ) {
    final isCorrect = question.isAnswerCorrect(selectedAnswer);
    final isSelected = !question.isSkipped(selectedAnswer);

    if (isSelected && isCorrect) {
      return ['Correct Answer!', colorScheme.tertiary];
    } else if (!isSelected) {
      return ['You did not answer this question.', colorScheme.tertiary];
    } else if (!isCorrect) {
      return ['Wrong Answer!', colorScheme.error];
    }

    return ['', colorScheme.primary];
  }
}
