import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';
import 'package:quiz_master/features/quiz/data/datasources/local/quiz_local_data_source.dart';
import 'package:quiz_master/features/quiz/data/datasources/remote/quiz_remote_data_source.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_history_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_model.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/domain/repositories/quiz_repository.dart';

class QuizRepositoryImpl implements QuizRepository {
  final QuizLocalDataSource quizLocalDataSource;
  final QuizRemoteDataSource quizRemoteDataSource;
  final AuthRepository authRepository;

  QuizRepositoryImpl(
    this.quizLocalDataSource,
    this.quizRemoteDataSource,
    this.authRepository,
  );

  @override
  Future<void> addQuiz(Quiz quiz) async {
    final pendingQuiz = _markPendingSync(_scopeQuizToActiveSession(quiz));
    await quizLocalDataSource.addQuiz(QuizModel.fromEntity(pendingQuiz));
    await _syncQuizIfPossible(pendingQuiz);
  }

  @override
  Future<void> deleteQuizById(String id) async {
    final quiz = getQuizById(id);
    if (quiz == null) return;

    final activeUserId = authRepository.currentUser?.id;

    if (quiz.userId != null &&
        activeUserId != null &&
        quiz.userId == activeUserId) {
      await quizRemoteDataSource.deleteQuiz(
        userId: activeUserId,
        quizId: quiz.id,
      );
    }

    await quizLocalDataSource.deleteQuizById(id);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    final updatedQuiz = _markPendingSync(_scopeQuizToActiveSession(quiz));
    await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(updatedQuiz));
    await _syncQuizIfPossible(updatedQuiz);
  }

  @override
  Quiz? getQuizById(String id) {
    final quizModel = quizLocalDataSource.getQuizById(id);
    if (quizModel == null || !_isVisibleToActiveSession(quizModel.userId)) {
      return null;
    }
    return quizModel.toEntity();
  }

  @override
  List<Quiz> getQuizzes() {
    final quizModelList = quizLocalDataSource.getQuizzes();
    return quizModelList
        .where((quiz) => _isVisibleToActiveSession(quiz.userId))
        .map((q) => q.toEntity())
        .toList();
  }

  @override
  Future<void> addQuizHistory(QuizHistory quizHistory) async {
    final scopedHistory = _scopeHistoryToActiveSession(quizHistory);
    await quizLocalDataSource.addQuizHistory(
      QuizHistoryModel.fromEntity(scopedHistory),
    );

    final existingQuiz = quizLocalDataSource.getQuizById(scopedHistory.quizId);
    if (existingQuiz == null) return;
    if (!_isVisibleToSession(existingQuiz.userId, scopedHistory.userId)) {
      return;
    }

    final updatedQuiz = _markPendingSync(
      existingQuiz.toEntity().copyWith(
            playCount: existingQuiz.playCount + 1,
            sumScorePercent:
                existingQuiz.sumScorePercent + scopedHistory.scorePercent,
            sumCorrectAnswers:
                existingQuiz.sumCorrectAnswers + scopedHistory.correctAnswers,
            sumTotalQuestions:
                existingQuiz.sumTotalQuestions + scopedHistory.totalQuestions,
          ),
    );

    await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(updatedQuiz));
    await _syncQuizIfPossible(updatedQuiz);
  }

  @override
  List<QuizHistory> getQuizHistoryList() {
    final list = quizLocalDataSource.getQuizHistoryList();
    return list
        .where((history) => _isVisibleToActiveSession(history.userId))
        .map((m) => m.toEntity())
        .toList();
  }

  @override
  QuizHistory? getQuizHistoryById(String id) {
    final model = quizLocalDataSource.getQuizHistoryById(id);
    if (model == null || !_isVisibleToActiveSession(model.userId)) {
      return null;
    }
    return model.toEntity();
  }

  @override
  Future<void> syncQuizzes({required String userId}) async {
    final localQuizzes = quizLocalDataSource.getQuizzes().where((quiz) {
      return quiz.userId == userId;
    }).toList();
    final remoteQuizzes = await quizRemoteDataSource.fetchQuizzes(userId);

    final localMap = {for (final quiz in localQuizzes) quiz.id: quiz};
    final remoteMap = {for (final quiz in remoteQuizzes) quiz.id: quiz};
    final allIds = {...localMap.keys, ...remoteMap.keys};

    for (final id in allIds) {
      final local = localMap[id];
      final remote = remoteMap[id];

      if (remote == null && local != null) {
        await _syncQuizIfPossible(_scopeQuizToUser(local.toEntity(), userId));
      } else if (local == null && remote != null) {
        final remoteQuiz = _scopeQuizToUser(remote.toEntity(), userId).copyWith(
          syncStatus: SyncStatus.synced,
        );
        await quizLocalDataSource.addQuiz(QuizModel.fromEntity(remoteQuiz));
      } else if (local != null && remote != null) {
        final localDate =
            local.lastSyncedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final remoteDate =
            remote.lastSyncedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        if (localDate.isAfter(remoteDate)) {
          await _syncQuizIfPossible(_scopeQuizToUser(local.toEntity(), userId));
        } else {
          final remoteQuiz =
              _scopeQuizToUser(remote.toEntity(), userId).copyWith(
            syncStatus: SyncStatus.synced,
          );
          await quizLocalDataSource.updateQuiz(
            QuizModel.fromEntity(remoteQuiz),
          );
        }
      }
    }
  }

  Future<void> _syncQuizIfPossible(Quiz quiz) async {
    final activeUserId = authRepository.currentUser?.id;
    if (quiz.userId == null ||
        activeUserId == null ||
        quiz.userId != activeUserId) {
      return;
    }

    try {
      final syncedQuiz = quiz.copyWith(
        syncStatus: SyncStatus.synced,
        lastSyncedAt: DateTime.now(),
      );
      await quizRemoteDataSource.upsertQuiz(QuizModel.fromEntity(syncedQuiz));
      await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(syncedQuiz));
    } catch (_) {
      final failedQuiz = quiz.copyWith(syncStatus: SyncStatus.failed);
      await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(failedQuiz));
    }
  }

  Quiz _markPendingSync(Quiz quiz) {
    return quiz.copyWith(
      syncStatus: SyncStatus.pending,
      lastSyncedAt: quiz.userId != null ? DateTime.now() : quiz.lastSyncedAt,
    );
  }

  Quiz _scopeQuizToActiveSession(Quiz quiz) {
    final activeUserId = authRepository.currentUser?.id;
    return _scopeQuizToUser(quiz, activeUserId);
  }

  Quiz _scopeQuizToUser(Quiz quiz, String? userId) {
    if (userId == null) {
      return quiz.copyWith(
        userId: null,
        lastSyncedAt: null,
        syncStatus: SyncStatus.pending,
      );
    }

    if (quiz.userId == userId) return quiz;

    return quiz.copyWith(
      userId: userId,
      createdByUserId: quiz.createdByUserId ?? userId,
      syncStatus: SyncStatus.pending,
    );
  }

  QuizHistory _scopeHistoryToActiveSession(QuizHistory history) {
    final activeUserId = authRepository.currentUser?.id;
    if (history.userId == activeUserId) return history;

    return QuizHistory(
      id: history.id,
      quizId: history.quizId,
      quizTitle: history.quizTitle,
      selectedAnswers: history.selectedAnswers,
      questions: history.questions,
      playedAt: history.playedAt,
      elapsedTimeSeconds: history.elapsedTimeSeconds,
      totalDurationSeconds: history.totalDurationSeconds,
      userId: activeUserId,
    );
  }

  bool _isVisibleToActiveSession(String? ownerUserId) {
    return _isVisibleToSession(ownerUserId, authRepository.currentUser?.id);
  }

  bool _isVisibleToSession(String? ownerUserId, String? activeUserId) {
    if (activeUserId == null) {
      return ownerUserId == null;
    }
    return ownerUserId == activeUserId;
  }
}
