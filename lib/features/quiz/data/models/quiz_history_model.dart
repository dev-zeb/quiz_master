import 'package:hive/hive.dart';
import 'package:quiz_master/features/quiz/data/models/question_model.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';

part 'quiz_history_model.g.dart';

@HiveType(typeId: 3)
class QuizHistoryModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String quizId;

  @HiveField(2)
  final String quizTitle;

  @HiveField(3)
  final List<QuestionModel> questions;

  @HiveField(4)
  final List<dynamic> selectedAnswers;

  @HiveField(5)
  final DateTime playedAt;

  @HiveField(6)
  final int elapsedTimeSeconds;

  @HiveField(7)
  final int totalDurationSeconds;

  @HiveField(8)
  final String? userId;

  @HiveField(9)
  final int xpEarned;

  @HiveField(10)
  final int attemptCount;

  QuizHistoryModel({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    required this.questions,
    required this.selectedAnswers,
    required this.playedAt,
    required this.elapsedTimeSeconds,
    required this.totalDurationSeconds,
    required this.userId,
    this.xpEarned = 0,
    this.attemptCount = 1,
  });

  // Convert from domain entity to data model
  factory QuizHistoryModel.fromEntity(QuizHistory quizHistory) {
    return QuizHistoryModel(
      id: quizHistory.id,
      quizId: quizHistory.quizId,
      quizTitle: quizHistory.quizTitle,
      questions: quizHistory.questions
          .map((question) => QuestionModel.fromEntity(question))
          .toList(),
      selectedAnswers: quizHistory.selectedAnswers,
      playedAt: quizHistory.playedAt,
      elapsedTimeSeconds: quizHistory.elapsedTimeSeconds,
      totalDurationSeconds: quizHistory.totalDurationSeconds,
      userId: quizHistory.userId,
      xpEarned: quizHistory.xpEarned,
      attemptCount: quizHistory.attemptCount,
    );
  }

  // Convert from data model to domain entity
  QuizHistory toEntity() {
    return QuizHistory(
      id: id,
      quizId: quizId,
      quizTitle: quizTitle,
      selectedAnswers: _normalizeSelectedAnswers(selectedAnswers),
      questions: questions.map((question) => question.toEntity()).toList(),
      playedAt: playedAt,
      elapsedTimeSeconds: elapsedTimeSeconds,
      totalDurationSeconds: totalDurationSeconds,
      xpEarned: xpEarned,
      attemptCount: attemptCount,
      userId: userId,
    );
  }

  List<List<String>> _normalizeSelectedAnswers(List<dynamic> values) {
    return values.map((value) {
      if (value == null) return <String>[];
      if (value is String) return value.trim().isEmpty ? <String>[] : [value];
      if (value is List) {
        return value
            .whereType<String>()
            .where((answer) => answer.trim().isNotEmpty)
            .toList();
      }
      return <String>[];
    }).toList();
  }
}
