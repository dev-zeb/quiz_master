import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:quiz_master/features/quiz/domain/usecases/quiz_use_cases.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_event.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_state.dart';

import '../../../../helpers/fake_repositories.dart';

void main() {
  group('QuizBloc', () {
    late FakeQuizRepository quizRepository;
    late FakeAuthRepository authRepository;
    late QuizBloc bloc;

    setUp(() {
      quizRepository = FakeQuizRepository();
      authRepository = FakeAuthRepository();
      bloc = QuizBloc(
        quizUseCases: QuizUseCases(quizRepository),
        authUseCases: AuthUseCases(authRepository),
      );
    });

    tearDown(() async {
      await bloc.close();
      await authRepository.dispose();
    });

    test('emits loading then success when adding a quiz', () async {
      final quiz = sampleQuiz();
      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(QuizAdded(quiz));

      final states = await statesFuture;

      expect(states.first, isA<QuizLoadInProgress>());
      expect(states.last, isA<QuizLoadSuccess>());
      expect((states.last as QuizLoadSuccess).quizzes.single.id, quiz.id);
    });

    test('emits failure when local loading throws', () async {
      quizRepository.loadError = StateError('load failed');
      final statesFuture = bloc.stream.take(1).toList();

      bloc.add(QuizReloadRequested());

      final states = await statesFuture;

      expect(states.single, isA<QuizLoadFailure>());
    });
  });
}
