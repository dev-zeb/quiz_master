import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/domain/repositories/quiz_repository.dart';

class QuizUseCases {
  const QuizUseCases(this._repository);

  final QuizRepository _repository;

  Future<void> addQuiz(Quiz quiz) => _repository.addQuiz(quiz);

  Future<void> updateQuiz(Quiz quiz) => _repository.updateQuiz(quiz);

  Future<void> deleteQuizById(String id) => _repository.deleteQuizById(id);

  List<Quiz> getQuizzes() => _repository.getQuizzes();

  Quiz? getQuizById(String id) => _repository.getQuizById(id);

  Future<void> addQuizHistory(QuizHistory history) {
    return _repository.addQuizHistory(history);
  }

  List<QuizHistory> getQuizHistoryList() => _repository.getQuizHistoryList();

  QuizHistory? getQuizHistoryById(String id) {
    return _repository.getQuizHistoryById(id);
  }

  Future<void> syncQuizzes({required String userId}) {
    return _repository.syncQuizzes(userId: userId);
  }
}
