import 'package:equatable/equatable.dart';
import '../../domain/entities/quiz.dart';

sealed class AiQuizState extends Equatable {
  const AiQuizState({this.quiz});

  final Quiz? quiz;

  @override
  List<Object?> get props => [quiz];
}

class AiQuizInitial extends AiQuizState {
  const AiQuizInitial();
}

class AiQuizGenerationInProgress extends AiQuizState {
  const AiQuizGenerationInProgress();
}

class AiQuizGenerationSuccess extends AiQuizState {
  const AiQuizGenerationSuccess(Quiz generatedQuiz)
    : super(quiz: generatedQuiz);
}

class AiQuizGenerationFailure extends AiQuizState {
  const AiQuizGenerationFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [...super.props, error];
}

extension AiQuizStateX on AiQuizState {
  bool get isLoading => this is AiQuizGenerationInProgress;

  Object? get errorOrNull {
    final currentState = this;
    return currentState is AiQuizGenerationFailure ? currentState.error : null;
  }
}
