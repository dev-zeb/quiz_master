import 'package:hive/hive.dart';
import 'package:quiz_master/features/quiz/domain/entities/question.dart';

part 'question_model.g.dart';

@HiveType(typeId: 2)
class QuestionModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final List<String> answers;

  @HiveField(3)
  final String? type;

  @HiveField(4)
  final List<String>? correctAnswers;

  QuestionModel({
    required this.id,
    required this.text,
    required this.answers,
    this.type,
    this.correctAnswers,
  });

  // Convert from domain entity to data model
  factory QuestionModel.fromEntity(Question question) {
    return QuestionModel(
      id: question.id,
      text: question.text,
      answers: question.answers,
      type: question.type.name,
      correctAnswers: question.effectiveCorrectAnswers,
    );
  }

  // Convert from data model to domain entity
  Question toEntity() {
    return Question(
      id: id,
      text: text,
      answers: answers,
      type: _questionTypeFromString(type),
      correctAnswers:
          correctAnswers ?? (answers.isEmpty ? const [] : [answers.first]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'answers': answers,
      'type': type,
      'correctAnswers': correctAnswers,
    };
  }

  factory QuestionModel.fromMap(Map<String, dynamic> data) {
    return QuestionModel(
      id: data['id'] as String,
      text: data['text'] as String,
      answers: List<String>.from(data['answers'] as List<dynamic>),
      type: data['type'] as String?,
      correctAnswers: data['correctAnswers'] == null
          ? null
          : List<String>.from(data['correctAnswers'] as List<dynamic>),
    );
  }

  QuestionType _questionTypeFromString(String? value) {
    switch (value) {
      case 'multipleChoice':
        return QuestionType.multipleChoice;
      case 'fillInBlank':
        return QuestionType.fillInBlank;
      default:
        return QuestionType.singleChoice;
    }
  }
}
