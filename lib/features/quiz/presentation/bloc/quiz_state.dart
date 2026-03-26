import 'package:equatable/equatable.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';

sealed class QuizState extends Equatable {
  const QuizState({this.quizzes = const [], this.histories = const []});

  final List<Quiz> quizzes;
  final List<QuizHistory> histories;

  @override
  List<Object?> get props => [quizzes, histories];
}

class QuizInitial extends QuizState {
  const QuizInitial();
}

class QuizLoadInProgress extends QuizState {
  const QuizLoadInProgress({
    super.quizzes = const [],
    super.histories = const [],
  });
}

class QuizLoadSuccess extends QuizState {
  const QuizLoadSuccess({required super.quizzes, required super.histories});
}

class QuizLoadFailure extends QuizState {
  const QuizLoadFailure({
    required this.error,
    super.quizzes = const [],
    super.histories = const [],
  });

  final Object error;

  @override
  List<Object?> get props => [...super.props, error];
}

extension QuizStateX on QuizState {
  bool get isLoading => this is QuizInitial || this is QuizLoadInProgress;

  Object? get errorOrNull {
    final currentState = this;
    return currentState is QuizLoadFailure ? currentState.error : null;
  }
}
