enum QuestionType { singleChoice, multipleChoice, fillInBlank }

class Question {
  final String id;
  final String text;
  final List<String> answers;
  final QuestionType type;
  final List<String> correctAnswers;

  const Question({
    required this.id,
    required this.text,
    required this.answers,
    this.type = QuestionType.singleChoice,
    this.correctAnswers = const [],
  });

  Question copyWith({
    String? id,
    String? text,
    List<String>? answers,
    QuestionType? type,
    List<String>? correctAnswers,
  }) {
    return Question(
      id: id ?? this.id,
      text: text ?? this.text,
      answers: answers ?? this.answers,
      type: type ?? this.type,
      correctAnswers: correctAnswers ?? this.correctAnswers,
    );
  }

  List<String> get effectiveCorrectAnswers {
    if (correctAnswers.isNotEmpty) return correctAnswers;
    return answers.isEmpty ? const [] : [answers.first];
  }

  String get correctAnswer =>
      effectiveCorrectAnswers.isEmpty ? '' : effectiveCorrectAnswers.first;

  bool get isSingleChoice => type == QuestionType.singleChoice;
  bool get isMultipleChoice => type == QuestionType.multipleChoice;
  bool get isFillInBlank => type == QuestionType.fillInBlank;

  bool isAnswerCorrect(List<String> selectedAnswers) {
    if (isSkipped(selectedAnswers)) return false;

    if (isFillInBlank) {
      final selected = _normalizeText(selectedAnswers.first);
      return effectiveCorrectAnswers
          .map(_normalizeText)
          .any((answer) => answer == selected);
    }

    final selectedSet = selectedAnswers.toSet();
    final correctSet = effectiveCorrectAnswers.toSet();
    return selectedSet.length == correctSet.length &&
        selectedSet.containsAll(correctSet);
  }

  bool isSkipped(List<String> selectedAnswers) {
    return selectedAnswers.isEmpty ||
        selectedAnswers.every((answer) => answer.trim().isEmpty);
  }

  List<String> get shuffledAnswers {
    final shuffledList = List.of(answers);
    shuffledList.shuffle();
    return shuffledList;
  }

  static String _normalizeText(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
}
