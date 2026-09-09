import 'package:flutter/material.dart';
import 'package:quiz_master/features/quiz/domain/entities/question.dart';

class QuizQuestionCard extends StatefulWidget {
  final String questionText;
  final int questionIndex;
  final QuestionType questionType;
  final List<String> answers;

  final List<String> selectedAnswer;
  final void Function(List<String> answer) onAnswerSelected;

  const QuizQuestionCard({
    super.key,
    required this.questionText,
    required this.questionIndex,
    required this.questionType,
    required this.answers,
    required this.selectedAnswer,
    required this.onAnswerSelected,
  });

  @override
  State<QuizQuestionCard> createState() => _QuizQuestionCardState();
}

class _QuizQuestionCardState extends State<QuizQuestionCard> {
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _textAnswerController;

  @override
  void initState() {
    super.initState();
    _textAnswerController = TextEditingController(
      text: widget.selectedAnswer.isEmpty ? '' : widget.selectedAnswer.first,
    );
  }

  @override
  void didUpdateWidget(covariant QuizQuestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionIndex != widget.questionIndex) {
      _textAnswerController.text = widget.selectedAnswer.isEmpty
          ? ''
          : widget.selectedAnswer.first;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textAnswerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = widget.selectedAnswer;

    return Scrollbar(
      controller: _scrollController,
      interactive: true,
      scrollbarOrientation: ScrollbarOrientation.right,
      thickness: 4.0,
      thumbVisibility: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                widget.questionText,
                style: TextStyle(color: colorScheme.primary, fontSize: 22),
              ),
              const SizedBox(height: 16),
              _buildAnswerInput(colorScheme, selected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerInput(ColorScheme colorScheme, List<String> selected) {
    if (widget.questionType == QuestionType.fillInBlank) {
      return TextField(
        controller: _textAnswerController,
        style: TextStyle(color: colorScheme.primary),
        decoration: InputDecoration(
          hintText: 'Type your answer',
          hintStyle: TextStyle(
            color: colorScheme.primary.withValues(alpha: 0.55),
          ),
          filled: true,
          fillColor: colorScheme.surfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: colorScheme.secondary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: colorScheme.secondary.withValues(alpha: 0.45),
            ),
          ),
        ),
        onChanged: (value) => widget.onAnswerSelected(
          value.trim().isEmpty ? <String>[] : [value],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.questionType == QuestionType.multipleChoice)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Select all correct answers.',
              style: TextStyle(
                color: colorScheme.primary.withValues(alpha: 0.75),
                fontSize: 14,
              ),
            ),
          ),
        ...widget.answers.map((answer) {
          final isSelected = selected.contains(answer);

          return Card(
            color: isSelected
                ? colorScheme.secondary
                : colorScheme.surfaceContainer,
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            child: widget.questionType == QuestionType.multipleChoice
                ? CheckboxListTile(
                    title: _answerText(answer, isSelected, colorScheme),
                    value: isSelected,
                    selected: isSelected,
                    activeColor: colorScheme.onSecondary,
                    checkColor: colorScheme.secondary,
                    controlAffinity: ListTileControlAffinity.leading,
                    visualDensity: VisualDensity.compact,
                    onChanged: (bool? value) {
                      final next = List<String>.from(selected);
                      if (value == true) {
                        next.add(answer);
                      } else {
                        next.remove(answer);
                      }
                      widget.onAnswerSelected(next);
                      setState(() {});
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  )
                : RadioListTile<String>(
                    title: _answerText(answer, isSelected, colorScheme),
                    dense: true,
                    groupValue: selected.isEmpty ? null : selected.first,
                    value: answer,
                    selected: isSelected,
                    activeColor: colorScheme.onSecondary,
                    selectedTileColor: colorScheme.primary,
                    tileColor: colorScheme.surfaceContainer,
                    controlAffinity: ListTileControlAffinity.leading,
                    visualDensity: VisualDensity.compact,
                    onChanged: (String? value) {
                      if (value == null) return;
                      widget.onAnswerSelected([value]);
                      setState(() {});
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
          );
        }),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _answerText(String answer, bool isSelected, ColorScheme colorScheme) {
    return Text(
      answer,
      style: TextStyle(
        color: isSelected ? colorScheme.onSecondary : colorScheme.primary,
        fontSize: 16,
      ),
    );
  }
}
