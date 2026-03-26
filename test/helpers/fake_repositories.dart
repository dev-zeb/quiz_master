import 'dart:async';

import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';
import 'package:quiz_master/features/quiz/domain/entities/question.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/domain/repositories/ai_quiz_repository.dart';
import 'package:quiz_master/features/quiz/domain/repositories/quiz_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;
  Object? signInError;
  Object? signUpError;
  Object? googleSignInError;
  Object? signOutError;

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  void emitAuthState(AppUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  void seedCurrentUser(AppUser? user) {
    _currentUser = user;
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    if (googleSignInError != null) throw googleSignInError!;
    return _currentUser;
  }

  @override
  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    return _currentUser;
  }

  @override
  Future<AppUser?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (signUpError != null) throw signUpError!;
    return _currentUser;
  }

  @override
  Future<void> signOut() async {
    if (signOutError != null) throw signOutError!;
    _currentUser = null;
  }

  @override
  AppUser? get currentUser => _currentUser;

  Future<void> dispose() => _controller.close();
}

class FakeQuizRepository implements QuizRepository {
  List<Quiz> quizzes = [];
  List<QuizHistory> histories = [];
  Object? loadError;
  Object? mutationError;
  Object? syncError;

  @override
  Future<void> addQuiz(Quiz quiz) async {
    if (mutationError != null) throw mutationError!;
    quizzes = [...quizzes, quiz];
  }

  @override
  Future<void> deleteQuizById(String id) async {
    if (mutationError != null) throw mutationError!;
    quizzes = quizzes.where((quiz) => quiz.id != id).toList();
  }

  @override
  Quiz? getQuizById(String id) {
    for (final quiz in quizzes) {
      if (quiz.id == id) return quiz;
    }
    return null;
  }

  @override
  List<Quiz> getQuizzes() {
    if (loadError != null) throw loadError!;
    return List<Quiz>.from(quizzes);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    if (mutationError != null) throw mutationError!;
    quizzes = [
      for (final currentQuiz in quizzes)
        if (currentQuiz.id == quiz.id) quiz else currentQuiz,
    ];
  }

  @override
  Future<void> addQuizHistory(QuizHistory quizHistory) async {
    if (mutationError != null) throw mutationError!;
    histories = [...histories, quizHistory];
  }

  @override
  QuizHistory? getQuizHistoryById(String id) {
    for (final history in histories) {
      if (history.id == id) return history;
    }
    return null;
  }

  @override
  List<QuizHistory> getQuizHistoryList() {
    if (loadError != null) throw loadError!;
    return List<QuizHistory>.from(histories);
  }

  @override
  Future<void> syncQuizzes({required String userId}) async {
    if (syncError != null) throw syncError!;
  }
}

class FakeAiQuizRepository implements AiQuizRepository {
  Quiz? generatedQuiz;
  Object? generationError;

  @override
  Future<Quiz> generateQuizFromText({
    required String text,
    required int numQuestions,
    required String? userId,
    required int durationSeconds,
  }) async {
    if (generationError != null) throw generationError!;
    return generatedQuiz!;
  }

  @override
  Future<Quiz> generateQuizFromFile({
    required List<int> bytes,
    required String filename,
    required int numQuestions,
    required String? userId,
    required int durationSeconds,
    String? extraInstructions,
  }) async {
    if (generationError != null) throw generationError!;
    return generatedQuiz!;
  }
}

AppUser sampleUser() {
  return const AppUser(
    id: 'user-1',
    email: 'user@example.com',
    displayName: 'Quiz User',
  );
}

Quiz sampleQuiz({String id = 'quiz-1', String title = 'Sample Quiz'}) {
  return Quiz(
    id: id,
    title: title,
    questions: const [
      Question(
        id: 'question-1',
        text: 'What is 2 + 2?',
        answers: ['4', '3', '2', '1'],
      ),
    ],
    durationSeconds: 120,
    userId: 'user-1',
    syncStatus: SyncStatus.pending,
  );
}
