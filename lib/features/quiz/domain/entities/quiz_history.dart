import 'package:quiz_master/features/quiz/domain/entities/question.dart';

class QuizHistory {
  final String id;
  final String quizId;
  final String quizTitle;
  final List<List<String>> selectedAnswers;
  final List<Question> questions;
  final DateTime playedAt;
  final int elapsedTimeSeconds;
  final int totalDurationSeconds;
  final int xpEarned;
  final int attemptCount;
  final String? userId; // null = offline/local

  QuizHistory({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    required this.selectedAnswers,
    required this.questions,
    required this.playedAt,
    required this.elapsedTimeSeconds,
    required this.totalDurationSeconds,
    this.xpEarned = 0,
    this.attemptCount = 1,
    this.userId,
  });

  QuizHistory toEntity() {
    return QuizHistory(
      id: id,
      quizId: quizId,
      quizTitle: quizTitle,
      questions: questions,
      selectedAnswers: selectedAnswers,
      playedAt: playedAt,
      elapsedTimeSeconds: elapsedTimeSeconds,
      totalDurationSeconds: totalDurationSeconds,
      xpEarned: xpEarned,
      attemptCount: attemptCount,
      userId: userId,
    );
  }

  int get totalQuestions => questions.length;

  int get correctAnswers => List.generate(questions.length, (i) {
    final selected = selectedAnswers[i];
    return questions[i].isAnswerCorrect(selected) ? 1 : 0;
  }).fold(0, (a, b) => a + b);

  int get skippedAnswers => List.generate(questions.length, (i) {
    return questions[i].isSkipped(selectedAnswers[i]) ? 1 : 0;
  }).fold(0, (a, b) => a + b);

  int get wrongAnswers => totalQuestions - correctAnswers - skippedAnswers;

  double get scorePercent =>
      totalQuestions == 0 ? 0.0 : (correctAnswers / totalQuestions) * 100;

  double get avgTimePerQuestionSeconds =>
      totalQuestions == 0 ? 0.0 : elapsedTimeSeconds / totalQuestions;

  List<int> get reviewQuestionIndexes {
    return List.generate(questions.length, (index) => index)
        .where(
          (index) => !questions[index].isAnswerCorrect(selectedAnswers[index]),
        )
        .toList();
  }

  static int calculateXp({
    required bool isFirstAttempt,
    required int correctAnswers,
    required int wrongAnswers,
  }) {
    final correctXp = isFirstAttempt ? 10 : 5;
    final wrongXp = isFirstAttempt ? 3 : 1;
    return (correctAnswers * correctXp) + (wrongAnswers * wrongXp);
  }

  static String formatAttemptCount(int attemptCount) {
    final normalized = attemptCount <= 0 ? 1 : attemptCount;
    final mod100 = normalized % 100;
    if (mod100 >= 11 && mod100 <= 13) return '${normalized}th attempt';

    switch (normalized % 10) {
      case 1:
        return '${normalized}st attempt';
      case 2:
        return '${normalized}nd attempt';
      case 3:
        return '${normalized}rd attempt';
      default:
        return '${normalized}th attempt';
    }
  }
}

// user_profile.dart (for future use)
class UserProfile {
  final String userId;
  final String name;
  final String email;

  UserProfile({required this.userId, required this.name, required this.email});
}
