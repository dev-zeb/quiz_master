import 'package:flutter/material.dart';
import 'package:quiz_master/features/quiz/presentation/constants/quiz_strings.dart';
import 'package:quiz_master/core/utils/dialog_utils.dart';
import 'package:quiz_master/features/quiz/domain/entities/question.dart';

import 'quiz_text_field.dart';

class QuizFormQuestionItem extends StatefulWidget {
  final Question? question;

  const QuizFormQuestionItem({super.key, this.question});

  @override
  State<QuizFormQuestionItem> createState() => QuizFormQuestionItemState();
}

class QuizFormQuestionItemState extends State<QuizFormQuestionItem> {
  final TextEditingController _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [];
  final List<TextEditingController> _blankAnswerControllers = [];
  final GlobalKey<FormState> questionFormKey = GlobalKey();
  QuestionType _questionType = QuestionType.singleChoice;
  final Set<int> _correctAnswerIndexes = {0};

  @override
  void initState() {
    super.initState();

    if (widget.question != null) {
      final question = widget.question!;
      _questionController.text = question.text;
      _questionType = question.type;

      if (question.isFillInBlank) {
        final answers = question.effectiveCorrectAnswers.isEmpty
            ? ['']
            : question.effectiveCorrectAnswers;
        for (final answer in answers) {
          _addBlankAnswer(answerText: answer);
        }
      } else {
        for (final answer in question.answers) {
          _addOption(optionText: answer);
        }
        _correctAnswerIndexes
          ..clear()
          ..addAll(
            question.effectiveCorrectAnswers
                .map((answer) => question.answers.indexOf(answer))
                .where((index) => index >= 0),
          );
        if (_correctAnswerIndexes.isEmpty) _correctAnswerIndexes.add(0);
      }
    } else {
      _addOption();
      _addOption();
      _addBlankAnswer();
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    for (var controller in _blankAnswerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Form(
          key: questionFormKey,
          child: QuizTextField(
            hintText: 'Enter question',
            textEditingController: _questionController,
            onChanged: (_) {
              if (questionFormKey.currentState != null) {
                questionFormKey.currentState!.validate();
              }
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter the question.';
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<QuestionType>(
          initialValue: _questionType,
          dropdownColor: colorScheme.surfaceContainer,
          decoration: InputDecoration(
            labelText: 'Question type',
            labelStyle: TextStyle(color: colorScheme.primary),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colorScheme.primary),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colorScheme.secondary),
            ),
          ),
          style: TextStyle(color: colorScheme.primary),
          items: const [
            DropdownMenuItem(
              value: QuestionType.singleChoice,
              child: Text('Single correct answer'),
            ),
            DropdownMenuItem(
              value: QuestionType.multipleChoice,
              child: Text('Multiple correct answers'),
            ),
            DropdownMenuItem(
              value: QuestionType.fillInBlank,
              child: Text('Fill in the blank'),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            _setQuestionType(value);
          },
        ),
        const SizedBox(height: 16),
        if (_questionType == QuestionType.fillInBlank)
          _buildBlankAnswerInputs(colorScheme)
        else
          _buildChoiceInputs(colorScheme),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildChoiceInputs(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(QuizStrings.options, style: TextStyle(color: colorScheme.primary)),
        const SizedBox(height: 8),
        for (var i = 0; i < _optionControllers.length; i++)
          _buildChoiceRow(i, colorScheme),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Material(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              clipBehavior: Clip.antiAlias,
              color: colorScheme.primary,
              child: InkWell(
                onTap: _addOption,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Icon(Icons.add, color: colorScheme.onPrimary, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        QuizStrings.addOption,
                        style: TextStyle(color: colorScheme.onPrimary),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChoiceRow(int index, ColorScheme colorScheme) {
    final isCorrect = _correctAnswerIndexes.contains(index);
    final canDelete = _optionControllers.length > 2;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (_questionType == QuestionType.singleChoice)
            Radio<int>(
              value: index,
              groupValue: _correctAnswerIndexes.first,
              fillColor: WidgetStateProperty.resolveWith<Color>(
                (states) => states.contains(WidgetState.selected)
                    ? colorScheme.primary
                    : colorScheme.primary.withValues(alpha: 0.6),
              ),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _correctAnswerIndexes
                    ..clear()
                    ..add(value);
                });
              },
            )
          else
            Checkbox(
              value: isCorrect,
              fillColor: WidgetStateProperty.resolveWith<Color>(
                (states) => states.contains(WidgetState.selected)
                    ? colorScheme.primary
                    : colorScheme.primary.withValues(alpha: 0.2),
              ),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _correctAnswerIndexes.add(index);
                  } else {
                    _correctAnswerIndexes.remove(index);
                  }
                });
              },
            ),
          Expanded(
            child: QuizTextField(
              hintText: '${QuizStrings.option} ${index + 1}',
              textEditingController: _optionControllers[index],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.remove_circle_outline,
              color: canDelete
                  ? colorScheme.error
                  : colorScheme.primary.withValues(alpha: 0.3),
            ),
            onPressed: canDelete ? () => _removeOption(index) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBlankAnswerInputs(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Accepted answers', style: TextStyle(color: colorScheme.primary)),
        const SizedBox(height: 8),
        for (var i = 0; i < _blankAnswerControllers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: QuizTextField(
                    hintText: 'Answer ${i + 1}',
                    textEditingController: _blankAnswerControllers[i],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.remove_circle_outline,
                    color: _blankAnswerControllers.length <= 1
                        ? colorScheme.primary.withValues(alpha: 0.3)
                        : colorScheme.error,
                  ),
                  onPressed: _blankAnswerControllers.length <= 1
                      ? null
                      : () => _removeBlankAnswer(i),
                ),
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Material(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              clipBehavior: Clip.antiAlias,
              color: colorScheme.primary,
              child: InkWell(
                onTap: _addBlankAnswer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Icon(Icons.add, color: colorScheme.onPrimary, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        'Add answer',
                        style: TextStyle(color: colorScheme.onPrimary),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _addOption({String? optionText}) {
    setState(() {
      _optionControllers.add(TextEditingController(text: optionText));
    });
  }

  void _addBlankAnswer({String? answerText}) {
    setState(() {
      _blankAnswerControllers.add(TextEditingController(text: answerText));
    });
  }

  void _setQuestionType(QuestionType value) {
    setState(() {
      _questionType = value;
      if (_questionType == QuestionType.fillInBlank &&
          _blankAnswerControllers.isEmpty) {
        _blankAnswerControllers.add(TextEditingController());
      }

      if (_questionType != QuestionType.fillInBlank &&
          _optionControllers.isEmpty) {
        _optionControllers
          ..add(TextEditingController())
          ..add(TextEditingController());
        _correctAnswerIndexes
          ..clear()
          ..add(0);
      }
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length <= 2) return; // Maintain minimum 2 options
    setState(() {
      _optionControllers[index].dispose();
      _optionControllers.removeAt(index);
      final shiftedIndexes = _correctAnswerIndexes
          .where((correctIndex) => correctIndex != index)
          .map(
            (correctIndex) =>
                correctIndex > index ? correctIndex - 1 : correctIndex,
          )
          .toSet();
      _correctAnswerIndexes
        ..clear()
        ..addAll(shiftedIndexes);
      if (_correctAnswerIndexes.isEmpty) _correctAnswerIndexes.add(0);
    });
  }

  void _removeBlankAnswer(int index) {
    if (_blankAnswerControllers.length <= 1) return;
    setState(() {
      _blankAnswerControllers[index].dispose();
      _blankAnswerControllers.removeAt(index);
    });
  }

  bool _hasDuplicateOptions() {
    // Get all non-empty options and trim them
    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    // Check for duplicates
    final uniqueOptions = options.toSet();
    return uniqueOptions.length != options.length;
  }

  bool _hasDuplicateBlankAnswers() {
    final answers = _blankAnswerControllers
        .map((c) => c.text.trim().toLowerCase())
        .where((text) => text.isNotEmpty)
        .toList();

    final uniqueAnswers = answers.toSet();
    return uniqueAnswers.length != answers.length;
  }

  Question? getQuestion() {
    final colorScheme = Theme.of(context).colorScheme;

    final question = _questionController.text.trim();
    if (question.isEmpty) {
      showSnackBar(
        context: context,
        message: QuizStrings.pleaseEnterQuestionAndOptions,
        backgroundColor: colorScheme.error,
        textColor: colorScheme.onError,
      );
      return null;
    }

    if (_questionType == QuestionType.fillInBlank) {
      final answers = _blankAnswerControllers
          .map((c) => c.text.trim())
          .where((text) => text.isNotEmpty)
          .toList();

      if (answers.isEmpty) {
        showSnackBar(
          context: context,
          message: 'Please enter at least one correct answer.',
          backgroundColor: colorScheme.error,
          textColor: colorScheme.onError,
        );
        return null;
      }

      if (_hasDuplicateBlankAnswers()) {
        showSnackBar(
          context: context,
          message: QuizStrings.optionsMustBeUnique,
          backgroundColor: colorScheme.error,
          textColor: colorScheme.onError,
        );
        return null;
      }

      return Question(
        id: widget.question?.id ?? UniqueKey().toString(),
        text: question,
        answers: answers,
        type: QuestionType.fillInBlank,
        correctAnswers: answers,
      );
    }

    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    // Check for duplicate options
    if (_hasDuplicateOptions()) {
      showSnackBar(
        context: context,
        message: QuizStrings.optionsMustBeUnique,
        backgroundColor: colorScheme.error,
        textColor: colorScheme.onError,
      );
      return null;
    }

    if (options.length < 2) {
      showSnackBar(
        context: context,
        message: QuizStrings.pleaseEnterQuestionAndOptions,
        backgroundColor: colorScheme.error,
        textColor: colorScheme.onError,
      );
      return null;
    }

    final validCorrectIndexes =
        _correctAnswerIndexes
            .where((index) => index >= 0 && index < options.length)
            .toList()
          ..sort();

    if (validCorrectIndexes.isEmpty) {
      showSnackBar(
        context: context,
        message: 'Please select at least one correct answer.',
        backgroundColor: colorScheme.error,
        textColor: colorScheme.onError,
      );
      return null;
    }

    return Question(
      id: widget.question?.id ?? UniqueKey().toString(),
      text: question,
      answers: options,
      type: _questionType,
      correctAnswers: validCorrectIndexes
          .map((index) => options[index])
          .toList(),
    );
  }
}
