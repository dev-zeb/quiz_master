import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/features/quiz/domain/usecases/ai_quiz_use_cases.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/ai_quiz_bloc.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/ai_quiz_event.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/ai_quiz_state.dart';

import '../../../../helpers/fake_repositories.dart';

void main() {
  group('AiQuizBloc', () {
    late FakeAiQuizRepository repository;
    late AiQuizBloc bloc;

    setUp(() {
      repository = FakeAiQuizRepository();
      bloc = AiQuizBloc(AiQuizUseCases(repository));
    });

    tearDown(() async {
      await bloc.close();
    });

    test(
      'emits in-progress then success when text generation succeeds',
      () async {
        repository.generatedQuiz = sampleQuiz();
        final statesFuture = bloc.stream.take(2).toList();

        bloc.add(
          const AiQuizGenerateFromTextRequested(
            text: 'Create a math quiz',
            numQuestions: 5,
            durationSeconds: 120,
            userId: 'user-1',
          ),
        );

        final states = await statesFuture;

        expect(states.first, isA<AiQuizGenerationInProgress>());
        expect(states.last, isA<AiQuizGenerationSuccess>());
        expect((states.last as AiQuizGenerationSuccess).quiz?.id, 'quiz-1');
      },
    );

    test('emits failure when repository throws', () async {
      repository.generationError = StateError('generation failed');
      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(
        const AiQuizGenerateFromTextRequested(
          text: 'Create a science quiz',
          numQuestions: 5,
          durationSeconds: 120,
          userId: 'user-1',
        ),
      );

      final states = await statesFuture;

      expect(states.first, isA<AiQuizGenerationInProgress>());
      expect(states.last, isA<AiQuizGenerationFailure>());
    });
  });
}
