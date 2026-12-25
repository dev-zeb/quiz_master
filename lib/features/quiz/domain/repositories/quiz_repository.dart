import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_play_record.dart';

abstract class QuizRepository {
  Future<void> addQuiz(Quiz quiz);

  Future<void> deleteQuizById(String id);

  Future<void> updateQuiz(Quiz quiz);

  List<Quiz> getQuizzes();

  Quiz? getQuizById(String id);

  // old detailed history (you can keep or phase out)
  Future<void> addQuizHistory(QuizHistory quizHistory);

  List<QuizHistory> getQuizHistoryList();

  QuizHistory? getQuizHistoryById(String id);

  Future<void> syncQuizzes({required String userId});

  // NEW: summary play records
  Future<void> addQuizPlayRecord(QuizPlayRecord record);

  List<QuizPlayRecord> getQuizPlayRecords();

  QuizPlayRecord? getQuizPlayRecordById(String id);
}
