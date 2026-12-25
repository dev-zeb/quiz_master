import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';

import 'question_model.dart';

part 'quiz_model.g.dart';

@HiveType(typeId: 1)
class QuizModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final List<QuestionModel> questions;

  @HiveField(3)
  final int? durationSeconds;

  @HiveField(4)
  final String? userId;

  @HiveField(5)
  final DateTime? lastSyncedAt;

  @HiveField(6)
  final String syncStatus;

  @HiveField(7)
  final bool isPublic;

  @HiveField(8)
  final String? createdByUserId;

  @HiveField(9)
  final DateTime? createdAt;

  // NEW: stats
  @HiveField(10)
  final int playCount;

  @HiveField(11)
  final double sumScorePercent;

  @HiveField(12)
  final int sumCorrectAnswers;

  @HiveField(13)
  final int sumTotalQuestions;

  QuizModel({
    required this.id,
    required this.title,
    required this.questions,
    this.durationSeconds,
    this.userId,
    this.lastSyncedAt,
    this.syncStatus = 'pending',
    this.isPublic = false,
    this.createdByUserId,
    this.createdAt,
    this.playCount = 0,
    this.sumScorePercent = 0.0,
    this.sumCorrectAnswers = 0,
    this.sumTotalQuestions = 0,
  });

  QuizModel copyWith({
    String? id,
    String? title,
    List<QuestionModel>? questions,
    int? durationSeconds,
    String? userId,
    DateTime? lastSyncedAt,
    String? syncStatus,
    bool? isPublic,
    String? createdByUserId,
    DateTime? createdAt,
    int? playCount,
    double? sumScorePercent,
    int? sumCorrectAnswers,
    int? sumTotalQuestions,
  }) {
    return QuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      questions: questions ?? this.questions,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      userId: userId ?? this.userId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      isPublic: isPublic ?? this.isPublic,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdAt: createdAt ?? this.createdAt,
      playCount: playCount ?? this.playCount,
      sumScorePercent: sumScorePercent ?? this.sumScorePercent,
      sumCorrectAnswers: sumCorrectAnswers ?? this.sumCorrectAnswers,
      sumTotalQuestions: sumTotalQuestions ?? this.sumTotalQuestions,
    );
  }

  // Convert from domain entity to data model
  factory QuizModel.fromEntity(Quiz quiz) {
    return QuizModel(
      id: quiz.id,
      title: quiz.title,
      questions:
          quiz.questions.map((q) => QuestionModel.fromEntity(q)).toList(),
      durationSeconds: quiz.durationSeconds,
      userId: quiz.userId,
      lastSyncedAt: quiz.lastSynedAt,
      syncStatus: quiz.syncStatus.name,
      isPublic: quiz.isPublic,
      createdByUserId: quiz.createdByUserId,
      createdAt: quiz.createdAt,
      playCount: quiz.playCount,
      sumScorePercent: quiz.sumScorePercent,
      sumCorrectAnswers: quiz.sumCorrectAnswers,
      sumTotalQuestions: quiz.sumTotalQuestions,
    );
  }

  // Convert from data model to domain entity
  Quiz toEntity() {
    return Quiz(
      id: id,
      title: title,
      questions: questions.map((q) => q.toEntity()).toList(),
      durationSeconds: durationSeconds ?? 120,
      userId: userId,
      lastSyncedAt: lastSyncedAt,
      syncStatus: _syncStatusFromString(syncStatus),
      isPublic: isPublic,
      createdByUserId: createdByUserId,
      createdAt: createdAt,
      playCount: playCount,
      sumScorePercent: sumScorePercent,
      sumCorrectAnswers: sumCorrectAnswers,
      sumTotalQuestions: sumTotalQuestions,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'questions': questions.map((q) => q.toMap()).toList(),
      'durationSeconds': durationSeconds,
      'userId': userId,
      'lastSyncedAt': (lastSyncedAt ?? DateTime.now()).toUtc(),
      'syncStatus': syncStatus,
      'isPublic': isPublic,
      'createdByUserId': createdByUserId,
      'createdAt': (createdAt ?? DateTime.now()).toUtc(),
      'playCount': playCount,
      'sumScorePercent': sumScorePercent,
      'sumCorrectAnswers': sumCorrectAnswers,
      'sumTotalQuestions': sumTotalQuestions,
    };
  }

  factory QuizModel.fromFirestore(Map<String, dynamic> data) {
    final syncedTimestamp = data['lastSyncedAt'];
    DateTime? syncedAt;
    if (syncedTimestamp is Timestamp) {
      syncedAt = syncedTimestamp.toDate();
    } else if (syncedTimestamp is DateTime) {
      syncedAt = syncedTimestamp;
    } else if (syncedTimestamp is String) {
      syncedAt = DateTime.tryParse(syncedTimestamp);
    }

    final createdField = data['createdAt'];
    DateTime? createdAt;
    if (createdField is Timestamp) {
      createdAt = createdField.toDate();
    } else if (createdField is DateTime) {
      createdAt = createdField;
    } else if (createdField is String) {
      createdAt = DateTime.tryParse(createdField);
    }

    return QuizModel(
      id: data['id'] as String,
      title: data['title'] as String,
      questions: (data['questions'] as List<dynamic>)
          .map((q) => QuestionModel.fromMap(q as Map<String, dynamic>))
          .toList(),
      durationSeconds: (data['durationSeconds'] as num?)?.toInt(),
      userId: data['userId'] as String?,
      lastSyncedAt: syncedAt,
      syncStatus: data['syncStatus'] as String? ?? 'synced',
      isPublic: data['isPublic'] as bool? ?? false,
      createdByUserId: data['createdByUserId'] as String?,
      createdAt: createdAt,
      playCount: (data['playCount'] as num? ?? 0).toInt(),
      sumScorePercent: (data['sumScorePercent'] as num? ?? 0.0).toDouble(),
      sumCorrectAnswers: (data['sumCorrectAnswers'] as num? ?? 0).toInt(),
      sumTotalQuestions: (data['sumTotalQuestions'] as num? ?? 0).toInt(),
    );
  }

  SyncStatus _syncStatusFromString(String? value) {
    switch (value) {
      case 'synced':
        return SyncStatus.synced;
      case 'failed':
        return SyncStatus.failed;
      default:
        return SyncStatus.pending;
    }
  }
}
