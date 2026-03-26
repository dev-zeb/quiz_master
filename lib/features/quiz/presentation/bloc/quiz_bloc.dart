import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_event.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_state.dart';

import '../../../auth/domain/usecases/auth_use_cases.dart';
import '../../domain/entities/quiz.dart';
import '../../domain/usecases/quiz_use_cases.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc({
    required QuizUseCases quizUseCases,
    required AuthUseCases authUseCases,
  }) : _repo = quizUseCases,
       _authUseCases = authUseCases,
       super(const QuizInitial()) {
    on<QuizBootstrapped>(_onBootstrapped);
    on<QuizReloadRequested>(_onReload);
    on<QuizAdded>(_onAdd);
    on<QuizUpdated>(_onUpdate);
    on<QuizDeleted>(_onDelete);
    on<QuizHistoryAdded>(_onHistoryAdded);
    on<QuizSyncRequested>(_onSync);
  }

  final QuizUseCases _repo;
  final AuthUseCases _authUseCases;

  Future<void> _onBootstrapped(
    QuizBootstrapped event,
    Emitter<QuizState> emit,
  ) async {
    await _loadLocal(emit);

    final user = _authUseCases.currentUser;
    if (user != null) {
      add(QuizSyncRequested(user.id));
    }
  }

  Future<void> _onReload(
    QuizReloadRequested event,
    Emitter<QuizState> emit,
  ) async {
    await _loadLocal(emit);
  }

  Future<void> _onAdd(QuizAdded event, Emitter<QuizState> emit) async {
    try {
      emit(
        QuizLoadInProgress(quizzes: state.quizzes, histories: state.histories),
      );
      await _repo.addQuiz(event.quiz);
      await _loadLocal(emit);
    } catch (e) {
      emit(
        QuizLoadFailure(
          error: e,
          quizzes: state.quizzes,
          histories: state.histories,
        ),
      );
    }
  }

  Future<void> _onUpdate(QuizUpdated event, Emitter<QuizState> emit) async {
    try {
      emit(
        QuizLoadInProgress(quizzes: state.quizzes, histories: state.histories),
      );
      await _repo.updateQuiz(event.quiz);
      await _loadLocal(emit);
    } catch (e) {
      emit(
        QuizLoadFailure(
          error: e,
          quizzes: state.quizzes,
          histories: state.histories,
        ),
      );
    }
  }

  Future<void> _onDelete(QuizDeleted event, Emitter<QuizState> emit) async {
    try {
      emit(
        QuizLoadInProgress(quizzes: state.quizzes, histories: state.histories),
      );
      await _repo.deleteQuizById(event.id);
      await _loadLocal(emit);
    } catch (e) {
      emit(
        QuizLoadFailure(
          error: e,
          quizzes: state.quizzes,
          histories: state.histories,
        ),
      );
    }
  }

  Future<void> _onHistoryAdded(
    QuizHistoryAdded event,
    Emitter<QuizState> emit,
  ) async {
    try {
      await _repo.addQuizHistory(event.history);
      final quizzes = _repo.getQuizzes();
      final histories = _repo.getQuizHistoryList();
      emit(QuizLoadSuccess(quizzes: quizzes, histories: histories));
    } catch (e) {
      emit(
        QuizLoadFailure(
          error: e,
          quizzes: state.quizzes,
          histories: state.histories,
        ),
      );
    }
  }

  Future<void> _onSync(QuizSyncRequested event, Emitter<QuizState> emit) async {
    try {
      emit(
        QuizLoadInProgress(quizzes: state.quizzes, histories: state.histories),
      );
      await _repo.syncQuizzes(userId: event.userId);
      await _loadLocal(emit);
    } catch (e) {
      emit(
        QuizLoadFailure(
          error: e,
          quizzes: state.quizzes,
          histories: state.histories,
        ),
      );
    }
  }

  Future<void> _loadLocal(Emitter<QuizState> emit) async {
    try {
      final quizzes = _repo.getQuizzes();
      final histories = _repo.getQuizHistoryList();
      emit(QuizLoadSuccess(quizzes: quizzes, histories: histories));
    } catch (e) {
      emit(
        QuizLoadFailure(
          error: e,
          quizzes: state.quizzes,
          histories: state.histories,
        ),
      );
    }
  }

  Quiz? getQuizById(String id) => _repo.getQuizById(id);
}
