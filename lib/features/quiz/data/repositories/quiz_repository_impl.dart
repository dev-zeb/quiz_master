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
    final pendingQuiz = _markPendingSync(quiz);
    await quizLocalDataSource.addQuiz(QuizModel.fromEntity(pendingQuiz));
    await _syncQuizIfPossible(pendingQuiz);
  }

  @override
  Future<void> deleteQuizById(String id) async {
    final quiz = quizLocalDataSource.getQuizById(id)?.toEntity();
    final activeUserId = authRepository.currentUser?.id;

    if (quiz?.userId != null &&
        activeUserId != null &&
        quiz!.userId == activeUserId) {
      await quizRemoteDataSource.deleteQuiz(
        userId: activeUserId,
        quizId: quiz.id,
      );
    }

    await quizLocalDataSource.deleteQuizById(id);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    final updatedQuiz = _markPendingSync(quiz);
    await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(updatedQuiz));
    await _syncQuizIfPossible(updatedQuiz);
  }

  @override
  Quiz? getQuizById(String id) {
    final quizModel = quizLocalDataSource.getQuizById(id);
    return quizModel?.toEntity();
  }

  @override
  List<Quiz> getQuizzes() {
    final quizModelList = quizLocalDataSource.getQuizzes();
    return quizModelList.map((q) => q.toEntity()).toList();
  }

  @override
  Future<void> addQuizHistory(QuizHistory quizHistory) async {
    await quizLocalDataSource.addQuizHistory(
      QuizHistoryModel.fromEntity(quizHistory),
    );

    final existingQuiz = quizLocalDataSource.getQuizById(quizHistory.quizId);
    if (existingQuiz == null) return;

    final updatedQuiz = _markPendingSync(
      existingQuiz.toEntity().copyWith(
        playCount: existingQuiz.playCount + 1,
        sumScorePercent:
            existingQuiz.sumScorePercent + quizHistory.scorePercent,
        sumCorrectAnswers:
            existingQuiz.sumCorrectAnswers + quizHistory.correctAnswers,
        sumTotalQuestions:
            existingQuiz.sumTotalQuestions + quizHistory.totalQuestions,
      ),
    );

    await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(updatedQuiz));
    await _syncQuizIfPossible(updatedQuiz);
  }

  @override
  List<QuizHistory> getQuizHistoryList() {
    final list = quizLocalDataSource.getQuizHistoryList();
    return list.map((m) => m.toEntity()).toList();
  }

  @override
  QuizHistory? getQuizHistoryById(String id) {
    final model = quizLocalDataSource.getQuizHistoryById(id);
    return model?.toEntity();
  }

  @override
  Future<void> syncQuizzes({required String userId}) async {
    final localQuizzes = quizLocalDataSource.getQuizzes();
    final remoteQuizzes = await quizRemoteDataSource.fetchQuizzes(userId);

    final localMap = {for (final quiz in localQuizzes) quiz.id: quiz};
    final remoteMap = {for (final quiz in remoteQuizzes) quiz.id: quiz};
    final allIds = {...localMap.keys, ...remoteMap.keys};

    for (final id in allIds) {
      final local = localMap[id];
      final remote = remoteMap[id];

      if (remote == null && local != null) {
        final localQuiz = await _bindQuizToUser(local.toEntity(), userId);
        await _syncQuizIfPossible(localQuiz);
      } else if (local == null && remote != null) {
        final remoteQuiz = remote.toEntity().copyWith(
          syncStatus: SyncStatus.synced,
        );
        await quizLocalDataSource.addQuiz(QuizModel.fromEntity(remoteQuiz));
      } else if (local != null && remote != null) {
        final localDate =
            local.lastSyncedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final remoteDate =
            remote.lastSyncedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        if (localDate.isAfter(remoteDate)) {
          final localQuiz = await _bindQuizToUser(local.toEntity(), userId);
          await _syncQuizIfPossible(localQuiz);
        } else {
          final remoteQuiz = remote.toEntity().copyWith(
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

  Future<Quiz> _bindQuizToUser(Quiz quiz, String userId) async {
    if (quiz.userId == userId) return quiz;

    final reboundQuiz = quiz.copyWith(
      userId: userId,
      createdByUserId: quiz.createdByUserId ?? userId,
      syncStatus: SyncStatus.pending,
    );
    await quizLocalDataSource.updateQuiz(QuizModel.fromEntity(reboundQuiz));
    return reboundQuiz;
  }
}
