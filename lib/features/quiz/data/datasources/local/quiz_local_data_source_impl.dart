import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:quiz_master/core/config/strings.dart';
import 'package:quiz_master/features/quiz/data/datasources/local/quiz_local_data_source.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_history_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_play_record_model.dart';

final hiveLocalDataSourceProvider = Provider<QuizLocalDataSource>((ref) {
  final quizBox = Hive.box<QuizModel>(AppStrings.quizBoxName);
  final quizHistoryBox =
      Hive.box<QuizHistoryModel>(AppStrings.quizHistoryBoxName);

  // NEW: separate box for summary play records
  final quizPlayRecordBox =
      Hive.box<QuizPlayRecordModel>(AppStrings.quizPlayRecordBoxName);

  return HiveLocalDataSource(quizBox, quizHistoryBox, quizPlayRecordBox);
});

class HiveLocalDataSource implements QuizLocalDataSource {
  final Box<QuizModel> quizBox;
  final Box<QuizHistoryModel> quizHistoryBox;
  final Box<QuizPlayRecordModel> quizPlayRecordBox;

  HiveLocalDataSource(
    this.quizBox,
    this.quizHistoryBox,
    this.quizPlayRecordBox,
  );

  @override
  Future<void> addQuiz(QuizModel quiz) async {
    await quizBox.put(quiz.id, quiz);
  }

  @override
  Future<void> deleteQuizById(String id) async {
    await quizBox.delete(id);
  }

  @override
  QuizModel? getQuizById(String id) {
    return quizBox.get(id);
  }

  @override
  List<QuizModel> getQuizzes() {
    return quizBox.values.toList();
  }

  @override
  Future<void> updateQuiz(QuizModel quiz) async {
    await quizBox.put(quiz.id, quiz);
  }

  @override
  Future<void> upsertQuizzes(List<QuizModel> quizzes) async {
    await quizBox.putAll({
      for (final quiz in quizzes) quiz.id: quiz,
    });
  }

  @override
  Future<void> addQuizHistory(QuizHistoryModel quizHistory) async {
    await quizHistoryBox.put(quizHistory.id, quizHistory);
  }

  @override
  List<QuizHistoryModel> getQuizHistoryList() {
    return quizHistoryBox.values.toList();
  }

  @override
  QuizHistoryModel? getQuizHistoryById(String id) {
    return quizHistoryBox.get(id);
  }

  // SUMMARY PLAY RECORDS

  @override
  Future<void> addPlayRecord(QuizPlayRecordModel record) async {
    await quizPlayRecordBox.put(record.id, record);
  }

  @override
  List<QuizPlayRecordModel> getPlayRecords() {
    return quizPlayRecordBox.values.toList();
  }

  @override
  QuizPlayRecordModel? getPlayRecordById(String id) {
    return quizPlayRecordBox.get(id);
  }
}
