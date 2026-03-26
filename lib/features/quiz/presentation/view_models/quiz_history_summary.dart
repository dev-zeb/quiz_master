import 'dart:math' as math;

import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';

class QuizHistorySummary {
  QuizHistorySummary({
    required this.quizId,
    required this.quizTitle,
    required this.attempts,
  });

  final String quizId;
  final String quizTitle;
  final List<QuizHistory> attempts;

  static List<QuizHistorySummary> fromHistories(List<QuizHistory> histories) {
    final grouped = <String, List<QuizHistory>>{};

    for (final history in histories) {
      grouped.putIfAbsent(history.quizId, () => []).add(history);
    }

    final summaries = grouped.entries.map((entry) {
      final attempts = List<QuizHistory>.from(entry.value)
        ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
      final latestAttempt = attempts.first;

      return QuizHistorySummary(
        quizId: entry.key,
        quizTitle: latestAttempt.quizTitle,
        attempts: attempts,
      );
    }).toList();

    summaries.sort((a, b) => b.lastPlayedAt.compareTo(a.lastPlayedAt));
    return summaries;
  }

  int get attemptCount => attempts.length;

  DateTime get lastPlayedAt => attempts.first.playedAt;

  double get averageScorePercent {
    if (attempts.isEmpty) return 0.0;

    final totalScore = attempts.fold<double>(
      0,
      (sum, attempt) => sum + attempt.scorePercent,
    );
    return totalScore / attempts.length;
  }

  double get bestScorePercent {
    if (attempts.isEmpty) return 0.0;

    return attempts.fold<double>(
      attempts.first.scorePercent,
      (best, attempt) => math.max(best, attempt.scorePercent),
    );
  }

  int get averageElapsedSeconds {
    if (attempts.isEmpty) return 0;

    final totalSeconds = attempts.fold<int>(
      0,
      (sum, attempt) => sum + attempt.elapsedTimeSeconds,
    );
    return (totalSeconds / attempts.length).round();
  }
}
