import 'package:quiz_master/features/quiz/data/models/quiz_history_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_play_record_model.dart';

abstract class QuizLocalDataSource {
  QuizModel? getQuizById(String id);

  List<QuizModel> getQuizzes();

  Future<void> addQuiz(QuizModel quiz);

  Future<void> deleteQuizById(String id);

  Future<void> updateQuiz(QuizModel quiz);

  Future<void> upsertQuizzes(List<QuizModel> quizzes);

  // old detailed history (you can keep/remove as needed)
  Future<void> addQuizHistory(QuizHistoryModel quizHistory);

  List<QuizHistoryModel> getQuizHistoryList();

  QuizHistoryModel? getQuizHistoryById(String id);

  // NEW: summary history
  Future<void> addPlayRecord(QuizPlayRecordModel record);

  List<QuizPlayRecordModel> getPlayRecords();

  QuizPlayRecordModel? getPlayRecordById(String id);
}
