import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/repositories/ai_quiz_repository.dart';

class AiQuizUseCases {
  const AiQuizUseCases(this._repository);

  final AiQuizRepository _repository;

  Future<Quiz> generateQuizFromText({
    required String text,
    required int numQuestions,
    required String? userId,
    required int durationSeconds,
  }) {
    return _repository.generateQuizFromText(
      text: text,
      numQuestions: numQuestions,
      userId: userId,
      durationSeconds: durationSeconds,
    );
  }

  Future<Quiz> generateQuizFromFile({
    required List<int> bytes,
    required String filename,
    required int numQuestions,
    required String? userId,
    required int durationSeconds,
    String? extraInstructions,
  }) {
    return _repository.generateQuizFromFile(
      bytes: bytes,
      filename: filename,
      numQuestions: numQuestions,
      userId: userId,
      durationSeconds: durationSeconds,
      extraInstructions: extraInstructions,
    );
  }
}
